import type { PrismaClient } from "@heymey/db";
import { OTP_ABUSE_POLICY } from "@heymey/domain/modules/auth";
import { composeEmailUsage, mailboxHash, type EmailCounterRow, type EmailFailureRow, type EmailLogRow, type EmailUsageReport, type AbuseRefusalRow } from "@heymey/domain/modules/liveops";
import type { Clock } from "@heymey/domain/shared";
import type { ApiEnv } from "./env.js";
import type { EmailSendLog } from "./mailer.js";

/**
 * Postgres side of Desk "Email and OTP usage" (SQL 083): the writer the mailer calls for every attempt, and the reader that
 * feeds the pure report in the liveops module. Rows hold no address and no code; only a 12-character keyed mailbox hash.
 * Both sides fail open: a missing table never stops mail, and the screen then says the recording has not started.
 */

/** Writes one row per attempt. Errors are swallowed after one logged warning: the mail matters more than its record. */
export function pgEmailSendLog(prisma: PrismaClient, clock: Clock, pepper: string, warn: (line: string) => void = (l) => console.warn(l)): EmailSendLog {
  let warned = false;
  return {
    async record(e) {
      try {
        await prisma.$executeRaw`
          INSERT INTO "EmailSendLog" ("sentAt", "provider", "purpose", "outcome", "errorCode", "mailboxHash")
          VALUES (${clock.now().toISOString()}::timestamptz AT TIME ZONE 'UTC', ${e.provider}, ${e.purpose}, ${e.outcome}, ${e.errorCode}, ${mailboxHash(pepper, e.mailbox)})`;
      } catch {
        if (!warned) {
          warned = true;
          warn(JSON.stringify({ level: "warn", event: "email.send_log_unavailable", hint: "run infra/supabase/sql/083_email_send_log.sql" }));
        }
      }
    },
  };
}

type UsageEnv = Pick<ApiEnv, "EMAIL_PROVIDER" | "EMAIL_FALLBACK_PROVIDER" | "SMTP_USER" | "SMTP_PASS" | "BREVO_API_KEY" | "RESEND_API_KEY"> &
  Partial<Pick<ApiEnv, "BREVO_DAILY_LIMIT" | "SMTP_DAILY_LIMIT" | "RESEND_DAILY_LIMIT" | "OTP_DAILY_BUDGET" | "OTP_ABUSE_GUARD">>;

const DAY_KEY_IST = (col: string) => `to_char(${col} AT TIME ZONE 'UTC' AT TIME ZONE 'Asia/Kolkata', 'YYYY-MM-DD')`;

export interface EmailUsageSource {
  report(): Promise<EmailUsageReport>;
}

export function pgEmailUsage(prisma: PrismaClient, clock: Clock, env: UsageEnv): EmailUsageSource {
  return {
    async report() {
      const now = clock.now();
      // Seven IST days back from now, as a UTC instant: midnight IST six days ago.
      const since = new Date(now.getTime() + 330 * 60_000);
      since.setUTCHours(0, 0, 0, 0);
      const from = new Date(since.getTime() - 6 * 86_400_000 - 330 * 60_000);

      let logReady = true;
      let rows: EmailLogRow[] = [];
      let failures: EmailFailureRow[] = [];
      try {
        const grouped = await prisma.$queryRawUnsafe<{ dayKey: string; provider: string; purpose: string; outcome: string; count: bigint | number }[]>(
          `SELECT ${DAY_KEY_IST('"sentAt"')} AS "dayKey", "provider", "purpose", "outcome", count(*) AS "count"
             FROM "EmailSendLog" WHERE "sentAt" >= $1::timestamptz AT TIME ZONE 'UTC' GROUP BY 1, 2, 3, 4`,
          from.toISOString(),
        );
        rows = grouped.map((r) => ({ ...r, count: Number(r.count) }));
        const bad = await prisma.$queryRaw<{ sentAt: Date; provider: string; purpose: string; errorCode: string | null }[]>`
          SELECT "sentAt", "provider", "purpose", "errorCode" FROM "EmailSendLog"
          WHERE "outcome" IN ('failed', 'quota_exhausted') ORDER BY "sentAt" DESC LIMIT 20`;
        failures = bad.map((f) => ({ at: new Date(f.sentAt), provider: f.provider, purpose: f.purpose, errorCode: f.errorCode ?? "unknown" }));
      } catch {
        logReady = false;
      }

      const counters = await prisma.$queryRaw<{ provider: string; dayKey: string; count: number }[]>`
        SELECT "provider", "dayKey", "count" FROM "EmailSendCount"`.then((r) => r.map((c): EmailCounterRow => ({ ...c, count: Number(c.count) }))).catch((): EmailCounterRow[] => []);

      let refusals: AbuseRefusalRow[] = [];
      let blocksActive = 0;
      try {
        const g = await prisma.$queryRawUnsafe<{ dayKey: string; reason: string; count: bigint | number }[]>(
          `SELECT ${DAY_KEY_IST('"at"')} AS "dayKey", "reason", count(*) AS "count"
             FROM "OtpAbuseEvent" WHERE "at" >= $1::timestamptz AT TIME ZONE 'UTC' GROUP BY 1, 2`,
          from.toISOString(),
        );
        refusals = g.map((r) => ({ ...r, count: Number(r.count) }));
        const b = await prisma.$queryRaw<{ n: bigint | number }[]>`SELECT count(*) AS n FROM "OtpAbuseBlock" WHERE "blockedUntil" > now()`;
        blocksActive = Number(b[0]?.n ?? 0);
      } catch {
        // SQL 082 not run: the abuse panel shows zeros and the guard itself already runs without its blocks.
      }

      return composeEmailUsage({
        now,
        rows,
        counters,
        failures,
        abuse: { refusals, blocksActive },
        logReady,
        config: {
          limits: { brevo: env.BREVO_DAILY_LIMIT ?? 300, smtp: env.SMTP_DAILY_LIMIT ?? 500, resend: env.RESEND_DAILY_LIMIT ?? 100 },
          // Booleans only: whether a key exists, never the key.
          configured: { brevo: Boolean(env.BREVO_API_KEY), smtp: Boolean(env.SMTP_USER && env.SMTP_PASS), resend: Boolean(env.RESEND_API_KEY) },
          primary: env.EMAIL_PROVIDER,
          fallback: env.EMAIL_FALLBACK_PROVIDER,
          otpDailyBudget: env.OTP_DAILY_BUDGET ?? OTP_ABUSE_POLICY.budget.defaultDailyTotal,
          signupShare: OTP_ABUSE_POLICY.budget.nonCriticalShare,
          guardEnabled: env.OTP_ABUSE_GUARD !== "off",
        },
      });
    },
  };
}

/** Rows older than 30 days go in the daily `cleanup` job. A missing table counts as 0. */
export async function purgeEmailSendLog(prisma: PrismaClient, limit: number): Promise<number> {
  try {
    return await prisma.$executeRaw`DELETE FROM "EmailSendLog" WHERE "id" IN (SELECT "id" FROM "EmailSendLog" WHERE "sentAt" < now() - interval '30 days' LIMIT ${limit})`;
  } catch {
    return 0;
  }
}
