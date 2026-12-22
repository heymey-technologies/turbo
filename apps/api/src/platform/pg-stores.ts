import { purgeEmailSendLog } from "./email-log.js";
import type { PrismaClient } from "@heymey/db";
import type { OneTimeTokenStore } from "@heymey/domain/modules/auth";
import { istDayKey, type Clock, type RateLimiter } from "@heymey/domain/shared";
import type { EmailQuota } from "./mailer.js";

/**
 * Postgres-backed platform stores. They replace Valkey (rate limits, idempotency, one-time tokens) and BullMQ (jobs)
 * so the API runs stateless on Vercel with Supabase as the only datastore. Every method is one atomic statement.
 */

/** Fixed-window rate limiter: one upsert that starts a new window when the old one has ended. */
export class PgRateLimiter implements RateLimiter {
  constructor(private readonly prisma: PrismaClient) {}

  async hit(key: string, limit: number, windowSeconds: number): Promise<{ allowed: boolean; retryAfterSeconds: number; count: number }> {
    const rows = await this.prisma.$queryRaw<{ count: number; retry: number }[]>`
      INSERT INTO "RateLimitCounter" ("key", "count", "resetAt")
      VALUES (${key}, 1, now() + (${windowSeconds} * interval '1 second'))
      ON CONFLICT ("key") DO UPDATE SET
        "count"   = CASE WHEN "RateLimitCounter"."resetAt" <= now() THEN 1 ELSE "RateLimitCounter"."count" + 1 END,
        "resetAt" = CASE WHEN "RateLimitCounter"."resetAt" <= now() THEN now() + (${windowSeconds} * interval '1 second')
                         ELSE "RateLimitCounter"."resetAt" END
      RETURNING "count", GREATEST(1, CEIL(EXTRACT(EPOCH FROM ("resetAt" - now()))))::int AS retry`;
    const row = rows[0];
    const count = Number(row?.count ?? 0);
    return { allowed: count <= limit, retryAfterSeconds: Number(row?.retry ?? windowSeconds), count };
  }
}

export type BeginResult =
  | { kind: "new" }
  | { kind: "replay"; status: number; body: unknown }
  | { kind: "conflict" }
  | { kind: "in_progress" };

const PENDING_SECONDS = 60;

/** Idempotency-Key store in Postgres. status 0 = "pending" marker; it expires after 60 s so a crashed request can retry. */
export class PgIdempotencyStore {
  constructor(private readonly prisma: PrismaClient) {}

  async begin(scope: string, key: string, hash: string): Promise<BeginResult> {
    // Take over a dead pending marker or an expired record; otherwise insert. Returns a row only when we own the key.
    const mine = await this.prisma.$queryRaw<{ scope: string }[]>`
      INSERT INTO "IdempotencyRecord" ("scope", "key", "requestHash", "status", "body", "createdAt", "expiresAt")
      VALUES (${scope}, ${key}::uuid, ${hash}, 0, 'null'::jsonb, now(), now() + (${PENDING_SECONDS} * interval '1 second'))
      ON CONFLICT ("scope", "key") DO UPDATE SET
        "requestHash" = EXCLUDED."requestHash", "status" = 0, "body" = 'null'::jsonb,
        "createdAt" = now(), "expiresAt" = EXCLUDED."expiresAt"
      WHERE "IdempotencyRecord"."expiresAt" <= now()
      RETURNING "scope"`;
    if (mine.length > 0) return { kind: "new" };

    const rows = await this.prisma.$queryRaw<{ requestHash: string; status: number; body: unknown }[]>`
      SELECT "requestHash", "status", "body" FROM "IdempotencyRecord"
      WHERE "scope" = ${scope} AND "key" = ${key}::uuid`;
    const stored = rows[0];
    if (!stored) return this.begin(scope, key, hash); // deleted between the two statements
    if (stored.requestHash !== hash) return { kind: "conflict" };
    if (stored.status === 0) return { kind: "in_progress" };
    return { kind: "replay", status: stored.status, body: stored.body };
  }

  async complete(scope: string, key: string, hash: string, status: number, body: unknown, ttlSeconds: number): Promise<void> {
    await this.prisma.$executeRaw`
      UPDATE "IdempotencyRecord"
      SET "status" = ${status}, "body" = ${JSON.stringify(body ?? null)}::jsonb,
          "expiresAt" = now() + (${ttlSeconds} * interval '1 second')
      WHERE "scope" = ${scope} AND "key" = ${key}::uuid AND "requestHash" = ${hash}`;
  }

  /** The handler failed: forget the key so the client can retry. */
  async abandon(scope: string, key: string): Promise<void> {
    await this.prisma.$executeRaw`
      DELETE FROM "IdempotencyRecord" WHERE "scope" = ${scope} AND "key" = ${key}::uuid AND "status" = 0`;
  }
}

/** A JWT id may be consumed once. True for the first caller. Fails closed: a database error rejects the request. */
export function pgOneTimeTokens(prisma: PrismaClient): OneTimeTokenStore {
  return {
    async consume(jti, ttlSeconds) {
      const rows = await prisma.$queryRaw<{ jti: string }[]>`
        INSERT INTO "OneTimeToken" ("jti", "expiresAt") VALUES (${jti}, now() + (${Math.max(1, Math.ceil(ttlSeconds))} * interval '1 second'))
        ON CONFLICT ("jti") DO UPDATE SET "expiresAt" = EXCLUDED."expiresAt" WHERE "OneTimeToken"."expiresAt" <= now()
        RETURNING "jti"`;
      return rows.length > 0;
    },
  };
}

