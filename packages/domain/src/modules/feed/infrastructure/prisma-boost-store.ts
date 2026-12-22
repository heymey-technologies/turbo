import type { PrismaClient } from "@heymey/db";
import type { BoostRow, BoostStore } from "../application/feed-service.js";

/** Paid boosts over the PostBoost table (r30). */
export class PrismaBoostStore implements BoostStore {
  constructor(private readonly prisma: PrismaClient) {}

  async create(b: Omit<BoostRow, "id" | "refundedAt">): Promise<BoostRow> {
    return this.prisma.postBoost.create({ data: b });
  }

  async liveFor(postIds: string[], now: Date): Promise<BoostRow[]> {
    if (!postIds.length) return [];
    return this.prisma.postBoost.findMany({ where: { postId: { in: postIds }, startsAt: { lte: now }, endsAt: { gt: now }, refundedAt: null } });
  }

  async liveForTrack(track: string | null, now: Date, limit: number): Promise<string[]> {
    if (limit <= 0) return [];
    const rows = await this.prisma.postBoost.findMany({
      where: { trackCode: track, startsAt: { lte: now }, endsAt: { gt: now }, refundedAt: null },
      orderBy: { startsAt: "desc" },
      take: limit,
      select: { postId: true },
    });
    return rows.map((r) => r.postId);
  }

  async latestOf(postId: string): Promise<BoostRow | null> {
    return this.prisma.postBoost.findFirst({ where: { postId }, orderBy: { startsAt: "desc" } });
  }

  async markRefunded(id: string, at: Date): Promise<boolean> {
    const r = await this.prisma.postBoost.updateMany({ where: { id, refundedAt: null }, data: { refundedAt: at } });
    return r.count === 1;
  }
}
