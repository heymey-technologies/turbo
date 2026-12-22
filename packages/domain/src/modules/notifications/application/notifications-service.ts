import type { AlertSettings, RegisterPushTokenBody, z } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import type { SettingsPort } from "../../../shared/settings.js";
import { istDayKey, type Clock } from "../../../shared/clock.js";
import {
  pushTokenMoveAllowed,
  clampDailyLimit,
  decideSend,
  FEW_A_WEEK,
  defaultPrefs,
  inQuietHours,
  istMinuteOfDay,
  type AlertCategory,
  type AlertPrefs,
  type SendStatus,
} from "../domain/policy.js";
import type {
  SendLogRow,
  AlertPreferenceRepository,
  OffersConsentReader,
  PushSender,
  PushTokenRepository,
  SendDispatcher,
  NoticeRepository,
  NoticeRow,
  SendLogRepository,
} from "./ports.js";

export type AlertSettingsDto = z.infer<typeof AlertSettings>;

export interface NotificationsDeps {
  tokens: PushTokenRepository;
  prefs: AlertPreferenceRepository;
  sendLog: SendLogRepository;
  notices?: NoticeRepository;
  consent: OffersConsentReader;
  clock: Clock;
  sender?: PushSender;
  dispatcher?: SendDispatcher;
  settings?: SettingsPort;
}

// ------------------------------------------------------------------ tokens (S16, invariant 7)

export async function registerToken(d: NotificationsDeps, userId: string, body: z.infer<typeof RegisterPushTokenBody>, sessionDeviceId?: string) {
  const at = d.clock.now();
  const res = await d.tokens.upsert({ userId, deviceId: body.deviceId, platform: body.platform, token: body.token, at }, (owner) =>
    pushTokenMoveAllowed(owner, { userId, deviceId: body.deviceId, sessionDeviceId }),
  );
  if (res === "refused") throw new DomainError("FORBIDDEN"); // SEC-P2-L1
  return { deviceId: body.deviceId, registeredAt: at.toISOString() };
}

export async function deleteToken(d: NotificationsDeps, userId: string, deviceId: string) {
  await d.tokens.remove(userId, deviceId); // idempotent: removing twice is ok
  return { ok: true as const };
}

// ------------------------------------------------------------------ settings (§17.1 step 11, §19.8 Q78)

function toDto(p: AlertPrefs): AlertSettingsDto {
  return {
    studyReminders: p.studyReminders,
    examAlerts: p.examAlerts,
    offers: p.offers,
    socialAlerts: p.socialAlerts,
    quietHours: { enabled: p.quietEnabled, startMinute: p.quietStartMinute, endMinute: p.quietEndMinute },
    morningAlertMinute: p.morningAlertMinute,
    dailyLimit: clampDailyLimit(p.dailyLimit),
    nudgeFrequency: p.nudgeFrequency,
  };
}

export async function getSettings(d: NotificationsDeps, userId: string): Promise<AlertSettingsDto> {
  return toDto((await d.prefs.get(userId)) ?? defaultPrefs());
}

export async function putSettings(d: NotificationsDeps, userId: string, body: AlertSettingsDto): Promise<AlertSettingsDto> {
  // Invariant 8: offers on only with the offers consent.
  if (body.offers && !(await d.consent.offersGranted(userId))) throw new DomainError("CONSENT_REQUIRED", { purpose: "offers_email" });
  const prefs: AlertPrefs = {
    studyReminders: body.studyReminders,
    examAlerts: body.examAlerts,
    offers: body.offers,
    socialAlerts: body.socialAlerts,
    quietEnabled: body.quietHours.enabled,
    quietStartMinute: body.quietHours.startMinute,
    quietEndMinute: body.quietHours.endMinute,
    morningAlertMinute: body.morningAlertMinute,
    dailyLimit: clampDailyLimit(body.dailyLimit),
    nudgeFrequency: body.nudgeFrequency ?? ((await d.prefs.get(userId))?.nudgeFrequency ?? "daily"), // older apps do not send it
  };
  await d.prefs.put(userId, prefs);
  return toDto(prefs);
}

// ------------------------------------------------------------------ sending (worker)

export interface EnqueueInput {
  userId: string;
  category: AlertCategory;
  templateKey: string;
  /** Same logical alert -> same key -> decided once (invariant 6). */
  dedupeKey: string;
  hasActiveExamHallAttempt?: boolean;
}

