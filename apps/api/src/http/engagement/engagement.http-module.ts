import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createAnalyticsModule } from "@heymey/domain/modules/analytics";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import { createEngagementModule } from "@heymey/domain/modules/engagement";
import type { NotificationsApi } from "@heymey/domain/modules/notifications";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import { ANALYTICS_API, CLOCK, ECONOMY_API, ENGAGEMENT_API, NOTIFICATIONS_API, PRISMA, SETTINGS, USERS_API } from "../../platform/tokens.js";
import { EngagementController } from "./engagement.controller.js";
import { createLearnerFactsReader } from "./learner-facts.js";

/** Trophies at least this far along are "close" enough to mention. */
const TROPHY_CLOSE_SHARE = 0.6;

/**
 * r23 engagement and analytics. The composition root fills the engagement ports: real facts (learner-facts.ts), nudge
 * delivery (notifications), Points (economy firewall API, Points only) and the nearest trophy (economy).
 */
@Global()
@Module({
  controllers: [EngagementController],
  providers: [
    {
      provide: ENGAGEMENT_API,
      inject: [PRISMA, CLOCK, SETTINGS, NOTIFICATIONS_API, ECONOMY_API],
      useFactory: (prisma: PrismaClient, clock: Clock, settings: SettingsPort, notifications: NotificationsApi, economy: EconomyProgressionApi) =>
        createEngagementModule({
          prisma,
          clock,
          settings,
          facts: createLearnerFactsReader(prisma),
          notifier: { deliver: (a) => notifications.deliverNudge(a) },
          points: { award: (a) => economy.awardMilestonePoints(a) },
          trophyClose: async (userId) => {
            const close = (await economy.trophies(userId)).items
              .filter((t) => t.unlockedAt === null && t.progress && t.progress.current / t.progress.target >= TROPHY_CLOSE_SHARE)
              .map((t) => ({ title: t.title, remaining: (t.progress?.target ?? 0) - (t.progress?.current ?? 0) }))
              .filter((t) => t.remaining > 0)
              .sort((a, b) => a.remaining - b.remaining);
            return close[0] ?? null;
          },
        }),
    },
    {
      provide: ANALYTICS_API,
      inject: [PRISMA, CLOCK, USERS_API],
      useFactory: (prisma: PrismaClient, clock: Clock, users: UsersApi) =>
        createAnalyticsModule({
          prisma,
          clock,
          consent: {
            analyticsGranted: async (userId) => (await users.analyticsConsent(userId)).granted,
          },
        }),
    },
  ],
  exports: [ENGAGEMENT_API, ANALYTICS_API],
})
export class EngagementHttpModule {}
