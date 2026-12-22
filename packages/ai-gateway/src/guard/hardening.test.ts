import { describe, expect, it, vi } from "vitest";
import type { ModelRoute } from "../contract.js";
import { AiAbuseBlockedError, AiBudgetExceededError } from "../errors.js";
import { createAbuseDetector, createMemoryAbuseStore, hashPrompt, type AbuseState, type AbuseStateStore } from "./abuse.js";
import { PESSIMISTIC_PRICE, createCostEstimator, parseModelPrices } from "./cost.js";
import { createGuardedGateway } from "./gateway.js";
import { createMemoryUsageRecorder } from "./usage.js";

const clock = (start = 1_800_000_000_000) => {
  let t = start;
  return { now: () => t, advance: (ms: number) => (t += ms) };
};

describe("cost estimator", () => {
  it("parses a price table and skips malformed entries", () => {
    expect(parseModelPrices("a/b=100/200;bad;c=x/1;d:free=0/0; e=5/6 ")).toEqual({
      "a/b": { inputPer1kMicroUsd: 100, outputPer1kMicroUsd: 200 },
      "d:free": { inputPer1kMicroUsd: 0, outputPer1kMicroUsd: 0 },
      e: { inputPer1kMicroUsd: 5, outputPer1kMicroUsd: 6 },
    });
    expect(parseModelPrices(undefined)).toEqual({});
  });
  it("prices listed models, rounds up, and treats :free as zero", () => {
    const est = createCostEstimator({ m: { inputPer1kMicroUsd: 1000, outputPer1kMicroUsd: 3000 } });
    expect(est("m", 1000, 1000)).toBe(4000);
    expect(est("m", 1, 1)).toBe(4); // 1 + 3 micro-USD, rounded up from 1 and 3
    expect(est("vendor/x:free", 5000, 5000)).toBe(0);
    expect(est("none", 5000, 5000)).toBe(0);
  });
  it("prices an unknown paid model pessimistically, never as zero", () => {
    const est = createCostEstimator({});
    expect(est("vendor/paid", 1000, 1000)).toBe(PESSIMISTIC_PRICE.inputPer1kMicroUsd + PESSIMISTIC_PRICE.outputPer1kMicroUsd);
  });
});

const route = (models: string[]): ModelRoute => ({ task: "doubt_help", models: models as ModelRoute["models"], maxOutputTokens: 1000, temperature: 0, modelFamily: "f" });
const request = { task: "doubt_help" as const, subjectId: "u1", messages: [{ role: "system" as const, content: "t" }, { role: "user" as const, content: "q" }] };

describe("cost-cap accounting", () => {
  const price = (m: string) => (m === "dear" ? 10_000 : 1_000);
  const estimate = (m: string, _i: number, o: number) => (price(m) * o) / 1000;

  it("reserves the dearest model of the route, so a fallback cannot overshoot the cap", async () => {
    const complete = vi.fn(async () => ({ text: "x", inputTokens: 1, outputTokens: 1, costMicroUsd: 5 }));
    const gw = createGuardedGateway({ complete }, {
      routes: () => route(["cheap", "dear"]), clock: clock(), abuseEnabled: false, estimateCostMicroUsd: estimate,
      config: { limits: { globalDailyCostMicroUsd: 9_999 } },
    });
    // dear costs 10_000 for 1000 output tokens, which is over the 9_999 cap, so nothing is called.
    await expect(gw.complete(request)).rejects.toBeInstanceOf(AiBudgetExceededError);
    expect(complete).not.toHaveBeenCalled();
  });

  it("reconciles to the real cost after the call so the cap is not burned by the estimate", async () => {
    const gw = createGuardedGateway({ complete: async () => ({ text: "x", inputTokens: 2, outputTokens: 2, costMicroUsd: 100 }) }, {
      routes: () => route(["cheap"]), clock: clock(), abuseEnabled: false, estimateCostMicroUsd: estimate,
      config: { limits: { globalDailyCostMicroUsd: 2_500 } },
    });
    for (let i = 0; i < 10; i++) await gw.complete(request); // 10 x 100 = 1000 used, each reserved 1000 while running
    await expect(gw.complete(request)).resolves.toBeDefined();
  });

  it("two concurrent calls cannot both reserve past the cap", async () => {
    let release!: () => void;
    const gate = new Promise<void>((r) => (release = r));
    const complete = vi.fn(async () => {
      await gate;
      return { text: "x", inputTokens: 1, outputTokens: 1, costMicroUsd: 10 };
    });
    const gw = createGuardedGateway({ complete }, {
      routes: () => route(["cheap"]), clock: clock(), abuseEnabled: false, estimateCostMicroUsd: estimate,
      config: { limits: { globalDailyCostMicroUsd: 1_500 } },
    });
    const first = gw.complete(request);
    await new Promise((r) => setTimeout(r, 0));
    await expect(gw.complete(request)).rejects.toBeInstanceOf(AiBudgetExceededError);
    release();
    await first;
  });

  it("records the estimated cost of a streamed answer in the usage log", async () => {
    const usage = createMemoryUsageRecorder();
    const gw = createGuardedGateway({ complete: async () => ({ text: "", inputTokens: 0, outputTokens: 0, costMicroUsd: 0 }), stream: async function* () { yield "abcd".repeat(100); } }, {
      routes: () => route(["cheap"]), clock: clock(), abuseEnabled: false, estimateCostMicroUsd: estimate, usage,
    });
    for await (const _ of gw.stream(request)) void _;
    expect(usage.records().at(-1)?.costMicroUsd).toBeGreaterThan(0);
  });
});

