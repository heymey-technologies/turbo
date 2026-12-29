import type { CheckInResult, LeaderboardOptIn, MyProgress, TrophiesSeen, TrophyList, WeeklyLeaderboard, z } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import { assertGameReward, assertMilestoneReward, assertPointsReason, assertReferralReward, assertTrophyReward } from "../domain/firewall.js";
import {
  BEST_MOCK_PERCENT_KEY,
  isExternalMetric,
  mockPercent,
  trophyProgress,
  trophyRewardPoints,
  type ExternalMetric,
  type TrophyDefRow,
} from "../domain/trophies.js";
import { istDayKey, type Clock, type DomainEvent, type SettingsPort } from "../../../shared/index.js";
import {
  CHECK_IN_REWARD,
  XP_RULES,
  istWeekRange,
  levelFor,
  type XpReason,
} from "../domain/progression.js";

/** Port: economy storage for XP awards, Points, trophies and leaderboard opt-in. Adapter: infrastructure/. */
export interface EconomyRepository {
  /** Append one XP award. false = this (userId, sourceKey) was already awarded (idempotent). */
  awardXp(a: { userId: string; amount: number; reason: string; sourceKey: string; at: Date }): Promise<boolean>;
  /** One transaction: Points row + XP row for this IST day. false = already checked in that day. */
  checkIn(a: { userId: string; day: string; xp: number; points: number; at: Date }): Promise<boolean>;
  hasCheckedIn(userId: string, day: string): Promise<boolean>;
  /** True when the user earned learning XP (check-in excluded) on this IST day. */
  studiedOn(userId: string, day: string): Promise<boolean>;
  /** The delta of the Points row with this idempotency key, or null when there is none. */
  pointsByKey(key: string): Promise<number | null>;
  /** Append one Points row. false = this idempotency key was already used. */
  awardPoints(a: { userId: string; delta: number; reason: string; key: string; at: Date }): Promise<boolean>;
  xpTotal(userId: string): Promise<number>;
  pointsBalance(userId: string): Promise<number>;
  trophiesOf(userId: string): Promise<{ code: string; earnedAt: Date; celebrated: boolean }[]>;
  /** One transaction: the unlock row and, when reward is given, its Points row. false = already had it (nothing paid). */
  awardTrophy(userId: string, code: string, at: Date, reward?: { points: number }): Promise<boolean>;
  /** Active catalogue rows, in display order. */
  trophyCatalogue(): Promise<TrophyDefRow[]>;
  /** How many XP awards of this reason the user has (each is one real event, once per source). */
  countXp(userId: string, reason: string): Promise<number>;
  metric(userId: string, key: string): Promise<number>;
  /** Keeps the highest value ever reported. */
  bumpMetric(userId: string, key: string, value: number, at: Date): Promise<void>;
  /** Marks every unlock as celebrated. Returns how many changed. */
  markTrophiesCelebrated(userId: string, at: Date): Promise<number>;
  /** Distinct IST days with learning XP (check-in excluded). */
  studyDays(userId: string): Promise<number>;
  setOptIn(userId: string, optIn: boolean, at: Date): Promise<void>;
  isOptedIn(userId: string): Promise<boolean>;
  /** XP in [from, to) summed per opted-in user, highest first. */
  weeklyXp(from: Date, to: Date, limit: number): Promise<{ userId: string; xp: number }[]>;
  /** Users who opted in to leaderboards (the rankings audience). */
  optedInUserIds(): Promise<string[]>;
  /** Points earned (positive rows only; spending ignored) in [from, to) per user. */
  pointsEarned(userIds: string[], from: Date, to: Date): Promise<Map<string, number>>;
}

/** Facts from `users`, passed in by the composition root (economy does not depend on users). */
export interface PeoplePort {
  profile(userId: string): Promise<{ nickname: string | null; isGuest: boolean; hideFromLeaderboards: boolean; deleted: boolean } | null>;
}

/** Facts from `syllabus` + `mastery`, passed in by the composition root. */
export interface LearningPort {
  /** True when every lamp of this topic's subject is lit for the user. */
  subjectFullyLit(userId: string, topicId: string): Promise<boolean>;
}

/** Counts that other modules own (posts, followers, referrals), passed in by the composition root. */
export interface TrophyMetricsPort {
  value(userId: string, metric: ExternalMetric): Promise<number>;
}

