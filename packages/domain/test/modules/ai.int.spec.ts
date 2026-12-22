// AI guard persistence on REAL PostgreSQL (Testcontainers, blueprint §44; AI_INT_DATABASE_URL points at an
// already-migrated database when Docker is not available). Covers the atomic limit check under concurrency, expiry,
// usage rows, the Desk overview's minimum group size, retention cleanup and account erasure.
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { FakeClock, startPostgres, type StartedDb } from "@heymey/testing";
import {
  aiSubjectId,
  createAiModule,
  createDoubtService,
  safeBudgetLimits,
} from "../../src/modules/ai/index.js";
import { PrismaAiAdmin } from "../../src/modules/ai/infrastructure/prisma-ai-admin.js";
import { PrismaAbuseState, PrismaAnswerStore, PrismaBudgetStore, PrismaInFlightCounter, PrismaUsageRecorder } from "../../src/modules/ai/infrastructure/prisma-ai-stores.js";

let db: StartedDb | undefined;
let prisma: PrismaClient;

beforeAll(async () => {
  const external = process.env.AI_INT_DATABASE_URL;
  if (external) prisma = createPrismaClient(external);
  else {
    db = await startPostgres();
    prisma = createPrismaClient(db.url);
  }
  // A reused database starts clean, so the file can be run again.
  await Promise.all([prisma.aiUsageDaily.deleteMany({}), prisma.aiBudgetCounter.deleteMany({}), prisma.aiAnswerCache.deleteMany({}), prisma.aiAbuseBlock.deleteMany({}), prisma.aiInFlightRun.deleteMany({})]);
});
afterAll(async () => {
  await prisma?.$disconnect();
  await db?.stop();
});

const t0 = "2026-12-07T10:00:00.000Z";
const ms = (c: FakeClock) => c.now().getTime();

describe("budget store on Postgres", () => {
  it("tryAdd lets exactly `limit` of 25 simultaneous requests through and counts only those", async () => {
    const clock = new FakeClock(t0);
    const store = new PrismaBudgetStore(prisma, clock);
    const key = "ai:u:race01:2026-12:requests:doubt_help";
    const results = await Promise.all(Array.from({ length: 25 }, () => store.tryAdd(key, 1, 86_400_000, 3)));
    expect(results.filter((r) => r !== null)).toHaveLength(3);
    expect([...results].filter((r): r is number => r !== null).sort()).toEqual([1, 2, 3]);
    expect(await store.add(key, 0, 86_400_000)).toBe(3);
    const row = await prisma.aiBudgetCounter.findUnique({ where: { key } });
    expect(row).toMatchObject({ scope: "user", period: "month", unit: "requests", subjectId: "race01" });
  });

  it("refuses a first request that is bigger than the limit and stores nothing", async () => {
    const store = new PrismaBudgetStore(prisma, new FakeClock(t0));
    expect(await store.tryAdd("ai:g:2026-12-07:tokens", 600, 1000, 500)).toBeNull();
    expect(await prisma.aiBudgetCounter.findUnique({ where: { key: "ai:g:2026-12-07:tokens" } })).toBeNull();
  });

  it("a refund never goes below zero, and an expired counter starts again", async () => {
    const clock = new FakeClock(t0);
    const store = new PrismaBudgetStore(prisma, clock);
    const key = "ai:u:exp01:2026-12-07:tokens";
    expect(await store.add(key, 100, 1000)).toBe(100);
    expect(await store.add(key, -500, 1000)).toBe(0);
    expect(await store.add(key, 40, 1000)).toBe(40);
    clock.advance(2000);
    expect(await store.tryAdd(key, 7, 1000, 10)).toBe(7);
  });

  it("once is true for exactly one of many callers per period", async () => {
    const store = new PrismaBudgetStore(prisma, new FakeClock(t0));
    const r = await Promise.all(Array.from({ length: 10 }, () => store.once("ai:g:2026-12-07:tokens:alert:80", 86_400_000)));
    expect(r.filter(Boolean)).toHaveLength(1);
  });
});

