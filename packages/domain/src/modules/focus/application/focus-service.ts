/**
 * Study Timer (BOLT-0134). The server keeps each session's start time, so reported focus time can never exceed the
 * real time that passed. Stats are per subject by day, week or month, in India time. The planner is a list of tasks
 * per day. Nothing here gives Sparks, Points or anything worth money; missing a day resets nothing.
 */
import { DomainError } from "../../../shared/index.js";

export const MAX_SESSION_MINUTES = 900;
const IST = 5.5 * 3600 * 1000;

export interface SessionRow {
  id: string;
  userId: string;
  subject: string;
  mode: string;
  plannedMinutes: number;
  startedAt: Date;
  endedAt: Date | null;
  focusSeconds: number;
  breakSeconds: number;
  interruptions: number;
  status: string;
}

export interface TaskRow {
  id: string;
  day: string;
  title: string;
  subject: string | null;
  plannedMinutes: number | null;
  done: boolean;
  doneAt: Date | null;
  createdAt: Date;
}

export interface FocusStore {
  running(userId: string): Promise<SessionRow | null>;
  start(s: { userId: string; subject: string; mode: string; plannedMinutes: number; at: Date }): Promise<SessionRow>;
  /** Closes a running session. False if it was not running. */
  finish(id: string, r: { status: "done" | "abandoned"; endedAt: Date; focusSeconds: number; breakSeconds: number; interruptions: number }): Promise<boolean>;
  get(id: string): Promise<SessionRow | null>;
  sessions(userId: string, from: Date, to: Date): Promise<SessionRow[]>;
  /** Total focus seconds per user in a period (finished sessions). */
  totals(userIds: string[], from: Date, to: Date): Promise<Map<string, number>>;
  runningFor(userIds: string[]): Promise<Map<string, { subject: string; startedAt: Date }>>;
  tasks(userId: string, day: string): Promise<TaskRow[]>;
  addTask(userId: string, t: { day: string; title: string; subject: string | null; plannedMinutes: number | null }, at: Date): Promise<TaskRow>;
  setTask(userId: string, id: string, patch: { done?: boolean; title?: string }, at: Date): Promise<TaskRow | null>;
  deleteTask(userId: string, id: string): Promise<boolean>;
  goal(userId: string): Promise<number>;
  setGoal(userId: string, minutes: number): Promise<void>;
}

export interface FocusDeps {
  store: FocusStore;
  now: () => Date;
}

/** YYYY-MM-DD in India time. */
export function istDay(t: Date): string {
  return new Date(t.getTime() + IST).toISOString().slice(0, 10);
}

/** Start (UTC instant) of the IST day, week (Monday) or month containing `t`, and of the next one. */
export function istRange(t: Date, unit: "day" | "week" | "month"): { from: Date; to: Date } {
  const l = new Date(t.getTime() + IST);
  let y = l.getUTCFullYear();
  let m = l.getUTCMonth();
  let d = l.getUTCDate();
  if (unit === "week") d -= (l.getUTCDay() + 6) % 7;
  if (unit === "month") d = 1;
  const from = new Date(Date.UTC(y, m, d) - IST);
  if (unit === "day") return { from, to: new Date(from.getTime() + 24 * 3600 * 1000) };
  if (unit === "week") return { from, to: new Date(from.getTime() + 7 * 24 * 3600 * 1000) };
  m += 1;
  if (m === 12) {
    m = 0;
    y += 1;
  }
  return { from, to: new Date(Date.UTC(y, m, 1) - IST) };
}

function cleanSubject(s: string) {
  const v = s.trim().replace(/\s+/g, " ");
  if (v.length < 2 || v.length > 40) throw new DomainError("VALIDATION_FAILED", { field: "subject" });
  return v;
}

/** Starting while one is running closes the old one at its real elapsed time (capped at the plan). */
export async function start(d: FocusDeps, userId: string, input: { subject: string; mode: "pomodoro" | "stopwatch"; plannedMinutes: number }) {
  const subject = cleanSubject(input.subject);
  const planned = Math.round(input.plannedMinutes);
  if (planned < 5 || planned > MAX_SESSION_MINUTES) throw new DomainError("VALIDATION_FAILED", { field: "plannedMinutes" });
  const now = d.now();
  const old = await d.store.running(userId);
  if (old) {
    const elapsed = Math.floor((now.getTime() - old.startedAt.getTime()) / 1000);
    await d.store.finish(old.id, {
      status: "abandoned",
      endedAt: now,
      focusSeconds: Math.min(elapsed, old.plannedMinutes * 60),
      breakSeconds: 0,
      interruptions: old.interruptions,
    });
  }
  return d.store.start({ userId, subject, mode: input.mode, plannedMinutes: planned, at: now });
}

/** Finish: focus time is what the phone reports, never more than real elapsed time or the 4-hour cap. */
export async function finish(
  d: FocusDeps,
  userId: string,
  id: string,
  report: { focusSeconds: number; breakSeconds: number; interruptions: number; completed: boolean },
) {
  const s = await d.store.get(id);
  if (!s || s.userId !== userId) throw new DomainError("NOT_FOUND");
  if (s.status !== "running") throw new DomainError("FOCUS_NOT_RUNNING");
  const now = d.now();
  const elapsed = Math.max(0, Math.floor((now.getTime() - s.startedAt.getTime()) / 1000));
  const focus = Math.max(0, Math.min(Math.floor(report.focusSeconds), elapsed, MAX_SESSION_MINUTES * 60));
  const brk = Math.max(0, Math.min(Math.floor(report.breakSeconds), elapsed - focus));
  const ok = await d.store.finish(id, {
    status: report.completed ? "done" : "abandoned",
    endedAt: now,
    focusSeconds: focus,
    breakSeconds: brk,
    interruptions: Math.max(0, Math.min(Math.floor(report.interruptions), 999)),
  });
  if (!ok) throw new DomainError("FOCUS_NOT_RUNNING");
  return { ...s, status: report.completed ? "done" : "abandoned", endedAt: now, focusSeconds: focus, breakSeconds: brk };
}

