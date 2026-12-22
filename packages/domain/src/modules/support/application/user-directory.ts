/**
 * Desk Users: a staff-only directory of learners and a read-only picture of what one learner is doing.
 *
 * Privacy rules kept here, so no adapter can loosen them (DPDP, CLAUDE.md rule 3):
 *  - Email is masked. Showing it needs a written reason and writes an audit row.
 *  - Every detail view writes an audit row BEFORE any data is returned; if the audit fails, nothing is shown.
 *  - Only an age band is shown, never the date of birth. Nothing about devices, IP, tokens, location, chat or
 *    direct messages is ever read.
 *  - A learner under 18 shows identity, track and plan only: no activity, squads or timeline.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";
import { maskEmail } from "./support-service.js";

export const USER_LIST_MAX = 50;
export const EMAIL_SEARCH_MIN = 3;
export const STUDY_DAYS = 14;
export const TIMELINE_MAX = 30;
const STREAK_WINDOW_DAYS = 60;
const DAY_MS = 86_400_000;
const IST_OFFSET_MS = 330 * 60_000;
const ACTIVE_WINDOW_MS = { "24h": DAY_MS, "7d": 7 * DAY_MS, "30d": 30 * DAY_MS } as const;

export type UserSort = "last_active" | "joined";
export type UserPlan = "free" | "pro";
export type ActiveFilter = "24h" | "7d" | "30d" | "never";

export interface UserListQuery {
  q?: string;
  track?: string;
  plan?: UserPlan;
  active?: ActiveFilter;
  sort: UserSort;
  cursor?: string;
  limit: number;
}

/** What the store is asked for. `activeSince` is for 24h/7d/30d; `neverActive` is the "never" filter. */
export interface UserListFilter {
  namePrefix?: string;
  /** Only set when the search text is at least 3 characters. */
  emailPrefix?: string;
  track?: string;
  plan?: UserPlan;
  activeSince?: Date;
  neverActive?: boolean;
  sort: UserSort;
  after?: { key: Date; id: string };
  limit: number;
  now: Date;
}

export interface UserListRecord {
  id: string;
  displayName: string | null;
  avatarKey: string | null;
  createdAt: Date;
  lastActiveAt: Date | null;
  /** The key the page is ordered by: last activity (epoch when never) or the joined time. */
  sortKey: Date;
  tracks: string[];
  plan: UserPlan;
  minorUntil: Date | null;
  dateOfBirth: Date | null;
}

export interface UserFacts {
  id: string;
  displayName: string | null;
  avatarKey: string | null;
  email: string | null;
  isGuest: boolean;
  createdAt: Date;
  minorUntil: Date | null;
  dateOfBirth: Date | null;
  hasProfile: boolean;
  dailyGoalMinutes: number | null;
  lastActiveAt: Date | null;
  /** An active Pro entitlement exists; `proEndsAt` is null when it has no end date. */
  pro: boolean;
  proEndsAt: Date | null;
}

export interface ReadinessFacts {
  examCode: string;
  day: string;
  label: string;
  coverage: number | null;
  memory: number | null;
  examPerformance: number | null;
  speed: number | null;
  litPct: number;
  steadyPct: number;
  goldPct: number;
}

export interface RawEvent {
  at: Date;
  kind: "lesson_done" | "lit_pass" | "lit_fail" | "recall_pass" | "recall_fail" | "relight" | "gold" | "practice" | "mock" | "post" | "squad_join" | "purchase" | "sign_in";
  /** A short public noun: a topic name, mock title, squad name, product id. Never user-written text. */
  detail?: string | null;
}

