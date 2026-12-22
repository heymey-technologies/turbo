import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createCalendarFeedModule, createDistractingAppsModule, createFocusModule, createRoomsModule } from "@heymey/domain/modules/focus";
import type { ExamAlertsApi } from "@heymey/domain/modules/exams";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import { createBadges, type NotificationsApi } from "@heymey/domain/modules/notifications";
import { DomainError, istDayKey, type Clock } from "@heymey/domain/shared";
import type { LimitsService } from "@heymey/domain/modules/billing";
import { createChatCipher, createChatModule, createDirectMessagesModule, createSquadsModule, type ChatCipher, type DirectMessagesApi, type SquadsApi } from "@heymey/domain/modules/squads";
import type { FeedApi } from "@heymey/domain/modules/feed";
import { isMinorOn } from "@heymey/domain/modules/users";
import type { ApiEnv } from "../../platform/env.js";
import type { UsersApi } from "@heymey/domain/modules/users";
import { CHAT_IMAGES_BUCKET, SupabaseImageStorage } from "../../platform/supabase-storage.js";
import { AUDIT_API, BADGES_API, CHAT_API, CALENDAR_FEED_API, CLOCK, DIRECT_MESSAGES_API, DISTRACTING_APPS_API, ENV, EXAM_ALERTS_API, FEED_API, FOCUS_API, LIMITS_API, MODERATION_API, NOTIFICATIONS_API, PRISMA, ROOMS_API, SQUADS_API, USERS_API } from "../../platform/tokens.js";
import { DirectMessagesController } from "./direct-messages.controller.js";
import { BadgesController } from "./badges.controller.js";
import { RankingsController } from "./rankings.controller.js";
import { FocusAppsController } from "./focus-apps.controller.js";
import { RoomsController } from "./rooms.controller.js";
import { SquadsController } from "./squads.controller.js";
import { ChatController } from "./chat.controller.js";

const displayNames = (users: UsersApi) => async (ids: string[]) => {
  const out = new Map<string, string>();
  const rows = await Promise.all(ids.map((id) => users.getById(id)));
  ids.forEach((id, i) => {
    const u = rows[i];
    if (u && !u.deletedAt) out.set(id, u.nickname?.trim() || "Aspirant");
  });
  return out;
};

/**
 * Squads (BOLT-0133), Study Timer (BOLT-0134), Rankings (Phase 4), and cam study rooms and the calendar feed
 * (ADR 0016). Squads and rooms file reports and check limits through moderation; rooms ask squads who is a member.
 */
