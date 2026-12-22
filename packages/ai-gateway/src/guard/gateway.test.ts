import { describe, expect, it, vi } from "vitest";
import type { AiRequest, ModelRoute } from "../contract.js";
import { AiAbuseBlockedError, AiBudgetExceededError, AiInputTooLargeError, AiUnavailableError } from "../errors.js";
import { createGuardedGateway, readGuardConfig, type GuardedGatewayDeps } from "./gateway.js";
import { ProviderHttpError, type AiProvider, type ProviderRequest, type ProviderResult } from "./types.js";
import { createMemoryUsageRecorder } from "./usage.js";

const route = (task: ModelRoute["task"] = "doubt_help", models: string[] = ["m1", "m2"]): ModelRoute => ({
  task,
  models: models as ModelRoute["models"],
  maxOutputTokens: 100,
  temperature: 0,
  modelFamily: "f",
});
const ok = (text = "answer", inputTokens = 20, outputTokens = 10): ProviderResult => ({ text, inputTokens, outputTokens, costMicroUsd: 7 });
const req = (over: Partial<AiRequest> = {}): AiRequest => ({
  task: "doubt_help",
  subjectId: "u1",
  messages: [
    { role: "system", content: "tutor" },
    { role: "user", content: "what is inflation?" },
  ],
  ...over,
});

function setup(provider: Partial<AiProvider> & { complete: AiProvider["complete"] }, over: Partial<GuardedGatewayDeps> = {}) {
  const usage = createMemoryUsageRecorder();
  const gw = createGuardedGateway(provider, {
    routes: (t) => route(t),
    clock: { now: () => 1_800_000_000_000 },
    usage,
    sleep: async () => {},
    random: () => 0,
    abuseEnabled: false,
    ...over,
  });
  return { gw, usage };
}

describe("guarded gateway: happy path and redaction", () => {
  it("redacts personal data before the provider sees it and records usage", async () => {
    const seen: ProviderRequest[] = [];
    const { gw, usage } = setup({ complete: async (r) => (seen.push(r), ok()) });
    const res = await gw.complete(req({ messages: [{ role: "system", content: "tutor" }, { role: "user", content: "mail me at asha@example.com or 9876543210" }] }));
    expect(res).toMatchObject({ text: "answer", model: "m1", cached: false, costMicroUsd: 7 });
    const sent = JSON.stringify(seen[0]?.messages);
    expect(sent).not.toContain("asha@example.com");
    expect(sent).not.toContain("9876543210");
    expect(sent).toContain("[email]");
    expect(usage.records()[0]).toMatchObject({ task: "doubt_help", subjectId: "u1", model: "m1", inputTokens: 20, outputTokens: 10, costMicroUsd: 7, cached: false, outcome: "ok" });
    expect(usage.records()[0]).not.toHaveProperty("prompt");
  });
  it("a failing usage recorder never fails the request", async () => {
    const { gw } = setup({ complete: async () => ok() }, { usage: { record: async () => { throw new Error("db down"); } } });
    await expect(gw.complete(req())).resolves.toMatchObject({ text: "answer" });
  });
});

