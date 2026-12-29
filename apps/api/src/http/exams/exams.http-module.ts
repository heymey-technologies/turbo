import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createExamsModule } from "@heymey/domain/modules/exams";
import type { Clock } from "@heymey/domain/shared";
import { CATALOGUE_CACHE_MS } from "../../platform/cache.js";
import { CLOCK, EXAMS_API, PRISMA } from "../../platform/tokens.js";
import { ExamsController } from "./exams.controller.js";

/**
 * HTTP adapter for the `exams` module. Owner: backend (catalog track).
 * Scope: exams: list, detail, eligibility check, my exams. Provides EXAMS_API.
 */
@Global()
@Module({
  controllers: [ExamsController],
  providers: [
    {
      provide: EXAMS_API,
      inject: [PRISMA, CLOCK],
      useFactory: (prisma: PrismaClient, clock: Clock) => createExamsModule({ prisma, clock, catalogueCacheMs: CATALOGUE_CACHE_MS }),
    },
  ],
  exports: [EXAMS_API],
})
export class ExamsHttpModule {}
