/**
 * Public API of the `focus` module (Study Timer, BOLT-0134): server-timed focus sessions, subject stats, daily planner.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import * as svc from "./application/focus-service.js";
import { PrismaFocusStore } from "./infrastructure/prisma-focus-store.js";
import { randomBytes } from "node:crypto";
import * as rooms from "./application/rooms-service.js";
import * as feed from "./application/calendar-feed.js";
import { PrismaCalendarFeedStore, PrismaRoomStore } from "./infrastructure/prisma-rooms-store.js";
import * as apps from "./application/distracting-apps.js";
import { PrismaDistractingAppStore } from "./infrastructure/prisma-distracting-app-store.js";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/index.js";

export const FocusModule = { name: "focus" } as const;

export type { FocusStore, SessionRow, TaskRow } from "./application/focus-service.js";
export { istDay, istRange, MAX_SESSION_MINUTES } from "./application/focus-service.js";
export { rankBoard, type RankBoard, type RankEntry, type RankPerson } from "./application/rankings.js";

export interface FocusApi {
  start(userId: string, input: { subject: string; mode: "pomodoro" | "stopwatch"; plannedMinutes: number }): Promise<svc.SessionRow>;
  finish(userId: string, id: string, report: { focusSeconds: number; breakSeconds: number; interruptions: number; completed: boolean }): ReturnType<typeof svc.finish>;
  current(userId: string): Promise<svc.SessionRow | null>;
  stats(userId: string, unit: "day" | "week" | "month"): ReturnType<typeof svc.stats>;
  tasks(userId: string, day: string | null): Promise<svc.TaskRow[]>;
  addTask(userId: string, t: { day?: string | null; title: string; subject?: string | null; plannedMinutes?: number | null }): Promise<svc.TaskRow>;
  setTask(userId: string, id: string, patch: { done?: boolean; title?: string }): Promise<svc.TaskRow>;
  deleteTask(userId: string, id: string): Promise<{ deleted: boolean }>;
  setGoal(userId: string, minutes: number): Promise<{ dailyGoalMinutes: number }>;
  weeklyTotals(userIds: string[]): Promise<Map<string, number>>;
  /** Finished focus seconds per user in the current IST week or month (for rankings). */
  periodTotals(userIds: string[], period: "week" | "month"): ReturnType<typeof svc.periodTotals>;
  studyingNow(userIds: string[]): Promise<Map<string, { subject: string; startedAt: Date }>>;
}

export function createFocusModule(deps: ({ prisma: PrismaClient } | { store: svc.FocusStore }) & { now?: () => Date }): FocusApi {
  const d: svc.FocusDeps = { store: "store" in deps ? deps.store : new PrismaFocusStore(deps.prisma), now: deps.now ?? (() => new Date()) };
  return {
    start: (u, i) => svc.start(d, u, i),
    finish: (u, id, r) => svc.finish(d, u, id, r),
    current: (u) => svc.current(d, u),
    stats: (u, unit) => svc.stats(d, u, unit),
    tasks: (u, day) => svc.tasks(d, u, day),
    addTask: (u, t) => svc.addTask(d, u, t),
    setTask: (u, id, p) => svc.setTask(d, u, id, p),
    deleteTask: (u, id) => svc.deleteTask(d, u, id),
    setGoal: (u, m) => svc.setGoal(d, u, m),
    weeklyTotals: (ids) => svc.weeklyTotals(d, ids),
    periodTotals: (ids, p) => svc.periodTotals(d, ids, p),
    studyingNow: (ids) => svc.studyingNow(d, ids),
  };
}
export * from "./infrastructure/growth-reads.js";

// ------------------------------------------------------------------ Cam study rooms and calendar feed (ADR 0016)

export type { PeerRow, RoomModerationPort, RoomRow, RoomStore, SignalRow, SignalKind } from "./application/rooms-service.js";
export {
  PRESENCE_TIMEOUT_MS,
  ROOM_KIND,
  ROOM_MAX_MINUTES,
  ROOM_MAX_PEOPLE,
  ROOM_MIN_MINUTES,
  SIGNAL_KINDS,
  SIGNAL_MAX_BYTES,
  SIGNALS_PER_MINUTE,
} from "./application/rooms-service.js";
export type { CalendarFeedStore, FeedTask } from "./application/calendar-feed.js";
export { buildFeedIcs, feedRange, FEED_DAYS, hashFeedToken, icsEscape } from "./application/calendar-feed.js";

type CreateRoom = Parameters<typeof rooms.create>[2];