export interface UserDirectoryStore {
  list(f: UserListFilter): Promise<UserListRecord[]>;
  facts(userId: string): Promise<UserFacts | null>;
  tracks(userId: string): Promise<{ examCode: string; isMain: boolean }[]>;
  readiness(userId: string): Promise<ReadinessFacts[]>;
  focusSince(userId: string, since: Date): Promise<{ startedAt: Date; focusSeconds: number }[]>;
  focusTotalSeconds(userId: string): Promise<number>;
  /** Distinct IST days (YYYY-MM-DD) with any study, on or after `sinceDay`. */
  activeDays(userId: string, sinceDay: string): Promise<string[]>;
  lamps(userId: string): Promise<{ lit: number; steady: number; gold: number; bright: number; dimming: number; dim: number }>;
  practice(userId: string): Promise<{ answered: number; correct: number }>;
  mocks(userId: string, limit: number): Promise<{ taken: number; recent: { id: string; title: string; submittedAt: Date; scoreNum: number | null; scoreDen: number | null; correct: number | null; wrong: number | null }[] }>;
  events(userId: string, limit: number): Promise<RawEvent[]>;
  squads(userId: string): Promise<{ id: string; name: string; role: string; joinedAt: Date }[]>;
  tickets(userId: string): Promise<{ total: number; open: number }>;
}

export interface UserDirectoryDeps {
  store: UserDirectoryStore;
  audit: AuditApi;
  now: () => Date;
}

export const istDay = (d: Date): string => new Date(d.getTime() + IST_OFFSET_MS).toISOString().slice(0, 10);

/** Age band from the date of birth. The date itself never leaves this function. */
export function ageBand(dob: Date | null, minorUntil: Date | null, now: Date): string {
  if (minorUntil && minorUntil.getTime() > now.getTime()) return "under_18";
  if (!dob) return "unknown";
  let age = now.getUTCFullYear() - dob.getUTCFullYear();
  const beforeBirthday = now.getUTCMonth() < dob.getUTCMonth() || (now.getUTCMonth() === dob.getUTCMonth() && now.getUTCDate() < dob.getUTCDate());
  if (beforeBirthday) age -= 1;
  if (age < 18) return "under_18";
  if (age <= 24) return "18_24";
  if (age <= 34) return "25_34";
  if (age <= 44) return "35_44";
  return "45_plus";
}

export const isRestricted = (f: { minorUntil: Date | null; dateOfBirth: Date | null }, now: Date) => ageBand(f.dateOfBirth, f.minorUntil, now) === "under_18";

/** Consecutive study days counted back from today, or from yesterday when today has none yet. */
export function currentStreak(days: readonly string[], now: Date): number {
  const set = new Set(days);
  let cursor = new Date(now.getTime());
  if (!set.has(istDay(cursor))) cursor = new Date(cursor.getTime() - DAY_MS);
  let n = 0;
  while (n < STREAK_WINDOW_DAYS && set.has(istDay(cursor))) {
    n += 1;
    cursor = new Date(cursor.getTime() - DAY_MS);
  }
  return n;
}

/** Minutes of focus-timer study for each of the last `STUDY_DAYS` IST days, oldest first, zero-filled. */
export function studyByDay(sessions: readonly { startedAt: Date; focusSeconds: number }[], now: Date): { day: string; minutes: number }[] {
  const seconds = new Map<string, number>();
  for (const s of sessions) seconds.set(istDay(s.startedAt), (seconds.get(istDay(s.startedAt)) ?? 0) + Math.max(0, s.focusSeconds));
  const out: { day: string; minutes: number }[] = [];
  for (let i = STUDY_DAYS - 1; i >= 0; i--) {
    const day = istDay(new Date(now.getTime() - i * DAY_MS));
    out.push({ day, minutes: Math.round((seconds.get(day) ?? 0) / 60) });
  }
  return out;
}

const LABELS: Record<RawEvent["kind"], (d: string | null | undefined) => string> = {
  lesson_done: (d) => (d ? `Finished the lesson: ${d}` : "Finished a lesson"),
  lit_pass: (d) => (d ? `Passed the Lit check: ${d}` : "Passed a Lit check"),
  lit_fail: (d) => (d ? `Did not pass the Lit check yet: ${d}` : "Did not pass a Lit check yet"),
  recall_pass: (d) => (d ? `Passed a recall check: ${d}` : "Passed a recall check"),
  recall_fail: (d) => (d ? `Missed a recall check: ${d}` : "Missed a recall check"),
  relight: (d) => (d ? `Relit a lamp: ${d}` : "Relit a lamp"),
  gold: (d) => (d ? `Reached Gold: ${d}` : "Reached Gold"),
  practice: (d) => (d ? `Practice session: ${d}` : "Practice session"),
  mock: (d) => (d ? `Finished a mock: ${d}` : "Finished a mock"),
  post: () => "Posted in the feed",
  squad_join: (d) => (d ? `Joined the squad ${d}` : "Joined a squad"),
  purchase: (d) => (d ? `Payment completed: ${d}` : "Payment completed"),
  sign_in: () => "Signed in",
};

