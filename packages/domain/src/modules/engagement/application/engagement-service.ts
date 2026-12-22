import { istDayKey, type Clock } from "../../../shared/clock.js";
import type { SettingsPort } from "../../../shared/settings.js";
import { DEFAULT_TEMPLATES, pickNudge, type NudgeTemplate } from "../domain/nudges.js";
import { nextActions } from "../domain/next.js";
import { buildProfile } from "../domain/profile.js";
import { DEFAULT_SURPRISE_ODDS, detectMilestones, rollSurprise, type SurpriseOdds } from "../domain/rewards.js";
import type { EngagementRepository, LearnerFactsReader, NudgeNotifier, PointsAwarder } from "./ports.js";

export interface EngagementDeps {
  repo: EngagementRepository;
  facts: LearnerFactsReader;
  notifier: NudgeNotifier;
  points: PointsAwarder;
  clock: Clock;
  settings: SettingsPort;
  randomInt: (maxExclusive: number) => number;
  /** Optional, slower fact: the locked trophy nearest to unlocking. Asked only when nothing else is worth a nudge. */
  trophyClose?: (userId: string) => Promise<{ title: string; remaining: number } | null>;
}

/** Defaults; each can be changed in Desk Settings. */
export const ENGAGEMENT_SETTINGS = {
  defaultMinute: { key: "engagement.nudge_default_minute", fallback: 7 * 60 + 30 },
  returnAfterDays: { key: "engagement.return_after_days", fallback: 3 },
  activeWithinDays: { key: "engagement.nudge_active_within_days", fallback: 45 },
  surpriseChance: { key: "engagement.surprise_chance_percent", fallback: DEFAULT_SURPRISE_ODDS.chancePercent },
  surprisePoints: { key: "engagement.surprise_points", fallback: DEFAULT_SURPRISE_ODDS.points.join(",") },
} as const;

const DAY_MS = 86_400_000;
const PAGE = 100;
const SURPRISE_MAX = 50;

/** Staff-edited rows override the code defaults key by key; a key not in the table keeps its default. */
async function templates(d: EngagementDeps): Promise<readonly NudgeTemplate[]> {
  const byKey = new Map(DEFAULT_TEMPLATES.map((t) => [t.key, t]));
  for (const r of await d.repo.templates()) byKey.set(r.key, r);
  return [...byKey.values()];
}

/**
 * Job `notify-plan` (every 10 minutes): for the learners whose nudge time falls in this 10-minute IST window, pick at
 * most one meaningful nudge each from real state and hand it to notifications. One per learner per IST day (dedupe key),
 * so a repeated call never sends twice. Batches: one state read per page of 100 learners.
 */
export async function planNudges(d: EngagementDeps, opts: { maxUsers: number }) {
  const now = d.clock.now();
  const from = Math.floor(istMinute(now) / 10) * 10;
  const s = ENGAGEMENT_SETTINGS;
  const window = {
    fromMinute: from,
    toMinute: from + 9,
    defaultMinute: await d.settings.int(s.defaultMinute.key, s.defaultMinute.fallback),
    activeSince: new Date(now.getTime() - (await d.settings.int(s.activeWithinDays.key, s.activeWithinDays.fallback)) * DAY_MS),
  };
  const returnAfterDays = await d.settings.int(s.returnAfterDays.key, s.returnAfterDays.fallback);
  const tpl = await templates(d);
  const day = istDayKey(now);
  const outcomes: Record<string, number> = {};
  const bump = (k: string) => void (outcomes[k] = (outcomes[k] ?? 0) + 1);
  let users = 0;
  let after: string | null = null;
  for (;;) {
    const room = opts.maxUsers - users;
    if (room <= 0) return { users, outcomes, done: false };
    const size = Math.min(PAGE, room);
    const ids = await d.repo.dueForWindow(window, after, size);
    const states = await d.facts.states(ids, now);
    for (const userId of ids) {
      users++;
      const state = states.get(userId);
      if (!state) {
        bump("no_state");
        continue;
      }
      let nudge = pickNudge(state, tpl, { now, returnAfterDays });
      if (!nudge && d.trophyClose) nudge = pickNudge({ ...state, trophyClose: await d.trophyClose(userId) }, tpl, { now, returnAfterDays });
      if (!nudge) {
        bump("nothing_to_say");
        continue;
      }
      bump(await d.notifier.deliver({ userId, dedupeKey: `nudge:${day}:${userId}`, nudge }));
    }
    if (ids.length < size) return { users, outcomes, done: true };
    after = ids[ids.length - 1] ?? null;
  }
}

function istMinute(at: Date): number {
  const total = Math.floor(at.getTime() / 60_000) + 330;
  return ((total % 1440) + 1440) % 1440;
}

/** A profile refreshed within this window is skipped, so repeated calls move on to the rest. */
const REFRESH_EVERY_MS = 20 * 3_600_000;

/**
 * Job `engagement-refresh` (nightly, repeated until done): recompute profile signals for learners active in the last day.
 * At most `maxUsers` profiles per call; learners refreshed in the last 20 hours are skipped, so the next call carries on.
 */
