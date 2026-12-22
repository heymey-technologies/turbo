/**
 * Public API of the `notifications` module. Push tokens, alert preferences, daily alert budget, quiet hours.
 * Export use cases and types only. Never export repositories or Prisma models.
 * Design: aidlc/construction/units/U-notifications/. Blueprint §6, §9.10, §17.1 step 11, §19.8 Q78, §36.
 */
import type { PrismaClient } from "@heymey/db";
import type { RegisterPushTokenBody, z } from "@heymey/contracts";
import type { Clock } from "../../shared/clock.js";
import type { SettingsPort } from "../../shared/settings.js";
import * as svc from "./application/notifications-service.js";
import * as badgeSvc from "./application/badges.js";
import type {
  AlertPreferenceRepository,
  NoticeRepository,
  OffersConsentReader,
  PushSender,
  PushTokenRepository,
  SendDispatcher,
  SendLogRepository,
} from "./application/ports.js";
import type { SendStatus } from "./domain/policy.js";
import {
  LogOnlyPushSender,
  PrismaBadgeSeenStore,
  PrismaAlertPreferenceRepository,
  PrismaNoticeRepository,
  PrismaPushTokenRepository,
  PrismaSendLogRepository,
} from "./infrastructure/prisma-notifications.js";

export const NotificationsModule = { name: "notifications" } as const;

export { NOTIFICATIONS_CONFIG } from "./domain/config.js";
export {
  clampDailyLimit,
  decideSend,
  defaultPrefs,
  inQuietHours,
  istMinuteOfDay,
  pushTokenMoveAllowed,
  FEW_A_WEEK,
  type NudgeFrequency,
  type AlertCategory,
  type AlertPrefs,
  type SendInput,
  type SendStatus,
} from "./domain/policy.js";
export type {
  AlertPreferenceRepository,
  NoticeRepository,
  NoticeRow,
  OffersConsentReader,
  PushSender,
  PushTokenRepository,
  PushTokenRow,
  SendDispatcher,
  SendLogRepository,
  SendLogRow,
} from "./application/ports.js";
export type { AlertSettingsDto, EnqueueInput, NoticeItem, NudgeInput } from "./application/notifications-service.js";
export { LEGACY_NOTICE_KINDS, NUDGE_CAP_SETTING } from "./application/notifications-service.js";
export { FcmPushSender, parseServiceAccount, type FcmServiceAccount } from "./infrastructure/fcm-sender.js";
export { notificationOpenStats } from "./infrastructure/stats.js";

export interface NotificationsApi {
  /** `sessionDeviceId`: the device the caller's session is bound to (proof for moving a token, SEC-P2-L1). */
  registerToken(userId: string, body: z.infer<typeof RegisterPushTokenBody>, sessionDeviceId?: string): Promise<{ deviceId: string; registeredAt: string }>;
  deleteToken(userId: string, deviceId: string): Promise<{ ok: true }>;
  getSettings(userId: string): Promise<svc.AlertSettingsDto>;
  putSettings(userId: string, body: svc.AlertSettingsDto): Promise<svc.AlertSettingsDto>;
  enqueue(input: svc.EnqueueInput): Promise<{ id: string; status: SendStatus; created: boolean }>;
  /** Exam Alert fan-out (from `exams.notification_published`, followers passed in by the worker). */
  enqueueExamAlert(alertId: string, followerIds: readonly string[], hasActiveExamHallAttempt?: (userId: string) => Promise<boolean>): Promise<Record<string, number>>;
  send(sendLogId: string): Promise<SendStatus | "skipped">;
  releaseHeld(limit?: number): Promise<number>;
  /** Job `study-reminders`: the morning reminder for this 10-minute IST window (idempotent per user per IST day). */
  sendStudyReminders(opts: { maxUsers: number }): ReturnType<typeof svc.sendStudyReminders>;
  forgetUser(userId: string): Promise<number>;
  /** The in-app inbox (r22): newest first, with the unread count. */
  notices(userId: string, q: { cursor?: string | null | undefined; limit: number; all?: boolean | undefined }): ReturnType<typeof svc.notices>;
  /** A planned nudge from the engagement planner: inbox row plus push (settings, frequency, quiet hours, day cap). */
  deliverNudge(a: svc.NudgeInput): Promise<string>;
  /** The learner tapped a notification or inbox row. */
  openNotice(userId: string, noticeId: string): ReturnType<typeof svc.openNotice>;
  unreadNotices(userId: string): Promise<number>;
  /** Marks the whole inbox read. Safe to repeat. */
  markNoticesRead(userId: string): ReturnType<typeof svc.markNoticesRead>;
  /** A new follower: inbox row plus push, once per follower pair. */
  notifyNewFollower(a: { followerId: string; followeeId: string; followerName: string }): ReturnType<typeof svc.notifyNewFollower>;
  /** A follow request to a private account (r29): inbox row for the owner, no push. */
  notifyPostActivity(a: { kind: "reaction" | "comment" | "repost"; actorId: string; ownerId: string; postId: string; ref: string; actorName: string }): ReturnType<typeof svc.notifyPostActivity>;
  /** A reply to my comment, or an @mention of me in a comment (r32): one inbox row, no push, once per comment. */
  notifyCommentActivity(a: { kind: "reply" | "mention"; actorId: string; recipientId: string; postId: string; commentId: string; snippet: string; actorName: string }): ReturnType<typeof svc.notifyCommentActivity>;
  notifyFollowRequest(a: { requesterId: string; ownerId: string; requesterName: string }): ReturnType<typeof svc.notifyFollowRequest>;
  /** The owner accepted (r29): inbox row for the person who asked. */
  notifyFollowAccepted(a: { ownerId: string; requesterId: string; ownerName: string }): ReturnType<typeof svc.notifyFollowAccepted>;
  notifySquadJoinRequest(a: Parameters<typeof svc.notifySquadJoinRequest>[1]): ReturnType<typeof svc.notifySquadJoinRequest>;
  notifySquadJoinDecision(a: Parameters<typeof svc.notifySquadJoinDecision>[1]): ReturnType<typeof svc.notifySquadJoinDecision>;
}