export interface ProgressionDeps {
  repo: EconomyRepository;
  clock: Clock;
  people: PeoplePort;
  learning: LearningPort;
  settings: SettingsPort;
  metrics?: TrophyMetricsPort;
  /** CSPRNG integer in [0, max) (node:crypto randomInt in apps), never Math.random. */
  randomInt: (maxExclusive: number) => number;
}

const BOARD_SIZE = 50;
/** Lamp events earn XP once per topic; the rest once per occurrence. */
const LAMP_KINDS = ["lesson_done", "lit", "recall_pass", "relight", "gold"] as const satisfies readonly XpReason[];

export async function getProgress(d: ProgressionDeps, userId: string): Promise<z.infer<typeof MyProgress>> {
  const [xp, points, earned, catalogue, checkedInToday] = await Promise.all([
    d.repo.xpTotal(userId),
    d.repo.pointsBalance(userId),
    d.repo.trophiesOf(userId),
    d.repo.trophyCatalogue(),
    d.repo.hasCheckedIn(userId, istDayKey(d.clock.now())),
  ]);
  const titles = new Map(catalogue.map((t) => [t.code, t.title]));
  return {
    xp,
    ...levelFor(xp),
    points,
    checkedInToday,
    trophies: earned
      .filter((t) => titles.has(t.code))
      .map((t) => ({ code: t.code, title: titles.get(t.code) ?? t.code, earnedAt: t.earnedAt.toISOString(), celebrated: t.celebrated })),
  };
}

export async function checkIn(d: ProgressionDeps, userId: string): Promise<z.infer<typeof CheckInResult>> {
  const at = d.clock.now();
  const [xp, points] = await Promise.all([
    d.settings.int("economy.check_in_xp", CHECK_IN_REWARD.xp),
    d.settings.int("economy.check_in_points", CHECK_IN_REWARD.points),
  ]);
  const fresh = await d.repo.checkIn({ userId, day: istDayKey(at), xp, points, at });
  return fresh ? { awarded: { xp, points }, alreadyCheckedIn: false } : { awarded: { xp: 0, points: 0 }, alreadyCheckedIn: true };
}

/** Unlock one catalogue trophy and pay its Points in the same transaction. Idempotent per (user, trophy). */
async function unlock(d: ProgressionDeps, userId: string, def: TrophyDefRow): Promise<boolean> {
  const points = trophyRewardPoints(def.rewardPoints);
  if (points > 0) {
    assertTrophyReward(points);
    assertPointsReason(`trophy:${def.code}`);
  }
  return d.repo.awardTrophy(userId, def.code, d.clock.now(), points > 0 ? { points } : undefined);
}

/** Award a trophy that a module reports as an event . Idempotent. Unknown or switched-off codes are refused. */
export async function awardTrophy(d: ProgressionDeps, userId: string, code: string): Promise<boolean> {
  const def = (await d.repo.trophyCatalogue()).find((t) => t.code === code);
  if (!def) throw new DomainError("VALIDATION_FAILED", { trophy: code });
  return unlock(d, userId, def);
}

/** The current value of one measure, or null when this server cannot measure it (event trophies, unknown criteria). */
async function measure(d: ProgressionDeps, userId: string, criteria: string, cache: Map<string, number | null>): Promise<number | null> {
  if (cache.has(criteria)) return cache.get(criteria) ?? null;
  let v: number | null;
  switch (criteria) {
    case "lamps_lit": v = await d.repo.countXp(userId, "lit"); break;
    case "gold_lamps": v = await d.repo.countXp(userId, "gold"); break;
    case "mocks_finished": v = await d.repo.countXp(userId, "mock_submitted"); break;
    case "study_days": v = await d.repo.studyDays(userId); break;
    case "level": v = levelFor(await d.repo.xpTotal(userId)).level; break;
    case "best_mock_percent": v = await d.repo.metric(userId, BEST_MOCK_PERCENT_KEY); break;
    default: v = isExternalMetric(criteria) && d.metrics ? await d.metrics.value(userId, criteria) : null;
  }
  cache.set(criteria, v);
  return v;
}