describe("abuse state in a shared store", () => {
  const slow = (store: AbuseStateStore, c = clock()) => createAbuseDetector({ clock: c, store, config: { maxBurst: 2 } });

  it("counts across two detectors that share a store, as two serverless instances would", async () => {
    const store = createMemoryAbuseStore();
    const a = slow(store);
    const b = slow(store);
    await a.check("u", hashPrompt("one"));
    await b.check("u", hashPrompt("two"));
    await expect(a.check("u", hashPrompt("three"))).rejects.toBeInstanceOf(AiAbuseBlockedError);
    await expect(b.check("u", hashPrompt("four"))).rejects.toBeInstanceOf(AiAbuseBlockedError);
  });

  it("a block set on one instance is seen by another, including a manual block", async () => {
    const store = createMemoryAbuseStore();
    const c = clock();
    await slow(store, c).block("u", 60_000);
    expect(await slow(store, c).isBlocked("u")).toBe(true);
    await expect(slow(store, c).check("u", "h")).rejects.toBeInstanceOf(AiAbuseBlockedError);
    c.advance(61_000);
    expect(await slow(store, c).isBlocked("u")).toBe(false);
  });

  it("failure ratio is shared too", async () => {
    const store = createMemoryAbuseStore();
    const d = createAbuseDetector({ clock: clock(), store, config: { failureMinSamples: 4 } });
    const e = createAbuseDetector({ clock: clock(), store, config: { failureMinSamples: 4 } });
    await d.recordOutcome("u", false);
    await e.recordOutcome("u", false);
    await d.recordOutcome("u", false);
    await e.recordOutcome("u", false);
    expect(await d.isBlocked("u")).toBe(true);
  });

  it("a failing store never breaks a request (fails open) and never throws from recordOutcome", async () => {
    const broken: AbuseStateStore = { load: async () => { throw new Error("db down"); }, save: async () => { throw new Error("db down"); } };
    const d = createAbuseDetector({ clock: clock(), store: broken });
    await expect(d.check("u", "h")).resolves.toBeUndefined();
    await expect(d.recordOutcome("u", true)).resolves.toBeUndefined();
    expect(await d.isBlocked("u")).toBe(false);
  });

  it("memory store evicts the oldest subject past its cap", async () => {
    const store = createMemoryAbuseStore(2);
    const s: AbuseState = { times: [], hashes: [], outcomes: [], blockedUntil: 0, blockKind: "manual" };
    await store.save("a", s);
    await store.save("b", s);
    await store.save("c", s);
    expect(await store.load("a")).toBeUndefined();
    expect(await store.load("c")).toBeDefined();
  });
});