export async function enqueue(d: NotificationsDeps, input: EnqueueInput): Promise<{ id: string; status: SendStatus; created: boolean }> {
  const at = d.clock.now();
  const prefs = (await d.prefs.get(input.userId)) ?? defaultPrefs();
  const offersConsent = input.category === "offer" ? await d.consent.offersGranted(input.userId) : false;
  const { row, created } = await d.sendLog.record(
    { userId: input.userId, category: input.category, templateKey: input.templateKey, dedupeKey: input.dedupeKey, istDay: istDayKey(at) },
    (nonExamCountedToday) =>
      decideSend({ category: input.category, at, prefs, nonExamCountedToday, hasActiveExamHallAttempt: input.hasActiveExamHallAttempt ?? false, offersConsent }),
  );
  if (created && row.status === "queued") {
    // No queue worker on serverless (r23): with a live sender and no dispatcher, push right away.
    if (d.dispatcher) await d.dispatcher.dispatch(row.id);
    else if (d.sender) return { id: row.id, status: await pushRow(d, d.sender, row, null), created };
  }
  return { id: row.id, status: row.status, created };
}

/**
 * Job `study-reminders` (every 10 minutes): the daily reminder for everyone whose chosen morning time falls in this
 * 10-minute IST window. Goes through enqueue, so opt-outs, quiet hours and the daily budget all apply. One reminder per
 * user per IST day (dedupe key), so a repeat call or a changed setting never sends twice.
 */
export async function sendStudyReminders(d: NotificationsDeps, opts: { maxUsers: number }) {
  const now = d.clock.now();
  const fromMinute = Math.floor(istMinuteOfDay(now) / 10) * 10;
  const window = { fromMinute, toMinute: fromMinute + 9, defaultMinute: defaultPrefs().morningAlertMinute };
  const day = istDayKey(now);
  const counts: Record<string, number> = {};
  let users = 0;
  let after: string | null = null;
  for (;;) {
    const room = opts.maxUsers - users;
    if (room <= 0) return { users, outcomes: counts, done: false };
    const page = Math.min(100, room);
    const ids = await d.prefs.usersDueForMorning(window, after, page);
    for (const userId of ids) {
      users++;
      const r = await enqueue(d, { userId, category: "study", templateKey: "study.reminder", dedupeKey: `study-reminder:${day}:${userId}` });
      const key = r.created ? r.status : "existing";
      counts[key] = (counts[key] ?? 0) + 1;
    }
    if (ids.length < page) return { users, outcomes: counts, done: true };
    after = ids[ids.length - 1] ?? null;
  }
}

/** `push.send` job: deliver a queued row to every active device. Safe to retry. */
export async function send(d: NotificationsDeps, sendLogId: string): Promise<SendStatus | "skipped"> {
  if (!d.sender) throw new Error("notifications.send needs a PushSender");
  const row = await d.sendLog.get(sendLogId);
  if (!row || row.status !== "queued") return "skipped";
  return pushRow(d, d.sender, row, null);
}

async function pushRow(d: NotificationsDeps, sender: PushSender, row: SendLogRow, noticeId: string | null): Promise<SendStatus> {
  const devices = await d.tokens.activeForUser(row.userId);
  let delivered = 0;
  for (const dev of devices) {
    const r = await sender.send({
      sendLogId: row.id,
      deviceId: dev.deviceId,
      platform: dev.platform,
      token: dev.token,
      templateKey: row.templateKey,
      title: row.title ?? null,
      body: row.body ?? null,
      route: row.route ?? null,
      noticeId,
    });
    if (r === "sent") delivered++;
    else if (r === "invalid_token") await d.tokens.revokeToken(dev.token, d.clock.now()); // FCM 404: token is dead
  }
  const to: SendStatus = delivered > 0 ? "sent" : "failed";
  await d.sendLog.transition(row.id, "queued", to, to === "sent" ? d.clock.now() : undefined);
  return to;
}

// ------------------------------------------------------------------ planned nudges (r23)

export interface NudgeInput {
  userId: string;
  /** One planned nudge per learner per IST day: nudge:<day>:<user>. */
  dedupeKey: string;
  nudge: { templateKey: string; category: "study" | "exam" | "social"; title: string; body: string; route: string };
}

/** Setting: non-exam alerts already sent today at which the day's planned nudge is held back (push only; inbox still). */
export const NUDGE_CAP_SETTING = { key: "notify.daily_cap", fallback: 1 } as const;
const WEEK_MS = 7 * 86_400_000;

/**
 * Deliver a planned nudge: one inbox row and, when settings, quiet hours and the day's cap allow, a push right away.
 * Frequency "off" or "a few a week" already used up: nothing at all. Decided once per dedupeKey. Returns the outcome.
 */
