import type { PrismaClient } from "@heymey/db";

/** Learners who started a mock, per IST day. Ids stay on the server; Desk sees only counts. */
export function mockActiveDays(prisma: PrismaClient, since: Date): Promise<{ day: string; userId: string }[]> {
  return prisma.$queryRaw<{ day: string; userId: string }[]>`
    SELECT DISTINCT to_char("startedAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, "userId"::text AS "userId"
    FROM "MockAttempt" WHERE "startedAt" >= ${since}`;
}
