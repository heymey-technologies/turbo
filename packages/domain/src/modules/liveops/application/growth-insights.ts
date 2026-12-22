/**
 * Desk Growth cards: aggregate counts only, each card computed on its own so one failing query never takes the screen
 * down. Nothing here names a person. Honest by construction: a figure that cannot be worked out yet is null, never zero.
 */
export type CardData = Record<string, unknown>;

export interface GrowthCard {
  key: string;
  ok: boolean;
  /** Plain-words reason when ok is false. */
  reason: string | null;
  data: CardData | null;
}

export const GROWTH_RANGES = [7, 30, 90] as const;
export type GrowthRange = (typeof GROWTH_RANGES)[number];

export function rangeOf(days: number | undefined): GrowthRange {
  return (GROWTH_RANGES as readonly number[]).includes(days ?? 30) ? ((days ?? 30) as GrowthRange) : 30;
}

/** One card: runs the reader, and turns a failure into an honest "not available" card. */
export async function settleCard(key: string, read: () => Promise<CardData>): Promise<GrowthCard> {
  try {
    return { key, ok: true, reason: null, data: await read() };
  } catch {
    return { key, ok: false, reason: "These numbers could not be read just now. The other cards are not affected.", data: null };
  }
}

/** Whole-number percent, or null when the base is zero (no base means no rate). */
export function percent(part: number, whole: number): number | null {
  if (!Number.isFinite(part) || !Number.isFinite(whole) || whole <= 0) return null;
  return Math.round((Math.min(part, whole) / whole) * 100);
}

const DAY_MS = 24 * 3600 * 1000;

export interface CohortRow {
  /** First day (IST Monday) of the sign-up week. */
  weekStart: string;
  size: number;
  /** Learners from the cohort who studied in days 7 to 13, 14 to 20 and 28 to 34 after signing up. */
  w1: number;
  w2: number;
  w4: number;
}

/** A cohort's later weeks are shown only once every member has lived through them. */
export function matureCohort(c: CohortRow, now: Date) {
  const lastSignup = Date.parse(`${c.weekStart}T00:00:00Z`) + 7 * DAY_MS - 330 * 60 * 1000;
  const done = (endDay: number) => now.getTime() >= lastSignup + endDay * DAY_MS;
  return {
    weekStart: c.weekStart,
    size: c.size,
    w1Pct: done(14) ? percent(c.w1, c.size) : null,
    w2Pct: done(21) ? percent(c.w2, c.size) : null,
    w4Pct: done(35) ? percent(c.w4, c.size) : null,
  };
}

export function sumSeries(points: readonly number[]): number {
  return points.reduce((a, b) => a + b, 0);
}
