import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import { createOtpMaintenance } from "@heymey/domain/modules/auth";
import { PRISMA, OTP_MAINTENANCE } from "../../platform/tokens.js";
import { ReadinessHttpModule } from "../readiness/readiness.http-module.js";
import { ReferralsHttpModule } from "../referrals/referrals.http-module.js";
import { GuardianHttpModule } from "../guardian/guardian.http-module.js";
import { ExamHallHttpModule } from "../exam-hall/exam-hall.http-module.js";
import { JobsController } from "./jobs.controller.js";

/** Scheduled jobs (plan v2 §8), called by pg_cron + pg_net. Replaces the BullMQ repeat jobs of apps/worker. */
@Module({
  imports: [ReadinessHttpModule, ReferralsHttpModule, GuardianHttpModule, ExamHallHttpModule],
  controllers: [JobsController],
  providers: [{ provide: OTP_MAINTENANCE, inject: [PRISMA], useFactory: (prisma: PrismaClient) => createOtpMaintenance({ prisma }) }],
})
export class JobsHttpModule {}
