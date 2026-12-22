import type { PrismaClient } from "@heymey/db";
import type { WeeklyProgress } from "../application/institutions-service.js";

/**
 * Aggregate reads for consenting learners only (the service passes seat holders, nobody else). Read-only counts and sums
 * over study hours (focus), lamps (mastery) and finished mocks (exam-hall); no answers, chats or personal details.
 * Same pattern as the per-module `growth-reads`: one narrow query per source, never a row-level export.
 */
export async function weeklyProgress(prisma: PrismaClient, userIds: string[], from: Date, to: Date): Promise<Map<string, WeeklyProgress>> {
  const out = new Map<string, WeeklyProgress>();
  if (!userIds.length) return out;
  const get = (id: string) => {
    let p = out.get(id);
    if (!p) out.set(id, (p = { studySeconds: 0, lampsLit: 0, mocksTaken: 0, mockPercentSum: 0 }));
    return p;
  };
  const [focus, lamps, mocks] = await Promise.all([
    prisma.$queryRaw<{ id: string; n: number }[]>`
      SELECT "userId"::text AS id, COALESCE(sum("focusSeconds"), 0)::int AS n FROM "FocusSession"
      WHERE "userId" = ANY(${userIds}::uuid[]) AND "startedAt" >= ${from} AND "startedAt" < ${to} GROUP BY 1`,
    prisma.$queryRaw<{ id: string; n: number }[]>`
      SELECT "userId"::text AS id, count(*)::int AS n FROM "UserTopicState"
      WHERE "userId" = ANY(${userIds}::uuid[]) AND "litAt" IS NOT NULL GROUP BY 1`,
    prisma.$queryRaw<{ id: string; n: number; pct: number }[]>`
      SELECT "userId"::text AS id, count(*)::int AS n, COALESCE(sum(100.0 * "scoreNum" / NULLIF("scoreDen", 0)), 0)::float8 AS pct
      FROM "MockAttempt" WHERE "userId" = ANY(${userIds}::uuid[]) AND "status" = 'submitted' AND "scoreDen" > 0 GROUP BY 1`,
  ]);
  for (const r of focus) get(r.id).studySeconds = r.n;
  for (const r of lamps) get(r.id).lampsLit = r.n;
  for (const r of mocks) {
    const p = get(r.id);
    p.mocksTaken = r.n;
    p.mockPercentSum = r.pct;
  }
  return out;
}
