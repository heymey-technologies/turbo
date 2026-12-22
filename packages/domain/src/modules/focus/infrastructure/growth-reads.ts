import type { PrismaClient } from "@heymey/db";

/** Desk Growth (aggregate only): server-checked focus minutes per IST day (by start time) since `since`. */
export function focusMinutesPerDay(prisma: PrismaClient, since: Date): Promise<{ day: string; n: number }[]> {
  return prisma.$queryRaw<{ day: string; n: number }[]>`
    SELECT to_char("startedAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, (sum("focusSeconds") / 60)::int AS n
    FROM "FocusSession" WHERE "startedAt" >= ${since} GROUP BY 1`;
}

/** Learners who ran a focus session, per IST day. Ids never leave the server; Desk sees only counts. */
export function focusActiveDays(prisma: PrismaClient, since: Date): Promise<{ day: string; userId: string }[]> {
  return prisma.$queryRaw<{ day: string; userId: string }[]>`
    SELECT DISTINCT to_char("startedAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, "userId"::text AS "userId"
    FROM "FocusSession" WHERE "startedAt" >= ${since} AND "focusSeconds" > 0`;
}
