import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createCurrentAffairs, createExamsModule } from "@heymey/domain/modules/exams";
import type { Clock } from "@heymey/domain/shared";
import { CATALOGUE_CACHE_MS } from "../../platform/cache.js";
import { AUDIT_API, CLOCK, CURRENT_AFFAIRS_API, EXAMS_API, PRISMA } from "../../platform/tokens.js";
import { CurrentAffairsController } from "./current-affairs.controller.js";
import { ExamsController } from "./exams.controller.js";

/**
 * HTTP adapter for the `exams` module. Owner: backend (catalog track).
 * Scope: exams: list, detail, eligibility check, my exams, current affairs cards. Provides EXAMS_API.
 */
@Global()
@Module({
  controllers: [ExamsController, CurrentAffairsController],
  providers: [
    {
      provide: EXAMS_API,
      inject: [PRISMA, CLOCK],
      useFactory: (prisma: PrismaClient, clock: Clock) => createExamsModule({ prisma, clock, catalogueCacheMs: CATALOGUE_CACHE_MS }),
    },
    {
      provide: CURRENT_AFFAIRS_API,
      inject: [PRISMA, AUDIT_API, CLOCK],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock) => createCurrentAffairs({ prisma, audit, clock, cacheMs: CATALOGUE_CACHE_MS }),
    },
  ],
  exports: [EXAMS_API],
})
export class ExamsHttpModule {}
