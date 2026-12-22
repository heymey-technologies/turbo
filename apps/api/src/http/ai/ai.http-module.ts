import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createAiModule } from "@heymey/domain/modules/ai";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import { AI_API, BILLING_API, CLOCK, PRISMA, SETTINGS } from "../../platform/tokens.js";
import { AiController } from "./ai.controller.js";

/**
 * HTTP adapter for the `ai` module. Postgres-backed budgets, cache, usage and abuse state (SQL 080). Pro comes from
 * billing on the server. The environment variables are read here once and documented in docs/ENV_SETUP.md.
 */
@Global()
@Module({
  controllers: [AiController],
  providers: [
    {
      provide: AI_API,
      inject: [PRISMA, CLOCK, BILLING_API, SETTINGS],
      useFactory: (prisma: PrismaClient, clock: Clock, billing: BillingApi, settings: SettingsPort) =>
        createAiModule({ prisma, clock, env: process.env, isPro: (id) => billing.isPro(id), settings }),
    },
  ],
  exports: [AI_API],
})
export class AiHttpModule {}