export async function refreshProfiles(d: EngagementDeps, opts: { maxUsers: number }) {
  const now = d.clock.now();
  const since = new Date(now.getTime() - DAY_MS);
  let users = 0;
  let after: string | null = null;
  for (;;) {
    const room = opts.maxUsers - users;
    if (room <= 0) return { users, done: false };
    const page = await d.facts.activeUserIds(since, after, PAGE);
    if (page.length === 0) return { users, done: true };
    after = page[page.length - 1] ?? null;
    const fresh = await d.repo.refreshedSince(page, new Date(now.getTime() - REFRESH_EVERY_MS));
    const todo = page.filter((u) => !fresh.has(u));
    const ids = todo.slice(0, room);
    const facts = await d.facts.profileFacts(ids, now);
    for (const userId of ids) {
      const f = facts.get(userId);
      if (!f) continue;
      // Minors: no learned hours or session habits (no behavioural profiling). Weak topics are core study data.
      const p = f.minor ? { notifyMinute: null, preferredSessionMinutes: null, activeHours: [] } : buildProfile(f);
      await d.repo.upsertProfile({ userId, ...p, weakTopicIds: f.weakTopicIds, favouriteSubjectIds: f.favouriteSubjectIds, lastActiveAt: f.lastActiveAt, minor: f.minor, updatedAt: now });
      users++;
    }
    if (todo.length > ids.length) return { users, done: false };
    if (page.length < PAGE) return { users, done: true };
  }
}

/** GET /v1/me/next. */
export async function next(d: EngagementDeps, userId: string) {
  const now = d.clock.now();
  const [states, profile, weakTopics] = await Promise.all([d.facts.states([userId], now), d.repo.profile(userId), d.facts.weakTopics(userId, 3)]);
  const state = states.get(userId);
  if (!state) throw new Error("engagement.next: no state for the signed-in learner");
  const r = nextActions(state, { preferredSessionMinutes: state.minor ? null : (profile?.preferredSessionMinutes ?? null), weakTopics });
  return { ...r, generatedAt: now.toISOString() };
}

async function surpriseOdds(d: EngagementDeps): Promise<SurpriseOdds> {
  const s = ENGAGEMENT_SETTINGS;
  const chance = Math.max(0, Math.min(100, await d.settings.int(s.surpriseChance.key, s.surpriseChance.fallback)));
  const points = (await d.settings.text(s.surprisePoints.key, s.surprisePoints.fallback))
    .split(",")
    .map((x) => Number(x.trim()))
    .filter((n) => Number.isInteger(n) && n > 0 && n <= SURPRISE_MAX);
  return { chancePercent: chance, points: points.length ? points : DEFAULT_SURPRISE_ODDS.points };
}

/** The published odds (Game Rules & Odds page). */
export const publicOdds = (d: EngagementDeps) => surpriseOdds(d);

/** Points per milestone (PROVISIONAL, founder to confirm). Bounded by the economy firewall. */
export const MILESTONE_POINTS: Record<string, number> = {
  first_lesson: 20,
  first_3_days: 30,
  days_7: 50,
  first_hard_right: 20,
  mock_personal_best: 30,
};
const FEATURE_POINTS = 10;

/**
 * POST /v1/me/milestones/check, called after an activity. Records milestones reached by real activity (once each) and,
 * once per IST day after completed study, rolls the published surprise bonus. Idempotent: repeating it pays nothing new.
 */
export async function checkMilestones(d: EngagementDeps, userId: string, minor: boolean) {
  const now = d.clock.now();
  const facts = await d.facts.milestoneFacts(userId, now);
  const have = await d.repo.milestones(userId);
  const already = new Set(have.map((m) => m.code));
  // A personal best is recorded per attempt: a later best is a new milestone.
  const pbCode = facts.latestMockAttemptId ? `mock_personal_best:${facts.latestMockAttemptId}` : null;
  const reached = detectMilestones(facts, already).filter((c) => c !== "mock_personal_best" || (pbCode && !already.has(pbCode)));
  const earned: { code: string; points: number }[] = [];
  for (const raw of reached) {
    const code = raw === "mock_personal_best" && pbCode ? pbCode : raw;
    const points = raw.startsWith("feature_") ? FEATURE_POINTS : (MILESTONE_POINTS[raw] ?? 0);
    if (!(await d.repo.addMilestone(userId, { code, kind: "milestone", points, at: now }))) continue;
    if (points > 0) await d.points.award({ userId, code, amount: points });
    earned.push({ code: raw, points });
  }
  let surprise: number | null = null;
  const rollCode = `surprise:${istDayKey(now)}`;
  if (facts.completedToday && !minor && !already.has(rollCode)) {
    const won = rollSurprise({ completedToday: true, minor }, await surpriseOdds(d), d.randomInt);
    // The roll is recorded either way, so asking again the same day cannot re-roll.
    if (await d.repo.addMilestone(userId, { code: rollCode, kind: "surprise", points: won, at: now })) {
      if (won > 0) await d.points.award({ userId, code: rollCode, amount: won });
      surprise = won;
    }
  }
  return { earned, surprisePoints: surprise && surprise > 0 ? surprise : null };
}

export async function listMilestones(d: EngagementDeps, userId: string) {
  return (await d.repo.milestones(userId)).filter((m) => m.kind === "milestone" || m.points > 0);
}
