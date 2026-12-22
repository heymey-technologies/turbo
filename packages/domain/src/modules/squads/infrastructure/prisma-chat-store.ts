import type { PrismaClient } from "@heymey/db";
import type { ChatMemberState, ChatMsg, ChatStore, LastSeenVisibility, NewChatMsg, PrivacyRow } from "../application/chat-service.js";

/** Squad chat extras (r30) over squads-owned tables. */
export class PrismaChatStore implements ChatStore {
  constructor(private readonly prisma: PrismaClient) {}

  async squadMeta(squadId: string): Promise<{ iconKey: string; pinnedMessageId: string | null } | null> {
    return this.prisma.squad.findUnique({ where: { id: squadId }, select: { iconKey: true, pinnedMessageId: true } });
  }

  async setIcon(squadId: string, iconKey: string): Promise<void> {
    await this.prisma.squad.update({ where: { id: squadId }, data: { iconKey } });
  }

  async setDescription(squadId: string, description: string): Promise<void> {
    await this.prisma.squad.update({ where: { id: squadId }, data: { description } });
  }

  async setPinned(squadId: string, messageId: string | null): Promise<void> {
    await this.prisma.squad.update({ where: { id: squadId }, data: { pinnedMessageId: messageId } });
  }

  memberStates(squadId: string): Promise<ChatMemberState[]> {
    return this.prisma.squadMember.findMany({
      where: { squadId },
      select: { userId: true, role: true, joinedAt: true, mutedAt: true, lastDeliveredAt: true, lastSeenReceiptAt: true },
    });
  }

  async setRole(squadId: string, userId: string, role: string): Promise<void> {
    await this.prisma.squadMember.update({ where: { squadId_userId: { squadId, userId } }, data: { role } });
  }

  async setMuted(squadId: string, userId: string, at: Date | null): Promise<void> {
    await this.prisma.squadMember.update({ where: { squadId_userId: { squadId, userId } }, data: { mutedAt: at } });
  }

  async markDelivered(squadId: string, userId: string, at: Date): Promise<void> {
    await this.prisma.squadMember.updateMany({
      where: { squadId, userId, OR: [{ lastDeliveredAt: null }, { lastDeliveredAt: { lt: at } }] },
      data: { lastDeliveredAt: at },
    });
  }

  async markSeen(squadId: string, userId: string, at: Date): Promise<void> {
    await this.prisma.squadMember.updateMany({
      where: { squadId, userId, OR: [{ lastSeenReceiptAt: null }, { lastSeenReceiptAt: { lt: at } }] },
      data: { lastSeenReceiptAt: at },
    });
  }

  async deleteSquad(squadId: string): Promise<string[]> {
    return this.prisma.$transaction(async (tx) => {
      const msgs = await tx.chatMessage.findMany({ where: { squadId }, select: { id: true, imagePath: true } });
      const ids = msgs.map((m) => m.id);
      if (ids.length) {
        await tx.chatMessageReaction.deleteMany({ where: { messageId: { in: ids } } });
        await tx.chatMessageStar.deleteMany({ where: { messageId: { in: ids } } });
        await tx.chatMessageHidden.deleteMany({ where: { messageId: { in: ids } } });
      }
      await tx.chatMessage.deleteMany({ where: { squadId } });
      await tx.squadNudge.deleteMany({ where: { squadId } });
      await tx.squadMember.deleteMany({ where: { squadId } });
      await tx.squad.delete({ where: { id: squadId } });
      return msgs.flatMap((m) => (m.imagePath ? [m.imagePath] : []));
    });
  }

  insert(m: NewChatMsg): Promise<ChatMsg> {
    return this.prisma.chatMessage.create({ data: m });
  }

  async list(squadId: string, viewer: string, q: { after: Date | null; before: Date | null; limit: number }): Promise<ChatMsg[]> {
    const hiddenRows = await this.prisma.chatMessageHidden.findMany({ where: { userId: viewer }, select: { messageId: true } });
    const hidden = hiddenRows.map((h) => h.messageId);
    const notHidden = hidden.length ? { id: { notIn: hidden } } : {};
    if (q.after && !q.before) {
      return this.prisma.chatMessage.findMany({ where: { squadId, createdAt: { gt: q.after }, ...notHidden }, orderBy: { createdAt: "asc" }, take: q.limit });
    }
    const rows = await this.prisma.chatMessage.findMany({
      where: { squadId, ...(q.before ? { createdAt: { lt: q.before } } : {}), ...notHidden },
      orderBy: { createdAt: "desc" },
      take: q.limit,
    });
    return rows.reverse();
  }

  get(id: string): Promise<ChatMsg | null> {
    return this.prisma.chatMessage.findUnique({ where: { id } });
  }

