import { AI_DOUBT_PLAN_LIMITS, DomainError, type SettingsPort } from "../../../shared/index.js";

/**
 * Free vs Pro limits (R31). Pure: the caller passes server time, the learner's level and the counts.
 * Every number is a Desk setting (see `LIMIT_SETTING_KEYS`); the defaults here match docs/r31/pro-policy.md.
 * Free never loses the Study Map, text lessons, the daily practice allowance, focus timer, plan, mates or feed.
 * A downgrade keeps all data; limits only gate new use.
 */
export interface LimitPolicy {
  /** Last level that still gets the larger daily allowance. */
  levelGate: number;
  practiceDailyEarly: number;
  practiceDailyLater: number;
  tracksFree: number;
  tracksPro: number;
  /** Free full mocks per exam per IST month. exam-hall reads the same setting. */
  mocksPerMonthFree: number;
  pyqFreeYears: number;
  mistakesFree: number;
  aiDoubtFree: number;
  aiDoubtPro: number;
  squadSizeFree: number;
  squadSizePro: number;
  /** Weeks of practice history the free statistics show. Pro: the full history. */
  statsFreeWeeks: number;
}

export const DEFAULT_LIMIT_POLICY: LimitPolicy = {
  levelGate: 10,
  practiceDailyEarly: 30,
  practiceDailyLater: 15,
  tracksFree: 1,
  tracksPro: 3,
  mocksPerMonthFree: 1,
  pyqFreeYears: 2,
  mistakesFree: 20,
  aiDoubtFree: AI_DOUBT_PLAN_LIMITS.freePerMonth,
  aiDoubtPro: AI_DOUBT_PLAN_LIMITS.proPerDay,
  squadSizeFree: 10,
  squadSizePro: 50,
  statsFreeWeeks: 2,
};

export const LIMIT_SETTING_KEYS: Record<keyof LimitPolicy, string> = {
  levelGate: "limits.level_gate",
  practiceDailyEarly: "limits.practice_daily_early",
  practiceDailyLater: "limits.practice_daily_later",
  tracksFree: "limits.tracks_free",
  tracksPro: "limits.tracks_pro",
  mocksPerMonthFree: "limits.mocks_per_month_free",
  pyqFreeYears: "limits.free_pyq_years",
  mistakesFree: "limits.mistakes_free",
  aiDoubtFree: "limits.ai_doubt_free",
  aiDoubtPro: "limits.ai_doubt_pro",
  squadSizeFree: "limits.squad_size_free",
  squadSizePro: "limits.squad_size_pro",
  statsFreeWeeks: "limits.stats_free_weeks",
};

export async function loadLimitPolicy(settings: SettingsPort): Promise<LimitPolicy> {
  const out = { ...DEFAULT_LIMIT_POLICY };
  for (const k of Object.keys(LIMIT_SETTING_KEYS) as (keyof LimitPolicy)[]) {
    out[k] = Math.max(0, Math.trunc(await settings.int(LIMIT_SETTING_KEYS[k], DEFAULT_LIMIT_POLICY[k])));
  }
  return out;
}

/** `null` = unlimited. */
export function practiceDailyLimit(policy: LimitPolicy, level: number, pro: boolean): number | null {
  if (pro) return null;
  return level <= policy.levelGate ? policy.practiceDailyEarly : policy.practiceDailyLater;
}

export const trackLimit = (policy: LimitPolicy, pro: boolean): number => (pro ? policy.tracksPro : policy.tracksFree);
export const mistakesVisible = (policy: LimitPolicy, pro: boolean): number | null => (pro ? null : policy.mistakesFree);

const IST_MS = 330 * 60_000;
const DAY_MS = 86_400_000;

/** First instant of the next IST month: when the monthly free mock opens again. */
export function nextIstMonthStart(now: Date): Date {
  const ist = new Date(now.getTime() + IST_MS);
  return new Date(Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth() + 1, 1) - IST_MS);
}