export async function deliverNudge(d: NotificationsDeps, a: NudgeInput): Promise<string> {
  const at = d.clock.now();
  const prefs = (await d.prefs.get(a.userId)) ?? defaultPrefs();
  let held: SendStatus | null = null;
  if (prefs.nudgeFrequency === "off") held = "dropped_opted_out";
  else if (prefs.nudgeFrequency === "few_week" && ((await d.sendLog.countPlannedSince?.(a.userId, new Date(at.getTime() - WEEK_MS))) ?? 0) >= FEW_A_WEEK) held = "dropped_frequency";
  const cap = await (d.settings?.int(NUDGE_CAP_SETTING.key, NUDGE_CAP_SETTING.fallback) ?? NUDGE_CAP_SETTING.fallback);
  const n = a.nudge;
  const { row, created } = await d.sendLog.record(
    { userId: a.userId, category: n.category, templateKey: n.templateKey, dedupeKey: a.dedupeKey, istDay: istDayKey(at), title: n.title, body: n.body, route: n.route },
    (counted) => held ?? decideSend({ category: n.category, at, prefs, nonExamCountedToday: counted, hasActiveExamHallAttempt: false, offersConsent: false, planned: { cap } }),
  );
  if (!created) return "existing";
  if (held) return row.status;
  await inbox(d).create({ userId: a.userId, kind: "nudge", actorId: null, title: n.title, body: n.body, route: n.route, dedupeKey: a.dedupeKey, createdAt: at });
  if (row.status !== "queued") return row.status;
  if (!d.sender) {
    await d.dispatcher?.dispatch(row.id);
    return row.status;
  }
  const notice = (await d.notices?.byDedupeKey?.(a.dedupeKey)) ?? null;
  return pushRow(d, d.sender, { ...row, title: n.title, body: n.body, route: n.route }, notice?.id ?? null);
}

/** The learner tapped a notification or its inbox row: mark it read and count the open (once). */
export async function openNotice(d: NotificationsDeps, userId: string, noticeId: string) {
  const row = (await inbox(d).markOneRead?.(userId, noticeId, d.clock.now())) ?? null;
  if (!row) return { opened: false, route: null };
  await d.sendLog.markOpened?.(userId, row.dedupeKey, d.clock.now());
  return { opened: true, route: row.route ?? null };
}

/** `notifications.release-held` (every 15 min): Exam Alerts held in quiet hours go out once quiet hours end. */
export async function releaseHeld(d: NotificationsDeps, limit = 500): Promise<number> {
  const minute = istMinuteOfDay(d.clock.now());
  let released = 0;
  for (const row of await d.sendLog.listHeld(limit)) {
    const prefs = (await d.prefs.get(row.userId)) ?? defaultPrefs();
    if (inQuietHours(minute, prefs)) continue;
    if (await d.sendLog.transition(row.id, "held_quiet", "queued")) {
      await d.dispatcher?.dispatch(row.id);
      released++;
    }
  }
  return released;
}

/** Account erasure: no token survives (invariant 7). */
export async function forgetUser(d: NotificationsDeps, userId: string): Promise<number> {
  return (await d.tokens.removeAllForUser(userId)) + ((await d.notices?.forgetUser(userId)) ?? 0) + ((await d.sendLog.forgetUser?.(userId)) ?? 0);
}

// ------------------------------------------------------------------ in-app inbox (r22)

const NAME_MAX = 40;

export interface NoticeItem {
  id: string;
  kind: string;
  actorId: string | null;
  title: string;
  body: string;
  createdAt: string;
  read: boolean;
  route: string | null;
  /** How many people this row stands for ("Asha and 4 others liked your post"). 1 for a single event. */
  count: number;
}

function inbox(d: NotificationsDeps): NoticeRepository {
  if (!d.notices) throw new Error("notifications: the inbox needs a NoticeRepository");
  return d.notices;
}

const encodeNoticeCursor = (r: Pick<NoticeRow, "createdAt" | "id">) => Buffer.from(`${r.createdAt.toISOString()}|${r.id}`).toString("base64url");

function decodeNoticeCursor(c: string | null | undefined): { at: Date; id: string } | null {
  if (!c) return null;
  const [at, id] = Buffer.from(c, "base64url").toString("utf8").split("|");
  const date = new Date(at ?? "");
  if (!id || Number.isNaN(date.getTime())) throw new DomainError("VALIDATION_FAILED", { field: "cursor" });
  return { at: date, id };
}

