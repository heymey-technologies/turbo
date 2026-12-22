import { Global, Inject, Module, type OnApplicationShutdown } from "@nestjs/common";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { createDeskInbox, createFlagReaderFor, createSettingsReaderFor } from "@heymey/domain/modules/liveops";
import { systemClock, type Clock } from "@heymey/domain/shared";
import { type ApiEnv, loadApiEnv } from "./env.js";
import { PgIdempotencyStore, PgJobQueue, PgRateLimiter, type JobQueue } from "./pg-stores.js";
import { CLOCK, DESK_INBOX_API, ENV, FLAG_READER, IDEMPOTENCY_STORE, JOB_QUEUE, PRISMA, RATE_LIMITER, SETTINGS } from "./tokens.js";

export type { JobQueue } from "./pg-stores.js";

/**
 * Process-wide singletons. Postgres (Supabase) is the only datastore: rate limits, idempotency, one-time tokens and
 * background jobs all live in tables, so every Vercel function instance is stateless. Connections are lazy, so the app
 * (and the contract test) can boot without a database.
 */
@Global()
@Module({
  providers: [
    { provide: ENV, useFactory: () => loadApiEnv() },
    { provide: PRISMA, inject: [ENV], useFactory: (env: ApiEnv) => createPrismaClient(env.DATABASE_URL) },
    { provide: CLOCK, useValue: systemClock },
    { provide: RATE_LIMITER, inject: [PRISMA], useFactory: (p: PrismaClient) => new PgRateLimiter(p) },
    { provide: IDEMPOTENCY_STORE, inject: [PRISMA], useFactory: (p: PrismaClient) => new PgIdempotencyStore(p) },
    { provide: JOB_QUEUE, inject: [PRISMA], useFactory: (p: PrismaClient): JobQueue => new PgJobQueue(p) },
    // Runtime settings from Postgres, cached 60 s per instance; modules fall back to their code defaults.
    { provide: SETTINGS, inject: [PRISMA, CLOCK], useFactory: (p: PrismaClient, clock: Clock) => createSettingsReaderFor({ prisma: p, clock }) },
    // Feature flags and emergency switches, cached 15 s per instance; the platform guard asks it before gated routes.
    { provide: FLAG_READER, inject: [PRISMA, CLOCK], useFactory: (p: PrismaClient, clock: Clock) => createFlagReaderFor({ prisma: p, clock }) },
    // Desk notices and guided tours (liveops).
    { provide: DESK_INBOX_API, inject: [PRISMA, CLOCK], useFactory: (p: PrismaClient, clock: Clock) => createDeskInbox({ prisma: p, clock }) },
  ],
  exports: [ENV, PRISMA, CLOCK, RATE_LIMITER, IDEMPOTENCY_STORE, JOB_QUEUE, SETTINGS, FLAG_READER, DESK_INBOX_API],
})
export class InfraModule implements OnApplicationShutdown {
  constructor(@Inject(PRISMA) private readonly prisma: PrismaClient) {}

  async onApplicationShutdown(): Promise<void> {
    await this.prisma.$disconnect();
  }
}
