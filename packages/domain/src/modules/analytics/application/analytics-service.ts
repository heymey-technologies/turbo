import { istDayKey, type Clock } from "../../../shared/clock.js";
import { MAX_EVENTS_PER_BATCH, sanitizeEvent, type PropValue } from "../domain/events.js";
import type { DailyRow } from "../domain/cards.js";

export interface EventRow {
  userId: string;
  name: string;
  props: Record<string, PropValue>;
  at: Date;
  istDay: string;
}

/** Port: the analytics module's own tables. */
export interface AnalyticsRepository {
  /** Stores events and marks the learner active on each event's IST day (sessions = session_start count). */
  insert(rows: readonly EventRow[]): Promise<void>;
  /** Recomputes the aggregates of one IST day (idempotent upsert). Returns rows written. */
  rollup(istDay: string): Promise<number>;
  daily(fromDay: string, toDay: string): Promise<DailyRow[]>;
  /** TTL: raw events older than `eventsBefore`, active days older than `activeBefore`; at most `limit` rows each. */
  purge(a: { eventsBefore: Date; activeBefore: string; limit: number }): Promise<{ events: number; activeDays: number }>;
  forgetUser(userId: string): Promise<number>;
}

/** Port: has the learner agreed to product analytics (consent purpose product_research)? */
export interface AnalyticsConsentReader {
  analyticsGranted(userId: string): Promise<boolean>;
}

export interface AnalyticsDeps {
  repo: AnalyticsRepository;
  clock: Clock;
  consent: AnalyticsConsentReader;
}

export const RAW_EVENT_TTL_DAYS = 30;
export const ACTIVE_DAY_TTL_DAYS = 120;
const DAY_MS = 86_400_000;

/**
 * POST /v1/me/events. Adults with analytics consent only (DPDP: no behavioural analytics for under-18s); otherwise
 * every event is dropped and nothing is stored.
 */
export async function ingest(
  d: AnalyticsDeps,
  userId: string,
  who: { minor: boolean },
  body: { events: { name: string; at: string; props?: Record<string, unknown> | undefined }[] },
) {
  if (who.minor || !(await d.consent.analyticsGranted(userId))) return { accepted: 0, dropped: body.events.length };
  const now = d.clock.now();
  const rows: EventRow[] = [];
  for (const e of body.events.slice(0, MAX_EVENTS_PER_BATCH)) {
    const s = sanitizeEvent(e, now);
    if (s) rows.push({ userId, name: s.name, props: s.props, at: s.at, istDay: istDayKey(s.at) });
  }
  if (rows.length) await d.repo.insert(rows);
  return { accepted: rows.length, dropped: body.events.length - rows.length };
}

/** Job `analytics-rollup`: yesterday and today (IST), so late offline events are counted. Idempotent. */
export async function rollup(d: AnalyticsDeps) {
  const now = d.clock.now();
  const days = [istDayKey(new Date(now.getTime() - DAY_MS)), istDayKey(now)];
  let rows = 0;
  for (const day of days) rows += await d.repo.rollup(day);
  return { days: days.length, rows };
}

/** Part of the cleanup job. */
export async function purge(d: AnalyticsDeps, limit: number) {
  const now = d.clock.now().getTime();
  return d.repo.purge({ eventsBefore: new Date(now - RAW_EVENT_TTL_DAYS * DAY_MS), activeBefore: istDayKey(new Date(now - ACTIVE_DAY_TTL_DAYS * DAY_MS)), limit });
}