const likeEscape = (s: string) => s.replace(/[\\%_]/g, (c) => `\\${c}`);

export function encodeCursor(key: Date, id: string): string {
  return Buffer.from(JSON.stringify({ k: key.getTime(), id }), "utf8").toString("base64url");
}

const STRICT_UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export function decodeCursor(raw: string): { key: Date; id: string } {
  const bad = () => new DomainError("VALIDATION_FAILED", { field: "cursor" });
  let v: { k?: unknown; id?: unknown };
  try {
    v = JSON.parse(Buffer.from(raw, "base64url").toString("utf8")) as { k?: unknown; id?: unknown };
  } catch {
    throw bad();
  }
  if (!v || typeof v !== "object" || typeof v.k !== "number" || !Number.isSafeInteger(v.k) || typeof v.id !== "string" || !STRICT_UUID.test(v.id)) throw bad();
  const key = new Date(v.k);
  if (Number.isNaN(key.getTime())) throw bad();
  return { key, id: v.id };
}

const name = (n: string | null) => n?.trim() || "Learner";

export async function listUsers(d: UserDirectoryDeps, actor: Actor, q: UserListQuery) {
  const now = d.now();
  const limit = Math.min(Math.max(1, q.limit), USER_LIST_MAX);
  const text = q.q?.trim();
  const filter: UserListFilter = { sort: q.sort, limit: limit + 1, now };
  if (text) {
    filter.namePrefix = likeEscape(text.toLowerCase());
    if (text.length >= EMAIL_SEARCH_MIN) filter.emailPrefix = likeEscape(text.toLowerCase());
  }
  if (q.track) filter.track = q.track;
  if (q.plan) filter.plan = q.plan;
  if (q.active === "never") filter.neverActive = true;
  else if (q.active) filter.activeSince = new Date(now.getTime() - ACTIVE_WINDOW_MS[q.active]);
  if (q.cursor) filter.after = decodeCursor(q.cursor);

  // Searching can reveal who has an account at an email prefix, so a search is on the record first (never its text).
  if (text) await d.audit.record({ actor, action: "users.search", after: { queryLength: text.length, track: q.track ?? null, plan: q.plan ?? null, active: q.active ?? null } });
  const rows = await d.store.list(filter);
  const page = rows.slice(0, limit);
  const last = page[page.length - 1];
  const minor = (r: UserListRecord) => isRestricted({ minorUntil: r.minorUntil, dateOfBirth: r.dateOfBirth }, now);
  // An under-18 account sorts as "never active" so neither the order nor the cursor can reveal when they were last on.
  const keyOf = (r: UserListRecord) => (q.sort === "last_active" && minor(r) ? new Date(0) : r.sortKey);
  return {
    items: page.map((r) => ({
      id: r.id,
      displayName: name(r.displayName),
      avatarKey: r.avatarKey,
      tracks: r.tracks,
      plan: r.plan,
      joinedAt: r.createdAt,
      lastActiveAt: minor(r) ? null : r.lastActiveAt,
      restricted: minor(r),
    })),
    nextCursor: rows.length > limit && last ? encodeCursor(keyOf(last), last.id) : null,
  };
}

async function visible(d: UserDirectoryDeps, userId: string): Promise<UserFacts> {
  const f = await d.store.facts(userId);
  if (!f) throw new DomainError("USER_NOT_FOUND");
  return f;
}

