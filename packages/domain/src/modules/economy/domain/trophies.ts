/**
 * Trophy rules (r22). The catalogue is data in the database (TrophyDef); this file holds only the pure rules for
 * reading it. A trophy unlocks when real activity, counted by the server, reaches its threshold. Pure, no I/O.
 */

import { TROPHY_REWARD_MAX_POINTS } from "./firewall.js";

/** What a catalogue row can measure. "event" trophies unlock only when a module reports the event. */
export const TROPHY_CRITERIA = [
  "lamps_lit",
  "gold_lamps",
  "mocks_finished",
  "study_days",
  "best_mock_percent",
  "level",
  "posts",
  "followers",
  "referrals",
  "event",
] as const;
export type TrophyCriteria = (typeof TROPHY_CRITERIA)[number];

/** Measures owned by other modules. Economy asks for them through a port. */
export const EXTERNAL_METRICS = ["posts", "followers", "referrals"] as const;
export type ExternalMetric = (typeof EXTERNAL_METRICS)[number];
export const isExternalMetric = (c: string): c is ExternalMetric => (EXTERNAL_METRICS as readonly string[]).includes(c);

export interface TrophyDefRow {
  code: string;
  title: string;
  description: string;
  hint: string;
  tier: string;
  criteria: string;
  threshold: number;
  rewardPoints: number;
  sortOrder: number;
  active?: boolean;
}

/** A catalogue reward outside 1..TROPHY_REWARD_MAX_POINTS is never paid: the trophy unlocks as a badge only. */
export const trophyRewardPoints = (rewardPoints: number): number =>
  Number.isInteger(rewardPoints) && rewardPoints > 0 && rewardPoints <= TROPHY_REWARD_MAX_POINTS ? rewardPoints : 0;

export const isKnownCriteria = (c: string): c is TrophyCriteria => (TROPHY_CRITERIA as readonly string[]).includes(c);

/** Progress toward the target, never above it. null for event trophies and for criteria this server does not know. */
export function trophyProgress(def: Pick<TrophyDefRow, "criteria" | "threshold">, current: number): { current: number; target: number } | null {
  if (!isKnownCriteria(def.criteria) || def.criteria === "event" || def.threshold <= 0) return null;
  return { current: Math.max(0, Math.min(Math.trunc(current), def.threshold)), target: def.threshold };
}

/** Right answers over all questions, rounded; null when nothing was answered (a blank mock proves nothing). */
export function mockPercent(r: { correct: number; wrong: number; unanswered: number }): number | null {
  const total = r.correct + r.wrong + r.unanswered;
  if (total <= 0 || r.correct + r.wrong <= 0) return null;
  return Math.round((r.correct * 100) / total);
}

export const BEST_MOCK_PERCENT_KEY = "best_mock_percent";
