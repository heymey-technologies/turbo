import { randomInt } from "node:crypto";
import { Global, Module } from "@nestjs/common";
import { ModuleRef } from "@nestjs/core";
import type { PrismaClient } from "@heymey/db";
import type { AiApi } from "@heymey/domain/modules/ai";
import { createLimitsService, type BillingApi, type EntitlementReader, type LimitsService } from "@heymey/domain/modules/billing";
import { levelFor } from "@heymey/domain/modules/economy";
import { istMonthStart } from "@heymey/domain/modules/exam-hall";
import { createPracticeContent, type PracticeContentApi } from "@heymey/domain/modules/content";
import { createPracticeModule, type PracticeApi } from "@heymey/domain/modules/practice";
import type { SyllabusApi } from "@heymey/domain/modules/syllabus";
import { istDayKey, type Clock, type SettingsPort } from "@heymey/domain/shared";
import { AI_API, BILLING_API, CLOCK, ENTITLEMENTS, LIMITS_API, PRACTICE_API, PRACTICE_CONTENT_API, PRISMA, SETTINGS, SYLLABUS_API } from "../../platform/tokens.js";
import { QuestionsController } from "../content/questions.controller.js";
import { LimitsController } from "./limits.controller.js";
import { PracticeController } from "./practice.controller.js";

/** Allowance keys look like `M2026-12-01:tnpsc-group-4#1`; the cap is per exam, so show the busiest exam. */
function maxPerExam(keys: string[]): number {
  const per = new Map<string, number>();
  for (const k of keys) per.set(k.split("#")[0] ?? k, (per.get(k.split("#")[0] ?? k) ?? 0) + 1);
  return Math.max(0, ...per.values());
}

/**
 * HTTP adapter for `practice` + the Phase 2 `content` routes (BOLT-0010, blueprint §10.6, §11, §19.4, §39). Owner: backend.
 * Composition: practice depends on content + billing (module.json). Billing is the Phase 2 stub: everyone Free.
 * CSPRNG for question picking = node:crypto. PRACTICE_API is also used by the offline sync dispatcher (mastery controller).
 */
@Global()
@Module({
  controllers: [PracticeController, QuestionsController, LimitsController],
  providers: [
    // Real entitlements from billing (plan v2 Phase 1).
    { provide: ENTITLEMENTS, inject: [BILLING_API], useFactory: (billing: BillingApi): EntitlementReader => billing },
    {
      provide: PRACTICE_CONTENT_API,
      inject: [PRISMA, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, syllabus: SyllabusApi): PracticeContentApi =>
        createPracticeContent({ prisma, syllabus, randomInt: (max) => randomInt(max) }),
    },
    {
      provide: PRACTICE_API,
      inject: [PRISMA, CLOCK, PRACTICE_CONTENT_API, ENTITLEMENTS, LIMITS_API],
      useFactory: (prisma: PrismaClient, clock: Clock, content: PracticeContentApi, billing: EntitlementReader, limits: LimitsService) =>
        createPracticeModule({ prisma, clock, content, billing, limits: limits.practiceLimits() }),
    },
    {
      // R31 Free vs Pro limits. Postgres counters only (the practice day counter, the mock allowance rows, track choices).
      provide: LIMITS_API,
      inject: [PRISMA, CLOCK, SETTINGS, ENTITLEMENTS, ModuleRef],
      useFactory: (prisma: PrismaClient, clock: Clock, settings: SettingsPort, billing: EntitlementReader, refs: ModuleRef): LimitsService =>
        createLimitsService({
          settings,
          clock,
          isPro: async (userId) => (await billing.entitlementOf(userId)) === "pro",
          level: async (userId) => levelFor((await prisma.xpAward.aggregate({ where: { userId }, _sum: { amount: true } }))._sum.amount ?? 0).level,
          usage: async (userId, now) => {
            const [day, mocks, tracks, mistakes, aiDoubt] = await Promise.all([
              prisma.practiceDayCounter.findUnique({ where: { userId_istDay: { userId, istDay: istDayKey(now) } } }),
              prisma.mockAllowanceUse.findMany({ where: { userId, istMonth: { startsWith: `M${istMonthStart(now)}:` } }, select: { istMonth: true } }),
              prisma.userExamChoice.count({ where: { userId } }),
              // Free users see at most the cap, so one page of 50 is enough to show "N of 20".
              refs.get<PracticeApi>(PRACTICE_API, { strict: false }).mistakes(userId, { limit: 50 }),
              refs.get<AiApi>(AI_API, { strict: false }).doubtUsage(userId),
            ]);
            return { practiceToday: day?.counted ?? 0, mocksThisMonth: maxPerExam(mocks.map((m) => m.istMonth)), mistakes: mistakes.items.length, aiDoubtUsed: aiDoubt, tracks };
          },
        }),
    },
  ],
  exports: [PRACTICE_API, PRACTICE_CONTENT_API, ENTITLEMENTS, LIMITS_API],
})
export class PracticeHttpModule {}
