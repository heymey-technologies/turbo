import type { PrismaClient } from "@heymey/db";
import type { Cursor, SocialSettings, SocialStore } from "../application/feed-service.js";

const pick = (r: { bio: string; isPrivate: boolean; allowDmFromAnyone: boolean }): SocialSettings => ({
  bio: r.bio,
  isPrivate: r.isPrivate,
  allowDmFromAnyone: r.allowDmFromAnyone,
});

/** Privacy, bio and follow requests over feed-owned tables (r29). */
export class PrismaSocialStore implements SocialStore {
  constructor(private readonly prisma: PrismaClient) {}

  async settingsOf(ids: string[]) {
    if (!ids.length) return new Map<string, SocialSettings>();
    const rows = await this.prisma.userSocial.findMany({ where: { userId: { in: ids } } });
    return new Map(rows.map((r) => [r.userId, pick(r)]));
  }

  async save(userId: string, patch: Partial<SocialSettings>, at: Date) {
    const data = {
      ...(patch.bio !== undefined ? { bio: patch.bio } : {}),
      ...(patch.isPrivate !== undefined ? { isPrivate: patch.isPrivate } : {}),
      ...(patch.allowDmFromAnyone !== undefined ? { allowDmFromAnyone: patch.allowDmFromAnyone } : {}),
      updatedAt: at,
    };
    const r = await this.prisma.userSocial.upsert({ where: { userId }, create: { userId, ...data }, update: data });
    return pick(r);
  }

  async addRequest(requesterId: string, targetId: string) {
    const r = await this.prisma.followRequest.createMany({ data: [{ requesterId, targetId }], skipDuplicates: true });
    return r.count > 0;
  }

  async removeRequest(requesterId: string, targetId: string) {
    const r = await this.prisma.followRequest.deleteMany({ where: { requesterId, targetId } });
    return r.count > 0;
  }

  async requestedAmong(requesterId: string, ids: string[]) {
    if (!ids.length) return new Set<string>();
    const rows = await this.prisma.followRequest.findMany({ where: { requesterId, targetId: { in: ids } }, select: { targetId: true } });
    return new Set(rows.map((r) => r.targetId));
  }

  async requestPage(targetId: string, before: Cursor | null, limit: number) {
    const rows = await this.prisma.followRequest.findMany({
      where: {
        targetId,
        ...(before ? { OR: [{ createdAt: { lt: before.at } }, { createdAt: before.at, requesterId: { lt: before.id } }] } : {}),
      },
      orderBy: [{ createdAt: "desc" }, { requesterId: "desc" }],
      take: limit,
    });
    return rows.map((r) => ({ otherId: r.requesterId, createdAt: r.createdAt }));
  }

  requestCount(targetId: string): Promise<number> {
    return this.prisma.followRequest.count({ where: { targetId } });
  }

  async forgetUser(userId: string) {
    await this.prisma.$transaction([
      this.prisma.userSocial.deleteMany({ where: { userId } }),
      this.prisma.followRequest.deleteMany({ where: { OR: [{ requesterId: userId }, { targetId: userId }] } }),
    ]);
  }
}
