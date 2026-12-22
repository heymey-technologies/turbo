import { randomUUID } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import type { AbuseSignal, AbuseSignalPort, AbuseState, AbuseStateStore, AnswerStore, BudgetStore, CachedAnswer, InFlightCounter, UsageRecord, UsageRecorder } from "@heymey/ai-gateway";
import type { Clock } from "../../../shared/index.js";
import { describeCounterKey } from "../domain/rules.js";

/**
 * Postgres-backed ports for the AI guard layer (SQL 080). Every timestamp comes from the injected server clock and is
 * passed as a parameter, never read from the database or the process. No prompt or answer text of a learner is stored.
 */

const ts = (ms: number) => new Date(ms);

export class PrismaBudgetStore implements BudgetStore {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly clock: Clock,
  ) {}

  /** One UPSERT. An expired row restarts from `delta`. The value never goes below 0 (a refund cannot go negative). */
  async add(key: string, delta: number, ttlMs: number): Promise<number> {
    const now = this.clock.now();
    const info = describeCounterKey(key);
    const rows = await this.prisma.$queryRaw<{ used: bigint }[]>`
      INSERT INTO "AiBudgetCounter" ("key", "scope", "period", "unit", "subjectId", "used", "expiresAt")
      VALUES (${key}, ${info.scope}, ${info.period}, ${info.unit}, ${info.subjectId}, GREATEST(0, ${delta}::bigint), ${ts(now.getTime() + ttlMs)})
      ON CONFLICT ("key") DO UPDATE SET
        "used" = CASE WHEN "AiBudgetCounter"."expiresAt" <= ${now} THEN GREATEST(0, ${delta}::bigint) ELSE GREATEST(0, "AiBudgetCounter"."used" + ${delta}::bigint) END,
        "expiresAt" = GREATEST("AiBudgetCounter"."expiresAt", ${ts(now.getTime() + ttlMs)})
      RETURNING "used"`;
    return Number(rows[0]?.used ?? 0);
  }

  /**
   * The atomic spend: add `delta` only if the result stays within `limit`, in ONE statement (the same shape as the
   * Sparks spend fix). Two requests at the same instant cannot both pass. Returns null when it would cross the limit.
   */
  async tryAdd(key: string, delta: number, ttlMs: number, limit: number): Promise<number | null> {
    if (delta > limit) return null;
    const now = this.clock.now();
    const info = describeCounterKey(key);
    const rows = await this.prisma.$queryRaw<{ used: bigint }[]>`
      INSERT INTO "AiBudgetCounter" ("key", "scope", "period", "unit", "subjectId", "used", "expiresAt")
      VALUES (${key}, ${info.scope}, ${info.period}, ${info.unit}, ${info.subjectId}, GREATEST(0, ${delta}::bigint), ${ts(now.getTime() + ttlMs)})
      ON CONFLICT ("key") DO UPDATE SET
        "used" = CASE WHEN "AiBudgetCounter"."expiresAt" <= ${now} THEN GREATEST(0, ${delta}::bigint) ELSE GREATEST(0, "AiBudgetCounter"."used" + ${delta}::bigint) END,
        "expiresAt" = GREATEST("AiBudgetCounter"."expiresAt", ${ts(now.getTime() + ttlMs)})
      WHERE "AiBudgetCounter"."expiresAt" <= ${now} OR "AiBudgetCounter"."used" + ${delta}::bigint <= ${limit}::bigint
      RETURNING "used"`;
    return rows.length === 0 ? null : Number(rows[0]?.used);
  }

  /** Current value of a counter, 0 when it is missing or expired. Read only. */
  async peek(key: string): Promise<number> {
    const now = this.clock.now();
    const rows = await this.prisma.$queryRaw<{ used: bigint }[]>`SELECT "used" FROM "AiBudgetCounter" WHERE "key" = ${key} AND "expiresAt" > ${now}`;
    return Number(rows[0]?.used ?? 0);
  }

  /** True only for the caller that created (or renewed an expired) marker. Used so each alert fires once per period. */
  async once(key: string, ttlMs: number): Promise<boolean> {
    const now = this.clock.now();
    const info = describeCounterKey(key);
    const rows = await this.prisma.$queryRaw<{ key: string }[]>`
      INSERT INTO "AiBudgetCounter" ("key", "scope", "period", "unit", "subjectId", "used", "expiresAt")
      VALUES (${key}, ${info.scope}, ${info.period}, 'once', ${info.subjectId}, 1, ${ts(now.getTime() + ttlMs)})
      ON CONFLICT ("key") DO UPDATE SET "used" = 1, "expiresAt" = ${ts(now.getTime() + ttlMs)}
      WHERE "AiBudgetCounter"."expiresAt" <= ${now}
      RETURNING "key"`;
    return rows.length > 0;
  }
}

export class PrismaAnswerStore implements AnswerStore {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly clock: Clock,
  ) {}

  async get(key: string, opts?: { allowStale?: boolean }): Promise<CachedAnswer | undefined> {
    const row = await this.prisma.aiAnswerCache.findUnique({ where: { cacheKey: key } });
    if (!row) return undefined;
    if (row.expiresAt.getTime() <= this.clock.now().getTime() && !opts?.allowStale) return undefined;
    return { text: row.text, model: row.model };
  }

  async set(key: string, value: CachedAnswer, ttlMs: number): Promise<void> {
    const now = this.clock.now();
    const data = { text: value.text, model: value.model, createdAt: now, expiresAt: ts(now.getTime() + ttlMs) };
    await this.prisma.aiAnswerCache.upsert({ where: { cacheKey: key }, create: { cacheKey: key, ...data }, update: data });
  }
}

