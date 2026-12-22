import { randomInt } from "node:crypto";
import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createExpoBank, createQuestionSetReader, type ExpoBankApi } from "@heymey/domain/modules/content";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import type { FeedApi } from "@heymey/domain/modules/feed";
import { createChallengesModule, type ChallengesApi } from "@heymey/domain/modules/liveops";
import { createLampCheck } from "@heymey/domain/modules/mastery";
import { createExpoModule } from "@heymey/domain/modules/practice";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock } from "@heymey/domain/shared";
import { AUDIT_API, CHALLENGES_API, CLOCK, EXAMS_API, EXPO_API, EXPO_BANK_API, FEED_API, PRISMA, USERS_API } from "../../platform/tokens.js";
import { ChallengesController } from "./challenges.controller.js";
import { ExpoController } from "./expo.controller.js";

/**
 * HTTP adapter for the stall slice of `practice` (BOLT-0112). Composition: practice depends on content (question set)
 * and mastery (first lamp check), both read-only; the checklist (D-2026-11-30-10) reads and writes posts through the
 * feed module's API, the main exam name from exams and the display name from users. CSPRNG = node:crypto.
 */
@Module({
  controllers: [ExpoController, ChallengesController],
  providers: [
    {
      provide: EXPO_API,
      inject: [PRISMA, CLOCK, FEED_API, EXAMS_API, USERS_API, CHALLENGES_API],
      useFactory: (prisma: PrismaClient, clock: Clock, feed: FeedApi, exams: ExamsApi, users: UsersApi, challenges: ChallengesApi) =>
        createExpoModule({
          prisma,
          clock,
          // The challenge learners can take now is set in Desk (liveops), not fixed in code.
          challenges: challenges.runner,
          randomInt: (max) => randomInt(max),
          questions: createQuestionSetReader({ prisma }),
          lamps: createLampCheck({ prisma }),
          posts: {
            latestPostsSince: (pairs, rule) => feed.latestPostsSince(pairs, rule),
            shareComposed: async (userId, body) => {
              const p = await feed.shareComposed(userId, body);
              return p ? { id: p.id } : undefined;
            },
          },
          profile: {
            mainExamName: async (userId) => (await exams.getMyExams(userId)).main?.name ?? null,
            mainExamCode: async (userId) => (await exams.getMyExams(userId)).main?.code ?? null,
            displayName: async (userId) => {
              const u = await users.getById(userId);
              return (u && !u.deletedAt && u.nickname?.trim()) || "Learner";
            },
          },
        }),
    },
    { provide: EXPO_BANK_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createExpoBank({ prisma }) },
    {
      provide: CHALLENGES_API,
      inject: [PRISMA, AUDIT_API, CLOCK, EXPO_BANK_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock, bank: ExpoBankApi): ChallengesApi =>
        createChallengesModule({
          prisma,
          audit,
          clock,
          questions: { activeIn: async (setName) => (await bank.sets()).find((s) => s.setName === setName)?.active ?? 0 },
        }),
    },
  ],
})
export class ExpoHttpModule {}