/** Look at real activity and unlock every trophy whose threshold is now met. Returns the codes unlocked just now. */
export async function evaluateTrophies(d: ProgressionDeps, userId: string): Promise<string[]> {
  const [catalogue, earned] = await Promise.all([d.repo.trophyCatalogue(), d.repo.trophiesOf(userId)]);
  const have = new Set(earned.map((t) => t.code));
  const cache = new Map<string, number | null>();
  const unlocked: string[] = [];
  for (const def of catalogue) {
    if (have.has(def.code) || def.criteria === "event") continue;
    const value = await measure(d, userId, def.criteria, cache);
    if (value !== null && def.threshold > 0 && value >= def.threshold && (await unlock(d, userId, def))) unlocked.push(def.code);
  }
  return unlocked;
}

/** Trophies of ended events: never listed, though earned rows stay in the database (D-2026-12-23-01). */
const RETIRED_TROPHIES = new Set(["expo_challenge"]);

/** The whole catalogue with my real progress. Evaluates first, so a missed hook never leaves a trophy locked. */
export async function listTrophies(d: ProgressionDeps, userId: string): Promise<z.infer<typeof TrophyList>> {
  await evaluateTrophies(d, userId);
  const [catalogue, earned] = await Promise.all([d.repo.trophyCatalogue(), d.repo.trophiesOf(userId)]);
  const mine = new Map(earned.map((t) => [t.code, t]));
  const cache = new Map<string, number | null>();
  const items: z.infer<typeof TrophyList>["items"] = [];
  for (const def of catalogue) {
    if (RETIRED_TROPHIES.has(def.code)) continue;
    const got = mine.get(def.code);
    const current = got ? def.threshold : ((await measure(d, userId, def.criteria, cache)) ?? 0);
    items.push({
      code: def.code,
      title: def.title,
      description: def.description,
      hint: def.hint,
      tier: def.tier === "gold" || def.tier === "silver" ? def.tier : "bronze",
      rewardPoints: trophyRewardPoints(def.rewardPoints),
      progress: trophyProgress(def, current),
      unlockedAt: got ? got.earnedAt.toISOString() : null,
      celebrated: got ? got.celebrated : false,
    });
  }
  return { items, unlocked: items.filter((i) => i.unlockedAt !== null).length, total: items.length };
}

export async function markTrophiesSeen(d: ProgressionDeps, userId: string): Promise<z.infer<typeof TrophiesSeen>> {
  return { marked: await d.repo.markTrophiesCelebrated(userId, d.clock.now()) };
}

async function award(d: ProgressionDeps, userId: string, reason: XpReason, sourceKey: string, at: Date): Promise<boolean> {
  return d.repo.awardXp({ userId, amount: XP_RULES[reason].xp, reason, sourceKey, at });
}

/**
 * In-process subscriber for learning events (mastery.lamp_changed with `kinds`, exam_hall.mock_submitted). Only
 * online actions earn XP: offline-synced ones are study progress only (FW-022). Every award has a stable source key,
 * so a re-delivered event awards nothing.
 */
export async function onLearningEvent(d: ProgressionDeps, e: DomainEvent): Promise<void> {
  const p = (e.payload ?? {}) as Record<string, unknown>;
  const userId = typeof p.userId === "string" ? p.userId : null;
  if (!userId) return;
  const at = e.occurredAt;
  if (e.type === "exam_hall.mock_submitted") {
    // A blank mock (nothing answered) earns nothing, so starting and submitting empty mocks cannot farm XP.
    if (typeof p.attemptId !== "string" || (Number(p.correct) || 0) + (Number(p.wrong) || 0) === 0) return;
    if (await award(d, userId, "mock_submitted", `mock_submitted:${p.attemptId}`, at)) {
      const percent = mockPercent({ correct: Number(p.correct) || 0, wrong: Number(p.wrong) || 0, unanswered: Number(p.unanswered) || 0 });
      if (percent !== null) await d.repo.bumpMetric(userId, BEST_MOCK_PERCENT_KEY, percent, at);
      await evaluateTrophies(d, userId);
    }
    return;
  }
  if (e.type !== "mastery.lamp_changed" || p.source !== "online" || typeof p.topicId !== "string" || !Array.isArray(p.kinds)) return;
  const topicId = p.topicId;
  let awarded = false;
  for (const kind of LAMP_KINDS) {
    if (!p.kinds.includes(kind)) continue;
    const key = XP_RULES[kind].once ? `${kind}:${topicId}` : `${kind}:${topicId}:${at.toISOString()}`;
    if (await award(d, userId, kind, key, at)) awarded = true;
  }
  if (!awarded) return;
  if ((p.kinds.includes("lit") || p.kinds.includes("relight")) && (await d.learning.subjectFullyLit(userId, topicId))) {
    const def = (await d.repo.trophyCatalogue()).find((t) => t.code === "subject_lit");
    if (def) await unlock(d, userId, def);
  }
  await evaluateTrophies(d, userId);
}