describe("answer cache, abuse state and in-flight runs on Postgres", () => {
  it("serves fresh answers, hides expired ones, and gives a stale one only when asked", async () => {
    const clock = new FakeClock(t0);
    const cache = new PrismaAnswerStore(prisma, clock);
    await cache.set("explain_question:q1", { text: "because", model: "m" }, 1000);
    expect(await cache.get("explain_question:q1")).toEqual({ text: "because", model: "m" });
    clock.advance(5000);
    expect(await cache.get("explain_question:q1")).toBeUndefined();
    expect(await cache.get("explain_question:q1", { allowStale: true })).toEqual({ text: "because", model: "m" });
  });

  it("keeps a block until it ends and stores a reason code only", async () => {
    const clock = new FakeClock(t0);
    const abuse = new PrismaAbuseState(prisma, clock);
    await abuse.emit({ subjectId: "blk01", kind: "burst", action: "throttle", until: ms(clock) + 60_000 });
    expect((await abuse.activeUntil("blk01"))?.getTime()).toBe(ms(clock) + 60_000);
    expect(await prisma.aiAbuseBlock.findUnique({ where: { subjectId: "blk01" } })).toMatchObject({ reason: "burst" });
    clock.advance(61_000);
    expect(await abuse.activeUntil("blk01")).toBeNull();
    expect(await abuse.activeUntil("nobody")).toBeNull();
  });

  it("counts running loops per subject, frees a slot on decrement, and lets a lapsed lease go", async () => {
    const clock = new FakeClock(t0);
    const runs = new PrismaInFlightCounter(prisma, clock, 60_000);
    expect(await runs.increment("run01")).toBe(1);
    expect(await runs.increment("run01")).toBe(2);
    expect(await runs.increment("other")).toBe(1);
    await runs.decrement("run01");
    expect(await runs.increment("run01")).toBe(2);
    clock.advance(61_000);
    expect(await runs.increment("run01")).toBe(1);
  });
});

