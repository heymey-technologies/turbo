// R31 Free vs Pro limits: pure policy. Expected numbers are the founder's defaults, written out as literals.
import { describe, expect, it } from "vitest";
import { DEFAULT_DOUBT_LIMITS } from "../../src/modules/ai/index.js";
import {
  DEFAULT_LIMIT_POLICY,
  LIMIT_SETTING_KEYS,
  buildLimits,
  createLimitsService,
  limitReachedError,
  limitTrendWeeks,
  loadLimitPolicy,
  mistakesVisible,
  nextIstMonthStart,
  practiceDailyLimit,
  trackLimit,
} from "../../src/modules/billing/index.js";
import { KNOWN_SETTINGS } from "../../src/modules/liveops/index.js";
import { DomainError } from "../../src/shared/index.js";

const P = DEFAULT_LIMIT_POLICY;
const NOW = new Date("2026-12-04T06:30:00.000Z");
const none = { practiceToday: 0, mocksThisMonth: 0, mistakes: 0, aiDoubtUsed: 0, tracks: 1 };
const find = (r: ReturnType<typeof buildLimits>, f: string) => r.limits.find((l) => l.feature === f)!;

describe("practice daily limit", () => {
  it("free: 30 at levels 1-10, 15 from level 11", () => {
    expect(practiceDailyLimit(P, 1, false)).toBe(30);
    expect(practiceDailyLimit(P, 10, false)).toBe(30);
    expect(practiceDailyLimit(P, 11, false)).toBe(15);
    expect(practiceDailyLimit(P, 40, false)).toBe(15);
  });
  it("Pro is unlimited at every level", () => {
    expect(practiceDailyLimit(P, 1, true)).toBeNull();
    expect(practiceDailyLimit(P, 99, true)).toBeNull();
  });
  it("the level gate comes from the policy", () => {
    expect(practiceDailyLimit({ ...P, levelGate: 5 }, 6, false)).toBe(15);
  });
});

describe("tracks, mistakes", () => {
  it("1 track free, 3 for Pro", () => {
    expect(trackLimit(P, false)).toBe(1);
    expect(trackLimit(P, true)).toBe(3);
  });
  it("free sees the last 20 mistakes, Pro all", () => {
    expect(mistakesVisible(P, false)).toBe(20);
    expect(mistakesVisible(P, true)).toBeNull();
  });
});

describe("month rollover (IST)", () => {
  it("resets at the next IST month start", () => {
    expect(nextIstMonthStart(NOW).toISOString()).toBe("2026-12-31T18:30:00.000Z");
  });
  it("the last IST minute of December is still December", () => {
    expect(nextIstMonthStart(new Date("2026-12-31T18:29:00.000Z")).toISOString()).toBe("2026-12-31T18:30:00.000Z");
    expect(nextIstMonthStart(new Date("2026-12-31T18:30:00.000Z")).toISOString()).toBe("2027-01-31T18:30:00.000Z");
  });
});

