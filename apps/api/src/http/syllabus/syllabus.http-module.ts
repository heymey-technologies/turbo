import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createSyllabusDesk, createSyllabusModule } from "@heymey/domain/modules/syllabus";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import { CATALOGUE_CACHE_MS } from "../../platform/cache.js";
import { AUDIT_API, CLOCK, PRISMA, SETTINGS, SYLLABUS_API, SYLLABUS_DESK_API } from "../../platform/tokens.js";
import { SyllabusController } from "./syllabus.controller.js";
import { SyllabusDeskController } from "./syllabus-desk.controller.js";

/**
 * HTTP adapter for the `syllabus` module. Owner: backend (catalog track).
 * Scope: syllabus: study map, glossary, Desk syllabus editor. Provides SYLLABUS_API and SYLLABUS_DESK_API.
 * AI lesson drafts stay off (setting ai.lesson_drafts_enabled = 0) and no gateway adapter is wired yet, so a draft
 * request answers AI_DRAFTS_OFF, or AI_BUSY once the setting is on but the gateway is not built.
 */
@Global()
@Module({
  controllers: [SyllabusController, SyllabusDeskController],
  providers: [
    { provide: SYLLABUS_API, inject: [PRISMA, CLOCK], useFactory: (prisma: PrismaClient, clock: Clock) => createSyllabusModule({ prisma, cache: { clock, ttlMs: CATALOGUE_CACHE_MS } }) },
    {
      provide: SYLLABUS_DESK_API,
      inject: [PRISMA, AUDIT_API, SETTINGS],
      useFactory: (prisma: PrismaClient, audit: AuditApi, settings: SettingsPort) => createSyllabusDesk({ prisma, audit, settings }),
    },
  ],
  exports: [SYLLABUS_API],
})
export class SyllabusHttpModule {}
