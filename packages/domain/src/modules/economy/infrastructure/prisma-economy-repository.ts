import type { PrismaClient } from "@heymey/db";
import type { EconomyRepository } from "../application/progression.js";
import type { TrophyDefRow } from "../domain/trophies.js";

const checkInKey = (userId: string, day: string) => `check_in:${userId}:${day}`;

/** Prisma adapter for XP awards, Points (PointsLedger), trophies and leaderboard opt-in. Unique keys make writes idempotent. */
export class PrismaEconomyRepository implements EconomyRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async awardXp(a: { userId: string; amount: number; reason: string; sourceKey: string; at: Date }): Promise<boolean> {
    const r = await this.prisma.xpAward.createMany({
      data: [{ userId: a.userId, amount: a.amount, reason: a.reason, sourceKey: a.sourceKey, createdAt: a.at }],
      skipDuplicates: true,
    });
    return r.count === 1;
  }

  async checkIn(a: { userId: string; day: string; xp: number; points: number; at: Date }): Promise<boolean> {
    return this.prisma.$transaction(async (tx) => {
      const p = await tx.pointsLedger.createMany({
        data: [{ userId: a.userId, delta: a.points, reason: "check_in", idempotencyKey: checkInKey(a.userId, a.day), createdAt: a.at }],
        skipDuplicates: true,
      });
      if (p.count === 0) return false;
      await tx.xpAward.createMany({
        data: [{ userId: a.userId, amount: a.xp, reason: "check_in", sourceKey: `check_in:${a.day}`, createdAt: a.at }],
        skipDuplicates: true,
      });
      return true;
    });
  }

  async hasCheckedIn(userId: string, day: string): Promise<boolean> {
    return (await this.prisma.pointsLedger.count({ where: { idempotencyKey: checkInKey(userId, day) } })) > 0;
  }

  async studiedOn(userId: string, day: string): Promise<boolean> {
    const rows = await this.prisma.$queryRaw<{ n: number }[]>`
      SELECT COUNT(*)::int AS n FROM "XpAward"
      WHERE "userId" = ${userId}::uuid AND "reason" <> 'check_in'
        AND ("createdAt" + interval '330 minutes')::date = ${day}::date`;
    return (rows[0]?.n ?? 0) > 0;
  }

  async pointsByKey(key: string): Promise<number | null> {
    return (await this.prisma.pointsLedger.findFirst({ where: { idempotencyKey: key }, select: { delta: true } }))?.delta ?? null;
  }

  async awardPoints(a: { userId: string; delta: number; reason: string; key: string; at: Date }): Promise<boolean> {
    const r = await this.prisma.pointsLedger.createMany({
      data: [{ userId: a.userId, delta: a.delta, reason: a.reason, idempotencyKey: a.key, createdAt: a.at }],
      skipDuplicates: true,
    });
    return r.count === 1;
  }

  async xpTotal(userId: string): Promise<number> {
    return (await this.prisma.xpAward.aggregate({ where: { userId }, _sum: { amount: true } }))._sum.amount ?? 0;
  }

  async pointsBalance(userId: string): Promise<number> {
    return (await this.prisma.pointsLedger.aggregate({ where: { userId }, _sum: { delta: true } }))._sum.delta ?? 0;
  }

  async trophiesOf(userId: string): Promise<{ code: string; earnedAt: Date; celebrated: boolean }[]> {
    const rows = await this.prisma.userTrophy.findMany({ where: { userId }, select: { code: true, earnedAt: true, celebratedAt: true }, orderBy: { earnedAt: "asc" } });
    return rows.map((r) => ({ code: r.code, earnedAt: r.earnedAt, celebrated: r.celebratedAt !== null }));
  }

  async awardTrophy(userId: string, code: string, at: Date, reward?: { points: number }): Promise<boolean> {
    return this.prisma.$transaction(async (tx) => {
      const r = await tx.userTrophy.createMany({ data: [{ userId, code, earnedAt: at }], skipDuplicates: true });
      if (r.count === 0) return false;
      if (reward && reward.points > 0) {
        await tx.pointsLedger.createMany({
          data: [{ userId, delta: reward.points, reason: `trophy:${code}`, idempotencyKey: `trophy:${code}:${userId}`, createdAt: at }],
          skipDuplicates: true,
        });
      }
      return true;
    });
  }

  async trophyCatalogue(): Promise<TrophyDefRow[]> {
    return this.prisma.trophyDef.findMany({ where: { active: true }, orderBy: [{ sortOrder: "asc" }, { code: "asc" }] });
  }

  async countXp(userId: string, reason: string): Promise<number> {
    return this.prisma.xpAward.count({ where: { userId, reason } });
  }

  async metric(userId: string, key: string): Promise<number> {
    return (await this.prisma.userMetric.findUnique({ where: { userId_key: { userId, key } }, select: { value: true } }))?.value ?? 0;
  }

  async bumpMetric(userId: string, key: string, value: number, at: Date): Promise<void> {
    await this.prisma.$executeRaw`
      INSERT INTO "UserMetric" ("userId", "key", "value", "updatedAt") VALUES (${userId}::uuid, ${key}, ${value}, ${at})
      ON CONFLICT ("userId", "key") DO UPDATE SET "value" = GREATEST("UserMetric"."value", EXCLUDED."value"), "updatedAt" = EXCLUDED."updatedAt"`;
  }

  async markTrophiesCelebrated(userId: string, at: Date): Promise<number> {
    return (await this.prisma.userTrophy.updateMany({ where: { userId, celebratedAt: null }, data: { celebratedAt: at } })).count;
  }

  async studyDays(userId: string): Promise<number> {
    const rows = await this.prisma.$queryRaw<{ n: number }[]>`
      SELECT COUNT(DISTINCT ("createdAt" + interval '330 minutes')::date)::int AS n
      FROM "XpAward" WHERE "userId" = ${userId}::uuid AND "reason" <> 'check_in'`;
    return rows[0]?.n ?? 0;
  }

  async setOptIn(userId: string, optIn: boolean, at: Date): Promise<void> {
    await this.prisma.leaderboardOptIn.upsert({ where: { userId }, create: { userId, optIn, updatedAt: at }, update: { optIn, updatedAt: at } });
  }

  async isOptedIn(userId: string): Promise<boolean> {
    return (await this.prisma.leaderboardOptIn.findUnique({ where: { userId } }))?.optIn ?? false;
  }

  async weeklyXp(from: Date, to: Date, limit: number): Promise<{ userId: string; xp: number }[]> {
    return this.prisma.$queryRaw<{ userId: string; xp: number }[]>`
      SELECT x."userId"::text AS "userId", SUM(x."amount")::int AS xp
      FROM "XpAward" x JOIN "LeaderboardOptIn" o ON o."userId" = x."userId" AND o."optIn"
      WHERE x."createdAt" >= ${from} AND x."createdAt" < ${to}
      GROUP BY x."userId" ORDER BY xp DESC, x."userId" LIMIT ${limit}`;
  }

  async optedInUserIds(): Promise<string[]> {
    const rows = await this.prisma.leaderboardOptIn.findMany({ where: { optIn: true }, select: { userId: true } });
    return rows.map((r) => r.userId);
  }

  async pointsEarned(userIds: string[], from: Date, to: Date): Promise<Map<string, number>> {
    if (!userIds.length) return new Map();
    const rows = await this.prisma.pointsLedger.groupBy({
      by: ["userId"],
      where: { userId: { in: userIds }, delta: { gt: 0 }, createdAt: { gte: from, lt: to } },
      _sum: { delta: true },
    });
    return new Map(rows.map((r) => [r.userId, r._sum.delta ?? 0]));
  }
}