describe("guarded gateway: retry, fallback and breaker", () => {
  it("retries a 503 on the same model, then succeeds", async () => {
    let n = 0;
    const { gw } = setup({ complete: async () => { if (++n === 1) throw new ProviderHttpError(503); return ok(); } });
    expect((await gw.complete(req())).model).toBe("m1");
    expect(n).toBe(2);
  });
  it("falls through to the next model after retries are exhausted", async () => {
    const models: string[] = [];
    const { gw } = setup({ complete: async (r) => { models.push(r.model); if (r.model === "m1") throw new ProviderHttpError(500); return ok("from m2"); } });
    const res = await gw.complete(req());
    expect(res).toMatchObject({ model: "m2", text: "from m2" });
    expect(models).toEqual(["m1", "m1", "m1", "m2"]); // 1 try + 2 retries
  });
  it("does not retry a 4xx but still tries the next model", async () => {
    const models: string[] = [];
    const { gw } = setup({ complete: async (r) => { models.push(r.model); if (r.model === "m1") throw new ProviderHttpError(400); return ok(); } });
    await gw.complete(req());
    expect(models).toEqual(["m1", "m2"]);
  });
  it("opens the breaker after repeated failures and skips that model", async () => {
    const models: string[] = [];
    const { gw } = setup(
      { complete: async (r) => { models.push(r.model); if (r.model === "m1") throw new ProviderHttpError(400); return ok(); } },
      { breaker: { failureThreshold: 2, coolDownMs: 60_000 } },
    );
    await gw.complete(req());
    await gw.complete(req());
    models.length = 0;
    await gw.complete(req());
    expect(models).toEqual(["m2"]);
    expect(gw.breakers.state("provider:m1")).toBe("open");
  });
  it("throws AiUnavailableError when all models fail", async () => {
    const { gw, usage } = setup({ complete: async () => { throw new ProviderHttpError(500); } });
    await expect(gw.complete(req())).rejects.toMatchObject({ reason: "all_models_failed" });
    expect(usage.records().at(-1)?.outcome).toBe("unavailable");
  });
  it("reports circuit_open when every breaker is open, without calling the provider", async () => {
    const complete = vi.fn(async () => { throw new ProviderHttpError(400); });
    const { gw } = setup({ complete }, { breaker: { failureThreshold: 1, coolDownMs: 60_000 } });
    await expect(gw.complete(req())).rejects.toBeInstanceOf(AiUnavailableError);
    complete.mockClear();
    await expect(gw.complete(req())).rejects.toMatchObject({ reason: "circuit_open" });
    expect(complete).not.toHaveBeenCalled();
  });
  it("serves a stale cached answer when everything is down, for cacheable tasks only", async () => {
    let down = false;
    let now = 0;
    const clock = { now: () => now };
    const { gw } = setup(
      { complete: async () => { if (down) throw new ProviderHttpError(500); return ok("explained"); } },
      { clock, config: { cacheTtlMs: 1000 }, routes: (t) => route(t) },
    );
    const r = req({ task: "explain_question", cacheKey: "q1" });
    await gw.complete(r);
    down = true;
    now += 5000; // past TTL
    expect(await gw.complete(r)).toMatchObject({ text: "explained", cached: true });
    await expect(gw.complete(req({ task: "doubt_help", cacheKey: "q1" }))).rejects.toBeInstanceOf(AiUnavailableError);
  });
});

describe("guarded gateway: timeout and cancellation", () => {
  it("times out with AiUnavailableError, aborts the provider request and does not retry", async () => {
    vi.useFakeTimers();
    try {
      let calls = 0;
      let aborted = false;
      const { gw, usage } = setup({
        complete: (r) => { calls++; return new Promise((_, rej) => r.signal.addEventListener("abort", () => { aborted = true; rej(Object.assign(new Error("a"), { name: "AbortError" })); })); },
      });
      const p = gw.complete(req(), { timeoutMs: 1000 }).catch((e) => e);
      await vi.advanceTimersByTimeAsync(1100);
      expect(await p).toBeInstanceOf(AiUnavailableError);
      expect(aborted).toBe(true);
      expect(calls).toBeLessThanOrEqual(2); // one per model at most, never a retry of a timeout
      expect(usage.records().at(-1)?.outcome).toBe("timeout");
    } finally {
      vi.useRealTimers();
    }
  });
  it("a hung first model times out per attempt and the fallback answers", async () => {
    vi.useFakeTimers();
    try {
      const { gw } = setup({
        complete: (r) => r.model === "m1" ? new Promise((_, rej) => r.signal.addEventListener("abort", () => rej(Object.assign(new Error("a"), { name: "AbortError" })))) : Promise.resolve(ok("fast")),
      });
      const p = gw.complete(req(), { timeoutMs: 1000 });
      await vi.advanceTimersByTimeAsync(600);
      expect((await p).model).toBe("m2");
    } finally {
      vi.useRealTimers();
    }
  });
  it("uses 20s for live tasks and 60s for batch by default", () => {
    expect(readGuardConfig({})).toMatchObject({ liveTimeoutMs: 20_000, batchTimeoutMs: 60_000, maxRetries: 2 });
    expect(readGuardConfig({ AI_MAX_RETRIES: "9", AI_TIMEOUT_LIVE_MS: "5000" })).toMatchObject({ maxRetries: 5, liveTimeoutMs: 5000 });
  });
  it("caller abort propagates to the provider, releases budget and is not a breaker failure", async () => {
    const ac = new AbortController();
    let seenSignal: AbortSignal | undefined;
    const { gw, usage } = setup(
      { complete: (r) => { seenSignal = r.signal; return new Promise((_, rej) => r.signal.addEventListener("abort", () => rej(Object.assign(new Error("a"), { name: "AbortError" })))); } },
      { config: { limits: { globalDailyTokens: 1000 } }, breaker: { failureThreshold: 1 } },
    );
    const p = gw.complete(req(), { signal: ac.signal }).catch((e) => e);
    await vi.waitFor(() => expect(seenSignal).toBeDefined());
    ac.abort();
    expect(await p).toMatchObject({ name: "AbortError" });
    expect(seenSignal?.aborted).toBe(true);
    expect(gw.breakers.state("provider:m1")).toBe("closed");
    expect(usage.records().at(-1)?.outcome).toBe("cancelled");
  });
});