export async function userDetail(d: UserDirectoryDeps, actor: Actor, userId: string) {
  // The view is on the record before anything is loaded, even for an id that does not exist. A failed audit write
  // means nothing is read or shown.
  await d.audit.record({ actor, action: "users.view", target: `user:${userId}` });
  const f = await visible(d, userId);
  const now = d.now();

  const restricted = isRestricted(f, now);
  const [tracks, tickets] = await Promise.all([d.store.tracks(userId), d.store.tickets(userId)]);
  const readiness = restricted ? [] : await d.store.readiness(userId);
  const ready = new Map(readiness.map((r) => [r.examCode, r]));

  const profile = {
    id: f.id,
    displayName: name(f.displayName),
    avatarKey: f.avatarKey,
    joinedAt: f.createdAt,
    lastActiveAt: restricted ? null : f.lastActiveAt,
    plan: (f.pro ? "pro" : "free") as UserPlan,
    planEndsAt: f.pro ? f.proEndsAt : null,
    ageBand: ageBand(f.dateOfBirth, f.minorUntil, now),
    onboarding: (!f.hasProfile ? "profile_pending" : tracks.length === 0 ? "track_pending" : "complete") as "profile_pending" | "track_pending" | "complete",
    dailyGoalMinutes: f.dailyGoalMinutes,
    maskedEmail: maskEmail(f.email),
    isGuest: f.isGuest,
    restricted,
  };
  const trackRows = tracks.map((t) => {
    const r = ready.get(t.examCode);
    return {
      examCode: t.examCode,
      isMain: t.isMain,
      readiness: r && !restricted ? { day: r.day, label: r.label, coverage: r.coverage, memory: r.memory, examPerformance: r.examPerformance, speed: r.speed, litPct: r.litPct, steadyPct: r.steadyPct, goldPct: r.goldPct } : null,
    };
  });

  if (restricted) return { profile, tracks: trackRows, activity: null, squads: [], tickets };

  const since = new Date(now.getTime() - (STUDY_DAYS + 1) * DAY_MS);
  const sinceDay = istDay(new Date(now.getTime() - STREAK_WINDOW_DAYS * DAY_MS));
  const [sessions, totalSeconds, days, lamps, practice, mocks, events, squads] = await Promise.all([
    d.store.focusSince(userId, since),
    d.store.focusTotalSeconds(userId),
    d.store.activeDays(userId, sinceDay),
    d.store.lamps(userId),
    d.store.practice(userId),
    d.store.mocks(userId, 5),
    d.store.events(userId, TIMELINE_MAX),
    d.store.squads(userId),
  ]);
  const cutoff30 = istDay(new Date(now.getTime() - 29 * DAY_MS));
  const timeline = [...events]
    .sort((a, b) => b.at.getTime() - a.at.getTime())
    .slice(0, TIMELINE_MAX)
    .map((e) => ({ at: e.at, kind: e.kind, label: LABELS[e.kind](e.detail) }));
  return {
    profile,
    tracks: trackRows,
    activity: {
      studyDays: studyByDay(sessions, now),
      totalStudyMinutes: Math.round(totalSeconds / 60),
      lamps,
      practice: { ...practice, accuracyPct: practice.answered > 0 ? Math.round((practice.correct / practice.answered) * 100) : null },
      mocks: {
        taken: mocks.taken,
        recent: mocks.recent.map((m) => ({
          id: m.id,
          title: m.title,
          submittedAt: m.submittedAt,
          scorePct: m.scoreNum !== null && m.scoreDen ? Math.round((m.scoreNum / m.scoreDen) * 100) : null,
          correct: m.correct,
          wrong: m.wrong,
        })),
      },
      activeDays30: days.filter((x) => x >= cutoff30).length,
      currentStreak: currentStreak(days, now),
      timeline,
    },
    squads,
    tickets,
  };
}

export async function revealUserEmail(d: UserDirectoryDeps, actor: Actor, userId: string, reason: string) {
  const why = reason.trim();
  if (why.length < 5 || why.includes("@")) throw new DomainError("VALIDATION_FAILED", { field: "reason" });
  const f = await visible(d, userId);
  // The reason is written to the audit log; the email itself is not (the log never stores addresses).
  await d.audit.record({ actor, action: "users.reveal_email", target: `user:${userId}`, after: { reason: why } });
  return { email: f.email };
}
