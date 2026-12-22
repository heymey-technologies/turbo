import type { ApproveExamChangeBody, SiteChangeWebhookBody, z } from "@heymey/contracts";
import type { PrismaClient } from "@heymey/db";
import type { Clock } from "../../../shared/clock.js";
import type { EventPublisher } from "../../../shared/ports.js";
import type { SettingsPort } from "../../../shared/settings.js";
import type { ExamAlertDto, ExamChangeDto, ExamChangeStatus } from "../domain/exam-alerts.js";
import { PrismaExamAlertsRepository, createWebhookSecretVerifier } from "../infrastructure/prisma-exam-alerts-repository.js";
import * as uc from "./exam-alerts.js";

/** Exam Alerts slice of the exams public API (BOLT-0014). Kept apart from ExamsApi so catalogue bolts don't collide. */
export interface ExamAlertsApi {
  receiveSiteChange(secret: string | undefined, parse: () => z.infer<typeof SiteChangeWebhookBody>): Promise<{ received: boolean }>;
  /** Papers service: official notices become pending Exam changes. The caller checks the papers secret. */
  ingestNotices(items: uc.NoticeInput[]): Promise<{ created: number; duplicates: number; refused: string[]; published?: number }>;
  listChanges(q: { status: ExamChangeStatus; cursor?: string | undefined; limit: number }): Promise<uc.Page<ExamChangeDto>>;
  /** `inTx` runs inside the review transaction (audit row, SEC-P2-M1). */
  approve(reviewerId: string, changeId: string, body: z.infer<typeof ApproveExamChangeBody>, inTx?: uc.ReviewTxHook): Promise<ExamChangeDto>;
  reject(reviewerId: string, changeId: string, reason: string, inTx?: uc.ReviewTxHook): Promise<ExamChangeDto>;
  myAlerts(userId: string, q: { cursor?: string | undefined; limit: number }): Promise<uc.Page<ExamAlertDto>>;
  /** Worker composition root: who follows an exam (UserExamChoice). */
  followersOf(examCode: string): Promise<string[]>;
  /** Fan-out job: alerts published since `since`, oldest first. */
  recentAlerts(since: Date, limit: number): Promise<{ id: string; examCode: string }[]>;
}

export function createExamAlertsModule(
  deps: ({ prisma: PrismaClient } | { repository: uc.ExamAlertsRepository }) & {
    clock: Clock;
    events: EventPublisher;
    /** CHANGEDETECTION_WEBHOOK_SECRET; omit in processes that don't receive the webhook (always refuses). */
    webhookSecret?: string;
    /** Reads exam_alerts.auto_publish (D-2026-12-02-02); without it nothing is published automatically. */
    settings?: SettingsPort;
  },
): ExamAlertsApi {
  const repo = "repository" in deps ? deps.repository : new PrismaExamAlertsRepository(deps.prisma);
  const verify = deps.webhookSecret ? createWebhookSecretVerifier(deps.webhookSecret) : () => false;
  const settings = deps.settings;
  const prisma = "prisma" in deps ? deps.prisma : null;
  const auto: uc.ExamAlertsDeps["auto"] = settings && prisma
    ? {
      enabled: async () => (await settings.int("exam_alerts.auto_publish", 0)) === 1,
      // AutomationLog (sql 022) is shared with content; undo there removes the alert and reopens its change.
      log: async (alertId, examCode, title) => {
        await prisma.$executeRaw`INSERT INTO "AutomationLog" ("kind", "ref", "examCode", "summary", "payload")
          VALUES ('alert_published', ${alertId}, ${examCode}, ${`Published an Exam Alert from the official page: ${title}`.slice(0, 300)}, '{}'::jsonb)`;
      },
    }
    : undefined;
  const d: uc.ExamAlertsDeps = { repo, clock: deps.clock, events: deps.events, verifySecret: verify, auto };
  return {
    receiveSiteChange: (s, p) => uc.receiveSiteChange(d, s, p),
    ingestNotices: (items) => uc.ingestNotices(d, items),
    listChanges: (q) => uc.listChanges(d, q),
    approve: (r, id, b, h) => uc.approveChange(d, r, id, b, h),
    reject: (r, id, reason, h) => uc.rejectChange(d, r, id, reason, h),
    myAlerts: (u, q) => uc.myExamAlerts(d, u, q),
    followersOf: (code) => repo.followersOf(code),
    recentAlerts: (since, limit) => repo.alertsSince(since, limit),
  };
}
