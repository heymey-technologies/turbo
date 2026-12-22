import { createHash, timingSafeEqual } from "node:crypto";
import { Controller, Headers, HttpCode, Inject, Param, Post } from "@nestjs/common";
import { JOBS_SECRET_HEADER, JobName, type JobResult, type z } from "@heymey/contracts";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { AUTH_POLICY, type AuthApi, type OtpMaintenance } from "@heymey/domain/modules/auth";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { ExamHallApi } from "@heymey/domain/modules/exam-hall";
import type { ExamAlertsApi } from "@heymey/domain/modules/exams";
import type { FeedApi } from "@heymey/domain/modules/feed";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { ChatApi, DirectMessagesApi } from "@heymey/domain/modules/squads";
import type { SupportApi } from "@heymey/domain/modules/support";
import type { NotificationsApi } from "@heymey/domain/modules/notifications";
import type { ReadinessApi } from "@heymey/domain/modules/readiness";
import type { ReferralsApi } from "@heymey/domain/modules/referrals";
import type { GuardianApi } from "@heymey/domain/modules/guardian";
import type { InstitutionsApi } from "@heymey/domain/modules/institutions";
import type { AiApi } from "@heymey/domain/modules/ai";
import type { AnalyticsApi } from "@heymey/domain/modules/analytics";
import type { EngagementApi } from "@heymey/domain/modules/engagement";
import type { PrismaClient } from "@heymey/db";
import { DomainError, type Clock } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { purgeExpiredPlatformRows } from "../../platform/pg-stores.js";
import { purgeExpiredWebhookEvents } from "../../platform/webhook-events.js";
import {
  AI_API,
  ANALYTICS_API,
  ENGAGEMENT_API,
  AUDIT_API,
  AUTH_API,
  BILLING_API,
  CHAT_API,
  CLOCK,
  DIRECT_MESSAGES_API,
  ENV,
  EXAM_ALERTS_API,
  EXAM_HALL_API,
  FEED_API,
  GUARDIAN_API,
  INSTITUTIONS_API,
  NOTIFICATIONS_API,
  OTP_MAINTENANCE,
  PRISMA,
  READINESS_API,
  REFERRALS_API,
  SUPPORT_API,
  USERS_API,
} from "../../platform/tokens.js";
import { deletionSweep, fanOutExamAlerts } from "./job-work.js";
import { forgetEngagement } from "../engagement/my-data-export.js";

/** Each call stops starting new work after this, well under the Vercel function limit (25 s). */
const BUDGET_MS = 15_000;
const SUNDAY_REPORTS_PER_CALL = 150;
const CLEANUP_ROWS_PER_TABLE = 5_000;
const REFERRALS_PER_PAGE = 100;
const SNAPSHOTS_PER_CALL = 200;
/** A purchase still pending after this long is asked about at Razorpay. */
const RECONCILE_AFTER_MS = 3_600_000;
const RECONCILE_PAGE = 50;
/** Seats ended per institutions-sweep page. */
const SEATS_PER_PAGE = 200;
/** Unposted photo uploads deleted per cleanup call. */
const UPLOADS_PER_CALL = 200;
/** Learners considered per notify-plan call (one state read per 100). */
const NUDGES_PER_CALL = 1_000;
/** Profiles recomputed per engagement-refresh call. */
const PROFILES_PER_CALL = 500;
/** Expired direct messages deleted per purge call. */
const DIRECT_MESSAGES_PER_CALL = 2_000;
/** Raw analytics rows deleted per table per cleanup call. */
const ANALYTICS_PURGE_ROWS = 5_000;

function sameSecret(expected: string | undefined, provided: string | undefined) {
  if (!expected || !provided) return false;
  const a = createHash("sha256").update(expected, "utf8").digest();
  const b = createHash("sha256").update(provided, "utf8").digest();
  return timingSafeEqual(a, b);
}

/**
 * Scheduled jobs (plan v2 §8): pg_cron + pg_net call these with the shared JOBS_SECRET. Every job is idempotent and does
 * one bounded chunk; `done: false` means the next scheduled call carries on. Each run is audited (counts only).
 */
