import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/**
 * Scheduled jobs (plan v2 §8). pg_cron + pg_net call POST /v1/internal/jobs/{name} with a shared secret header.
 * Every job is idempotent and does a bounded chunk of work per call; `done: false` means "call again".
 */
export const JOBS_SECRET_HEADER = "x-heymey-jobs-secret";

export const JOB_NAMES = [
  "sunday-reports",
  "cleanup",
  "referral-qualify",
  "readiness-snapshot",
  "exam-alert-fanout",
  "study-reminders",
  "payments-reconcile",
  "deletion-sweep",
  "institutions-sweep",
  "notify-plan",
  "analytics-rollup",
  "engagement-refresh",
  "build-mocks",
  "purge-direct-messages",
] as const;
export const JobName = z.enum(JOB_NAMES);

export const JobResult = z
  .object({
    job: JobName,
    done: z.boolean(),
    /** Counts from this call, e.g. { created: 40, existing: 12 }. Never personal data. */
    counts: z.record(z.string(), z.int()),
    tookMs: z.int(),
  })
  .openapi("JobResult");
