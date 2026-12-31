import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createContentModule, createPaperHostLoader, createPaperPipeline, createPaperQuestions, createPapers, createQuestionAdmin, createReviewDesk, createStudio } from "@heymey/domain/modules/content";
import type { AuditApi } from "@heymey/domain/modules/audit";
import type { SettingsPort } from "@heymey/domain/shared";
import type { SyllabusApi } from "@heymey/domain/modules/syllabus";
import { AUDIT_API, CONTENT_API, PRISMA, PAPERS_API, PAPER_QUESTIONS_API, PAPER_PIPELINE_API, PAPER_HOSTS, SETTINGS, REVIEW_API, STUDIO_API, SYLLABUS_API, QUESTION_ADMIN_API } from "../../platform/tokens.js";
import { ReviewController } from "./review.controller.js";
import { StudioController } from "./studio.controller.js";
import { PaperQuestionsController } from "./paper-questions.controller.js";
import type { HostLoader } from "@heymey/domain/modules/content";
import { PapersController } from "./papers.controller.js";
import { ContentController } from "./content.controller.js";

/**
 * HTTP adapter for the `content` module. Owner: backend (catalog track).
 * Scope: content: lessons. Provides CONTENT_API (content depends on syllabus, declared in module.json).
 */
@Global()
@Module({
  controllers: [ContentController, ReviewController, StudioController, PapersController, PaperQuestionsController],
  providers: [
    {
      provide: CONTENT_API,
      inject: [PRISMA, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, syllabus: SyllabusApi) => createContentModule({ prisma, syllabus }),
    },
    {
      provide: REVIEW_API,
      inject: [PRISMA, AUDIT_API, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, syllabus: SyllabusApi) => createReviewDesk({ prisma, audit, syllabus }),
    },
    {
      provide: STUDIO_API,
      inject: [PRISMA, AUDIT_API, SYLLABUS_API, SETTINGS],
      useFactory: (prisma: PrismaClient, audit: AuditApi, syllabus: SyllabusApi, settings: SettingsPort) => createStudio({ prisma, audit, syllabus, settings }),
    },
    {
      provide: QUESTION_ADMIN_API,
      inject: [PRISMA, AUDIT_API, SYLLABUS_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi, syllabus: SyllabusApi) => createQuestionAdmin({ prisma, audit, syllabus }),
    },
    {
      provide: PAPER_HOSTS,
      inject: [PRISMA],
      useFactory: (prisma: PrismaClient) => createPaperHostLoader({ prisma }),
    },
    {
      provide: PAPER_PIPELINE_API,
      inject: [PRISMA, AUDIT_API],
      useFactory: (prisma: PrismaClient, audit: AuditApi) => createPaperPipeline({ prisma, audit }),
    },
    {
      provide: PAPERS_API,
      inject: [PRISMA, AUDIT_API, PAPER_HOSTS],
      useFactory: (prisma: PrismaClient, audit: AuditApi, hosts: HostLoader) => createPapers({ prisma, audit, hosts }),
    },
    {
      provide: PAPER_QUESTIONS_API,
      inject: [PRISMA, AUDIT_API, SETTINGS, PAPER_HOSTS],
      useFactory: (prisma: PrismaClient, audit: AuditApi, settings: SettingsPort, hosts: HostLoader) => createPaperQuestions({ prisma, audit, settings, hosts }),
    },
  ],
  exports: [CONTENT_API, REVIEW_API, PAPERS_API, QUESTION_ADMIN_API],
})
export class ContentHttpModule {}