export function current(d: FocusDeps, userId: string) {
  return d.store.running(userId);
}

/** Stats for the day, week or month containing `at`: totals, per subject, per day, breaks and the goal. */
export async function stats(d: FocusDeps, userId: string, unit: "day" | "week" | "month") {
  const now = d.now();
  const { from, to } = istRange(now, unit);
  const rows = (await d.store.sessions(userId, from, to)).filter((s) => s.status !== "running");
  const bySubject = new Map<string, number>();
  const byDay = new Map<string, number>();
  /** Focus seconds by the IST hour each session started (0-23), for "best time of day". */
  const hours: number[] = Array.from({ length: 24 }, () => 0);
  let focus = 0;
  let breaks = 0;
  for (const s of rows) {
    focus += s.focusSeconds;
    breaks += s.breakSeconds;
    bySubject.set(s.subject, (bySubject.get(s.subject) ?? 0) + s.focusSeconds);
    const day = istDay(s.startedAt);
    byDay.set(day, (byDay.get(day) ?? 0) + s.focusSeconds);
    const h = new Date(s.startedAt.getTime() + IST).getUTCHours();
    hours[h] = (hours[h] ?? 0) + s.focusSeconds;
  }
  const days: { day: string; focusSeconds: number }[] = [];
  for (let t = from.getTime(); t < to.getTime(); t += 24 * 3600 * 1000) {
    const day = istDay(new Date(t));
    days.push({ day, focusSeconds: byDay.get(day) ?? 0 });
  }
  const today = istDay(now);
  const goalMinutes = await d.store.goal(userId);
  return {
    unit,
    from,
    to,
    focusSeconds: focus,
    breakSeconds: breaks,
    sessions: rows.length,
    completed: rows.filter((s) => s.status === "done").length,
    subjects: [...bySubject].map(([subject, seconds]) => ({ subject, focusSeconds: seconds })).sort((a, b) => b.focusSeconds - a.focusSeconds),
    days,
    hours,
    todaySeconds: unit === "day" ? focus : (byDay.get(today) ?? 0),
    goalMinutes,
  };
}

export function tasks(d: FocusDeps, userId: string, day: string | null) {
  return d.store.tasks(userId, day ?? istDay(d.now()));
}

export async function addTask(d: FocusDeps, userId: string, t: { day?: string | null; title: string; subject?: string | null; plannedMinutes?: number | null }) {
  const title = t.title.trim();
  if (title.length < 2 || title.length > 120) throw new DomainError("VALIDATION_FAILED", { field: "title" });
  const day = t.day ?? istDay(d.now());
  if (!/^\d{4}-\d{2}-\d{2}$/.test(day)) throw new DomainError("VALIDATION_FAILED", { field: "day" });
  const existing = await d.store.tasks(userId, day);
  if (existing.length >= 30) throw new DomainError("VALIDATION_FAILED", { field: "tasks" });
  return d.store.addTask(userId, { day, title, subject: t.subject?.trim() || null, plannedMinutes: t.plannedMinutes ?? null }, d.now());
}

export async function setTask(d: FocusDeps, userId: string, id: string, patch: { done?: boolean; title?: string }) {
  if (patch.title !== undefined && (patch.title.trim().length < 2 || patch.title.trim().length > 120)) {
    throw new DomainError("VALIDATION_FAILED", { field: "title" });
  }
  const r = await d.store.setTask(userId, id, { ...patch, ...(patch.title ? { title: patch.title.trim() } : {}) }, d.now());
  if (!r) throw new DomainError("NOT_FOUND");
  return r;
}

export async function deleteTask(d: FocusDeps, userId: string, id: string) {
  if (!(await d.store.deleteTask(userId, id))) throw new DomainError("NOT_FOUND");
  return { deleted: true };
}

export async function setGoal(d: FocusDeps, userId: string, minutes: number) {
  const m = Math.round(minutes);
  if (m < 15 || m > 900) throw new DomainError("VALIDATION_FAILED", { field: "dailyGoalMinutes" });
  await d.store.setGoal(userId, m);
  return { dailyGoalMinutes: m };
}

/** Weekly focus seconds for these users (for squad rankings). */
export function weeklyTotals(d: FocusDeps, userIds: string[]) {
  const { from, to } = istRange(d.now(), "week");
  return d.store.totals(userIds, from, to);
}

/** Focus seconds per user in the current IST week or month, with the period bounds. */
export async function periodTotals(d: FocusDeps, userIds: string[], period: "week" | "month") {
  const { from, to } = istRange(d.now(), period);
  return { from, to, totals: await d.store.totals(userIds, from, to) };
}

/** Who among these users is in a focus session right now. Sessions older than the cap are not counted. */
export async function studyingNow(d: FocusDeps, userIds: string[]) {
  const rows = await d.store.runningFor(userIds);
  const now = d.now().getTime();
  for (const [u, r] of rows) if (now - r.startedAt.getTime() > MAX_SESSION_MINUTES * 60 * 1000) rows.delete(u);
  return rows;
}
