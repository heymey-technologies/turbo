import type { PrismaClient } from "@heymey/db";
import type { Clock } from "../../../shared/index.js";
import { summariseBudgetAlerts, type BudgetAlertFlag } from "../domain/rules.js";

const DAY_MS = 24 * 3600 * 1000;
/** User-level rows are shown only when at least this many different people used AI in the window. */
export const MIN_GROUP_SIZE = 5;
/** Usage rows are kept this long, then removed by the `cleanup` job. */
export const USAGE_RETENTION_DAYS = 90;
/** Cached answers and abuse blocks are kept this long after they expire, so a stale answer can still serve an outage. */
export const EXPIRED_RETENTION_DAYS = 30;

export interface AiSpendLimits {
  globalDailyTokens: number;
  globalMonthlyTokens: number;
  globalDailyCostMicroUsd: number;
  globalMonthlyCostMicroUsd: number;
}

export interface AiUsageOverview {
  from: string;
  to: string;
  byFeature: { day: string; task: string; requests: number; failures: number; cached: number; inputTokens: number; outputTokens: number; costMicroUsd: number }[];
  topConsumers: {
    shown: boolean;
    minGroupSize: number;
    distinctUsers: number;
    /** Pseudonym prefixes (8 characters), never an id or an email. Empty unless `shown`. */
    rows: { pseudonym: string; requests: number; tokens: number; costMicroUsd: number }[];
  };
  spend: {
    day: { tokens: number; costMicroUsd: number; tokenCap: number; costCapMicroUsd: number };
    month: { tokens: number; costMicroUsd: number; tokenCap: number; costCapMicroUsd: number };
  };
  /** Staff flag: which 50/80/100% thresholds of the global monthly cap were reached this month (each recorded once). */
  budgetAlerts: { month: string; level: 0 | 50 | 80 | 100; reached: BudgetAlertFlag[] };
}

