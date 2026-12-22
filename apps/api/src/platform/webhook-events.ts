import type { PrismaClient } from "@heymey/db";

/** How long a handled event id is remembered. Razorpay retries a failed delivery for about a day. */
export const WEBHOOK_EVENT_TTL_DAYS = 30;
/** How long one delivery may hold an id in "processing". After this a crashed run can be taken over by a retry. */
export const WEBHOOK_LEASE_SECONDS = 120;

/**
 * A provider's event id as a safe table key, or null when the header is missing or odd. Razorpay ids are short and
 * plain; anything else is ignored, so the event is simply handled without the replay check (the payment and
 * subscription handlers repeat safely).
 */
export function normaliseEventId(raw: string | undefined): string | null {
  return raw && /^[A-Za-z0-9_-]{1,64}$/.test(raw) ? raw : null;
}

export type WebhookClaim = "claimed" | "busy" | "done";

/**
 * Webhook events by (source, event id), in two states: "processing" (a delivery holds the id and is running the
 * handler) and "done". The caller claims the id AFTER the signature was verified and BEFORE the handler runs, with one
 * atomic INSERT ... ON CONFLICT, so two identical deliveries at the same instant cannot both run:
 *  - claimed: this delivery owns the id and must call `complete` (success) or `release` (failure, so a retry can run);
 *  - busy: another delivery is running it; answer with a retryable status;
 *  - done: already handled; acknowledge without handling.
 * A "processing" row whose lease ran out (the process died) can be claimed again. Rows are removed by the `cleanup` job.
 */
export class PgWebhookEventStore {
  constructor(private readonly prisma: PrismaClient) {}

  async claim(source: string, eventId: string): Promise<WebhookClaim> {
    const rows = await this.prisma.$queryRaw<{ eventId: string }[]>`
      INSERT INTO "WebhookEvent" ("source", "eventId", "receivedAt", "expiresAt", "status", "leaseUntil")
      VALUES (${source}, ${eventId}, now(), now() + (${WEBHOOK_EVENT_TTL_DAYS} * interval '1 day'), 'processing',
              now() + (${WEBHOOK_LEASE_SECONDS} * interval '1 second'))
      ON CONFLICT ("source", "eventId") DO UPDATE
        SET "receivedAt" = now(), "leaseUntil" = now() + (${WEBHOOK_LEASE_SECONDS} * interval '1 second')
        WHERE "WebhookEvent"."status" = 'processing' AND "WebhookEvent"."leaseUntil" < now()
      RETURNING "eventId"`;
    if (rows.length > 0) return "claimed";
    const current = await this.prisma.$queryRaw<{ status: string }[]>`
      SELECT "status" FROM "WebhookEvent" WHERE "source" = ${source} AND "eventId" = ${eventId}`;
    // No row any more means it was released between the two statements: Razorpay's retry will claim it.
    return current[0]?.status === "done" ? "done" : "busy";
  }

  /** The handler finished: keep the id for the replay window. */
  async complete(source: string, eventId: string): Promise<void> {
    await this.prisma.$executeRaw`
      UPDATE "WebhookEvent" SET "status" = 'done', "leaseUntil" = NULL
      WHERE "source" = ${source} AND "eventId" = ${eventId} AND "status" = 'processing'`;
  }

  /** The handler failed: free the id so Razorpay's retry runs it again. Never touches a finished event. */
  async release(source: string, eventId: string): Promise<void> {
    await this.prisma.$executeRaw`
      DELETE FROM "WebhookEvent" WHERE "source" = ${source} AND "eventId" = ${eventId} AND "status" = 'processing'`;
  }
}

/** Part of the `cleanup` job: deletes expired event ids, at most `limit` per call. */
export async function purgeExpiredWebhookEvents(prisma: PrismaClient, limit: number): Promise<number> {
  return prisma.$executeRaw`DELETE FROM "WebhookEvent" WHERE ctid IN (SELECT ctid FROM "WebhookEvent" WHERE "expiresAt" < now() LIMIT ${limit})`;
}