@Controller()
export class JobsController {
  constructor(
    @Inject(ENV) private readonly env: ApiEnv,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(PRISMA) private readonly prisma: PrismaClient,
    @Inject(AUDIT_API) private readonly audit: AuditApi,
    @Inject(READINESS_API) private readonly readiness: ReadinessApi,
    @Inject(NOTIFICATIONS_API) private readonly notifications: NotificationsApi,
    @Inject(REFERRALS_API) private readonly referrals: ReferralsApi,
    @Inject(OTP_MAINTENANCE) private readonly otps: OtpMaintenance,
    @Inject(EXAM_ALERTS_API) private readonly examAlerts: ExamAlertsApi,
    @Inject(BILLING_API) private readonly billing: BillingApi,
    @Inject(USERS_API) private readonly users: UsersApi,
    @Inject(AUTH_API) private readonly auth: AuthApi,
    @Inject(GUARDIAN_API) private readonly guardian: GuardianApi,
    @Inject(INSTITUTIONS_API) private readonly institutions: InstitutionsApi,
    @Inject(FEED_API) private readonly feed: FeedApi,
    @Inject(ENGAGEMENT_API) private readonly engagement: EngagementApi,
    @Inject(ANALYTICS_API) private readonly analytics: AnalyticsApi,
    @Inject(EXAM_HALL_API) private readonly hall: ExamHallApi,
    @Inject(DIRECT_MESSAGES_API) private readonly direct: DirectMessagesApi,
    @Inject(CHAT_API) private readonly chat: ChatApi,
    @Inject(SUPPORT_API) private readonly support: SupportApi,
    @Inject(AI_API) private readonly ai: AiApi,
  ) {}

