import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  AiAbuseBlockedError,
  AiBudgetExceededError,
  AiInputTooLargeError,
  AiUnavailableError,
  createMemoryBudgetStore,
  type AiRequest,
  type AiResponse,
} from "@heymey/ai-gateway";
import { ERROR_CODES } from "@heymey/contracts";
import type { DomainError } from "../../src/shared/index.js";
import {
  aiErrorToDomainError,
  aiSubjectId,
  createDoubtService,
  describeCounterKey,
  doubtAllowance,
  doubtCounterKey,
  summariseBudgetAlerts,
  safeBudgetLimits,
} from "../../src/modules/ai/index.js";

const clock = new FakeClock("2026-12-07T10:00:00.000Z");
const gwClock = { now: () => clock.now().getTime() };

describe("aiSubjectId", () => {
  const userId = "7f1d2c9e-0000-4000-8000-123456789abc";
  it("is a stable pseudonym that does not contain the user id", () => {
    const a = aiSubjectId(userId, "salt-one");
    expect(a).toBe(aiSubjectId(userId, "salt-one"));
    expect(a).toMatch(/^[0-9a-f]{24}$/);
    expect(a).not.toContain("7f1d2c9e");
    expect(aiSubjectId(userId, "salt-two")).not.toBe(a);
    expect(aiSubjectId("other-user", "salt-one")).not.toBe(a);
  });
  it("refuses an empty salt, so a missing setting can never produce a guessable pseudonym", () => {
    expect(() => aiSubjectId(userId, "")).toThrow();
  });
});

describe("describeCounterKey", () => {
  it("reads scope, period, unit and subject from the gateway's keys", () => {
    expect(describeCounterKey("ai:u:abc123:2026-12-07:tokens")).toEqual({ scope: "user", period: "day", unit: "tokens", subjectId: "abc123" });
    expect(describeCounterKey("ai:u:abc123:2026-12:cost")).toEqual({ scope: "user", period: "month", unit: "cost", subjectId: "abc123" });
    expect(describeCounterKey("ai:g:2026-12:tokens")).toEqual({ scope: "global", period: "month", unit: "tokens", subjectId: "" });
    expect(describeCounterKey("ai:g:2026-12-07:cost:alert:80")).toEqual({ scope: "global", period: "day", unit: "once", subjectId: "" });
    expect(describeCounterKey("ai:u:abc123:2026-12:requests:doubt_help")).toEqual({ scope: "user", period: "month", unit: "requests", subjectId: "abc123" });
  });
});

describe("safeBudgetLimits", () => {
  it("is finite for every cap when nothing is set, so production is never uncapped", () => {
    const l = safeBudgetLimits({});
    for (const v of Object.values(l)) expect(Number.isFinite(v)).toBe(true);
    expect(Object.keys(l)).toHaveLength(8);
  });
  it("lets the environment override a default, and ignores junk", () => {
    const l = safeBudgetLimits({ AI_DAILY_TOKEN_BUDGET: "1234", AI_MONTHLY_TOKEN_BUDGET: "lots", AI_USER_DAILY_TOKEN_LIMIT: "-5" });
    expect(l.globalDailyTokens).toBe(1234);
    expect(l.globalMonthlyTokens).toBe(safeBudgetLimits({}).globalMonthlyTokens);
    expect(l.userDailyTokens).toBe(safeBudgetLimits({}).userDailyTokens);
  });
  it("keeps a user's cap below the global cap", () => {
    const l = safeBudgetLimits({});
    expect(l.userDailyTokens as number).toBeLessThan(l.globalDailyTokens as number);
    expect(l.userMonthlyTokens as number).toBeLessThan(l.globalMonthlyTokens as number);
  });
});