  getMany(ids: string[]): Promise<ChatMsg[]> {
    return this.prisma.chatMessage.findMany({ where: { id: { in: ids } } });
  }

  reactions(ids: string[]): Promise<{ messageId: string; userId: string; emoji: string }[]> {
    return this.prisma.chatMessageReaction.findMany({ where: { messageId: { in: ids } }, select: { messageId: true, userId: true, emoji: true } });
  }

  async setReaction(messageId: string, userId: string, emoji: string | null): Promise<void> {
    if (emoji === null) {
      await this.prisma.chatMessageReaction.deleteMany({ where: { messageId, userId } });
      return;
    }
    await this.prisma.chatMessageReaction.upsert({
      where: { messageId_userId: { messageId, userId } },
      create: { messageId, userId, emoji },
      update: { emoji },
    });
  }

  async starredIds(userId: string, ids: string[]): Promise<Set<string>> {
    const rows = await this.prisma.chatMessageStar.findMany({ where: { userId, messageId: { in: ids } }, select: { messageId: true } });
    return new Set(rows.map((r) => r.messageId));
  }

  async setStar(messageId: string, userId: string, on: boolean, at: Date): Promise<void> {
    if (!on) {
      await this.prisma.chatMessageStar.deleteMany({ where: { messageId, userId } });
      return;
    }
    await this.prisma.chatMessageStar.upsert({ where: { messageId_userId: { messageId, userId } }, create: { messageId, userId, createdAt: at }, update: {} });
  }

  async starred(userId: string, squadIds: string[], limit: number): Promise<ChatMsg[]> {
    const stars = await this.prisma.chatMessageStar.findMany({ where: { userId }, orderBy: { createdAt: "desc" }, take: limit * 2, select: { messageId: true } });
    if (stars.length === 0 || squadIds.length === 0) return [];
    const rows = await this.prisma.chatMessage.findMany({ where: { id: { in: stars.map((s) => s.messageId) }, squadId: { in: squadIds } }, take: limit });
    return rows;
  }

  async hideForMe(messageId: string, userId: string, at: Date): Promise<void> {
    await this.prisma.chatMessageHidden.upsert({ where: { messageId_userId: { messageId, userId } }, create: { messageId, userId, createdAt: at }, update: {} });
  }

  async markDeleted(id: string, by: string, at: Date): Promise<void> {
    await this.prisma.chatMessage.update({ where: { id }, data: { deletedAt: at, deletedBy: by } });
  }

  async imageUsed(path: string): Promise<boolean> {
    return (await this.prisma.chatMessage.count({ where: { imagePath: path } })) > 0;
  }

  async imagePathsOfUser(userId: string): Promise<string[]> {
    const rows = await this.prisma.chatMessage.findMany({ where: { userId, imagePath: { not: null } }, select: { imagePath: true } });
    return rows.flatMap((r) => (r.imagePath ? [r.imagePath] : []));
  }

  async markUserImagesDeleted(userId: string, at: Date): Promise<number> {
    const r = await this.prisma.chatMessage.updateMany({ where: { userId, imagePath: { not: null }, deletedAt: null }, data: { deletedAt: at, deletedBy: userId } });
    return r.count;
  }

  async privacy(userIds: string[]): Promise<Map<string, PrivacyRow>> {
    const rows = await this.prisma.chatPrivacy.findMany({ where: { userId: { in: userIds } } });
    return new Map(rows.map((r) => [r.userId, { userId: r.userId, lastSeenAt: r.lastSeenAt, lastSeenVisibility: r.lastSeenVisibility as LastSeenVisibility, readReceipts: r.readReceipts }]));
  }

  async touch(userId: string, at: Date, gapMs: number): Promise<boolean> {
    const cutoff = new Date(at.getTime() - gapMs);
    const updated = await this.prisma.chatPrivacy.updateMany({
      where: { userId, OR: [{ lastSeenAt: null }, { lastSeenAt: { lt: cutoff } }] },
      data: { lastSeenAt: at },
    });
    if (updated.count > 0) return true;
    if (await this.prisma.chatPrivacy.findUnique({ where: { userId }, select: { userId: true } })) return false;
    await this.prisma.chatPrivacy.createMany({ data: [{ userId, lastSeenAt: at, updatedAt: at }], skipDuplicates: true });
    return true;
  }

  async setPrivacy(userId: string, patch: { lastSeenVisibility?: LastSeenVisibility; readReceipts?: boolean }, at: Date): Promise<void> {
    await this.prisma.chatPrivacy.upsert({ where: { userId }, create: { userId, ...patch, updatedAt: at }, update: { ...patch, updatedAt: at } });
  }
}