export interface JobQueue {
  add(queue: string, name: string, data: Record<string, unknown>, opts?: { delayMs?: number; jobId?: string }): Promise<void>;
  close(): Promise<void>;
}

/** Jobs go into "JobQueueItem". A duplicate `jobId` is ignored, which keeps fan-out events exactly-once. */
export class PgJobQueue implements JobQueue {
  constructor(private readonly prisma: PrismaClient) {}

  async add(queue: string, name: string, data: Record<string, unknown>, opts?: { delayMs?: number; jobId?: string }): Promise<void> {
    const delay = Math.max(0, opts?.delayMs ?? 0);
    await this.prisma.$executeRaw`
      INSERT INTO "JobQueueItem" ("queue", "name", "jobId", "data", "runAt")
      VALUES (${queue}, ${name}, ${opts?.jobId ?? null}, ${JSON.stringify(data)}::jsonb, now() + (${delay} * interval '1 millisecond'))
      ON CONFLICT ("jobId") DO NOTHING`;
  }

  async close(): Promise<void> {}
}

/**
 * Job `cleanup`: deletes expired platform rows (idempotency records, rate-limit windows, one-time token marks), at most
 * `limit` per table per call so one call stays short. Returns how many rows went from each table.
 */
export async function purgeExpiredPlatformRows(prisma: PrismaClient, limit: number) {
  const [idempotency, rateLimits, oneTimeTokens, roomSignals, endedRooms, emailCounts, passkeyCeremonies, otpAbuse, emailSendLog] = await Promise.all([
    prisma.$executeRaw`DELETE FROM "IdempotencyRecord" WHERE ctid IN (SELECT ctid FROM "IdempotencyRecord" WHERE "expiresAt" < now() LIMIT ${limit})`,
    prisma.$executeRaw`DELETE FROM "RateLimitCounter" WHERE ctid IN (SELECT ctid FROM "RateLimitCounter" WHERE "resetAt" < now() LIMIT ${limit})`,
    prisma.$executeRaw`DELETE FROM "OneTimeToken" WHERE ctid IN (SELECT ctid FROM "OneTimeToken" WHERE "expiresAt" < now() LIMIT ${limit})`,
    // Cam study rooms (ADR 0016): signalling text lives at most 10 minutes; rooms past their end time are closed.
    prisma.$executeRaw`DELETE FROM "RoomSignal" WHERE ctid IN (SELECT ctid FROM "RoomSignal" WHERE "createdAt" < now() - interval '10 minutes' LIMIT ${limit})`,
    prisma.$executeRaw`UPDATE "Room" SET "status" = 'closed', "closedAt" = now(), "closedBy" = 'time' WHERE "id" IN (SELECT "id" FROM "Room" WHERE "status" = 'open' AND "endsAt" < now() LIMIT ${limit})`,
    // r24: daily email counts are kept a week; passkey ceremonies live 5 minutes.
    prisma.$executeRaw`DELETE FROM "EmailSendCount" WHERE "dayKey" < to_char((now() AT TIME ZONE 'Asia/Kolkata') - interval '7 days', 'YYYY-MM-DD')`,
    prisma.$executeRaw`DELETE FROM "PasskeyChallenge" WHERE ctid IN (SELECT ctid FROM "PasskeyChallenge" WHERE "expiresAt" < now() LIMIT ${limit})`,
    // Code-request abuse log: events 30 days, blocks and their strike counts once idle for 7 days. Missing tables (SQL 082 not run yet) count as 0.
    purgeOtpAbuse(prisma, limit),
    // Email send log (SQL 083): 30 days.
    purgeEmailSendLog(prisma, limit),
  ]);
  return { idempotency, rateLimits, oneTimeTokens, roomSignals, endedRooms, emailCounts, passkeyCeremonies, otpAbuse, emailSendLog };
}

/**
 * Daily email counter per provider (r24). One atomic upsert: counts the send only while the provider is under
 * `limit` for today's IST day, and answers whether it did. The day comes from the injected clock.
 */
export function pgEmailQuota(prisma: PrismaClient, clock: Clock): EmailQuota {
  return {
    async reserve(provider, limit) {
      if (limit <= 0) return false;
      const day = istDayKey(clock.now());
      const rows = await prisma.$queryRaw<{ count: number }[]>`
        INSERT INTO "EmailSendCount" ("provider", "dayKey", "count") VALUES (${provider}, ${day}, 1)
        ON CONFLICT ("provider", "dayKey") DO UPDATE SET "count" = "EmailSendCount"."count" + 1
        WHERE "EmailSendCount"."count" < ${limit}
        RETURNING "count"`;
      return rows.length > 0;
    },
  };
}

async function purgeOtpAbuse(prisma: PrismaClient, limit: number): Promise<number> {
  try {
    const events = await prisma.$executeRaw`DELETE FROM "OtpAbuseEvent" WHERE "id" IN (SELECT "id" FROM "OtpAbuseEvent" WHERE "at" < now() - interval '30 days' LIMIT ${limit})`;
    const blocks = await prisma.$executeRaw`DELETE FROM "OtpAbuseBlock" WHERE "subject" IN (SELECT "subject" FROM "OtpAbuseBlock" WHERE "updatedAt" < now() - interval '7 days' AND ("blockedUntil" IS NULL OR "blockedUntil" < now()) LIMIT ${limit})`;
    return events + blocks;
  } catch {
    return 0;
  }
}
