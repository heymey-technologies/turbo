import { AiBudgetExceededError, type BudgetPeriod, type BudgetScope } from "../errors.js";
import type { Clock } from "./types.js";

/** Every limit is optional; null or undefined means "no cap". Tokens are input + output. Cost is micro-USD. */
export interface BudgetLimits {
  userDailyTokens?: number | null;
  userMonthlyTokens?: number | null;
  userDailyCostMicroUsd?: number | null;
  userMonthlyCostMicroUsd?: number | null;
  globalDailyTokens?: number | null;
  globalMonthlyTokens?: number | null;
  globalDailyCostMicroUsd?: number | null;
  globalMonthlyCostMicroUsd?: number | null;
}

const num = (v: string | undefined): number | null => (/^\d+$/.test(v ?? "") ? Number(v) : null);

/**
 * AI_DAILY_TOKEN_BUDGET            global tokens per UTC day (existing)
 * AI_MONTHLY_TOKEN_BUDGET          global tokens per UTC month
 * AI_USER_DAILY_TOKEN_LIMIT        per user tokens per day
 * AI_USER_MONTHLY_TOKEN_LIMIT      per user tokens per month
 * AI_USER_DAILY_COST_MICRO_USD / AI_USER_MONTHLY_COST_MICRO_USD
 * AI_GLOBAL_DAILY_COST_MICRO_USD / AI_GLOBAL_MONTHLY_COST_MICRO_USD
 */
export function readBudgetLimits(env: Record<string, string | undefined>): BudgetLimits {
  return {
    globalDailyTokens: num(env.AI_DAILY_TOKEN_BUDGET),
    globalMonthlyTokens: num(env.AI_MONTHLY_TOKEN_BUDGET),
    userDailyTokens: num(env.AI_USER_DAILY_TOKEN_LIMIT),
    userMonthlyTokens: num(env.AI_USER_MONTHLY_TOKEN_LIMIT),
    userDailyCostMicroUsd: num(env.AI_USER_DAILY_COST_MICRO_USD),
    userMonthlyCostMicroUsd: num(env.AI_USER_MONTHLY_COST_MICRO_USD),
    globalDailyCostMicroUsd: num(env.AI_GLOBAL_DAILY_COST_MICRO_USD),
    globalMonthlyCostMicroUsd: num(env.AI_GLOBAL_MONTHLY_COST_MICRO_USD),
  };
}

/** Counter port. A database-backed adapter (owned by the `ai` module) must make `add` atomic. */
export interface BudgetStore {
  /** Add `delta` to the counter and return the new value. `ttlMs` lets the store expire old periods. */
  add(key: string, delta: number, ttlMs: number): Promise<number>;
  /**
   * Optional and preferred: add `delta` only if the new value stays at or under `limit`, in ONE atomic step (a single
   * UPSERT with the check inside). Returns the new value, or null when it would cross the limit (nothing is counted).
   */
  tryAdd?(key: string, delta: number, ttlMs: number, limit: number): Promise<number | null>;
  /** True the first time this key is seen (used so each alert fires once per period). */
  once(key: string, ttlMs: number): Promise<boolean>;
}

export function createMemoryBudgetStore(clock: Clock): BudgetStore {
  const counters = new Map<string, { value: number; expires: number }>();
  const live = (key: string) => {
    const c = counters.get(key);
    if (c && c.expires <= clock.now()) counters.delete(key);
    return counters.get(key);
  };
  return {
    async add(key, delta, ttlMs) {
      const c = live(key) ?? { value: 0, expires: clock.now() + ttlMs };
      c.value += delta;
      counters.set(key, c);
      return c.value;
    },
    async tryAdd(key, delta, ttlMs, limit) {
      const c = live(key) ?? { value: 0, expires: clock.now() + ttlMs };
      if (c.value + delta > limit) return null;
      c.value += delta;
      counters.set(key, c);
      return c.value;
    },
    async once(key, ttlMs) {
      if (live(key)) return false;
      counters.set(key, { value: 1, expires: clock.now() + ttlMs });
      return true;
    },
  };
}

export const ALERT_THRESHOLDS = [50, 80, 100] as const;
export interface BudgetAlert {
  scope: BudgetScope;
  period: BudgetPeriod;
  unit: "tokens" | "cost";
  threshold: 50 | 80 | 100;
  used: number;
  limit: number;
  subjectId?: string;
}

interface Cap {
  scope: BudgetScope;
  period: BudgetPeriod;
  unit: "tokens" | "cost";
  limit: number;
}

export interface Reservation {
  subjectId?: string;
  tokens: number;
  costMicroUsd: number;
  day: string;
  month: string;
}

export interface BudgetGuardDeps {
  store: BudgetStore;
  limits: BudgetLimits;
  clock: Clock;
  /** Called once per threshold per period. Failures are swallowed so an alert sink cannot break a request. */
  onAlert?: (alert: BudgetAlert) => void | Promise<void>;
}

