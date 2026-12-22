import { Prisma, type PrismaClient } from "@heymey/db";
import type { AnalyticsRepository, EventRow } from "../application/analytics-service.js";
import type { DailyRow } from "../domain/cards.js";

const RETENTION_DAYS = [1, 3, 7, 30] as const;

/** Postgres adapter. Every aggregate is one GROUP BY over indexed columns; no per-user loops. */
export class PrismaAnalyticsRepository implements AnalyticsRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async insert(rows: readonly EventRow[]): Promise<void> {
    const first = rows[0];
    if (!first) return;
    const perDay = new Map<string, number>();
    for (const r of rows) perDay.set(r.istDay, (perDay.get(r.istDay) ?? 0) + (r.name === "session_start" ? 1 : 0));
    const firstDay = [...perDay.keys()].sort()[0] ?? first.istDay;
    await this.prisma.$transaction([
      this.prisma.analyticsEvent.createMany({ data: rows.map((r) => ({ userId: r.userId, name: r.name, props: r.props, at: r.at, istDay: r.istDay })) }),
      ...[...perDay].map(
        ([istDay, sessions]) => this.prisma.$executeRaw`
          INSERT INTO "AnalyticsActiveDay" ("userId", "istDay", sessions) VALUES (${first.userId}::uuid, ${istDay}, ${sessions})
          ON CONFLICT ("userId", "istDay") DO UPDATE SET sessions = "AnalyticsActiveDay".sessions + EXCLUDED.sessions`,
      ),
      this.prisma.$executeRaw`
        INSERT INTO "AnalyticsCohort" ("userId", "firstDay") VALUES (${first.userId}::uuid, ${firstDay})
        ON CONFLICT ("userId") DO UPDATE SET "firstDay" = LEAST("AnalyticsCohort"."firstDay", EXCLUDED."firstDay")`,
    ]);
  }

  async rollup(day: string): Promise<number> {
    const back = (n: number) => Prisma.sql`to_char(${day}::date - ${n}::int, 'YYYY-MM-DD')`;
    const parts: Prisma.Sql[] = [
      Prisma.sql`SELECT 'dau'::text, ''::text, count(*)::int FROM "AnalyticsActiveDay" WHERE "istDay" = ${day}`,
      Prisma.sql`SELECT 'wau', '', count(DISTINCT "userId")::int FROM "AnalyticsActiveDay" WHERE "istDay" BETWEEN ${back(6)} AND ${day}`,
      Prisma.sql`SELECT 'sessions', '', coalesce(sum(sessions), 0)::int FROM "AnalyticsActiveDay" WHERE "istDay" = ${day}`,
      Prisma.sql`SELECT 'event:' || name, '', count(*)::int FROM "AnalyticsEvent" WHERE "istDay" = ${day} GROUP BY name`,
      Prisma.sql`SELECT 'users:' || name, '', count(DISTINCT "userId")::int FROM "AnalyticsEvent" WHERE "istDay" = ${day} GROUP BY name`,
      Prisma.sql`SELECT 'funnel:onboarding', coalesce(props->>'step', ''), count(DISTINCT "userId")::int FROM "AnalyticsEvent" WHERE "istDay" = ${day} AND name = 'onboarding_step' GROUP BY 2`,
      Prisma.sql`SELECT 'screen', coalesce(props->>'screen', 'other'), count(DISTINCT "userId")::int FROM "AnalyticsEvent" WHERE "istDay" = ${day} AND name = 'screen_view' GROUP BY 2`,
      Prisma.sql`SELECT 'feature:' || coalesce(props->>'feature', 'other'), '', count(DISTINCT "userId")::int FROM "AnalyticsEvent" WHERE "istDay" = ${day} AND name = 'feature_open' GROUP BY 1`,
      Prisma.sql`SELECT 'cohort_size', ${day}, count(*)::int FROM "AnalyticsCohort" WHERE "firstDay" = ${day}`,
      ...RETENTION_DAYS.map(
        (n) => Prisma.sql`SELECT ${`ret_d${n}`}, ${back(n)}, count(*)::int FROM "AnalyticsCohort" c
          JOIN "AnalyticsActiveDay" a ON a."userId" = c."userId" AND a."istDay" = ${day} WHERE c."firstDay" = ${back(n)}`,
      ),
    ];
    return this.prisma.$executeRaw`
      INSERT INTO "AnalyticsDaily" ("istDay", metric, key, value, "updatedAt")
      SELECT ${day}, s.metric, s.key, s.value, now() FROM (${Prisma.join(parts, " UNION ALL ")}) AS s(metric, key, value)
      ON CONFLICT ("istDay", metric, key) DO UPDATE SET value = EXCLUDED.value, "updatedAt" = now()`;
  }

  async daily(fromDay: string, toDay: string): Promise<DailyRow[]> {
    return this.prisma.analyticsDaily.findMany({ where: { istDay: { gte: fromDay, lte: toDay } }, select: { istDay: true, metric: true, key: true, value: true } });
  }

  async purge(a: { eventsBefore: Date; activeBefore: string; limit: number }) {
    const events = await this.prisma.$executeRaw`
      DELETE FROM "AnalyticsEvent" WHERE id IN (SELECT id FROM "AnalyticsEvent" WHERE "createdAt" < ${a.eventsBefore} ORDER BY id LIMIT ${a.limit})`;
    const activeDays = await this.prisma.$executeRaw`
      DELETE FROM "AnalyticsActiveDay" WHERE ("userId", "istDay") IN
        (SELECT "userId", "istDay" FROM "AnalyticsActiveDay" WHERE "istDay" < ${a.activeBefore} LIMIT ${a.limit})`;
    return { events, activeDays };
  }

  async forgetUser(userId: string): Promise<number> {
    const [a, b, c] = await this.prisma.$transaction([
      this.prisma.analyticsEvent.deleteMany({ where: { userId } }),
      this.prisma.analyticsActiveDay.deleteMany({ where: { userId } }),
      this.prisma.analyticsCohort.deleteMany({ where: { userId } }),
    ]);
    return a.count + b.count + c.count;
  }
}