describe("buildLimits", () => {
  it("free level 3 with 12 answers", () => {
    const r = buildLimits({ policy: P, pro: false, level: 3, now: NOW, usage: { ...none, practiceToday: 12 } });
    const p = find(r, "practice");
    expect(p).toMatchObject({ limit: 30, used: 12, remaining: 18, period: "day", reached: false, proFeature: true });
    expect(p.resetsAt).toBe("2026-12-04T18:30:00.000Z");
    expect(r.levelGate).toBe(10);
  });
  it("free level 11 is capped at 15 and flags reached", () => {
    const p = find(buildLimits({ policy: P, pro: false, level: 11, now: NOW, usage: { ...none, practiceToday: 15 } }), "practice");
    expect(p).toMatchObject({ limit: 15, remaining: 0, reached: true });
  });
  it("Pro: no caps, nothing reached, bigger AI and track allowance", () => {
    const r = buildLimits({ policy: P, pro: true, level: 50, now: NOW, usage: { ...none, practiceToday: 999, mistakes: 500, mocksThisMonth: 9 } });
    expect(find(r, "practice")).toMatchObject({ limit: null, remaining: null, reached: false });
    expect(find(r, "mocks")).toMatchObject({ limit: null, reached: false });
    expect(find(r, "mistakes").limit).toBeNull();
    expect(find(r, "ai_doubt").limit).toBe(30);
    expect(find(r, "tracks").limit).toBe(3);
    expect(r.proOnly.every((f) => f.allowed)).toBe(true);
  });
  it("free: one mock a month, AI 3 a month, Pro-only features locked", () => {
    const r = buildLimits({ policy: P, pro: false, level: 1, now: NOW, usage: { ...none, mocksThisMonth: 1, aiDoubtUsed: 3 } });
    expect(find(r, "mocks")).toMatchObject({ limit: 1, reached: true, period: "month", resetsAt: "2026-12-31T18:30:00.000Z" });
    expect(find(r, "ai_doubt")).toMatchObject({ limit: 3, reached: true });
    expect(find(r, "mistakes")).toMatchObject({ limit: 20, period: "total" });
    expect(r.proOnly.map((f) => f.feature).sort()).toEqual(["listen", "post_impressions", "readiness_trend", "stats_full"]);
    expect(r.proOnly.every((f) => !f.allowed)).toBe(true);
  });
  it("a limit of 0 means closed, never a negative remainder", () => {
    const p = find(buildLimits({ policy: { ...P, aiDoubtFree: 0 }, pro: false, level: 1, now: NOW, usage: { ...none, aiDoubtUsed: 2 } }), "ai_doubt");
    expect(p).toMatchObject({ limit: 0, remaining: 0, reached: true });
  });
});

describe("limitReachedError", () => {
  it("carries the structured details", () => {
    const l = find(buildLimits({ policy: P, pro: false, level: 1, now: NOW, usage: { ...none, aiDoubtUsed: 3 } }), "ai_doubt");
    const e = limitReachedError(l);
    expect(e).toBeInstanceOf(DomainError);
    expect(e.code).toBe("LIMIT_REACHED");
    expect(e.details).toEqual({ feature: "ai_doubt", limit: 3, used: 3, resetsAt: "2026-12-31T18:30:00.000Z", proFeature: true });
  });
});

describe("loadLimitPolicy", () => {
  it("reads settings, falls back to defaults, clamps negatives to 0", async () => {
    const values: Record<string, number> = { [LIMIT_SETTING_KEYS.practiceDailyEarly]: 40, [LIMIT_SETTING_KEYS.aiDoubtFree]: -4 };
    const policy = await loadLimitPolicy({ int: async (k, f) => values[k] ?? f, text: async (_k, f) => f });
    expect(policy.practiceDailyEarly).toBe(40);
    expect(policy.aiDoubtFree).toBe(0);
    expect(policy.practiceDailyLater).toBe(15);
    expect(policy.levelGate).toBe(10);
  });
});

describe("Desk settings match the policy defaults", () => {
  it("every limit key is editable in Desk with the same default and a sane range", () => {
    for (const [name, key] of Object.entries(LIMIT_SETTING_KEYS)) {
      const def = KNOWN_SETTINGS[key];
      expect(def, key).toBeDefined();
      expect(def).toMatchObject({ kind: "int", default: P[name as keyof typeof P] });
    }
  });
});