export interface RoomsApi {
  /** `minor`: under-18 accounts are refused (defence in depth; the platform guard refuses first). */
  create(userId: string, input: CreateRoom, opts?: { minor?: boolean }): Promise<rooms.RoomRow>;
  join(userId: string, by: { roomId?: string; inviteCode?: string }, opts?: { minor?: boolean }): Promise<rooms.RoomRow>;
  leave(userId: string, roomId: string): Promise<{ left: boolean }>;
  list(userId: string): ReturnType<typeof rooms.list>;
  state(userId: string, roomId: string): ReturnType<typeof rooms.state>;
  sendSignal(userId: string, roomId: string, s: { toUserId: string; kind: string; payload: string }): Promise<{ id: string }>;
  signals(userId: string, roomId: string, after: Date | null): Promise<rooms.SignalRow[]>;
  close(userId: string, roomId: string): Promise<{ closed: boolean }>;
  removePeer(userId: string, roomId: string, peerId: string): Promise<{ removed: boolean }>;
  report(userId: string, roomId: string, reason: string, note: string | null): Promise<{ reported: boolean; caseId: string }>;
  deskClose(roomId: string): Promise<{ closed: boolean }>;
}

export function createRoomsModule(
  deps: ({ prisma: PrismaClient } | { store: rooms.RoomStore }) & Omit<rooms.RoomDeps, "store" | "now" | "inviteCode"> & { now?: () => Date; inviteCode?: () => string },
): RoomsApi {
  const d: rooms.RoomDeps = {
    store: "store" in deps ? deps.store : new PrismaRoomStore(deps.prisma),
    squads: deps.squads,
    moderation: deps.moderation,
    names: deps.names,
    now: deps.now ?? (() => new Date()),
    inviteCode: deps.inviteCode ?? (() => newRoomCode()),
  };
  return {
    create: (u, i, o) => rooms.create(d, u, i, o),
    join: (u, b, o) => rooms.join(d, u, b, o),
    leave: (u, r) => rooms.leave(d, u, r),
    list: (u) => rooms.list(d, u),
    state: (u, r) => rooms.state(d, u, r),
    sendSignal: (u, r, s) => rooms.sendSignal(d, u, r, s),
    signals: (u, r, a) => rooms.signals(d, u, r, a),
    close: (u, r) => rooms.close(d, u, r),
    removePeer: (u, r, p) => rooms.removePeer(d, u, r, p),
    report: (u, r, re, n) => rooms.report(d, u, r, re, n),
    deskClose: (r) => rooms.deskClose(d, r),
  };
}

/** 8 characters without look-alikes (no 0/O, 1/I/L), from a secure random source. */
export function newRoomCode(): string {
  const a = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
  return [...randomBytes(8)].map((b) => a[b % a.length]).join("");
}

export interface CalendarFeedApi {
  /** Makes a new secret link token (shown once) and replaces any old one. */
  issue(userId: string): Promise<{ token: string }>;
  status(userId: string): Promise<{ active: boolean; createdAt: Date | null }>;
  revoke(userId: string): Promise<{ revoked: boolean }>;
  /** The user a token belongs to, or CALENDAR_FEED_NOT_FOUND. */
  resolve(token: string): Promise<string>;
  /** Open planner tasks for the feed window. */
  tasks(userId: string): Promise<feed.FeedTask[]>;
}

export function createCalendarFeedModule(
  deps: ({ prisma: PrismaClient } | { store: feed.CalendarFeedStore }) & { now?: () => Date; random?: (n: number) => Buffer },
): CalendarFeedApi {
  const d: feed.CalendarFeedDeps = {
    store: "store" in deps ? deps.store : new PrismaCalendarFeedStore(deps.prisma),
    now: deps.now ?? (() => new Date()),
    random: deps.random ?? ((n) => randomBytes(n)),
  };
  return {
    issue: (u) => feed.issue(d, u),
    status: (u) => feed.status(d, u),
    revoke: (u) => feed.revoke(d, u),
    resolve: (t) => feed.resolve(d, t),
    tasks: (u) => {
      const r = feed.feedRange(d.now());
      return d.store.tasksBetween(u, r.from, r.to);
    },
  };
}

// ------------------------------------------------------------------ Distracting apps list (CLAUDE.md 10a, item 10)

export type { DistractingAppRow, DistractingAppStore, DistractingCategory } from "./application/distracting-apps.js";
export { DISTRACTING_CATEGORIES, ESSENTIAL_PACKAGES, isEssentialPackage } from "./application/distracting-apps.js";

export interface DistractingAppsApi {
  /** Active entries for the app, and when the list last changed. */
  list(): ReturnType<typeof apps.publicList>;
  /** Every entry, hidden ones too (Desk). */
  deskList(): Promise<apps.DistractingAppRow[]>;
  save(actor: Actor, input: Parameters<typeof apps.save>[2]): Promise<apps.DistractingAppRow>;
  remove(actor: Actor, packageName: string): Promise<{ removed: boolean }>;
}

export function createDistractingAppsModule(
  deps: ({ prisma: PrismaClient } | { store: apps.DistractingAppStore }) & { audit: AuditApi },
): DistractingAppsApi {
  const d: apps.DistractingAppDeps = {
    store: "store" in deps ? deps.store : new PrismaDistractingAppStore(deps.prisma),
    audit: deps.audit,
  };
  return {
    list: () => apps.publicList(d),
    deskList: () => apps.deskList(d),
    save: (a, i) => apps.save(d, a, i),
    remove: (a, p) => apps.remove(d, a, p),
  };
}
