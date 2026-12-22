import { Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createAuthActivity, type AuthApi } from "@heymey/domain/modules/auth";
import { createFocusModule } from "@heymey/domain/modules/focus";
import { createGuardianModule } from "@heymey/domain/modules/guardian";
import type { MasteryApi } from "@heymey/domain/modules/mastery";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock, RateLimiter } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { httpPlainMailer } from "../../platform/mailer.js";
import { pgEmailSendLog } from "../../platform/email-log.js";
import { pgEmailQuota } from "../../platform/pg-stores.js";
import { AUDIT_API, AUTH_API, CLOCK, ENV, GUARDIAN_API, MASTERY_API, PRISMA, RATE_LIMITER, USERS_API } from "../../platform/tokens.js";
import { MasteryHttpModule } from "../mastery/mastery.http-module.js";
import { GuardianController } from "./guardian.controller.js";

/**
 * Guardians and under-18 accounts (plan v2 Phase 7). Accounts come from users; the guardian's code step and session
 * end from auth; study minutes from focus, lamps from mastery (read-only summary, never messages or answers).
 */
@Module({
  imports: [MasteryHttpModule],
  controllers: [GuardianController],
  providers: [
    {
      provide: GUARDIAN_API,
      inject: [ENV, PRISMA, CLOCK, USERS_API, AUDIT_API, AUTH_API, MASTERY_API, RATE_LIMITER],
      useFactory: (
        env: ApiEnv,
        prisma: PrismaClient,
        clock: Clock,
        users: UsersApi,
        audit: AuditApi,
        auth: AuthApi,
        mastery: MasteryApi,
        rateLimiter: RateLimiter,
      ) => {
        const focus = createFocusModule({ prisma, now: () => clock.now() });
        const activity = createAuthActivity({ prisma });
        return createGuardianModule({
          prisma,
          pepper: env.OTP_PEPPER,
          clock,
          users,
          audit,
          rateLimiter,
          mailer: httpPlainMailer(env, undefined, pgEmailQuota(prisma, clock), undefined, pgEmailSendLog(prisma, clock, env.OTP_PEPPER), "guardian"),
          auth: {
            confirmStepUp: (userId, code) => auth.confirmStepUp(userId, code),
            revokeSessions: async (userId, actor) => void (await auth.revokeAllForUser(userId, "deleted", actor)),
          },
          progress: {
            async progress(childId) {
              const [stats, summary, lastActiveAt] = await Promise.all([focus.stats(childId, "week"), mastery.summary(childId), activity.lastActiveAt(childId)]);
              const total = summary.counts.totalLamps;
              return {
                studyMinutesLast7Days: stats.days.map((x) => ({ day: x.day, minutes: Math.round(x.focusSeconds / 60) })),
                lampsLit: summary.counts.lit,
                lampsTotal: total,
                lastActiveAt,
              };
            },
          },
        });
      },
    },
  ],
  exports: [GUARDIAN_API],
})
export class GuardianHttpModule {}
