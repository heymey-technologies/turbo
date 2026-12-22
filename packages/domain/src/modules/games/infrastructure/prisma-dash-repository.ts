import type { PrismaClient } from "@heymey/db";
import type { DashBoardEntry, DashCourseRow, DashRepository, DashRunRow } from "../application/flame-dash.js";

/** Raw-SQL adapter for Flame Dash (tables in infra/supabase/sql/055). Unique keys make every write idempotent. */
export class PrismaDashRepository implements DashRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async course(day: string, examCode: string): Promise<DashCourseRow | null> {
    const rows = await this.prisma.$queryRaw<DashCourseRow[]>`SELECT "day","examCode","digest","gates","createdAt" FROM "FlameDashCourse" WHERE "day" = ${day} AND "examCode" = ${examCode}`;
    return rows[0] ?? null;
  }

  async insertCourse(row: DashCourseRow): Promise<boolean> {
    const n = await this.prisma.$executeRaw`INSERT INTO "FlameDashCourse" ("day","examCode","digest","gates","createdAt") VALUES (${row.day}, ${row.examCode}, ${row.digest}, ${JSON.stringify(row.gates)}::jsonb, ${row.createdAt}) ON CONFLICT DO NOTHING`;
    return n === 1;
  }

  async run(userId: string, day: string): Promise<DashRunRow | null> {
    const rows = await this.prisma.$queryRaw<DashRunRow[]>`SELECT * FROM "FlameDashRun" WHERE "userId" = ${userId}::uuid AND "day" = ${day}`;
    return rows[0] ?? null;
  }

  async insertRun(r: DashRunRow): Promise<boolean> {
    const n = await this.prisma.$executeRaw`INSERT INTO "FlameDashRun" ("userId","day","examCode","digest","startedAt","totalGates") VALUES (${r.userId}::uuid, ${r.day}, ${r.examCode}, ${r.digest}, ${r.startedAt}, ${r.totalGates}) ON CONFLICT DO NOTHING`;
    return n === 1;
  }

  async finishRun(userId: string, day: string, f: Parameters<DashRepository["finishRun"]>[2]): Promise<boolean> {
    const n = await this.prisma.$executeRaw`UPDATE "FlameDashRun" SET "submittedAt" = ${f.submittedAt}, "score" = ${f.score}, "correctCount" = ${f.correctCount}, "bestCombo" = ${f.bestCombo}, "notCounted" = ${f.notCounted}, "pointsAwarded" = ${f.pointsAwarded}, "result" = ${JSON.stringify(f.result)}::jsonb WHERE "userId" = ${userId}::uuid AND "day" = ${day} AND "submittedAt" IS NULL`;
    return n === 1;
  }

  async boardOptIn(userId: string): Promise<boolean> {
    const rows = await this.prisma.$queryRaw<{ boardOptIn: boolean }[]>`SELECT "boardOptIn" FROM "FlameDashPref" WHERE "userId" = ${userId}::uuid`;
    return rows[0]?.boardOptIn ?? false;
  }

  async setBoardOptIn(userId: string, on: boolean): Promise<void> {
    await this.prisma.$executeRaw`INSERT INTO "FlameDashPref" ("userId","boardOptIn","updatedAt") VALUES (${userId}::uuid, ${on}, now()) ON CONFLICT ("userId") DO UPDATE SET "boardOptIn" = ${on}, "updatedAt" = now()`;
  }

  /** Me plus mates (mutual follows) and squad mates, each opted in; empty unless I am opted in too. */
  async friendsBoard(userId: string, day: string): Promise<DashBoardEntry[]> {
    return this.prisma.$queryRaw<DashBoardEntry[]>`
      SELECT r."userId"::text AS "userId", COALESCE(NULLIF(u."nickname", ''), 'Learner') AS "displayName", r."score"
      FROM "FlameDashRun" r
      JOIN "User" u ON u."id" = r."userId" AND u."deletedAt" IS NULL AND NOT u."hideFromLeaderboards"
      JOIN "FlameDashPref" p ON p."userId" = r."userId" AND p."boardOptIn"
      WHERE EXISTS (SELECT 1 FROM "FlameDashPref" m WHERE m."userId" = ${userId}::uuid AND m."boardOptIn")
        AND r."day" = ${day} AND r."submittedAt" IS NOT NULL AND NOT r."notCounted"
        AND (
          r."userId" = ${userId}::uuid
          OR (EXISTS (SELECT 1 FROM "Follow" a WHERE a."followerId" = ${userId}::uuid AND a."followeeId" = r."userId")
              AND EXISTS (SELECT 1 FROM "Follow" b WHERE b."followerId" = r."userId" AND b."followeeId" = ${userId}::uuid))
          OR EXISTS (SELECT 1 FROM "SquadMember" s1 JOIN "SquadMember" s2 ON s2."squadId" = s1."squadId" WHERE s1."userId" = ${userId}::uuid AND s2."userId" = r."userId")
        )
      ORDER BY r."score" DESC, r."submittedAt" ASC
      LIMIT 20`;
  }
}