/** Kinds an app from before r23 can read. Newer apps ask for all kinds. */
export const LEGACY_NOTICE_KINDS = ["new_follower"] as const;

export async function notices(d: NotificationsDeps, userId: string, q: { cursor?: string | null | undefined; limit: number; all?: boolean | undefined }) {
  const repo = inbox(d);
  const before = decodeNoticeCursor(q.cursor);
  const kinds = q.all ? undefined : LEGACY_NOTICE_KINDS;
  const rows = await repo.page(userId, before, q.limit + 1, kinds);
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  const items = collapse(page);
  return { items, nextCursor: rows.length > q.limit && last ? encodeNoticeCursor(last) : null, unread: await repo.unread(userId, kinds) };
}

const PLURAL_BODY: Record<string, string> = {
  post_reaction: "reacted to your post",
  post_repost: "reposted your post",
  post_comment: "commented on your post",
};

/**
 * Likes, reposts and comments on the same post collapse into one row: the newest person's name, "and N others", the
 * newest time, read only when every one of them is read. Everything else stays one row per event.
 */
export function collapse(rows: readonly NoticeRow[]): NoticeItem[] {
  const out: NoticeItem[] = [];
  const groups = new Map<string, NoticeItem>();
  for (const r of rows) {
    const base: NoticeItem = { id: r.id, kind: r.kind, actorId: r.actorId, title: r.title, body: r.body, createdAt: r.createdAt.toISOString(), read: r.readAt !== null, route: r.route ?? null, count: 1 };
    const verb = PLURAL_BODY[r.kind];
    if (!verb || !r.route) {
      out.push(base);
      continue;
    }
    const key = `${r.kind}|${r.route}`;
    const g = groups.get(key);
    if (!g) {
      groups.set(key, base);
      out.push(base);
      continue;
    }
    g.count += 1;
    g.read = g.read && base.read;
    g.body = `${g.title} and ${g.count - 1} ${g.count === 2 ? "other" : "others"} ${verb}`;
  }
  return out;
}

export const unreadNotices = (d: NotificationsDeps, userId: string) => inbox(d).unread(userId);

export async function markNoticesRead(d: NotificationsDeps, userId: string) {
  return { marked: await inbox(d).markRead(userId, d.clock.now()) };
}

/**
 * Someone asked to follow a private account (r29): one inbox row for the owner that opens the requests screen. No push:
 * the owner sees it in Alerts, and a request is not worth waking a phone. One row per pair.
 */
export async function notifyFollowRequest(d: NotificationsDeps, a: { requesterId: string; ownerId: string; requesterName: string }) {
  const name = a.requesterName.trim().slice(0, NAME_MAX) || "A learner";
  const created = await inbox(d).create({
    userId: a.ownerId,
    kind: "follow_request",
    actorId: a.requesterId,
    title: "Follow request",
    body: `${name} asked to follow you.`,
    route: "/follow-requests",
    dedupeKey: `follow_request:${a.requesterId}:${a.ownerId}`,
    createdAt: d.clock.now(),
  });
  return { notice: !!created };
}

const POST_BODY = { reaction: "reacted to your post.", comment: "commented on your post.", repost: "reposted your post." } as const;

/**
 * Someone reacted to, commented on or reposted a post: one inbox row for the author, no push (the inbox collapses many
 * of them into one line). `ref` is the actor for reactions and reposts and the comment id for comments, so replays
 * and react, unreact, react again tell the author once.
 */
export async function notifyPostActivity(d: NotificationsDeps, a: { kind: "reaction" | "comment" | "repost"; actorId: string; ownerId: string; postId: string; ref: string; actorName: string }) {
  const name = a.actorName.trim().slice(0, NAME_MAX) || "A learner";
  const kind = `post_${a.kind}`;
  const created = await inbox(d).create({
    userId: a.ownerId,
    kind,
    actorId: a.actorId,
    title: name,
    body: `${name} ${POST_BODY[a.kind]}`,
    route: `/post/${a.postId}`,
    dedupeKey: `${kind}:${a.postId}:${a.ref}`,
    createdAt: d.clock.now(),
  });
  return { notice: !!created };
}

/**
 * Someone answered my comment (`reply`) or @mentioned me in a comment (`mention`): one inbox row, no push. The row carries
 * a short snippet of the comment and opens the thread at that comment. One row per person per comment.
 */
