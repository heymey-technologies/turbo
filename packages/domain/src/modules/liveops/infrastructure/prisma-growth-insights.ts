import type { PrismaClient } from "@heymey/db";
import {
  matureCohort,
  percent,
  settleCard,
  sumSeries,
  type CohortRow,
  type GrowthCard,
  type GrowthRange,
} from "../application/growth-insights.js";
import { growthWindow } from "../application/growth.js";

/**
 * Read-only reporting queries for Desk Growth. They count rows across the product's tables and return numbers only;
 * no user id or email ever leaves this file. Each card runs alone and fails alone.
 * Everything is counted from the product's own records, never from third-party analytics.
 */
export async function growthInsights(prisma: PrismaClient, range: GrowthRange, now: Date): Promise<{ days: string[]; cards: GrowthCard[] }> {
  const { since, days } = growthWindow(now, range);
  const q = prisma;

  const signups = () =>
    settleCard("signups", async () => {
      const rows = await q.$queryRaw<{ day: string; n: number }[]>`
        SELECT to_char("createdAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, count(*)::int AS n
        FROM "User" WHERE "createdAt" >= ${since} AND "isGuest" = false AND "deletedAt" IS NULL GROUP BY 1`;
      const by = new Map(rows.map((r) => [r.day, Number(r.n)]));
      const series = days.map((d) => by.get(d) ?? 0);
      return { series, total: sumSeries(series) };
    });

  const activation = () =>
    settleCard("activation", async () => {
      const [r] = await q.$queryRaw<{ signed: number; activated: number }[]>`
        SELECT count(*)::int AS signed,
          count(*) FILTER (WHERE EXISTS (SELECT 1 FROM "StudyLog" s WHERE s."userId" = u.id AND s."at" < u."createdAt" + interval '7 days'))::int AS activated
        FROM "User" u WHERE u."createdAt" >= ${since} AND u."isGuest" = false AND u."deletedAt" IS NULL`;
      const signed = Number(r?.signed ?? 0);
      const activated = Number(r?.activated ?? 0);
      return { signups: signed, activated, ratePct: percent(activated, signed) };
    });

  const activeByTrack = () =>
    settleCard("activeByTrack", async () => {
      const rows = await q.$queryRaw<{ examCode: string; n: number }[]>`
        SELECT "examCode", count(DISTINCT "userId")::int AS n FROM "PracticeSession"
        WHERE "startedAt" >= ${since} GROUP BY 1 ORDER BY n DESC LIMIT 12`;
      return { rows: rows.map((r) => ({ label: r.examCode, value: Number(r.n) })) };
    });

  const mocks = () =>
    settleCard("mocks", async () => {
      const [r] = await q.$queryRaw<{ started: number; completed: number }[]>`
        SELECT count(*)::int AS started, count(*) FILTER (WHERE status = 'submitted')::int AS completed
        FROM "MockAttempt" WHERE "startedAt" >= ${since}`;
      const started = Number(r?.started ?? 0);
      const completed = Number(r?.completed ?? 0);
      return { started, completed, completionPct: percent(completed, started) };
    });

  const retention = () =>
    settleCard("retention", async () => {
      const weeks = Math.max(range, 28);
      const from = growthWindow(now, weeks).since;
      const rows = await q.$queryRaw<{ weekStart: string; size: number; w1: number; w2: number; w4: number }[]>`
        WITH c AS (
          SELECT id, "createdAt" AS at, date_trunc('week', "createdAt" + interval '330 minutes') AS wk
          FROM "User" WHERE "createdAt" >= ${from} AND "isGuest" = false AND "deletedAt" IS NULL)
        SELECT to_char(wk, 'YYYY-MM-DD') AS "weekStart", count(*)::int AS size,
          count(*) FILTER (WHERE EXISTS (SELECT 1 FROM "StudyLog" s WHERE s."userId" = c.id AND s."at" >= c.at + interval '7 days' AND s."at" < c.at + interval '14 days'))::int AS w1,
          count(*) FILTER (WHERE EXISTS (SELECT 1 FROM "StudyLog" s WHERE s."userId" = c.id AND s."at" >= c.at + interval '14 days' AND s."at" < c.at + interval '21 days'))::int AS w2,
          count(*) FILTER (WHERE EXISTS (SELECT 1 FROM "StudyLog" s WHERE s."userId" = c.id AND s."at" >= c.at + interval '28 days' AND s."at" < c.at + interval '35 days'))::int AS w4
        FROM c GROUP BY wk ORDER BY wk DESC LIMIT 8`;
      const cohorts: CohortRow[] = rows.map((r) => ({ weekStart: r.weekStart, size: Number(r.size), w1: Number(r.w1), w2: Number(r.w2), w4: Number(r.w4) }));
      return { cohorts: cohorts.map((c) => matureCohort(c, now)) };
    });

  const referrals = () =>
    settleCard("referrals", async () => {
      const [r] = await q.$queryRaw<{ claimed: number; qualified: number }[]>`
        SELECT count(*)::int AS claimed, count(*) FILTER (WHERE "qualifiedAt" IS NOT NULL)::int AS qualified
        FROM "Referral" WHERE "claimedAt" >= ${since}`;
      const claimed = Number(r?.claimed ?? 0);
      const qualified = Number(r?.qualified ?? 0);
      return { claimed, qualified, qualifiedPct: percent(qualified, claimed) };
    });

  const proConversion = () =>
    settleCard("proConversion", async () => {
      const [r] = await q.$queryRaw<{ signed: number; payers: number }[]>`
        SELECT (SELECT count(*) FROM "User" WHERE "createdAt" >= ${since} AND "isGuest" = false AND "deletedAt" IS NULL)::int AS signed,
          (SELECT count(DISTINCT "userId") FROM "Purchase" WHERE "verifiedAt" >= ${since} AND status = 'paid' AND left("productId", 4) = 'pro_')::int AS payers`;
      const signed = Number(r?.signed ?? 0);
      const payers = Number(r?.payers ?? 0);
      return { signups: signed, payers, ratePct: percent(payers, signed) };
    });

  const feed = () =>
    settleCard("feed", async () => {
      const [r] = await q.$queryRaw<{ posts: number; comments: number; authors: number }[]>`
        SELECT (SELECT count(*) FROM "Post" WHERE "createdAt" >= ${since} AND kind <> 'repost')::int AS posts,
          (SELECT count(*) FROM "PostComment" WHERE "createdAt" >= ${since})::int AS comments,
          (SELECT count(DISTINCT "authorId") FROM "Post" WHERE "createdAt" >= ${since} AND kind <> 'repost')::int AS authors`;
      return { posts: Number(r?.posts ?? 0), comments: Number(r?.comments ?? 0), authors: Number(r?.authors ?? 0) };
    });

  // Two at a time: a pooled connection (connection_limit=1) handles queued reads, and a slow card cannot starve the rest.
  const readers = [signups, activation, activeByTrack, mocks, retention, referrals, proConversion, feed];
  const cards: GrowthCard[] = [];
  for (let i = 0; i < readers.length; i += 2) {
    cards.push(...(await Promise.all(readers.slice(i, i + 2).map((r) => r()))));
  }
  return { days, cards };
}