describe("guarded gateway: budget and context", () => {
  it("refuses before calling the provider when the user is over their daily cap", async () => {
    const complete = vi.fn(async () => ok());
    const { gw, usage } = setup({ complete }, { config: { limits: { userDailyTokens: 130 } } });
    await gw.complete(req()); // settles to 30 tokens, next reserve is ~118 more
    await expect(gw.complete(req())).rejects.toBeInstanceOf(AiBudgetExceededError);
    expect(complete).toHaveBeenCalledTimes(1);
    expect(usage.records().at(-1)?.outcome).toBe("budget_exceeded");
  });
  it("settles to actual tokens so small answers do not burn the cap", async () => {
    const { gw } = setup({ complete: async () => ok("x", 10, 5) }, { config: { limits: { userDailyTokens: 400 } } });
    for (let i = 0; i < 10; i++) await gw.complete(req());
  });
  it("releases the reservation when every model fails", async () => {
    const { gw } = setup({ complete: async () => { throw new ProviderHttpError(500); } }, { config: { limits: { userDailyTokens: 250 } } });
    for (let i = 0; i < 5; i++) await expect(gw.complete(req())).rejects.toBeInstanceOf(AiUnavailableError);
  });
  it("sends budget alerts through the callback", async () => {
    const alerts: number[] = [];
    const { gw } = setup({ complete: async () => ok("x", 10, 5) }, { config: { limits: { globalDailyTokens: 200 } }, onBudgetAlert: (a) => void alerts.push(a.threshold) });
    await gw.complete(req());
    expect(alerts).toContain(50);
  });
  it("rejects oversize input with a typed error and never calls the provider", async () => {
    const complete = vi.fn(async () => ok());
    const { gw, usage } = setup({ complete }, { config: { context: { maxMessageChars: 50 } } });
    await expect(gw.complete(req({ messages: [{ role: "system", content: "t" }, { role: "user", content: "z".repeat(51) }] }))).rejects.toBeInstanceOf(AiInputTooLargeError);
    expect(complete).not.toHaveBeenCalled();
    expect(usage.records().at(-1)?.outcome).toBe("too_large");
  });
  it("trims old turns before sending", async () => {
    const seen: ProviderRequest[] = [];
    const { gw } = setup({ complete: async (r) => (seen.push(r), ok()) }, { config: { context: { maxTurns: 3 } } });
    const msgs: AiRequest["messages"] = [{ role: "system", content: "s" }];
    for (let i = 0; i < 10; i++) msgs.push({ role: "user", content: `q${i}` });
    await gw.complete(req({ messages: msgs }));
    expect(seen[0]?.messages.map((m) => m.content)).toEqual(["s", "q7", "q8", "q9"]);
  });
});

describe("guarded gateway: cache and single flight", () => {
  it("serves the second identical explain request from cache with no provider call or cost", async () => {
    const complete = vi.fn(async () => ok("explained"));
    const { gw, usage } = setup({ complete });
    const r = req({ task: "explain_question", cacheKey: "q1", subjectId: undefined });
    await gw.complete(r);
    const second = await gw.complete(r);
    expect(complete).toHaveBeenCalledTimes(1);
    expect(second).toMatchObject({ cached: true, costMicroUsd: 0, text: "explained" });
    expect(usage.records().at(-1)).toMatchObject({ cached: true, outcome: "cached" });
  });
  it("never caches doubt_help, even with a cacheKey", async () => {
    const complete = vi.fn(async () => ok());
    const { gw } = setup({ complete });
    await gw.complete(req({ cacheKey: "same" }));
    await gw.complete(req({ cacheKey: "same" }));
    expect(complete).toHaveBeenCalledTimes(2);
  });
  it("concurrent identical requests share one provider call", async () => {
    let release!: (r: ProviderResult) => void;
    const complete = vi.fn(() => new Promise<ProviderResult>((r) => (release = r)));
    const { gw } = setup({ complete });
    const r = req({ task: "verify_answer", cacheKey: "q9" });
    const all = Promise.all([gw.complete(r), gw.complete(r), gw.complete(r)]);
    await vi.waitFor(() => expect(complete).toHaveBeenCalled());
    release(ok("verdict"));
    const out = await all;
    expect(complete).toHaveBeenCalledTimes(1);
    expect(out.map((o) => o.text)).toEqual(["verdict", "verdict", "verdict"]);
  });
});