describe("doubtAllowance", () => {
  it("Free gets 3 a month, counted per IST month", () => {
    const a = doubtAllowance(false, new Date("2026-12-31T20:00:00.000Z"));
    expect(a).toMatchObject({ period: "month", limit: 3, stamp: "2027-01" });
  });
  it("Pro gets 30 a day, counted per IST day", () => {
    const a = doubtAllowance(true, new Date("2026-12-07T19:00:00.000Z"));
    expect(a).toMatchObject({ period: "day", limit: 30, stamp: "2026-12-08" });
  });
  it("takes the numbers from settings when given", () => {
    expect(doubtAllowance(false, clock.now(), { freePerMonth: 5, proPerDay: 40 }).limit).toBe(5);
    expect(doubtAllowance(true, clock.now(), { freePerMonth: 5, proPerDay: 40 }).limit).toBe(40);
  });
});

describe("aiErrorToDomainError", () => {
  it("maps each gateway error to a stable code with a Retry-After where it helps", () => {
    expect(aiErrorToDomainError(new AiBudgetExceededError("user", "day"), clock.now())).toMatchObject({ code: "AI_LIMIT_REACHED" });
    expect(aiErrorToDomainError(new AiBudgetExceededError("global", "month"), clock.now())).toMatchObject({ code: "AI_BUSY" });
    const slow = aiErrorToDomainError(new AiAbuseBlockedError("rate", 12_300), clock.now());
    expect(slow).toMatchObject({ code: "AI_SLOW_DOWN", details: { retryAfterSeconds: 13 } });
    expect(aiErrorToDomainError(new AiInputTooLargeError("too_large", 6000), clock.now())).toMatchObject({ code: "AI_TOO_LARGE" });
    expect(aiErrorToDomainError(new AiUnavailableError("circuit_open"), clock.now())).toMatchObject({ code: "AI_BUSY" });
    expect(aiErrorToDomainError(new AiUnavailableError("not_configured"), clock.now())).toMatchObject({ code: "AI_BUSY" });
  });
  it("tells the user, in plain English, when their own day or month limit is reached", () => {
    const day = aiErrorToDomainError(new AiBudgetExceededError("user", "day"), clock.now());
    expect(day?.details?.retryAfterSeconds).toBeGreaterThan(0);
    expect(ERROR_CODES[day?.code ?? "AI_BUSY"]).toMatch(/AI help/);
  });
  it("returns null for anything else so real bugs still surface as errors", () => {
    expect(aiErrorToDomainError(new Error("boom"), clock.now())).toBeNull();
  });
});

function harness(over: { pro?: boolean; complete?: (r: AiRequest) => Promise<AiResponse>; blockedUntil?: Date | null } = {}) {
  const store = createMemoryBudgetStore(gwClock);
  const calls: AiRequest[] = [];
  const service = createDoubtService({
    gateway: {
      complete: async (r) => {
        calls.push(r);
        return over.complete ? over.complete(r) : { text: "Because x.", model: "m", cached: false, costMicroUsd: 0 };
      },
    },
    isPro: async () => over.pro ?? false,
    store,
    blocks: { activeUntil: async () => over.blockedUntil ?? null },
    clock,
    subjectOf: (id) => aiSubjectId(id, "test-salt"),
  });
  return { service, store, calls };
}