describe("limits service", () => {
  const make = (over: { pro?: boolean; level?: number; usage?: Partial<typeof none>; ints?: Record<string, number> } = {}) =>
    createLimitsService({
      settings: { int: async (k, f) => over.ints?.[k] ?? f, text: async (_k, f) => f },
      clock: { now: () => NOW },
      isPro: async () => over.pro ?? false,
      level: async () => over.level ?? 1,
      usage: async () => ({ ...none, ...over.usage }),
    });

  it("forUser reads settings, level, Pro and usage together", async () => {
    const v = await make({ level: 12, usage: { practiceToday: 4 }, ints: { [LIMIT_SETTING_KEYS.practiceDailyLater]: 20 } }).forUser("u");
    expect(v.limits.find((l) => l.feature === "practice")).toMatchObject({ limit: 20, used: 4 });
  });
  it("assertWithin throws LIMIT_REACHED at the cap and passes below it or for Pro", async () => {
    await expect(make({ usage: { aiDoubtUsed: 3 } }).assertWithin("u", "ai_doubt")).rejects.toMatchObject({ code: "LIMIT_REACHED", details: { feature: "ai_doubt", limit: 3, used: 3 } });
    await expect(make({ usage: { aiDoubtUsed: 2 } }).assertWithin("u", "ai_doubt")).resolves.toBeUndefined();
    await expect(make({ pro: true, usage: { aiDoubtUsed: 3 } }).assertWithin("u", "ai_doubt")).resolves.toBeUndefined();
  });
  it("trackCap, policy and isPro", async () => {
    expect(await make().trackCap("u")).toBe(1);
    expect(await make({ pro: true }).trackCap("u")).toBe(3);
    expect((await make({ ints: { [LIMIT_SETTING_KEYS.squadSizeFree]: 12 } }).policy()).squadSizeFree).toBe(12);
    expect(await make({ pro: true }).isPro("u")).toBe(true);
  });
  it("practice port is level-aware and free-only", async () => {
    const port = make({ level: 11 }).practiceLimits();
    expect(await port.dailyLimit("u", false)).toBe(15);
    expect(await port.dailyLimit("u", true)).toBeNull();
    expect(await port.mistakesCap("u", false)).toBe(20);
    expect(await port.mistakesCap("u", true)).toBeNull();
  });
});

describe("free study statistics window", () => {
  const week = (weekStart: string, answered: number, correct: number) => ({ weekStart, answered, correct, accuracyPct: answered ? Math.round((correct * 100) / answered) : null });
  const full = { weeks: [week("2026-11-09", 10, 5), week("2026-11-16", 20, 10), week("2026-11-23", 10, 10), week("2026-11-30", 4, 2)], totalAnswered: 44, totalCorrect: 27 };
  it("free keeps only the latest weeks and recomputes the totals; Pro keeps everything", () => {
    const free = limitTrendWeeks(full, 2);
    expect(free.weeks.map((w) => w.weekStart)).toEqual(["2026-11-23", "2026-11-30"]);
    expect(free).toMatchObject({ totalAnswered: 14, totalCorrect: 12, limitedToWeeks: 2 });
    expect(limitTrendWeeks(full, null)).toEqual(full);
    expect(limitTrendWeeks(full, 8)).toEqual(full);
  });
});

describe("AI doubt help limit: one source of truth", () => {
  it("the learner view shows Free 3 a month and Pro 30 a day, as literals", () => {
    const free = find(buildLimits({ policy: P, pro: false, level: 1, now: NOW, usage: { ...none, aiDoubtUsed: 1 } }), "ai_doubt");
    expect(free).toMatchObject({ limit: 3, used: 1, remaining: 2, period: "month", resetsAt: "2026-12-31T18:30:00.000Z", reached: false });
    const pro = find(buildLimits({ policy: P, pro: true, level: 1, now: NOW, usage: { ...none, aiDoubtUsed: 30 } }), "ai_doubt");
    expect(pro).toMatchObject({ limit: 30, period: "day", resetsAt: "2026-12-04T18:30:00.000Z", reached: true });
  });
  it("the Desk settings default to what the ai module enforces and say month and day", () => {
    expect(DEFAULT_DOUBT_LIMITS).toEqual({ freePerMonth: 3, proPerDay: 30 });
    expect(DEFAULT_LIMIT_POLICY.aiDoubtFree).toBe(DEFAULT_DOUBT_LIMITS.freePerMonth);
    expect(DEFAULT_LIMIT_POLICY.aiDoubtPro).toBe(DEFAULT_DOUBT_LIMITS.proPerDay);
    const free = KNOWN_SETTINGS["limits.ai_doubt_free"];
    const pro = KNOWN_SETTINGS["limits.ai_doubt_pro"];
    expect(free).toMatchObject({ default: 3 });
    expect(pro).toMatchObject({ default: 30 });
    expect(free?.description).toMatch(/per month/);
    expect(pro?.description).toMatch(/per day/);
  });
});