  @Post("v1/internal/jobs/:name")
  @HttpCode(200)
  async run(@Param("name") rawName: string, @Headers(JOBS_SECRET_HEADER) secret: string | undefined): Promise<z.infer<typeof JobResult>> {
    if (!sameSecret(this.env.JOBS_SECRET, secret)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    const parsed = JobName.safeParse(rawName);
    if (!parsed.success) throw new DomainError("NOT_FOUND");
    const job = parsed.data;
    const started = this.clock.now().getTime();
    const { done, counts } = await this.work(job, started);
    const result = { job, done, counts, tookMs: this.clock.now().getTime() - started };
    await this.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "job.run", target: `job:${job}`, after: result });
    return result;
  }

  private async work(job: z.infer<typeof JobName>, started: number): Promise<{ done: boolean; counts: Record<string, number> }> {
    switch (job) {
      case "sunday-reports": {
        const r = await this.readiness.buildSundayReports(
          async (userId, reportId) =>
            void (await this.notifications.enqueue({ userId, category: "study", templateKey: "readiness.sunday_report", dedupeKey: `sunday-report:${reportId}` })),
          { maxCreated: SUNDAY_REPORTS_PER_CALL },
        );
        return { done: r.done, counts: { users: r.users, created: r.created, existing: r.existing, failed: r.failed } };
      }
      case "cleanup": {
        const rows = { ...(await purgeExpiredPlatformRows(this.prisma, CLEANUP_ROWS_PER_TABLE)), webhookEvents: await purgeExpiredWebhookEvents(this.prisma, CLEANUP_ROWS_PER_TABLE) };
        const otpCodes = await this.otps.purgeExpiredOtpCodes(new Date(this.clock.now().getTime() - AUTH_POLICY.otpRetentionMs));
        // Pending guardian requests are erased after 7 days (DPDP data minimisation).
        const guardianRequests = await this.guardian.sweepExpired();
        // Photos picked in the composer but never posted are deleted after a day.
        const unpostedImages = await this.feed.sweepUploads(UPLOADS_PER_CALL);
        // Raw product events live 30 days, active-day rows 120 (r23).
        const analytics = await this.analytics.purge(ANALYTICS_PURGE_ROWS);
        // AI usage rows 90 days, expired counters, cached answers and blocks (SQL 080).
        const aiRows = await this.ai.purgeExpired(CLEANUP_ROWS_PER_TABLE);
        const counts = { ...rows, ...aiRows, otpCodes, guardianRequests, unpostedImages, analyticsEvents: analytics.events, analyticsActiveDays: analytics.activeDays };
        const analyticsDone = analytics.events < ANALYTICS_PURGE_ROWS && analytics.activeDays < ANALYTICS_PURGE_ROWS;
        return { done: [...Object.values(rows), ...Object.values(aiRows)].every((n) => n < CLEANUP_ROWS_PER_TABLE) && unpostedImages < UPLOADS_PER_CALL && analyticsDone, counts };
      }
      case "readiness-snapshot": {
        const r = await this.readiness.snapshotAll({ maxWritten: SNAPSHOTS_PER_CALL });
        return { done: r.done, counts: { users: r.users, written: r.written, existing: r.existing, failed: r.failed } };
      }
      case "exam-alert-fanout":
        return fanOutExamAlerts({
          now: () => this.clock.now(),
          exams: this.examAlerts,
          notifications: this.notifications,
          outOfTime: () => this.clock.now().getTime() - started >= BUDGET_MS,
        });
      // r23: the planner replaced the fixed morning reminder; the old name runs the planner so an old schedule never
      // sends a second notification on the same day.
      case "study-reminders":
      case "notify-plan": {
        const r = await this.engagement.planNudges({ maxUsers: NUDGES_PER_CALL });
        return { done: r.done, counts: { users: r.users, ...r.outcomes } };
      }
      case "engagement-refresh": {
        const r = await this.engagement.refreshProfiles({ maxUsers: PROFILES_PER_CALL });
        return { done: r.done, counts: { users: r.users } };
      }
      case "build-mocks": {
        const { done, ...counts } = await this.hall.buildMocks({ budgetMs: BUDGET_MS });
        return { done, counts };
      }
      case "purge-direct-messages": {
        // Reads already hide expired messages; this only frees the space. One bounded chunk per call, safe to repeat.
        const r = await this.direct.purgeExpired(DIRECT_MESSAGES_PER_CALL);
        return { done: r.done, counts: { purged: r.purged } };
      }
      case "analytics-rollup": {
        const r = await this.analytics.rollup();
        return { done: true, counts: r };
      }
      case "payments-reconcile": {
        const r = await this.billing.reconcile({
          olderThanMs: RECONCILE_AFTER_MS,
          limit: RECONCILE_PAGE,
          deadline: () => this.clock.now().getTime() - started >= BUDGET_MS,
        });
        const { done, ...counts } = r;
        return { done, counts };
      }
      case "deletion-sweep":
        return deletionSweep({
          users: this.users,
          sessions: this.auth,
          otps: this.otps,
          credentials: this.otps,
          notifications: this.notifications,
          feed: this.feed,
          // Squad chat photos and Help photos leave storage too; a failure keeps the account due.
          uploads: {
            forgetUser: async (id) => (await this.chat.forgetUserImages(id)).imagesRemoved + (await this.support.forgetUserImages(id)).imagesRemoved,
          },
          institutions: this.institutions,
          billing: this.billing,
          ai: this.ai,
          // Their one-to-one chats go with the rest of their personal data (the count is added to engagementRows).
          engagement: { forgetUser: async (id) => (await forgetEngagement(this.engagement, this.analytics, id)) + (await this.direct.forgetUser(id)) },
          outOfTime: () => this.clock.now().getTime() - started >= BUDGET_MS,
        });
      case "institutions-sweep": {
        // Seats of plans that ended or were cancelled end, and their Pro with them. One page at a time, within budget.
        let ended = 0;
        let more = true;
        while (more && this.clock.now().getTime() - started < BUDGET_MS) {
          const r = await this.institutions.sweep({ limit: SEATS_PER_PAGE });
          ended += r.ended;
          more = r.more;
        }
        return { done: !more, counts: { ended } };
      }
      case "referral-qualify": {
        const counts = { checked: 0, rewarded: 0 };
        let after: string | null = null;
        do {
          const page = await this.referrals.sweep({ after, limit: REFERRALS_PER_PAGE });
          counts.checked += page.checked;
          counts.rewarded += page.rewarded;
          after = page.next;
        } while (after && this.clock.now().getTime() - started < BUDGET_MS);
        return { done: after === null, counts };
      }
    }
  }
}
