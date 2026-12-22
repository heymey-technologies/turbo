import type { PrismaClient } from "@heymey/db";
import type { MemberRow, MessageRow, NudgeRow, SquadRow, SquadStore } from "../application/squads-service.js";

const memberSelect = { userId: true, role: true, showStudying: true, joinedAt: true } as const;

/** Squads over squads-owned tables (BOLT-0133). */
export class PrismaSquadStore implements SquadStore {
  constructor(private readonly prisma: PrismaClient) {}

  create(s: Omit<SquadRow, "id" | "memberCount" | "createdAt">, at: Date): Promise<SquadRow> {
    return this.prisma.squad.create({ data: { ...s, createdAt: at } });
  }

  get(id: string): Promise<SquadRow | null> {
    return this.prisma.squad.findUnique({ where: { id } });
  }

  byInvite(code: string): Promise<SquadRow | null> {
    return this.prisma.squad.findUnique({ where: { inviteCode: code } });
  }

  async mine(userId: string): Promise<SquadRow[]> {
    const rows = await this.prisma.squadMember.findMany({ where: { userId }, include: { squad: true }, orderBy: { joinedAt: "asc" } });
    return rows.map((r) => r.squad);
  }

  open(f: { examCode?: string | null; district?: string | null; q?: string | null; excludeUser: string; limit: number }): Promise<SquadRow[]> {
    return this.prisma.squad.findMany({
      where: {
        isOpen: true,
        ...(f.examCode ? { examCode: f.examCode } : {}),
        ...(f.district ? { district: f.district } : {}),
        ...(f.q ? { name: { contains: f.q, mode: "insensitive" as const } } : {}),
        members: { none: { userId: f.excludeUser } },
      },
      orderBy: [{ memberCount: "desc" }, { createdAt: "desc" }],
      take: f.limit,
    });
  }

  members(squadId: string): Promise<MemberRow[]> {
    return this.prisma.squadMember.findMany({ where: { squadId }, select: memberSelect, orderBy: { joinedAt: "asc" } });
  }

  member(squadId: string, userId: string): Promise<MemberRow | null> {
    return this.prisma.squadMember.findUnique({ where: { squadId_userId: { squadId, userId } }, select: memberSelect });
  }

  async join(squadId: string, userId: string, role: string, at: Date) {
    return this.prisma.$transaction(async (tx) => {
      // Claim a seat first so two people cannot take the last one.
      const seat = await tx.squad.updateMany({
        where: { id: squadId, memberCount: { lt: tx.squad.fields.capacity } },
        data: { memberCount: { increment: 1 } },
      });
      if (seat.count !== 1) return false;
      await tx.squadMember.create({ data: { squadId, userId, role, joinedAt: at } });
      return true;
    });
  }

  async leave(squadId: string, userId: string) {
    return this.prisma.$transaction(async (tx) => {
      const r = await tx.squadMember.deleteMany({ where: { squadId, userId } });
      if (r.count) await tx.squad.update({ where: { id: squadId }, data: { memberCount: { decrement: 1 } } });
      return r.count > 0;
    });
  }

  async setShowStudying(squadId: string, userId: string, show: boolean) {
    await this.prisma.squadMember.update({ where: { squadId_userId: { squadId, userId } }, data: { showStudying: show } });
  }

  async setCaptain(squadId: string, userId: string) {
    await this.prisma.squadMember.update({ where: { squadId_userId: { squadId, userId } }, data: { role: "captain" } });
    await this.prisma.squad.update({ where: { id: squadId }, data: { ownerId: userId } });
  }

  post(squadId: string, userId: string, body: string, at: Date): Promise<MessageRow> {
    return this.prisma.chatMessage.create({ data: { squadId, userId, body, createdAt: at } });
  }

  async messages(squadId: string, after: Date | null, before: Date | null, limit: number): Promise<MessageRow[]> {
    if (after && !before) {
      return this.prisma.chatMessage.findMany({ where: { squadId, createdAt: { gt: after } }, orderBy: { createdAt: "asc" }, take: limit });
    }
    const rows = await this.prisma.chatMessage.findMany({
      where: { squadId, ...(before ? { createdAt: { lt: before } } : {}) },
      orderBy: { createdAt: "desc" },
      take: limit,
    });
    return rows.reverse();
  }

  message(id: string): Promise<MessageRow | null> {
    return this.prisma.chatMessage.findUnique({ where: { id } });
  }

  async hide(ids: string[], at: Date) {
    await this.prisma.chatMessage.updateMany({ where: { id: { in: ids }, hiddenAt: null }, data: { hiddenAt: at } });
  }

  async lastNudge(fromUserId: string, toUserId: string) {
    const r = await this.prisma.squadNudge.findFirst({ where: { fromUserId, toUserId }, orderBy: { createdAt: "desc" }, select: { createdAt: true } });
    return r?.createdAt ?? null;
  }

  async nudge(squadId: string, fromUserId: string, toUserId: string, at: Date) {
    await this.prisma.squadNudge.create({ data: { squadId, fromUserId, toUserId, createdAt: at } });
  }

  unseenNudges(userId: string): Promise<NudgeRow[]> {
    return this.prisma.squadNudge.findMany({
      where: { toUserId: userId, seenAt: null },
      orderBy: { createdAt: "desc" },
      take: 20,
      select: { id: true, squadId: true, fromUserId: true, createdAt: true },
    });
  }

  async markNudgesSeen(userId: string, at: Date) {
    await this.prisma.squadNudge.updateMany({ where: { toUserId: userId, seenAt: null }, data: { seenAt: at } });
  }

  async squadsForExam(examCode: string, limit: number) {
    const rows = await this.prisma.squad.findMany({
      where: { examCode },
      take: limit,
      include: { members: { where: { showStudying: true }, select: { userId: true } } },
    });
    return rows.map(({ members, ...squad }) => ({ squad, visibleUserIds: members.map((m) => m.userId) }));
  }

  async markRead(squadId: string, userId: string, at: Date) {
    await this.prisma.squadMember.updateMany({ where: { squadId, userId }, data: { lastReadAt: at } });
  }

  /** At most MAX_SQUADS_PER_USER squads, so two small queries per squad. */
  async inbox(userId: string) {
    const rows = await this.prisma.squadMember.findMany({ where: { userId }, include: { squad: true } });
    return Promise.all(
      rows.map(async ({ squad, lastReadAt, joinedAt }) => {
        const [last, unread] = await Promise.all([
          this.prisma.chatMessage.findFirst({ where: { squadId: squad.id }, orderBy: { createdAt: "desc" } }),
          this.prisma.chatMessage.count({
            where: { squadId: squad.id, userId: { not: userId }, hiddenAt: null, createdAt: { gt: lastReadAt ?? joinedAt } },
          }),
        ]);
        return { squad, last, unread };
      }),
    );
  }
}