const FAILED = new Set(["error", "timeout", "unavailable"]);

/** One row per (UTC day, feature, model, pseudonym), added to with a single UPSERT. */
export class PrismaUsageRecorder implements UsageRecorder {
  constructor(private readonly prisma: PrismaClient) {}

  async record(rec: UsageRecord): Promise<void> {
    const day = ts(rec.at).toISOString().slice(0, 10);
    const failed = FAILED.has(rec.outcome) ? 1 : 0;
    const cached = rec.cached ? 1 : 0;
    await this.prisma.$executeRaw`
      INSERT INTO "AiUsageDaily" ("day", "task", "model", "subjectId", "inputTokens", "outputTokens", "costMicroUsd", "requests", "failures", "cached")
      VALUES (${day}, ${rec.task}, ${rec.model}, ${rec.subjectId ?? ""}, ${rec.inputTokens}::bigint, ${rec.outputTokens}::bigint, ${rec.costMicroUsd}::bigint, 1, ${failed}, ${cached})
      ON CONFLICT ("day", "task", "model", "subjectId") DO UPDATE SET
        "inputTokens" = "AiUsageDaily"."inputTokens" + ${rec.inputTokens}::bigint,
        "outputTokens" = "AiUsageDaily"."outputTokens" + ${rec.outputTokens}::bigint,
        "costMicroUsd" = "AiUsageDaily"."costMicroUsd" + ${rec.costMicroUsd}::bigint,
        "requests" = "AiUsageDaily"."requests" + 1,
        "failures" = "AiUsageDaily"."failures" + ${failed},
        "cached" = "AiUsageDaily"."cached" + ${cached}`;
  }
}

/** Throttle and block state shared by every instance. Holds the pseudonym, the end time and a reason code only. */
export class PrismaAbuseState implements AbuseSignalPort {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly clock: Clock,
  ) {}

  async emit(signal: AbuseSignal): Promise<void> {
    if (signal.subjectId === "anon") return;
    const until = ts(signal.until);
    await this.prisma.aiAbuseBlock.upsert({
      where: { subjectId: signal.subjectId },
      create: { subjectId: signal.subjectId, until, reason: signal.kind, createdAt: this.clock.now() },
      update: { until, reason: signal.kind },
    });
  }

  async activeUntil(subjectId: string): Promise<Date | null> {
    const row = await this.prisma.aiAbuseBlock.findUnique({ where: { subjectId } });
    return row && row.until.getTime() > this.clock.now().getTime() ? row.until : null;
  }
}

/** Concurrency cap for agent runs. Each running loop is a row with a lease, so a crashed run frees its slot by itself. */
export class PrismaInFlightCounter implements InFlightCounter {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly clock: Clock,
    private readonly leaseMs = 120_000,
  ) {}

  async increment(subject: string): Promise<number> {
    const now = this.clock.now();
    await this.prisma.aiInFlightRun.create({ data: { runId: randomUUID(), subjectId: subject, leaseUntil: ts(now.getTime() + this.leaseMs) } });
    return this.prisma.aiInFlightRun.count({ where: { subjectId: subject, leaseUntil: { gt: now } } });
  }

  async decrement(subject: string): Promise<void> {
    await this.prisma.$executeRaw`
      DELETE FROM "AiInFlightRun" WHERE "runId" = (
        SELECT "runId" FROM "AiInFlightRun" WHERE "subjectId" = ${subject} ORDER BY "leaseUntil" ASC LIMIT 1)`;
  }
}

const ABUSE_STATE_TTL_MS = 24 * 3600 * 1000;

/**
 * Abuse-detection counters shared by every instance (SQL 081). One row per pseudonym with the recent times, prompt
 * hashes and outcomes. Read-modify-write, so two requests in the same few milliseconds can lose one count: the limits
 * are soft thresholds, and the hard caps (budget, plan limit) are atomic elsewhere.
 */
export class PrismaAbuseStateStore implements AbuseStateStore {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly clock: Clock,
  ) {}

  async load(subjectId: string): Promise<AbuseState | undefined> {
    const now = this.clock.now();
    const rows = await this.prisma.$queryRaw<{ state: AbuseState }[]>`
      SELECT "state" FROM "AiAbuseState" WHERE "subjectId" = ${subjectId} AND "expiresAt" > ${now}`;
    return rows[0]?.state;
  }

  async save(subjectId: string, state: AbuseState): Promise<void> {
    const now = this.clock.now();
    const expiresAt = ts(Math.max(state.blockedUntil, now.getTime()) + ABUSE_STATE_TTL_MS);
    await this.prisma.$executeRaw`
      INSERT INTO "AiAbuseState" ("subjectId", "state", "updatedAt", "expiresAt")
      VALUES (${subjectId}, ${JSON.stringify(state)}::jsonb, ${now}, ${expiresAt})
      ON CONFLICT ("subjectId") DO UPDATE SET "state" = EXCLUDED."state", "updatedAt" = EXCLUDED."updatedAt", "expiresAt" = EXCLUDED."expiresAt"`;
  }
}