@Global()
@Module({
  controllers: [SquadsController, ChatController, DirectMessagesController, RankingsController, RoomsController, FocusAppsController, BadgesController],
  providers: [
    {
      provide: SQUADS_API,
      inject: [PRISMA, MODERATION_API, USERS_API, LIMITS_API],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi, limits: LimitsService) =>
        createSquadsModule({
          prisma,
          moderation,
          names: { displayNames: displayNames(users) },
          // R31: a Pro owner's new squad is bigger. Squads that already exist keep their size.
          capacityFor: async (userId) => {
            const p = await limits.policy();
            return (await limits.isPro(userId)) ? p.squadSizePro : p.squadSizeFree;
          },
        }),
    },
    {
      // r29 one-to-one messages. Who may message whom comes from the feed (follows and the "allow anyone" switch); the key
      // comes from CHAT_ENCRYPTION_KEY. Without the key messages are paused: nothing is stored or shown.
      provide: DIRECT_MESSAGES_API,
      inject: [PRISMA, MODERATION_API, USERS_API, FEED_API, ENV, CLOCK],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi, feed: FeedApi, env: ApiEnv, clock: Clock) => {
        const paused = (): never => {
          throw new DomainError("FEATURE_PAUSED", { feature: "direct_messages", reason: "chat_encryption_not_configured" });
        };
        const cipher: ChatCipher = env.CHAT_ENCRYPTION_KEY
          ? createChatCipher(env.CHAT_ENCRYPTION_KEY)
          : { keyVersion: 1, encrypt: paused, decrypt: paused };
        return createDirectMessagesModule({
          prisma,
          cipher,
          images: env.SUPABASE_URL && env.SUPABASE_SERVICE_ROLE_KEY ? new SupabaseImageStorage(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, CHAT_IMAGES_BUCKET) : null,
          moderation,
          now: () => clock.now(),
          people: {
            people: async (ids) => {
              const out = new Map<string, { id: string; displayName: string; avatarId: number | null; avatarKey: string | null }>();
              const rows = await Promise.all(ids.map((id) => users.getById(id)));
              for (const u of rows) {
                if (u && !u.deletedAt) out.set(u.id, { id: u.id, displayName: u.nickname?.trim() || "Learner", avatarId: u.avatarId, avatarKey: u.avatarKey ?? null });
              }
              return out;
            },
            isMinor: async (userId) => {
              const u = await users.getById(userId);
              return !!u && isMinorOn(u.minorUntil, istDayKey(clock.now()));
            },
            mutualFollow: async (a, b) => (await feed.relation(a, b)).mutual,
            allowsMessagesFromAnyone: (userId) => feed.allowsMessagesFromAnyone(userId),
            relation: (a, b) => feed.relation(a, b),
          },
        });
      },
    },
    {
      // r30 WhatsApp-style squad chat. Photos go to the private chat-images bucket; without the Supabase settings photo
      // sending is off and the app says so. Sharing into a person's chat reuses the direct message rules.
      provide: CHAT_API,
      inject: [PRISMA, MODERATION_API, USERS_API, FEED_API, DIRECT_MESSAGES_API, ENV, CLOCK],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi, feed: FeedApi, direct: DirectMessagesApi, env: ApiEnv, clock: Clock) =>
        createChatModule({
          prisma,
          moderation,
          names: { displayNames: displayNames(users) },
          now: () => clock.now(),
          images: env.SUPABASE_URL && env.SUPABASE_SERVICE_ROLE_KEY ? new SupabaseImageStorage(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, CHAT_IMAGES_BUCKET) : null,
          people: {
            isMinor: async (userId) => {
              const u = await users.getById(userId);
              return !!u && isMinorOn(u.minorUntil, istDayKey(clock.now()));
            },
            exists: async (userId) => {
              const u = await users.getById(userId);
              return !!u && !u.deletedAt;
            },
            mutualFollow: async (a, b) => (await feed.relation(a, b)).mutual,
          },
          direct: {
            openWith: async (userId, otherId) => ({ chatId: (await direct.open(userId, otherId)).chatId }),
            sendText: async (userId, chatId, body) => ({ id: (await direct.send(userId, chatId, body)).id }),
            sendShare: async (userId, chatId, share) => ({ id: (await direct.sendShare(userId, chatId, share)).id }),
          },
        }),
    },
    { provide: FOCUS_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createFocusModule({ prisma }) },
    {
      provide: ROOMS_API,
      inject: [PRISMA, MODERATION_API, USERS_API, SQUADS_API],
      useFactory: (prisma: PrismaClient, moderation: ModerationApi, users: UsersApi, squads: SquadsApi) =>
        createRoomsModule({
          prisma,
          moderation,
          names: { displayNames: displayNames(users) },
          squads: { mySquadIds: async (u) => (await squads.mine(u)).map((s) => s.id) },
        }),
    },
    {
      // App shell badges (release 2.1): Exam Alerts from exams, chats and nudges from squads, "seen" marks in notifications.
      provide: BADGES_API,
      inject: [PRISMA, CLOCK, EXAM_ALERTS_API, SQUADS_API, NOTIFICATIONS_API, DIRECT_MESSAGES_API],
      useFactory: (prisma: PrismaClient, clock: Clock, alerts: ExamAlertsApi, squads: SquadsApi, notifications: NotificationsApi, direct: DirectMessagesApi) =>
        createBadges({
          prisma,
          clock,
          recentAlerts: async (userId, limit) =>
            (await alerts.myAlerts(userId, { limit })).items.map((a) => ({ publishedAt: new Date(a.publishedAt) })),
          // Squad chats plus one-to-one chats. A paused or failing direct-message list never hides the squad count.
          chatsUnread: async (userId) =>
            (await squads.chats(userId)).totalUnread + (await direct.chats(userId).then((r) => r.totalUnread, () => 0)),
          notificationsUnseen: async (userId) => (await squads.myNudges(userId)).length + (await notifications.unreadNotices(userId)),
        }),
    },
    { provide: CALENDAR_FEED_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createCalendarFeedModule({ prisma }) },
    {
      provide: DISTRACTING_APPS_API,
      inject: [PRISMA, AUDIT_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi) => createDistractingAppsModule({ prisma, audit }),
    },
  ],
  // Global so the jobs module can purge expired messages and erase a person's chats.
  exports: [DIRECT_MESSAGES_API, CHAT_API],
})
export class SquadsHttpModule {}
