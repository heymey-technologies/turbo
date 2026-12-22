import { Prisma, type PrismaClient } from "@heymey/db";
import type { NudgeCategory, NudgeTemplate, NudgeTrigger } from "../domain/nudges.js";
import type { EngagementProfileRow, EngagementRepository, MilestoneRow } from "../application/ports.js";

export class PrismaEngagementRepository implements EngagementRepository {
  constructor(private readonly prisma: PrismaClient) {}

  async templates(): Promise<NudgeTemplate[]> {
    const rows = await this.prisma.notifyTemplate.findMany({ orderBy: { key: "asc" } });
    return rows.map((r) => ({ key: r.key, trigger: r.trigger as NudgeTrigger, category: r.category as NudgeCategory, title: r.title, body: r.body, active: r.active }));
  }

  async profile(userId: string): Promise<EngagementProfileRow | null> {
    return this.prisma.engagementProfile.findUnique({ where: { userId } });
  }

  async upsertProfile(p: EngagementProfileRow): Promise<void> {
    const { userId, ...data } = p;
    await this.prisma.engagementProfile.upsert({ where: { userId }, create: p, update: data });
  }

  async refreshedSince(userIds: readonly string[], since: Date): Promise<Set<string>> {
    if (userIds.length === 0) return new Set();
    const rows = await this.prisma.engagementProfile.findMany({ where: { userId: { in: [...userIds] }, updatedAt: { gte: since } }, select: { userId: true } });
    return new Set(rows.map((r) => r.userId));
  }

  async dueForWindow(w: { fromMinute: number; toMinute: number; defaultMinute: number; activeSince: Date }, after: string | null, limit: number): Promise<string[]> {
    const rows = await this.prisma.$queryRaw<{ userId: string }[]>(Prisma.sql`
      SELECT "userId"::text AS "userId" FROM "EngagementProfile"
      WHERE coalesce("notifyMinute", ${w.defaultMinute}) BETWEEN ${w.fromMinute} AND ${w.toMinute}
        AND "lastActiveAt" >= ${w.activeSince}
        ${after ? Prisma.sql`AND "userId" > ${after}::uuid` : Prisma.empty}
      ORDER BY "userId" LIMIT ${limit}`);
    return rows.map((r) => r.userId);
  }

  async milestones(userId: string): Promise<MilestoneRow[]> {
    const rows = await this.prisma.milestone.findMany({ where: { userId }, orderBy: { at: "asc" } });
    return rows.map((r) => ({ code: r.code, kind: r.kind === "surprise" ? "surprise" : "milestone", points: r.points, at: r.at }));
  }

  async addMilestone(userId: string, m: MilestoneRow): Promise<boolean> {
    const r = await this.prisma.milestone.createMany({ data: [{ userId, ...m }], skipDuplicates: true });
    return r.count > 0;
  }

  async forgetUser(userId: string): Promise<number> {
    const [a, b] = await this.prisma.$transaction([
      this.prisma.engagementProfile.deleteMany({ where: { userId } }),
      this.prisma.milestone.deleteMany({ where: { userId } }),
    ]);
    return a.count + b.count;
  }
}
