import { Global, Logger, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import type { LimitsService } from "@heymey/domain/modules/billing";
import { createFeedModule, suggestPeople, type Person } from "@heymey/domain/modules/feed";
import { createSparksWallet, PrismaSparksStore, type EconomyProgressionApi } from "@heymey/domain/modules/economy";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import type { NotificationsApi } from "@heymey/domain/modules/notifications";
import { isMinorOn, type UsersApi } from "@heymey/domain/modules/users";
import { CLOCK, ECONOMY_API, ENV, EXAMS_API, FEED_API, LIMITS_API, MODERATION_API, NOTIFICATIONS_API, PRISMA, SETTINGS, USERS_API } from "../../platform/tokens.js";
import type { ApiEnv } from "../../platform/env.js";
import { imageStorageFrom } from "../../platform/supabase-storage.js";
import { istDayKey, type Clock, type SettingsPort } from "@heymey/domain/shared";
import { FeedController } from "./feed.controller.js";

const log = new Logger("feed");

/**
 * Feed (plan v2 Phase 2). People come from users (display name + avatar), the track from exams, safety from moderation.
 * Global: the stall checklist (expo) reads qualifying posts through FEED_API (D-2026-11-30-10).
 */
@Global()
@Module({
  controllers: [FeedController],
  providers: [
    {
      provide: FEED_API,
      inject: [PRISMA, MODERATION_API, USERS_API, EXAMS_API, SETTINGS, ENV, NOTIFICATIONS_API, ECONOMY_API, CLOCK, LIMITS_API],
      useFactory: (
        prisma: PrismaClient,
        moderation: ModerationApi,
        users: UsersApi,
        exams: ExamsApi,
        settings: SettingsPort,
        env: ApiEnv,
        notifications: NotificationsApi,
        economy: EconomyProgressionApi,
        clock: Clock,
        limits: LimitsService,
      ) => {
        const person = (u: { id: string; nickname: string | null; avatarId: number | null; avatarKey?: string | null }): Person => ({
          id: u.id,
          displayName: u.nickname?.trim() || "Learner",
          avatarId: u.avatarId,
          avatarKey: u.avatarKey ?? null,
        });
        const wallet = createSparksWallet(new PrismaSparksStore(prisma));
        return createFeedModule({
          prisma,
          moderation,
          settings,
          sparks: wallet,
          // R31: post impressions are for Pro authors.
          entitlements: { isPro: (userId) => limits.isPro(userId) },
          sparksBalance: (userId) => wallet.balance(userId),
          // Without SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY image posting is off and the app says so.
          images: imageStorageFrom(env),
          people: {
            people: async (ids) => {
              const out = new Map<string, Person>();
              const rows = await Promise.all(ids.map((id) => users.getById(id)));
              for (const u of rows) if (u && !u.deletedAt) out.set(u.id, person(u));
              return out;
            },
            search: async (q, limit) => (await users.searchByNickname(q, limit)).map(person),
            // @handles are nicknames with spaces written as underscores. Only an exact, single match counts.
            byHandles: async (handles) => {
              const norm = (s: string) => s.trim().toLowerCase().replace(/\s+/g, "_");
              const out = new Map<string, Person>();
              for (const h of handles) {
                const hits = (await users.searchByNickname(h.replace(/[_.]+/g, " ").trim().split(" ")[0] ?? h, 25))
                  .filter((u) => !u.deletedAt && u.nickname && norm(u.nickname) === h);
                const only = hits[0];
                if (hits.length === 1 && only) out.set(h, person(only));
              }
              return out;
            },
            trackOf: async (userId) => (await exams.getMyExams(userId)).main?.code ?? null,
            isMinor: async (userId) => {
              const u = await users.getById(userId);
              return !!u && isMinorOn(u.minorUntil, istDayKey(clock.now()));
            },
            suggest: (_viewerId, trackCode, excluding, limit) => suggestPeople(prisma, trackCode, excluding, limit),
          },
          hooks: {
            // A new follower: inbox row + push for them, and a re-check of their follower trophies.
            onFollowed: async (followerId, followeeId) => {
              try {
                const follower = await users.getById(followerId);
                await notifications.notifyNewFollower({ followerId, followeeId, followerName: follower?.nickname?.trim() || "A learner" });
                await economy.evaluateTrophies(followeeId);
              } catch (e) {
                log.warn(`new follower side effects failed error=${e instanceof Error ? e.name : "unknown"}`);
              }
            },
            // A follow request to a private account: inbox row for the owner (no push).
            onFollowRequested: async (requesterId, targetId) => {
              try {
                const requester = await users.getById(requesterId);
                await notifications.notifyFollowRequest({ requesterId, ownerId: targetId, requesterName: requester?.nickname?.trim() || "A learner" });
              } catch (e) {
                log.warn(`follow request notice failed error=${e instanceof Error ? e.name : "unknown"}`);
              }
            },
            // The owner accepted: they are a follower now (trophies re-check) and the requester is told in their inbox.
            onFollowAccepted: async (ownerId, requesterId) => {
              try {
                const owner = await users.getById(ownerId);
                await notifications.notifyFollowAccepted({ ownerId, requesterId, ownerName: owner?.nickname?.trim() || "A learner" });
                await economy.evaluateTrophies(ownerId);
              } catch (e) {
                log.warn(`follow accepted side effects failed error=${e instanceof Error ? e.name : "unknown"}`);
              }
            },
            onPostActivity: async (a) => {
              try {
                const actor = await users.getById(a.actorId);
                await notifications.notifyPostActivity({ ...a, actorName: actor?.nickname?.trim() || "A learner" });
              } catch (e) {
                log.warn(`post activity notice failed error=${e instanceof Error ? e.name : "unknown"}`);
              }
            },
            onCommentActivity: async (a) => {
              try {
                const actor = await users.getById(a.actorId);
                await notifications.notifyCommentActivity({ ...a, actorName: actor?.nickname?.trim() || "A learner" });
              } catch (e) {
                log.warn(`comment activity notice failed error=${e instanceof Error ? e.name : "unknown"}`);
              }
            },
            onPosted: async (userId) => {
              try {
                await economy.evaluateTrophies(userId);
              } catch (e) {
                log.warn(`post trophy check failed error=${e instanceof Error ? e.name : "unknown"}`);
              }
            },
          },
        });
      },
    },
  ],
  exports: [FEED_API],
})
export class FeedHttpModule {}