describe("doubt help", () => {
  it("answers and reports what is left of the Free monthly allowance", async () => {
    const { service, calls } = harness();
    const r = await service.ask("u1", { question: "Why is the sky blue?" });
    expect(r).toMatchObject({ state: "answered", answer: "Because x.", allowance: { period: "month", limit: 3, used: 1, remaining: 2 } });
    expect(calls[0]).toMatchObject({ task: "doubt_help" });
    expect(calls[0]?.subjectId).toMatch(/^[0-9a-f]{24}$/);
    expect(calls[0]?.subjectId).not.toBe("u1");
  });

  it("stops a Free learner at the 4th doubt of the month, before the gateway is called", async () => {
    const { service, calls } = harness();
    for (let i = 0; i < 3; i++) await service.ask("u1", { question: `q${i}` });
    await expect(service.ask("u1", { question: "q4" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
    expect(calls).toHaveLength(3);
  });

  it("opens again in the next IST month", async () => {
    const { service } = harness();
    for (let i = 0; i < 3; i++) await service.ask("u1", { question: `q${i}` });
    clock.set("2027-01-01T00:00:00.000Z");
    await expect(service.ask("u1", { question: "again" })).resolves.toMatchObject({ state: "answered" });
    clock.set("2026-12-07T10:00:00.000Z");
  });

  it("gives Pro 30 a day, and counts people separately", async () => {
    const { service } = harness({ pro: true });
    for (let i = 0; i < 30; i++) await service.ask("u1", { question: `q${i}` });
    await expect(service.ask("u1", { question: "31st" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
    await expect(service.ask("u2", { question: "mine" })).resolves.toMatchObject({ state: "answered" });
  });

  it("decides Free or Pro on the server from the entitlement, never from the request", async () => {
    const { service } = harness({ pro: false });
    // an extra field a client might send is ignored: the input schema has no plan field
    for (let i = 0; i < 3; i++) await service.ask("u1", { question: `q${i}`, ...({ pro: true } as object) });
    await expect(service.ask("u1", { question: "q4" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
  });

  it("returns the written fallback, not an error, when AI is down, and does not use up the allowance", async () => {
    const { service } = harness({
      complete: async () => {
        throw new AiUnavailableError("all_models_failed");
      },
    });
    for (let i = 0; i < 5; i++) {
      const r = await service.ask("u1", { question: `q${i}` });
      expect(r).toMatchObject({ state: "fallback", answer: ERROR_CODES.AI_BUSY, allowance: { remaining: 3 } });
    }
  });

  it("also degrades when the shared global budget is spent", async () => {
    const { service } = harness({
      complete: async () => {
        throw new AiBudgetExceededError("global", "day");
      },
    });
    await expect(service.ask("u1", { question: "q" })).resolves.toMatchObject({ state: "fallback" });
  });

  it("tells a learner who hit their own token cap, with a wait time, and refunds the doubt", async () => {
    const { service } = harness({
      complete: async () => {
        throw new AiBudgetExceededError("user", "day");
      },
    });
    await expect(service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
    await expect(service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
    await expect(service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
    await expect(service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
  });

  it("maps a too-large question and an abuse block, and refunds both", async () => {
    const big = harness({
      complete: async () => {
        throw new AiInputTooLargeError("message_too_long", 4000);
      },
    });
    await expect(big.service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_TOO_LARGE" });
    const slow = harness({
      complete: async () => {
        throw new AiAbuseBlockedError("burst", 4000);
      },
    });
    await expect(slow.service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_SLOW_DOWN", details: { retryAfterSeconds: 4 } });
    // refunded: three more tries still reach the gateway (not the plan limit)
    for (let i = 0; i < 3; i++) await expect(slow.service.ask("u1", { question: "q" })).rejects.toMatchObject({ code: "AI_SLOW_DOWN" });
  });

  it("refuses a subject with a stored block before the gateway or the allowance are touched", async () => {
    const { service, calls } = harness({ blockedUntil: new Date(clock.now().getTime() + 90_000) });
    const err = (await service.ask("u1", { question: "q" }).catch((e: unknown) => e)) as DomainError;
    expect(err).toMatchObject({ code: "AI_SLOW_DOWN", details: { retryAfterSeconds: 90 } });
    expect(calls).toHaveLength(0);
  });

  it("lets a real bug through as an error and refunds the doubt", async () => {
    const { service } = harness({
      complete: async () => {
        throw new Error("boom");
      },
    });
    await expect(service.ask("u1", { question: "q" })).rejects.toThrow("boom");
    await expect(service.ask("u1", { question: "q" })).rejects.toThrow("boom");
    await expect(service.ask("u1", { question: "q" })).rejects.toThrow("boom");
    await expect(service.ask("u1", { question: "q" })).rejects.toThrow("boom");
  });
});

describe("founder budget numbers", () => {
  it("defaults are $2/day and $30/month for the app, $0.10/day and $1/month per learner, in micro-USD", () => {
    const l = safeBudgetLimits({});
    expect(l.globalDailyCostMicroUsd).toBe(2_000_000);
    expect(l.globalMonthlyCostMicroUsd).toBe(30_000_000);
    expect(l.userDailyCostMicroUsd).toBe(100_000);
    expect(l.userMonthlyCostMicroUsd).toBe(1_000_000);
  });
  it("an operator override still wins, and junk falls back to the default", () => {
    expect(safeBudgetLimits({ AI_GLOBAL_DAILY_COST_MICRO_USD: "500000" }).globalDailyCostMicroUsd).toBe(500_000);
    expect(safeBudgetLimits({ AI_GLOBAL_DAILY_COST_MICRO_USD: "abc" }).globalDailyCostMicroUsd).toBe(2_000_000);
  });
});

describe("summariseBudgetAlerts", () => {
  const keys = [
    "ai:g:2026-12:cost:alert:50",
    "ai:g:2026-12:cost:alert:80",
    "ai:g:2026-12:tokens:alert:50",
    "ai:g:2026-12:cost:alert:50", // duplicate marker is one flag
    "ai:g:2026-11:cost:alert:100", // other month
    "ai:g:2026-12-07:cost:alert:100", // daily marker is not the monthly cap
    "ai:u:abc:2026-12:cost:alert:100", // user marker
    "ai:g:2026-12:cost:alert:75", // not a threshold
    "ai:g:2026-12:cost", // a counter, not a marker
  ];
  it("lists each monthly threshold once and reports the highest level", () => {
    expect(summariseBudgetAlerts(keys, "2026-12")).toEqual({
      alerts: [
        { unit: "cost", threshold: 50 },
        { unit: "tokens", threshold: 50 },
        { unit: "cost", threshold: 80 },
      ],
      level: 80,
    });
  });
  it("is empty at level 0 when nothing was reached", () => {
    expect(summariseBudgetAlerts([], "2026-12")).toEqual({ alerts: [], level: 0 });
    expect(summariseBudgetAlerts(["ai:g:2026-12:cost:alert:100"], "2026-12").level).toBe(100);
  });
});

describe("doubt service reads limits from Desk settings on each ask", () => {
  it("a Desk change applies at once", async () => {
    const store = createMemoryBudgetStore(gwClock);
    let free = 1;
    const svc = createDoubtService({
      gateway: { complete: async (): Promise<AiResponse> => ({ text: "a", model: "m", cached: false, costMicroUsd: 0 }) },
      isPro: async () => false,
      store,
      blocks: { activeUntil: async () => null },
      clock,
      subjectOf: () => "s1",
      loadLimits: async () => ({ freePerMonth: free, proPerDay: 30 }),
    });
    await svc.ask("u", { question: "q" });
    await expect(svc.ask("u", { question: "q" })).rejects.toMatchObject({ code: "AI_LIMIT_REACHED" });
    free = 2;
    await expect(svc.ask("u", { question: "q" })).resolves.toMatchObject({ state: "answered", allowance: { limit: 2, used: 2 } });
  });
});

describe("doubtCounterKey", () => {
  it("matches the key the doubt service increments", () => {
    const a = doubtAllowance(false, new Date("2026-12-07T10:00:00.000Z"));
    expect(doubtCounterKey("abc", a)).toBe("ai:u:abc:2026-12:requests:doubt_help");
    expect(doubtCounterKey("abc", doubtAllowance(true, new Date("2026-12-07T10:00:00.000Z")))).toBe("ai:u:abc:2026-12-07:requests:doubt_help");
  });
});