const DAY_MS = 2 * 24 * 3600 * 1000;
const MONTH_MS = 32 * 24 * 3600 * 1000;

export function createBudgetGuard(deps: BudgetGuardDeps) {
  const clock = deps.clock;
  const L = deps.limits;

  function caps(hasUser: boolean): Cap[] {
    const all: [BudgetScope, BudgetPeriod, "tokens" | "cost", number | null | undefined][] = [
      ["user", "day", "tokens", L.userDailyTokens],
      ["user", "month", "tokens", L.userMonthlyTokens],
      ["user", "day", "cost", L.userDailyCostMicroUsd],
      ["user", "month", "cost", L.userMonthlyCostMicroUsd],
      ["global", "day", "tokens", L.globalDailyTokens],
      ["global", "month", "tokens", L.globalMonthlyTokens],
      ["global", "day", "cost", L.globalDailyCostMicroUsd],
      ["global", "month", "cost", L.globalMonthlyCostMicroUsd],
    ];
    const out: Cap[] = [];
    for (const [scope, period, unit, limit] of all) {
      if (limit == null || (scope === "user" && !hasUser)) continue;
      out.push({ scope, period, unit, limit });
    }
    return out;
  }

  const stamp = (): { day: string; month: string } => {
    const iso = new Date(clock.now()).toISOString();
    return { day: iso.slice(0, 10), month: iso.slice(0, 7) };
  };
  const keyOf = (c: Cap, r: Reservation) =>
    `ai:${c.scope === "user" ? `u:${r.subjectId}` : "g"}:${c.period === "day" ? r.day : r.month}:${c.unit}`;
  const ttl = (c: Cap) => (c.period === "day" ? DAY_MS : MONTH_MS);
  const amount = (c: Cap, tokens: number, cost: number) => (c.unit === "tokens" ? tokens : cost);

  async function alertCheck(c: Cap, r: Reservation, used: number): Promise<void> {
    if (!deps.onAlert) return;
    for (const t of ALERT_THRESHOLDS) {
      if (used * 100 < c.limit * t) continue;
      const k = `${keyOf(c, r)}:alert:${t}`;
      if (!(await deps.store.once(k, ttl(c)))) continue;
      try {
        await deps.onAlert({ scope: c.scope, period: c.period, unit: c.unit, threshold: t, used, limit: c.limit, subjectId: c.scope === "user" ? r.subjectId : undefined });
      } catch {
        /* alert sink failures never break a request */
      }
    }
  }

  return {
    /**
     * Reserve the worst case (input estimate + max output tokens) BEFORE the call. Throws AiBudgetExceededError and
     * rolls back anything already reserved when any cap would be crossed.
     */
    async reserve(input: { subjectId?: string; tokens: number; costMicroUsd?: number }): Promise<Reservation> {
      const r: Reservation = { subjectId: input.subjectId, tokens: input.tokens, costMicroUsd: input.costMicroUsd ?? 0, ...stamp() };
      const applied: { cap: Cap; used: number }[] = [];
      for (const c of caps(input.subjectId !== undefined)) {
        const delta = amount(c, r.tokens, r.costMicroUsd);
        const key = keyOf(c, r);
        const atomic = deps.store.tryAdd ? await deps.store.tryAdd(key, delta, ttl(c), c.limit) : undefined;
        if (atomic === null) {
          for (const a of applied) await deps.store.add(keyOf(a.cap, r), -amount(a.cap, r.tokens, r.costMicroUsd), ttl(a.cap));
          await alertCheck(c, r, c.limit);
          throw new AiBudgetExceededError(c.scope, c.period, c.unit);
        }
        const used = atomic ?? (await deps.store.add(key, delta, ttl(c)));
        applied.push({ cap: c, used });
        if (used > c.limit) {
          for (const a of applied) await deps.store.add(keyOf(a.cap, r), -amount(a.cap, r.tokens, r.costMicroUsd), ttl(a.cap));
          // The 100% alert is about hitting the wall, so fire it on the first refusal too.
          await alertCheck(c, r, c.limit);
          throw new AiBudgetExceededError(c.scope, c.period, c.unit);
        }
      }
      for (const a of applied) await alertCheck(a.cap, r, a.used);
      return r;
    },

    /** Replace the reservation with what was really used. */
    async settle(r: Reservation, actual: { tokens: number; costMicroUsd: number }): Promise<void> {
      for (const c of caps(r.subjectId !== undefined)) {
        const delta = amount(c, actual.tokens - r.tokens, actual.costMicroUsd - r.costMicroUsd);
        if (delta === 0) continue;
        const used = await deps.store.add(keyOf(c, r), delta, ttl(c));
        if (delta > 0) await alertCheck(c, r, used);
      }
    },

    /** Give back a reservation when no provider call was made or it produced nothing billable. */
    async release(r: Reservation): Promise<void> {
      await this.settle(r, { tokens: 0, costMicroUsd: 0 });
    },
  };
}
export type BudgetGuard = ReturnType<typeof createBudgetGuard>;