function nextIstMidnight(now: Date): Date {
  const startOfDay = Math.floor((now.getTime() + IST_MS) / DAY_MS) * DAY_MS;
  return new Date(startOfDay + DAY_MS - IST_MS);
}

export type LimitFeature = "practice" | "tracks" | "mocks" | "mistakes" | "ai_doubt";
export type ProOnlyFeature = "readiness_trend" | "stats_full" | "listen" | "post_impressions";

export interface FeatureLimit {
  feature: LimitFeature;
  /** `null` = unlimited. */
  limit: number | null;
  used: number;
  remaining: number | null;
  period: "day" | "month" | "total";
  resetsAt: string | null;
  reached: boolean;
  /** True when Pro lifts or raises this limit (every capped feature). */
  proFeature: boolean;
}

export interface LimitsView {
  pro: boolean;
  level: number;
  levelGate: number;
  limits: FeatureLimit[];
  proOnly: { feature: ProOnlyFeature; allowed: boolean }[];
}

export interface LimitUsage {
  practiceToday: number;
  mocksThisMonth: number;
  mistakes: number;
  /** Doubts counted in the current allowance period: this IST month for Free, this IST day for Pro. */
  aiDoubtUsed: number;
  tracks: number;
}

function one(feature: LimitFeature, limit: number | null, used: number, period: FeatureLimit["period"], resetsAt: Date | null): FeatureLimit {
  return {
    feature,
    limit,
    used,
    remaining: limit === null ? null : Math.max(0, limit - used),
    period,
    resetsAt: resetsAt ? resetsAt.toISOString() : null,
    reached: limit !== null && used >= limit,
    proFeature: true,
  };
}

export function buildLimits(i: { policy: LimitPolicy; pro: boolean; level: number; now: Date; usage: LimitUsage }): LimitsView {
  const { policy: p, pro, now, usage: u } = i;
  const day = nextIstMidnight(now);
  return {
    pro,
    level: i.level,
    levelGate: p.levelGate,
    limits: [
      one("practice", practiceDailyLimit(p, i.level, pro), u.practiceToday, "day", day),
      one("mocks", pro ? null : p.mocksPerMonthFree, u.mocksThisMonth, "month", nextIstMonthStart(now)),
      one("mistakes", mistakesVisible(p, pro), u.mistakes, "total", null),
      one("ai_doubt", pro ? p.aiDoubtPro : p.aiDoubtFree, u.aiDoubtUsed, pro ? "day" : "month", pro ? day : nextIstMonthStart(now)),
      one("tracks", trackLimit(p, pro), u.tracks, "total", null),
    ],
    proOnly: (["readiness_trend", "stats_full", "listen", "post_impressions"] as const).map((feature) => ({ feature, allowed: pro })),
  };
}

export function limitReachedError(l: FeatureLimit): DomainError {
  return new DomainError("LIMIT_REACHED", { feature: l.feature, limit: l.limit, used: l.used, resetsAt: l.resetsAt, proFeature: l.proFeature });
}

/**
 * Free study statistics: only the latest `weeks` weeks of a weekly series, with the totals recomputed from what is
 * shown (never invented). `null` or a window at least as long as the series leaves it unchanged. Pure.
 */
export function limitTrendWeeks<T extends { weeks: { answered: number; correct: number }[]; totalAnswered: number; totalCorrect: number }>(
  trend: T,
  weeks: number | null,
): T & { limitedToWeeks?: number } {
  if (weeks === null || weeks >= trend.weeks.length) return trend;
  const kept = trend.weeks.slice(trend.weeks.length - Math.max(0, weeks));
  return {
    ...trend,
    weeks: kept,
    totalAnswered: kept.reduce((n, w) => n + w.answered, 0),
    totalCorrect: kept.reduce((n, w) => n + w.correct, 0),
    limitedToWeeks: weeks,
  };
}