export type NotificationsModuleDeps = (
  | { prisma: PrismaClient }
  | { repositories: { tokens: PushTokenRepository; prefs: AlertPreferenceRepository; sendLog: SendLogRepository; notices?: NoticeRepository } }
) & {
  clock: Clock;
  consent: OffersConsentReader;
  sender?: PushSender;
  dispatcher?: SendDispatcher;
  settings?: SettingsPort;
};

export function createLogOnlyPushSender(log: (line: string) => void): PushSender {
  return new LogOnlyPushSender(log);
}

export function createNotificationsModule(deps: NotificationsModuleDeps): NotificationsApi {
  const repos =
    "repositories" in deps
      ? deps.repositories
      : {
          tokens: new PrismaPushTokenRepository(deps.prisma),
          prefs: new PrismaAlertPreferenceRepository(deps.prisma),
          sendLog: new PrismaSendLogRepository(deps.prisma),
          notices: new PrismaNoticeRepository(deps.prisma),
        };
  const d: svc.NotificationsDeps = {
    ...repos,
    clock: deps.clock,
    consent: deps.consent,
    ...(deps.sender ? { sender: deps.sender } : {}),
    ...(deps.dispatcher ? { dispatcher: deps.dispatcher } : {}),
    ...(deps.settings ? { settings: deps.settings } : {}),
  };
  return {
    registerToken: (u, b, s) => svc.registerToken(d, u, b, s),
    deleteToken: (u, dev) => svc.deleteToken(d, u, dev),
    getSettings: (u) => svc.getSettings(d, u),
    putSettings: (u, b) => svc.putSettings(d, u, b),
    enqueue: (i) => svc.enqueue(d, i),
    async enqueueExamAlert(alertId, followerIds, active) {
      const counts: Record<string, number> = {};
      for (const userId of followerIds) {
        const r = await svc.enqueue(d, {
          userId,
          category: "exam",
          templateKey: `exam_alert:${alertId}`,
          dedupeKey: `exam_alert:${alertId}:${userId}`,
          hasActiveExamHallAttempt: active ? await active(userId) : false,
        });
        counts[r.status] = (counts[r.status] ?? 0) + 1;
      }
      return counts;
    },
    send: (id) => svc.send(d, id),
    releaseHeld: (limit) => svc.releaseHeld(d, limit),
    sendStudyReminders: (o) => svc.sendStudyReminders(d, o),
    forgetUser: (u) => svc.forgetUser(d, u),
    notices: (u, q) => svc.notices(d, u, q),
    unreadNotices: (u) => svc.unreadNotices(d, u),
    markNoticesRead: (u) => svc.markNoticesRead(d, u),
    notifyNewFollower: (a) => svc.notifyNewFollower(d, a),
    notifyFollowRequest: (a) => svc.notifyFollowRequest(d, a),
    notifyPostActivity: (a) => svc.notifyPostActivity(d, a),
    notifyCommentActivity: (a) => svc.notifyCommentActivity(d, a),
    notifyFollowAccepted: (a) => svc.notifyFollowAccepted(d, a),
    notifySquadJoinRequest: (a) => svc.notifySquadJoinRequest(d, a),
    notifySquadJoinDecision: (a) => svc.notifySquadJoinDecision(d, a),
    deliverNudge: (a) => svc.deliverNudge(d, a),
    openNotice: (u, id) => svc.openNotice(d, u, id),
  };
}

// ------------------------------------------------------------------ Badges (release 2.1 app shell)

export { BADGE_CAP, type BadgeDeps, type BadgeKind, type BadgeSeenStore } from "./application/badges.js";

export interface BadgesApi {
  get(userId: string): Promise<{ alerts: number; chats: number; notifications: number }>;
  markSeen(userId: string, kind: badgeSvc.BadgeKind): Promise<{ alerts: number; chats: number; notifications: number }>;
}

/** Counts come from their owning modules through ports (wired in the API composition root). */
export function createBadges(
  deps: ({ prisma: PrismaClient } | { seen: badgeSvc.BadgeSeenStore }) & Omit<badgeSvc.BadgeDeps, "seen" | "now"> & { clock?: Clock },
): BadgesApi {
  const d: badgeSvc.BadgeDeps = {
    seen: "prisma" in deps ? new PrismaBadgeSeenStore(deps.prisma) : deps.seen,
    recentAlerts: deps.recentAlerts,
    chatsUnread: deps.chatsUnread,
    notificationsUnseen: deps.notificationsUnseen,
    now: (() => {
      const clock = deps.clock;
      return clock ? () => clock.now() : () => new Date();
    })(),
  };
  return { get: (u) => badgeSvc.badges(d, u), markSeen: (u, k) => badgeSvc.markSeen(d, u, k) };
}
