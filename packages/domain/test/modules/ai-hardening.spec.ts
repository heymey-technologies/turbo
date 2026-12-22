import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import type { AbuseState } from "@heymey/ai-gateway";
import type { PrismaClient } from "@heymey/db";
import { createAiModule } from "../../src/modules/ai/index.js";
import { PrismaAiAdmin } from "../../src/modules/ai/infrastructure/prisma-ai-admin.js";
import { PrismaAbuseStateStore, PrismaBudgetStore } from "../../src/modules/ai/infrastructure/prisma-ai-stores.js";

/** A prisma stand-in: tagged-template calls are matched by a fragment of their SQL and answered from `rules`. */
function fakePrisma(rules: { match: RegExp; rows?: unknown[]; count?: number }[]) {
  const calls: { sql: string; values: unknown[] }[] = [];
  const run = (strings: TemplateStringsArray, values: unknown[]) => {
    const sql = strings.join("?");
    calls.push({ sql, values });
    return rules.find((r) => r.match.test(sql));
  };
  const prisma = {
    $queryRaw: async (s: TemplateStringsArray, ...v: unknown[]) => run(s, v)?.rows ?? [],
    $executeRaw: async (s: TemplateStringsArray, ...v: unknown[]) => run(s, v)?.count ?? 0,
    aiUsageDaily: { deleteMany: async () => ({ count: 1 }) },
    aiBudgetCounter: { deleteMany: async () => ({ count: 2 }) },
    aiAbuseBlock: { deleteMany: async () => ({ count: 3 }), findUnique: async () => null },
    aiInFlightRun: { deleteMany: async () => ({ count: 4 }) },
  };
  return { prisma: prisma as unknown as PrismaClient, calls };
}

const clock = new FakeClock("2026-12-07T10:00:00.000Z");
const state: AbuseState = { times: [1, 2], hashes: [{ t: 1, h: "abc" }], outcomes: [true], blockedUntil: 0, blockKind: "manual" };

describe("PrismaAbuseStateStore", () => {
  it("returns undefined when there is no live row and the stored state when there is", async () => {
    expect(await new PrismaAbuseStateStore(fakePrisma([]).prisma, clock).load("s")).toBeUndefined();
    const { prisma } = fakePrisma([{ match: /FROM "AiAbuseState"/, rows: [{ state }] }]);
    expect(await new PrismaAbuseStateStore(prisma, clock).load("s")).toEqual(state);
  });
  it("only reads rows that have not expired, using the injected clock", async () => {
    const f = fakePrisma([]);
    await new PrismaAbuseStateStore(f.prisma, clock).load("s");
    expect(f.calls[0]?.sql).toContain('"expiresAt" >');
    expect(f.calls[0]?.values).toContainEqual(clock.now());
  });
  it("saves as one upsert that expires a day after the write, or a day after a long block ends", async () => {
    const f = fakePrisma([]);
    const store = new PrismaAbuseStateStore(f.prisma, clock);
    await store.save("s", state);
    expect(f.calls[0]?.sql).toContain("ON CONFLICT");
    expect(f.calls[0]?.values).toContainEqual(new Date(clock.now().getTime() + 24 * 3600 * 1000));
    const longBlock = clock.now().getTime() + 7 * 24 * 3600 * 1000;
    await store.save("s", { ...state, blockedUntil: longBlock });
    expect(f.calls[1]?.values).toContainEqual(new Date(longBlock + 24 * 3600 * 1000));
  });
  it("stores no prompt text, only the state it is given", async () => {
    const f = fakePrisma([]);
    await new PrismaAbuseStateStore(f.prisma, clock).save("s", state);
    expect(JSON.stringify(f.calls[0]?.values)).not.toMatch(/what is|question/i);
  });
});

describe("PrismaBudgetStore.peek", () => {
  it("is 0 when the counter is missing or expired and the value when live", async () => {
    expect(await new PrismaBudgetStore(fakePrisma([]).prisma, clock).peek("k")).toBe(0);
    const { prisma } = fakePrisma([{ match: /FROM "AiBudgetCounter"/, rows: [{ used: 2n }] }]);
    expect(await new PrismaBudgetStore(prisma, clock).peek("k")).toBe(2);
  });
});

describe("PrismaAiAdmin", () => {
  const limits = { globalDailyTokens: 1, globalMonthlyTokens: 2, globalDailyCostMicroUsd: 3, globalMonthlyCostMicroUsd: 4 };
  it("overview carries the monthly budget alert flag from the recorded markers", async () => {
    const { prisma, calls } = fakePrisma([
      { match: /"unit" = 'once'/, rows: [{ key: "ai:g:2026-12:cost:alert:50" }, { key: "ai:g:2026-12:cost:alert:80" }, { key: "ai:g:2026-12:tokens:alert:50" }] },
    ]);
    const o = await new PrismaAiAdmin(prisma, clock).overview(7, limits);
    expect(o.budgetAlerts).toEqual({
      month: "2026-12",
      level: 80,
      reached: [
        { unit: "cost", threshold: 50 },
        { unit: "tokens", threshold: 50 },
        { unit: "cost", threshold: 80 },
      ],
    });
    expect(calls.some((c) => c.values.includes("ai:g:2026-12:%:alert:%"))).toBe(true);
  });
  it("overview has level 0 when no alert was recorded", async () => {
    const o = await new PrismaAiAdmin(fakePrisma([]).prisma, clock).overview(1, limits);
    expect(o.budgetAlerts).toEqual({ month: "2026-12", level: 0, reached: [] });
  });
  it("cleanup removes expired abuse state too, and erasure counts it", async () => {
    const f = fakePrisma([{ match: /DELETE FROM "AiAbuseState" WHERE ctid/, count: 5 }, { match: /DELETE FROM "AiAbuseState" WHERE "subjectId"/, count: 1 }]);
    const admin = new PrismaAiAdmin(f.prisma, clock);
    expect((await admin.purgeExpired(10)).aiAbuseState).toBe(5);
    expect(await admin.forgetSubject("s")).toBe(1 + 2 + 3 + 4 + 1);
  });
});

