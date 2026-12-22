import type { PrismaClient } from "@heymey/db";

/** Desk Growth (aggregate only): posts (reposts excluded) and comments written per IST day since `since`. */
export async function feedActivityPerDay(prisma: PrismaClient, since: Date) {
  const [posts, comments] = await Promise.all([
    prisma.$queryRaw<{ day: string; n: number }[]>`
      SELECT to_char("createdAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, count(*)::int AS n
      FROM "Post" WHERE "createdAt" >= ${since} AND kind <> 'repost' GROUP BY 1`,
    prisma.$queryRaw<{ day: string; n: number }[]>`
      SELECT to_char("createdAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, count(*)::int AS n
      FROM "PostComment" WHERE "createdAt" >= ${since} GROUP BY 1`,
  ]);
  return { posts, comments };
}
