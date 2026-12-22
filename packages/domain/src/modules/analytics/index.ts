/**
 * Public API of the `analytics` module. First-party product analytics: consent-gated event ingestion (adults only, no
 * personal data), a daily rollup into aggregates, TTL cleanup, and the Desk Growth engagement cards.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import type { Clock } from "../../shared/clock.js";
import * as svc from "./application/analytics-service.js";
import type { AnalyticsConsentReader, AnalyticsRepository } from "./application/analytics-service.js";
import { PrismaAnalyticsRepository } from "./infrastructure/prisma-analytics.js";

export const AnalyticsModule = { name: "analytics" } as const;

export { CORE_ACTIONS, EVENT_NAMES, MAX_EVENTS_PER_BATCH, sanitizeEvent, type EventName } from "./domain/events.js";
export { engagementCards, MIN_GROUP_SIZE, type DailyRow, type EngagementCard } from "./domain/cards.js";
export { RAW_EVENT_TTL_DAYS, ACTIVE_DAY_TTL_DAYS } from "./application/analytics-service.js";
export type { AnalyticsConsentReader, AnalyticsRepository, EventRow } from "./application/analytics-service.js";

export interface AnalyticsApi {
  ingest(userId: string, who: { minor: boolean }, body: Parameters<typeof svc.ingest>[3]): ReturnType<typeof svc.ingest>;
  rollup(): ReturnType<typeof svc.rollup>;
  purge(limit: number): ReturnType<typeof svc.purge>;
  /** Daily aggregates for [fromDay, toDay] (IST). Aggregates only. */
  daily(fromDay: string, toDay: string): ReturnType<AnalyticsRepository["daily"]>;
  forgetUser(userId: string): Promise<number>;
}

export function createAnalyticsModule(
  deps: ({ prisma: PrismaClient } | { repository: AnalyticsRepository }) & { clock: Clock; consent: AnalyticsConsentReader },
): AnalyticsApi {
  const d: svc.AnalyticsDeps = {
    repo: "repository" in deps ? deps.repository : new PrismaAnalyticsRepository(deps.prisma),
    clock: deps.clock,
    consent: deps.consent,
  };
  return {
    ingest: (u, w, b) => svc.ingest(d, u, w, b),
    rollup: () => svc.rollup(d),
    purge: (limit) => svc.purge(d, limit),
    daily: (f, t) => d.repo.daily(f, t),
    forgetUser: (u) => d.repo.forgetUser(u),
  };
}
