import { Logger, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createExamHallModule } from "@heymey/domain/modules/exam-hall";
import { createExamCatalogueModule } from "@heymey/domain/modules/exams";
import type { Clock, DomainEvent, SettingsPort } from "@heymey/domain/shared";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { EconomyProgressionApi } from "@heymey/domain/modules/economy";
import { BILLING_API, CLOCK, ECONOMY_API, EXAM_CATALOGUE_API, EXAM_HALL_API, PRISMA, SETTINGS } from "../../platform/tokens.js";
import { economyEvents } from "../economy/economy.http-module.js";
import { ExamStructureController } from "../exams/exam-structure.controller.js";
import { DeskMocksController } from "./desk-mocks.controller.js";
import { ExamHallController } from "./exam-hall.controller.js";

const log = new Logger("exam-hall");

/**
 * HTTP adapter for the `exam-hall` module (BOLT-0011). Provides EXAM_HALL_API.
 * Pro comes from billing (unlimited full mocks, full analysis); the free weekly limit from Desk settings (release 2.1).
 * No event bus yet: events are logged by id.
 */
@Module({
  controllers: [ExamHallController, ExamStructureController, DeskMocksController],
  providers: [
    { provide: EXAM_CATALOGUE_API, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createExamCatalogueModule({ prisma }) },
    {
      provide: EXAM_HALL_API,
      inject: [PRISMA, CLOCK, ECONOMY_API, BILLING_API, SETTINGS],
      useFactory: (prisma: PrismaClient, clock: Clock, economy: EconomyProgressionApi, billing: BillingApi, settings: SettingsPort) =>
        createExamHallModule({
          prisma,
          clock,
          entitlements: { isPro: (userId) => billing.isPro(userId) },
          settings,
          // BOLT-0113: a finished mock earns XP and the first-mock trophy.
          events: economyEvents(economy, {
            publish: async (e: DomainEvent) => {
              const p = e.payload as { attemptId?: string; mockId?: string };
              log.log({ event: e.type, attemptId: p.attemptId, mockId: p.mockId });
            },
          }),
        }),
    },
  ],
  exports: [EXAM_HALL_API, EXAM_CATALOGUE_API],
})
export class ExamHallHttpModule {}