describe("guarded gateway: abuse", () => {
  it("blocks a hammering user with a typed error and leaves other users alone", async () => {
    const complete = vi.fn(async () => ok());
    const signals: string[] = [];
    const { gw, usage } = setup({ complete }, { abuseEnabled: true, abuse: { maxBurst: 2, burstWindowMs: 5000 }, abuseSignals: { emit: (s) => void signals.push(s.kind) } });
    const prompt = (i: number): AiRequest => req({ messages: [{ role: "system", content: "t" }, { role: "user", content: `different ${i}` }] });
    await gw.complete(prompt(1));
    await gw.complete(prompt(2));
    await expect(gw.complete(prompt(3))).rejects.toBeInstanceOf(AiAbuseBlockedError);
    await expect(gw.complete({ ...prompt(4), subjectId: "other" })).resolves.toBeDefined();
    expect(signals).toEqual(["burst"]);
    expect(usage.records().some((r) => r.outcome === "abuse_blocked")).toBe(true);
  });
  it("detects the same redacted prompt repeated", async () => {
    const { gw } = setup({ complete: async () => ok() }, { abuseEnabled: true, abuse: { repeatThreshold: 3, maxBurst: 99, cadenceMaxCv: 0 } });
    const r = (mail: string) => req({ messages: [{ role: "system", content: "t" }, { role: "user", content: `hello ${mail}` }] });
    await gw.complete(r("a@x.com"));
    await gw.complete(r("b@y.com")); // redacts to the same text
    await expect(gw.complete(r("c@z.com"))).rejects.toMatchObject({ signal: "repeat" });
  });
});

describe("guarded gateway: streaming", () => {
  async function collect(it: AsyncIterable<string>) {
    const out: string[] = [];
    for await (const c of it) out.push(c);
    return out;
  }
  it("streams chunks, enforces the budget and records usage", async () => {
    const { gw, usage } = setup({ complete: async () => ok(), stream: async function* () { yield "he"; yield "llo"; } }, { config: { limits: { userDailyTokens: 130 } } });
    expect(await collect(gw.stream(req()))).toEqual(["he", "llo"]);
    expect(usage.records().at(-1)).toMatchObject({ outcome: "ok", model: "m1" });
    await expect(collect(gw.stream(req()))).rejects.toBeInstanceOf(AiBudgetExceededError);
  });
  it("falls back to the next model when a stream fails before the first chunk", async () => {
    const { gw } = setup({
      complete: async () => ok(),
      stream: async function* (r) { if (r.model === "m1") throw new ProviderHttpError(500); yield "from m2"; },
    });
    expect(await collect(gw.stream(req()))).toEqual(["from m2"]);
  });
  it("does not switch model after text was sent", async () => {
    const { gw } = setup({ complete: async () => ok(), stream: async function* () { yield "part"; throw new ProviderHttpError(500); } });
    const got: string[] = [];
    await expect((async () => { for await (const c of gw.stream(req())) got.push(c); })()).rejects.toBeInstanceOf(AiUnavailableError);
    expect(got).toEqual(["part"]);
  });
  it("caller abort reaches the provider stream and ends the generator", async () => {
    const ac = new AbortController();
    let providerSignal: AbortSignal | undefined;
    const { gw, usage } = setup({
      complete: async () => ok(),
      stream: async function* (r) { providerSignal = r.signal; yield "a"; if (!r.signal.aborted) await new Promise((res) => r.signal.addEventListener("abort", res)); yield "b"; },
    });
    const got: string[] = [];
    await expect((async () => { for await (const c of gw.stream(req(), { signal: ac.signal })) { got.push(c); ac.abort(); } })()).rejects.toMatchObject({ name: "AbortError" });
    expect(got).toEqual(["a"]);
    expect(providerSignal?.aborted).toBe(true);
    expect(usage.records().at(-1)?.outcome).toBe("cancelled");
  });
  it("uses complete() when the provider cannot stream", async () => {
    const { gw } = setup({ complete: async () => ok("whole") });
    expect(await collect(gw.stream(req()))).toEqual(["whole"]);
  });
});