function listable(p: Awaited<ReturnType<PeoplePort["profile"]>>): p is { nickname: string; isGuest: false; hideFromLeaderboards: false; deleted: false } {
  return !!p && !p.isGuest && !p.deleted && !p.hideFromLeaderboards && !!p.nickname;
}

export async function setOptIn(d: ProgressionDeps, userId: string, optIn: boolean): Promise<z.infer<typeof LeaderboardOptIn>> {
  const profile = await d.people.profile(userId);
  if (optIn && (!profile || profile.isGuest)) throw new DomainError("GUEST_NOT_ALLOWED", { feature: "leaderboard" });
  await d.repo.setOptIn(userId, optIn, d.clock.now());
  return { optIn, listed: optIn && listable(profile) };
}

/** Only real, opted-in, named, non-guest users. Equal XP shares a rank. Never padded. */
export async function weeklyLeaderboard(d: ProgressionDeps, userId: string): Promise<z.infer<typeof WeeklyLeaderboard>> {
  const { from, to } = istWeekRange(d.clock.now());
  const [rows, optedIn] = await Promise.all([d.repo.weeklyXp(from, to, BOARD_SIZE * 2), d.repo.isOptedIn(userId)]);
  const entries: z.infer<typeof WeeklyLeaderboard>["entries"] = [];
  for (const r of rows) {
    if (entries.length >= BOARD_SIZE) break;
    const p = await d.people.profile(r.userId);
    if (!listable(p)) continue;
    const prev = entries.at(-1);
    entries.push({ rank: prev && prev.xp === r.xp ? prev.rank : entries.length + 1, displayName: p.nickname, xp: r.xp, isMe: r.userId === userId });
  }
  return { weekStart: from.toISOString(), weekEnd: to.toISOString(), optedIn, entries };
}

/**
 * The games -> economy firewall API (BOLT-0115). A game may credit Points only: the amount must be a positive integer
 * reward (assertGameReward) and the ledger reason is "game:<game>" (assertPointsReason). Never Sparks, never XP.
 * Idempotent per sourceKey.
 */
export async function awardGamePoints(d: ProgressionDeps, a: { userId: string; game: string; amount: number; sourceKey: string }): Promise<boolean> {
  assertGameReward({ kind: "currency", currency: "POINTS", amount: a.amount });
  if (a.amount === 0) return false;
  const reason = `game:${a.game}`;
  assertPointsReason(reason);
  return d.repo.awardPoints({ userId: a.userId, delta: a.amount, reason, key: `game:${a.sourceKey}`, at: d.clock.now() });
}

/**
 * The referrals -> economy firewall API (Phase 4). An invite credits Points only, reason "referral:<id>", at most
 * REFERRAL_REWARD_POINTS per side. Never Sparks, never XP. Idempotent per (referral, user).
 */
export async function awardReferralPoints(d: ProgressionDeps, a: { userId: string; referralId: string; amount: number }): Promise<boolean> {
  assertReferralReward(a.amount);
  const reason = `referral:${a.referralId}`;
  assertPointsReason(reason);
  return d.repo.awardPoints({ userId: a.userId, delta: a.amount, reason, key: `referral:${a.referralId}:${a.userId}`, at: d.clock.now() });
}

/** Engagement -> economy firewall API: Points only, 1..MILESTONE_REWARD_MAX_POINTS, idempotent per (code, user). */
export async function awardMilestonePoints(d: ProgressionDeps, a: { userId: string; code: string; amount: number }): Promise<boolean> {
  assertMilestoneReward(a.amount);
  const reason = `milestone:${a.code}`;
  assertPointsReason(reason);
  return d.repo.awardPoints({ userId: a.userId, delta: a.amount, reason, key: `milestone:${a.code}:${a.userId}`, at: d.clock.now() });
}

/** Distinct IST days with learning XP (check-in excluded). Read-only fact for referrals. */
export const studyDays = (d: ProgressionDeps, userId: string): Promise<number> => d.repo.studyDays(userId);