describe("createAiModule plan limits", () => {
  const counter = (used: number) => fakePrisma([{ match: /FROM "AiBudgetCounter"/, rows: [{ used: BigInt(used) }] }]).prisma;
  const settings = (ints: Record<string, number>) => ({ int: async (k: string, f: number) => ints[k] ?? f, text: async (_k: string, f: string) => f });

  it("doubtUsage reads the real counter and is 0 without the salt", async () => {
    const withSalt = createAiModule({ prisma: counter(2), clock, env: { AI_SUBJECT_SALT: "s" }, isPro: async () => false });
    expect(await withSalt.doubtUsage("u")).toBe(2);
    const noSalt = createAiModule({ prisma: counter(2), clock, env: {}, isPro: async () => false });
    expect(await noSalt.doubtUsage("u")).toBe(0);
  });
  it("doubtUsage looks at the month key for Free and the day key for Pro", async () => {
    for (const [pro, stamp] of [[false, "2026-12"], [true, "2026-12-07"]] as const) {
      const f = fakePrisma([]);
      await createAiModule({ prisma: f.prisma, clock, env: { AI_SUBJECT_SALT: "s" }, isPro: async () => pro }).doubtUsage("u");
      expect(String(f.calls[0]?.values[0])).toMatch(new RegExp(`^ai:u:[0-9a-f]{24}:${stamp}:requests:doubt_help$`));
    }
  });
  it("Desk settings reach the module (negative values are clamped to 0) and it still builds without them", async () => {
    const m = createAiModule({ prisma: counter(0), clock, env: { AI_SUBJECT_SALT: "s" }, isPro: async () => false, settings: settings({ "limits.ai_doubt_free": -5 }) });
    await expect(m.askDoubt("u", { question: "q" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
  });
  it("a configured module answers, reserves cost with AI_MODEL_PRICES and keeps abuse state in Postgres", async () => {
    const f = fakePrisma([{ match: /"AiBudgetCounter"/, rows: [{ used: 1n }] }]);
    const fetchOk = (async () => new Response(JSON.stringify({ choices: [{ message: { content: "step by step" } }], usage: { prompt_tokens: 5, completion_tokens: 5, cost: 0 } }), { status: 200 })) as typeof fetch;
    const m = createAiModule({
      prisma: f.prisma,
      clock,
      env: { AI_SUBJECT_SALT: "s", OPENROUTER_API_KEY: "k", AI_MODEL_PRIMARY: "vendor/model", AI_MODEL_PRICES: "vendor/model=1000/3000" },
      isPro: async () => false,
      fetch: fetchOk,
    });
    await expect(m.askDoubt("u", { question: "what is inflation?" })).resolves.toMatchObject({ state: "answered", answer: "step by step" });
    expect(f.calls.some((c) => c.sql.includes('"AiAbuseState"'))).toBe(true);
    const reserved = f.calls.filter((c) => c.sql.includes("AiBudgetCounter") && c.sql.includes(":cost") === false).length;
    expect(reserved).toBeGreaterThan(0);
  });

  it("usageOverview adds provider state and the alert flag, and housekeeping passes through", async () => {
    const day = "2026-12-07";
    const f = fakePrisma([
      { match: /GROUP BY "day", "task"/, rows: [{ day, task: "doubt_help", requests: 2n, failures: 0n, cached: 0n, input: 10n, output: 20n, cost: 7n }] },
      { match: /GROUP BY "subjectId"/, rows: ["a", "b", "c", "d", "e"].map((id) => ({ subjectId: `${id}`.repeat(10), requests: 1n, tokens: 3n, cost: 1n })) },
      { match: /GROUP BY "day"`?$|GROUP BY "day"\s*$/, rows: [{ day, tokens: 30n, cost: 7n }] },
      { match: /"unit" = 'once'/, rows: [{ key: "ai:g:2026-12:cost:alert:100" }] },
    ]);
    const m = createAiModule({ prisma: f.prisma, clock, env: { AI_SUBJECT_SALT: "s", OPENROUTER_API_KEY: "k", AI_MODEL_PRIMARY: "vendor/model" }, isPro: async () => false });
    const o = await m.usageOverview(1);
    expect(o).toMatchObject({ providerConfigured: true, budgetAlerts: { level: 100 }, topConsumers: { shown: true, distinctUsers: 5 } });
    expect(o.byFeature[0]).toMatchObject({ task: "doubt_help", requests: 2, costMicroUsd: 7 });
    expect(o.breakers).toEqual([{ model: "vendor/model", state: "closed", scope: "this_instance" }]);
    expect((await m.purgeExpired(5)).aiAbuseState).toBe(0);
    expect(await m.forgetUser("u")).toBe(1 + 2 + 3 + 4);
  });
});