export async function notifyCommentActivity(
  d: NotificationsDeps,
  a: { kind: "reply" | "mention"; actorId: string; recipientId: string; postId: string; commentId: string; snippet: string; actorName: string },
) {
  if (a.actorId === a.recipientId) return { notice: false };
  const name = a.actorName.trim().slice(0, NAME_MAX) || "A learner";
  const snippet = a.snippet.replace(/\s+/g, " ").trim().slice(0, 80);
  const kind = a.kind === "reply" ? "comment_reply" : "comment_mention";
  const verb = a.kind === "reply" ? "replied to your comment" : "mentioned you in a comment";
  const created = await inbox(d).create({
    userId: a.recipientId,
    kind,
    actorId: a.actorId,
    title: name,
    body: snippet ? `${name} ${verb}: ${snippet}` : `${name} ${verb}.`,
    route: `/post/${a.postId}?comment=${a.commentId}`,
    dedupeKey: `${kind}:${a.commentId}:${a.recipientId}`,
    createdAt: d.clock.now(),
  });
  return { notice: !!created };
}

/** Someone asked to join a private group: one inbox row for each captain or admin. Display name only. */
export async function notifySquadJoinRequest(d: NotificationsDeps, a: { requesterId: string; adminIds: string[]; squadId: string; squadName: string; requesterName: string; at: Date }) {
  const name = a.requesterName.trim().slice(0, NAME_MAX) || "A learner";
  const squad = a.squadName.trim().slice(0, NAME_MAX);
  let sent = 0;
  for (const adminId of a.adminIds) {
    if (adminId === a.requesterId) continue;
    const ok = await inbox(d).create({
      userId: adminId,
      kind: "squad_join_request",
      actorId: a.requesterId,
      title: "Request to join",
      body: `${name} asked to join ${squad}.`,
      route: `/squad/${a.squadId}/requests`,
      dedupeKey: `squad_join_request:${a.squadId}:${a.requesterId}:${a.at.getTime()}`,
      createdAt: d.clock.now(),
    });
    if (ok) sent += 1;
  }
  return { notices: sent };
}

/** The group answered: tell the person who asked. Inbox only. */
export async function notifySquadJoinDecision(d: NotificationsDeps, a: { requesterId: string; deciderId: string; squadId: string; squadName: string; accepted: boolean }) {
  const squad = a.squadName.trim().slice(0, NAME_MAX);
  const created = await inbox(d).create({
    userId: a.requesterId,
    kind: a.accepted ? "squad_join_accepted" : "squad_join_declined",
    actorId: null,
    title: a.accepted ? "Request accepted" : "Request not accepted",
    body: a.accepted ? `You are now in ${squad}.` : `${squad} did not accept your request.`,
    route: a.accepted ? `/squad/${a.squadId}` : null,
    dedupeKey: `squad_join_decision:${a.squadId}:${a.requesterId}:${d.clock.now().getTime()}`,
    createdAt: d.clock.now(),
  });
  return { notice: !!created };
}

/** The owner of a private account accepted: tell the person who asked. Inbox only, once per pair. */
export async function notifyFollowAccepted(d: NotificationsDeps, a: { ownerId: string; requesterId: string; ownerName: string }) {
  const name = a.ownerName.trim().slice(0, NAME_MAX) || "A learner";
  const created = await inbox(d).create({
    userId: a.requesterId,
    kind: "follow_accepted",
    actorId: a.ownerId,
    title: "Follow request accepted",
    body: `${name} accepted your follow request.`,
    dedupeKey: `follow_accepted:${a.ownerId}:${a.requesterId}`,
    createdAt: d.clock.now(),
  });
  return { notice: !!created };
}

/**
 * Someone followed userId: one inbox row and one push (through the send log, so settings, quiet hours and the daily
 * budget apply). The dedupe key is the pair, so follow, unfollow, follow again tells the person once.
 */
export async function notifyNewFollower(d: NotificationsDeps, a: { followerId: string; followeeId: string; followerName: string }) {
  const name = a.followerName.trim().slice(0, NAME_MAX) || "A learner";
  const key = `new_follower:${a.followerId}:${a.followeeId}`;
  const created = await inbox(d).create({
    userId: a.followeeId,
    kind: "new_follower",
    actorId: a.followerId,
    title: "New follower",
    body: `${name} started following you.`,
    dedupeKey: key,
    createdAt: d.clock.now(),
  });
  if (!created) return { notice: false, push: "skipped" as const };
  const r = await enqueue(d, { userId: a.followeeId, category: "social", templateKey: "social.new_follower", dedupeKey: key });
  return { notice: true, push: r.status };
}
