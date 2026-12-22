/** Features whose first use is a milestone ("first feature discovery"). */
export const DISCOVERABLE_FEATURES = ["focus", "mock", "practice", "feed", "planner"] as const;

export interface MilestoneFacts {
  lessonsCompleted: number;
  /** Distinct IST days with real study activity. */
  activeDays: number;
  /** Correct answers to hard questions (difficulty 4 or 5). */
  hardCorrect: number;
  /** The latest submitted mock beat every earlier one. */
  mockBestImproved: boolean;
  featuresUsed: readonly string[];
}

/** Milestone codes reached by real activity and not yet recorded. Order is stable. */
export function detectMilestones(f: MilestoneFacts, already: ReadonlySet<string>): string[] {
  const reached: string[] = [];
  if (f.lessonsCompleted >= 1) reached.push("first_lesson");
  if (f.activeDays >= 3) reached.push("first_3_days");
  if (f.activeDays >= 7) reached.push("days_7");
  if (f.hardCorrect >= 1) reached.push("first_hard_right");
  if (f.mockBestImproved) reached.push("mock_personal_best");
  for (const feature of DISCOVERABLE_FEATURES) if (f.featuresUsed.includes(feature)) reached.push(`feature_${feature}`);
  return reached.filter((c) => !already.has(c));
}

/**
 * Surprise bonus odds. Published on the Game Rules & Odds page; staff can change them in Settings within the firewall
 * cap (Points only, at most MILESTONE_REWARD_MAX_POINTS each).
 */
export interface SurpriseOdds {
  /** Chance out of 100 per IST day with completed study. */
  chancePercent: number;
  /** Equally likely amounts of Points. */
  points: readonly number[];
}

/** PROVISIONAL: the founder confirms these (prize rule). */
export const DEFAULT_SURPRISE_ODDS: SurpriseOdds = { chancePercent: 10, points: [5, 10, 15, 20] };

/**
 * One roll per IST day, only after real completed activity, never for minors (no chance-based rewards for under-18s).
 * `randomInt(max)` returns 0..max-1. Returns the Points won, 0 for none.
 */
export function rollSurprise(ctx: { completedToday: boolean; minor: boolean }, odds: SurpriseOdds, randomInt: (max: number) => number): number {
  if (!ctx.completedToday || ctx.minor || odds.points.length === 0) return 0;
  if (randomInt(100) >= odds.chancePercent) return 0;
  return odds.points[randomInt(odds.points.length)] ?? 0;
}
