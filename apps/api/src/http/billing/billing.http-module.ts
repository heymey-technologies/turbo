import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createBilling, createFinanceDesk, googlePlayFromEnv, planIdsFromEnv, razorpayFromEnv, type BillingApi, type FinanceDeskApi } from "@heymey/domain/modules/billing";
import type { Clock, SettingsPort } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { AUDIT_API, BILLING_API, CLOCK, ENV, FINANCE_DESK_API, PRISMA, SETTINGS, WEBHOOK_EVENTS } from "../../platform/tokens.js";
import { PgWebhookEventStore } from "../../platform/webhook-events.js";
import { httpPlainMailer } from "../../platform/mailer.js";
import { pgEmailSendLog } from "../../platform/email-log.js";
import { pgEmailQuota } from "../../platform/pg-stores.js";
import { BillingController } from "./billing.controller.js";
import { FinanceController } from "./finance.controller.js";

/** HTTP adapter for `billing` (plan v2 Phase 1). BILLING_API is global: practice, content and readiness read Pro from it. */
@Global()
@Module({
  controllers: [BillingController, FinanceController],
  providers: [
    { provide: WEBHOOK_EVENTS, inject: [PRISMA], useFactory: (prisma: PrismaClient) => new PgWebhookEventStore(prisma) },
    {
      provide: BILLING_API,
      inject: [PRISMA, AUDIT_API, CLOCK, ENV, SETTINGS],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock, env: ApiEnv, settings: SettingsPort): BillingApi =>
        createBilling({
          prisma,
          gateway: razorpayFromEnv(env as unknown as Record<string, string | undefined>),
          audit,
          clock,
          live: env.BILLING_LIVE === "true",
          settings,
          invoiceLinkSecret: env.INVOICE_LINK_SECRET,
          play: googlePlayFromEnv(env as unknown as Record<string, string | undefined>),
          playEnabled: env.BILLING_PLAY === "true",
          planIds: planIdsFromEnv(env.RAZORPAY_PLAN_IDS),
          // Receipts by email through the same Brevo/Resend path as sign-in codes.
          mailer: { send: (m) => httpPlainMailer(env, undefined, pgEmailQuota(prisma, clock), undefined, pgEmailSendLog(prisma, clock, env.OTP_PEPPER)).send(m) },
          // Self-serve refund rule: full mock tests started since the payment. Composition root wiring, so billing never
          // reads Exam Hall's tables itself.
          mocksSince: (userId, since) => prisma.mockAttempt.count({ where: { userId, startedAt: { gte: since }, mock: { kind: "full" } } }),
        }),
    },
    {
      // Desk Finance (r22). The refund goes to Razorpay from this server only; the key never leaves the gateway object.
      provide: FINANCE_DESK_API,
      inject: [PRISMA, AUDIT_API, CLOCK, ENV],
      useFactory: (prisma: PrismaClient, audit: AuditApi, clock: Clock, env: ApiEnv): FinanceDeskApi =>
        createFinanceDesk({ prisma, gateway: razorpayFromEnv(env as unknown as Record<string, string | undefined>), audit, clock }),
    },
  ],
  exports: [BILLING_API, FINANCE_DESK_API],
})
export class BillingHttpModule {}
