import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createAuditReader, type AuditApi } from "@heymey/domain/modules/audit";
import { createOpsDesk } from "@heymey/domain/modules/exams";
import { createLiveopsModule } from "@heymey/domain/modules/liveops";
import type { Clock } from "@heymey/domain/shared";
import type { JobQueue } from "../../platform/infra.module.js";
import { pgEmailUsage } from "../../platform/email-log.js";
import type { ApiEnv } from "../../platform/env.js";
import { AUDIT_API, AUDIT_READER, CLOCK, ENV, EMAIL_USAGE, FLAG_READER, JOB_QUEUE, LIVEOPS_API, OPS_DESK_API, PRISMA, SETTINGS } from "../../platform/tokens.js";
import { jobEventPublisher } from "../exams/exam-alerts.http-module.js";
import { SupportHttpModule } from "../support/support.http-module.js";
import { DeskContentController } from "../content/desk-content.controller.js";
import { EmailUsageController } from "./email-usage.controller.js";
import { GrowthController } from "./growth.controller.js";
import { OpsController } from "./ops.controller.js";

/** Ops and Admin Desk (BOLT-0130): Exam Alert drafts (exams), flags and switches (liveops), audit log (audit). */
@Module({
  imports: [SupportHttpModule],
  controllers: [OpsController, EmailUsageController, GrowthController, DeskContentController],
  providers: [
    {
      provide: OPS_DESK_API,
      inject: [PRISMA, AUDIT_API, CLOCK, JOB_QUEUE],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock, jobs: JobQueue) =>
        createOpsDesk({ prisma, audit, clock, events: jobEventPublisher(jobs) }),
    },
    {
      provide: LIVEOPS_API,
      inject: [PRISMA, AUDIT_API, CLOCK, SETTINGS, FLAG_READER],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock, settings: { invalidate(): void }, flags: { invalidate(): void }) =>
        createLiveopsModule({ prisma, audit, clock, onSettingChange: () => settings.invalidate(), onFlagChange: () => flags.invalidate() }),
    },
    {
      provide: EMAIL_USAGE,
      inject: [PRISMA, CLOCK, ENV],
      useFactory: (prisma: PrismaClient, clock: Clock, env: ApiEnv) => pgEmailUsage(prisma, clock, env),
    },
    {
      provide: AUDIT_READER,
      inject: [PRISMA],
      useFactory: (prisma: PrismaClient) => createAuditReader({ prisma }),
    },
  ],
})
export class OpsHttpModule {}
