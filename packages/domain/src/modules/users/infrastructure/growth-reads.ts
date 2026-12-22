import type { PrismaClient } from "@heymey/db";

/** Desk Growth (aggregate only): new accounts per IST day since `since`. Guests and erased accounts are not counted. */
export function signupsPerDay(prisma: PrismaClient, since: Date): Promise<{ day: string; n: number }[]> {
  return prisma.$queryRaw<{ day: string; n: number }[]>`
    SELECT to_char("createdAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, count(*)::int AS n
    FROM "User"
    WHERE "createdAt" >= ${since} AND "isGuest" = false AND "deletedAt" IS NULL
    GROUP BY 1`;
}