/** Reads and housekeeping for the AI tables: Desk overview, retention cleanup, account erasure. Counts only. */
export class PrismaAiAdmin {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly clock: Clock,
  ) {}

  async overview(days: number, limits: AiSpendLimits): Promise<AiUsageOverview> {
    const now = this.clock.now();
    const today = now.toISOString().slice(0, 10);
    const from = new Date(now.getTime() - (days - 1) * DAY_MS).toISOString().slice(0, 10);
    const month = today.slice(0, 7);

    const [byFeature, users, spend, markers] = await Promise.all([
      this.prisma.$queryRaw<{ day: string; task: string; requests: bigint; failures: bigint; cached: bigint; input: bigint; output: bigint; cost: bigint }[]>`
        SELECT "day", "task", SUM("requests") AS requests, SUM("failures") AS failures, SUM("cached") AS cached,
               SUM("inputTokens") AS input, SUM("outputTokens") AS output, SUM("costMicroUsd") AS cost
        FROM "AiUsageDaily" WHERE "day" >= ${from} AND "day" <= ${today}
        GROUP BY "day", "task" ORDER BY "day" DESC, "task" ASC`,
      this.prisma.$queryRaw<{ subjectId: string; requests: bigint; tokens: bigint; cost: bigint }[]>`
        SELECT "subjectId", SUM("requests") AS requests, SUM("inputTokens" + "outputTokens") AS tokens, SUM("costMicroUsd") AS cost
        FROM "AiUsageDaily" WHERE "day" >= ${from} AND "day" <= ${today} AND "subjectId" <> ''
        GROUP BY "subjectId" ORDER BY tokens DESC`,
      this.prisma.$queryRaw<{ day: string; tokens: bigint; cost: bigint }[]>`
        SELECT "day", SUM("inputTokens" + "outputTokens") AS tokens, SUM("costMicroUsd") AS cost
        FROM "AiUsageDaily" WHERE "day" >= ${`${month}-01`} AND "day" <= ${today} GROUP BY "day"`,
      this.prisma.$queryRaw<{ key: string }[]>`
        SELECT "key" FROM "AiBudgetCounter" WHERE "scope" = 'global' AND "unit" = 'once' AND "key" LIKE ${`ai:g:${month}:%:alert:%`}`,
    ]);
    const alerts = summariseBudgetAlerts(markers.map((m) => m.key), month);

    const shown = users.length >= MIN_GROUP_SIZE;
    const sum = (rows: { tokens: bigint; cost: bigint }[]) => ({ tokens: rows.reduce((a, r) => a + Number(r.tokens), 0), costMicroUsd: rows.reduce((a, r) => a + Number(r.cost), 0) });
    return {
      from,
      to: today,
      byFeature: byFeature.map((r) => ({ day: r.day, task: r.task, requests: Number(r.requests), failures: Number(r.failures), cached: Number(r.cached), inputTokens: Number(r.input), outputTokens: Number(r.output), costMicroUsd: Number(r.cost) })),
      topConsumers: {
        shown,
        minGroupSize: MIN_GROUP_SIZE,
        distinctUsers: users.length,
        rows: shown ? users.slice(0, 10).map((u) => ({ pseudonym: u.subjectId.slice(0, 8), requests: Number(u.requests), tokens: Number(u.tokens), costMicroUsd: Number(u.cost) })) : [],
      },
      budgetAlerts: { month, level: alerts.level, reached: alerts.alerts },
      spend: {
        day: { ...sum(spend.filter((r) => r.day === today)), tokenCap: limits.globalDailyTokens, costCapMicroUsd: limits.globalDailyCostMicroUsd },
        month: { ...sum(spend), tokenCap: limits.globalMonthlyTokens, costCapMicroUsd: limits.globalMonthlyCostMicroUsd },
      },
    };
  }

  /** The `cleanup` job step: removes expired rows, at most `limit` per table. Returns counts. */
  async purgeExpired(limit: number): Promise<{ aiUsage: number; aiCounters: number; aiAnswers: number; aiBlocks: number; aiRuns: number; aiAbuseState: number }> {
    const now = this.clock.now();
    const keepAfter = (days: number) => new Date(now.getTime() - days * DAY_MS);
    const usageCutoff = keepAfter(USAGE_RETENTION_DAYS).toISOString().slice(0, 10);
    const staleCutoff = keepAfter(EXPIRED_RETENTION_DAYS);
    return {
      aiUsage: await this.prisma.$executeRaw`DELETE FROM "AiUsageDaily" WHERE ctid IN (SELECT ctid FROM "AiUsageDaily" WHERE "day" < ${usageCutoff} LIMIT ${limit})`,
      aiCounters: await this.prisma.$executeRaw`DELETE FROM "AiBudgetCounter" WHERE ctid IN (SELECT ctid FROM "AiBudgetCounter" WHERE "expiresAt" < ${now} LIMIT ${limit})`,
      aiAnswers: await this.prisma.$executeRaw`DELETE FROM "AiAnswerCache" WHERE ctid IN (SELECT ctid FROM "AiAnswerCache" WHERE "expiresAt" < ${staleCutoff} LIMIT ${limit})`,
      aiBlocks: await this.prisma.$executeRaw`DELETE FROM "AiAbuseBlock" WHERE ctid IN (SELECT ctid FROM "AiAbuseBlock" WHERE "until" < ${staleCutoff} LIMIT ${limit})`,
      aiRuns: await this.prisma.$executeRaw`DELETE FROM "AiInFlightRun" WHERE ctid IN (SELECT ctid FROM "AiInFlightRun" WHERE "leaseUntil" < ${now} LIMIT ${limit})`,
      aiAbuseState: await this.prisma.$executeRaw`DELETE FROM "AiAbuseState" WHERE ctid IN (SELECT ctid FROM "AiAbuseState" WHERE "expiresAt" < ${now} LIMIT ${limit})`,
    };
  }

  /** Account erasure: every row that carries this pseudonym. Safe to repeat. Returns the number of rows removed. */
  async forgetSubject(subjectId: string): Promise<number> {
    const [a, b, c, d, e] = await Promise.all([
      this.prisma.aiUsageDaily.deleteMany({ where: { subjectId } }),
      this.prisma.aiBudgetCounter.deleteMany({ where: { subjectId } }),
      this.prisma.aiAbuseBlock.deleteMany({ where: { subjectId } }),
      this.prisma.aiInFlightRun.deleteMany({ where: { subjectId } }),
      this.prisma.$executeRaw`DELETE FROM "AiAbuseState" WHERE "subjectId" = ${subjectId}`,
    ]);
    return a.count + b.count + c.count + d.count + e;
  }
}
