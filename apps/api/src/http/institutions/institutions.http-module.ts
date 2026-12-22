import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import { createInstitutionOnboarding, createInstitutionsModule, type InstitutionOnboardingApi, type InstitutionsApi } from "@heymey/domain/modules/institutions";
import type { RolesApi } from "@heymey/domain/modules/roles";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { httpPlainMailer } from "../../platform/mailer.js";
import { pgEmailSendLog } from "../../platform/email-log.js";
import { pgEmailQuota } from "../../platform/pg-stores.js";
import { AUDIT_API, BILLING_API, CLOCK, ENV, EXAMS_API, INSTITUTIONS_API, ONBOARDING_API, PRISMA, ROLES_API, SETTINGS, USERS_API } from "../../platform/tokens.js";
import { InstitutionsController } from "./institutions.controller.js";
import { OnboardingController } from "./onboarding.controller.js";

/**
 * Institutions and seat plans (plan v2 Phase 8). Seats grant Pro through billing's public API only. Global so the
 * account-deletion and scheduled-job adapters can reach eraseLearner and sweep.
 */
@Global()
@Module({
  controllers: [InstitutionsController, OnboardingController],
  providers: [
    {
      // Invitations by email with a single-use, expiring set-up link (r22). Mail goes through the same Brevo/Resend path as sign-in codes.
      provide: ONBOARDING_API,
      inject: [PRISMA, CLOCK, AUDIT_API, ENV, ROLES_API],
      useFactory: (prisma: PrismaClient, clock: Clock, audit: AuditApi, env: ApiEnv, roles: RolesApi): InstitutionOnboardingApi =>
        createInstitutionOnboarding({
          prisma,
          clock,
          audit,
          mailer: { send: (m) => httpPlainMailer(env, undefined, pgEmailQuota(prisma, clock), undefined, pgEmailSendLog(prisma, clock, env.OTP_PEPPER)).send(m) },
          deskOrigin: process.env.DESK_ORIGIN ?? "https://desk.heymey.app",
          roles: {
            grantInstitutionAdmin: async (actor, userId) => void (await roles.grant({ userId, role: "INSTITUTION_ADMIN", actor })),
            grantMentor: async (actor, userId, institutionId) => void (await roles.grant({ userId, role: "MENTOR", actor, scopeId: institutionId })),
          },
        }),
    },
    {
      provide: INSTITUTIONS_API,
      inject: [PRISMA, CLOCK, SETTINGS, AUDIT_API, BILLING_API, USERS_API, ROLES_API, EXAMS_API],
      useFactory: (prisma: PrismaClient, clock: Clock, settings: SettingsPort, audit: AuditApi, billing: BillingApi, users: UsersApi, roles: RolesApi, exams: ExamsApi): InstitutionsApi => {
        const institutions = createInstitutionsModule({
          prisma,
          clock,
          settings,
          audit,
          billing,
          people: {
            account: async (id) => {
              const u = await users.getById(id);
              return u && !u.deletedAt ? { isGuest: u.isGuest } : null;
            },
            // Display name only: the nickname, never email, district or anything else.
            displayNames: async (ids) => {
              const rows = await Promise.all(ids.map((id) => users.getById(id)));
              return new Map(ids.map((id, i) => [id, rows[i]?.nickname?.trim() || "Learner"] as const));
            },
            emails: async (ids) => {
              const rows = await Promise.all(ids.map((id) => users.getById(id)));
              return new Map(ids.map((id, i) => [id, rows[i]?.email ?? null] as const));
            },
            userIdByEmail: async (email) => {
              const { user } = await users.findOrCreateByEmail(email);
              return user.deletedAt ? null : user.id;
            },
          },
          roles: {
            grantInstitutionAdmin: async (actor, userId) => void (await roles.grant({ userId, role: "INSTITUTION_ADMIN", actor })),
            revokeInstitutionAdmin: async (actor, userId) => void (await roles.revoke(actor, userId, "INSTITUTION_ADMIN")),
          },
          tracks: { exists: async (code) => (await exams.publishedCodes()).has(code) },
        });
        // Seat plans bought online: billing asks institutions to start or cancel the plan (billing never reads its tables).
        billing.setSeatPlanHooks({ paid: (o) => institutions.activatePaidPlan(o), refunded: (o) => institutions.refundPaidPlan(o) });
        return institutions;
      },
    },
  ],
  exports: [INSTITUTIONS_API, ONBOARDING_API],
})
export class InstitutionsHttpModule {}