describe("usage, Desk overview, cleanup and erasure on Postgres", () => {
  const rec = (subjectId: string | undefined, at: number, over: Record<string, unknown> = {}) => ({
    task: "doubt_help" as const, subjectId, model: "m/one", inputTokens: 100, outputTokens: 50, costMicroUsd: 1000, cached: false, outcome: "ok" as const, latencyMs: 5, at, ...over,
  });

  it("adds requests, tokens, cost, failures and cache hits into one row per day, feature, model and person", async () => {
    const clock = new FakeClock("2026-11-20T10:00:00.000Z");
    const usage = new PrismaUsageRecorder(prisma);
    await usage.record(rec("use01", ms(clock)));
    await usage.record(rec("use01", ms(clock), { outcome: "error", inputTokens: 0, outputTokens: 0, costMicroUsd: 0 }));
    await usage.record(rec("use01", ms(clock), { cached: true, outcome: "cached", inputTokens: 0, outputTokens: 0, costMicroUsd: 0 }));
    const rows = await prisma.aiUsageDaily.findMany({ where: { subjectId: "use01" } });
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ day: "2026-11-20", requests: 3, failures: 1, cached: 1, inputTokens: 100n, outputTokens: 50n, costMicroUsd: 1000n });
  });

  it("shows per-feature totals always, and top consumers only with 5 or more different people", async () => {
    await prisma.aiUsageDaily.deleteMany({});
    const clock = new FakeClock("2026-12-07T10:00:00.000Z");
    const usage = new PrismaUsageRecorder(prisma);
    const admin = new PrismaAiAdmin(prisma, clock);
    const limits = safeBudgetLimits({});
    for (const s of ["aaaaaaaaaaaa1", "bbbbbbbbbbbb2", "cccccccccccc3", "dddddddddddd4"]) await usage.record(rec(s, ms(clock)));
    let o = await admin.overview(7, limits);
    expect(o.byFeature).toEqual([{ day: "2026-12-07", task: "doubt_help", requests: 4, failures: 0, cached: 0, inputTokens: 400, outputTokens: 200, costMicroUsd: 4000 }]);
    expect(o.topConsumers).toMatchObject({ shown: false, distinctUsers: 4, rows: [] });
    await usage.record(rec("eeeeeeeeeeee5", ms(clock), { inputTokens: 900 }));
    o = await admin.overview(7, limits);
    expect(o.topConsumers.shown).toBe(true);
    expect(o.topConsumers.rows[0]).toMatchObject({ pseudonym: "eeeeeeee", tokens: 950 });
    expect(JSON.stringify(o)).not.toContain("eeeeeeeeeeee5");
    expect(o.spend.month).toMatchObject({ tokens: 1550, costMicroUsd: 5000, costCapMicroUsd: limits.globalMonthlyCostMicroUsd });
  });

  it("cleanup removes old usage and expired rows but keeps what is current", async () => {
    await prisma.aiUsageDaily.deleteMany({});
    await prisma.aiBudgetCounter.deleteMany({});
    const clock = new FakeClock("2026-12-07T10:00:00.000Z");
    const usage = new PrismaUsageRecorder(prisma);
    await usage.record(rec("old01", Date.UTC(2026, 6, 1)));
    await usage.record(rec("new01", ms(clock)));
    const store = new PrismaBudgetStore(prisma, clock);
    await store.add("ai:u:new01:2026-12-07:tokens", 5, 86_400_000);
    await store.add("ai:u:old01:2026-07-01:tokens", 5, 1000);
    clock.advance(10_000);
    const counts = await new PrismaAiAdmin(prisma, clock).purgeExpired(100);
    expect(counts.aiUsage).toBe(1);
    expect(counts.aiCounters).toBe(1);
    expect(await prisma.aiUsageDaily.count()).toBe(1);
    expect(await prisma.aiBudgetCounter.count()).toBe(1);
  });

  it("erasing an account deletes every row of its pseudonym and nobody else's", async () => {
    const clock = new FakeClock(t0);
    const salt = "int-salt";
    const me = aiSubjectId("user-me", salt);
    const other = aiSubjectId("user-other", salt);
    const usage = new PrismaUsageRecorder(prisma);
    const store = new PrismaBudgetStore(prisma, clock);
    const abuse = new PrismaAbuseState(prisma, clock);
    for (const s of [me, other]) {
      await usage.record(rec(s, ms(clock)));
      await store.add(`ai:u:${s}:2026-12-07:tokens`, 10, 86_400_000);
      await abuse.emit({ subjectId: s, kind: "rate", action: "throttle", until: ms(clock) + 1000 });
      await new PrismaInFlightCounter(prisma, clock).increment(s);
    }
    const ai = createAiModule({ prisma, clock, env: { AI_SUBJECT_SALT: salt }, isPro: async () => false });
    expect(await ai.forgetUser("user-me")).toBe(4);
    expect(await ai.forgetUser("user-me")).toBe(0);
    expect(await prisma.aiUsageDaily.count({ where: { subjectId: other } })).toBe(1);
    expect(await prisma.aiBudgetCounter.count({ where: { subjectId: other } })).toBe(1);
    expect(await prisma.aiUsageDaily.count({ where: { subjectId: me } })).toBe(0);
    expect(await prisma.aiAbuseBlock.count({ where: { subjectId: me } })).toBe(0);
  });
});

describe("doubt help on Postgres", () => {
  it("ten simultaneous questions from one Free learner: exactly three are answered", async () => {
    const clock = new FakeClock(t0);
    const store = new PrismaBudgetStore(prisma, clock);
    const abuse = new PrismaAbuseState(prisma, clock);
    const service = createDoubtService({
      gateway: { complete: async () => ({ text: "ok", model: "m", cached: false, costMicroUsd: 0 }) },
      isPro: async () => false,
      store,
      blocks: abuse,
      clock,
      subjectOf: (id) => aiSubjectId(id, "doubt-salt"),
    });
    const out = await Promise.allSettled(Array.from({ length: 10 }, (_, i) => service.ask("learner-1", { question: `q${i}` })));
    expect(out.filter((r) => r.status === "fulfilled")).toHaveLength(3);
    expect(out.filter((r) => r.status === "rejected" && (r.reason as { code?: string }).code === "AI_LIMIT_REACHED")).toHaveLength(7);
  });

  it("without a provider key the learner gets the written fallback and keeps the allowance", async () => {
    const clock = new FakeClock(t0);
    const ai = createAiModule({ prisma, clock, env: { AI_SUBJECT_SALT: "s" }, isPro: async () => false });
    const r = await ai.askDoubt("learner-2", { question: "why?" });
    expect(r).toMatchObject({ state: "fallback", allowance: { used: 0, remaining: 3 } });
    expect((await ai.usageOverview(7)).providerConfigured).toBe(false);
  });
});
