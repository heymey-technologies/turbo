import type { PrismaClient } from "@heymey/db";

/** Learners with a study log entry (lessons, checks, offline study), per IST day. Ids stay on the server. */
export function studyLogActiveDays(prisma: PrismaClient, since: Date): Promise<{ day: string; userId: string }[]> {
  return prisma.$queryRaw<{ day: string; userId: string }[]>`
    SELECT DISTINCT "istDay" AS day, "userId"::text AS "userId"
    FROM "StudyLog" WHERE "at" >= ${since}`;
}
