import { describe, expect, it } from "vitest";
import { AiUnavailableError } from "./errors.js";
import {
  contentHash,
  createOpenRouterClient,
  parseModels,
  readOpenRouterConfig,
  type TextCache,
  type UsageLedger,
} from "./openrouter.js";

const ENV = { OPENROUTER_API_KEY: "test-key-not-real", AI_MODEL_PRIMARY: "paid/one", AI_MODEL_FALLBACKS: "f/a, f/b ,f/a" };

function ledger(used = 0, budget: number | null = 1000) {
  const log: { model: string; promptTokens: number; completionTokens: number; costMicroUsd: number }[] = [];
  const l: UsageLedger = {
    tokensToday: async () => used,
    dailyBudget: async () => budget,
    record: async (e) => {
      used += e.promptTokens + e.completionTokens;
      log.push(e);
    },
  };
  return { l, log };
}

const okBody = (text: string) =>
  new Response(JSON.stringify({ choices: [{ message: { content: text } }], usage: { prompt_tokens: 50, completion_tokens: 20, cost: 0.0004 } }), {
    status: 200,
  });

describe("config", () => {
  it("takes the primary then up to five unique fallbacks", () => {
    expect(parseModels("p", "a,b,a,c,d,e,f,g")).toEqual(["p", "a", "b", "c", "d", "e"]);
    expect(parseModels(undefined, undefined)).toEqual([]);
  });
  it("reads the env and is not configured without a key", () => {
    expect(readOpenRouterConfig(ENV)).toMatchObject({ models: ["paid/one", "f/a", "f/b"], configured: true, dailyTokenBudget: null });
    expect(readOpenRouterConfig({ ...ENV, AI_DAILY_TOKEN_BUDGET: "5000" }).dailyTokenBudget).toBe(5000);
    expect(readOpenRouterConfig({ AI_MODEL_PRIMARY: "x" }).configured).toBe(false);
  });
});

describe("client", () => {
  it("falls back on 429 in order, logs tokens and cost", async () => {
    const tried: string[] = [];
    const { l, log } = ledger();
    const client = createOpenRouterClient({
      config: readOpenRouterConfig(ENV),
      ledger: l,
      fetch: (async (_url: string, init: RequestInit) => {
        const body = JSON.parse(String(init.body));
        tried.push(body.model);
        expect(body.provider).toEqual({ data_collection: "deny" });
        return body.model === "f/a" ? okBody("{}") : new Response("", { status: 429 });
      }) as unknown as typeof fetch,
    });
    const res = await client.complete({ system: "s", user: "u" });
    expect(tried).toEqual(["paid/one", "f/a"]);
    expect(res.model).toBe("f/a");
    expect(log).toEqual([{ model: "f/a", promptTokens: 50, completionTokens: 20, costMicroUsd: 400 }]);
  });

  it("redacts personal data before sending", async () => {
    let sent = "";
    const client = createOpenRouterClient({
      config: readOpenRouterConfig(ENV),
      fetch: (async (_u: string, init: RequestInit) => {
        sent = String(init.body);
        return okBody("{}");
      }) as unknown as typeof fetch,
    });
    await client.complete({ system: "s", user: "mail a@b.com or 9876543210" });
    expect(sent).not.toContain("a@b.com");
    expect(sent).not.toContain("9876543210");
    expect(sent).toContain("[email]");
  });

  it("throws the right reason when all models fail, budget is spent or nothing is configured", async () => {
    const fail = (async () => new Response("", { status: 500 })) as unknown as typeof fetch;
    const reasons: string[] = [];
    const attempts: [Parameters<typeof createOpenRouterClient>[0]][] = [
      [{ config: readOpenRouterConfig(ENV), ledger: ledger().l, fetch: fail }],
      [{ config: readOpenRouterConfig(ENV), ledger: ledger(1000).l, fetch: fail }],
      [{ config: readOpenRouterConfig({}), fetch: fail }],
    ];
    for (const [deps] of attempts) {
      try {
        await createOpenRouterClient(deps).complete({ system: "s", user: "u" });
      } catch (e) {
        expect(e).toBeInstanceOf(AiUnavailableError);
        reasons.push((e as AiUnavailableError).reason);
      }
    }
    expect(reasons).toEqual(["all_models_failed", "budget_exhausted", "not_configured"]);
  });

  it("never judges the same content twice", async () => {
    const store = new Map<string, string>();
    const cache: TextCache = {
      get: async (k) => store.get(k),
      set: async (k, t) => void store.set(k, t),
    };
    let calls = 0;
    const client = createOpenRouterClient({
      config: readOpenRouterConfig(ENV),
      cache,
      fetch: (async () => {
        calls += 1;
        return okBody('{"r":[]}');
      }) as unknown as typeof fetch,
    });
    const key = contentHash("Which city?", "Chennai");
    const a = await client.complete({ system: "s", user: "u", cacheKey: key });
    const b = await client.complete({ system: "s", user: "u", cacheKey: contentHash("which CITY", "chennai.") });
    expect(calls).toBe(1);
    expect(a.cached).toBe(false);
    expect(b).toMatchObject({ cached: true, text: '{"r":[]}' });
  });
});
