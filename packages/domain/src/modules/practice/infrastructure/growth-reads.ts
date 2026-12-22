import type { PrismaClient } from "@heymey/db";

/** Learners who started a practice session, per IST day. Ids never leave the server; Desk sees only counts. */
export function practiceActiveDays(prisma: PrismaClient, since: Date): Promise<{ day: string; userId: string }[]> {
  return prisma.$queryRaw<{ day: string; userId: string }[]>`
    SELECT DISTINCT to_char("startedAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, "userId"::text AS "userId"
    FROM "PracticeSession" WHERE "startedAt" >= ${since}`;
}
