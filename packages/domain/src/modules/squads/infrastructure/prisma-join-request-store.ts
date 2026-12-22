import type { PrismaClient } from "@heymey/db";
import type { JoinRequestRow, JoinRequestStore, SquadRow } from "../application/squads-service.js";

/** Join requests and group search over squads-owned tables. */
export class PrismaJoinRequestStore implements JoinRequestStore {
  constructor(private readonly prisma: PrismaClient) {}

  async get(squadId: string, userId: string): Promise<JoinRequestRow | null> {
    const r = await this.prisma.squadJoinRequest.findUnique({ where: { squadId_userId: { squadId, userId } } });
    return r as JoinRequestRow | null;
  }

  async upsertPending(squadId: string, userId: string, at: Date): Promise<void> {
    await this.prisma.squadJoinRequest.upsert({
      where: { squadId_userId: { squadId, userId } },
      create: { squadId, userId, status: "pending", createdAt: at },
      update: { status: "pending", createdAt: at, decidedAt: null },
    });
  }

  async pending(squadId: string): Promise<JoinRequestRow[]> {
    const rows = await this.prisma.squadJoinRequest.findMany({ where: { squadId, status: "pending" }, orderBy: { createdAt: "asc" }, take: 100 });
    return rows as JoinRequestRow[];
  }

  async decide(squadId: string, userId: string, status: "accepted" | "rejected", at: Date): Promise<void> {
    await this.prisma.squadJoinRequest.update({ where: { squadId_userId: { squadId, userId } }, data: { status, decidedAt: at } });
  }

  find(q: string, excludeUser: string, limit: number): Promise<SquadRow[]> {
    return this.prisma.squad.findMany({
      where: {
        OR: [{ name: { contains: q, mode: "insensitive" } }, { description: { contains: q, mode: "insensitive" } }],
        members: { none: { userId: excludeUser } },
      },
      orderBy: [{ memberCount: "desc" }, { createdAt: "desc" }],
      take: limit,
    });
  }
}
