import type { PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/index.js";
import type { DirectChatRow, DirectMemberRow, DirectMessageRow, DirectPrivacyRow, DirectStore } from "../application/direct-messages.js";
import type { LastSeenVisibility } from "../application/chat-service.js";

const bytes = (b: Uint8Array): Buffer => Buffer.from(b);

/**
 * Prisma P2021 (table missing) and P2022 (column missing) mean the database has not had the latest SQL yet
 * (064_direct_chat_parity.sql adds the r32 columns). Plain text chats must keep working until it is run, so each read
 * and write below has a path that only touches the original columns.
 */
export function isMissingSchema(e: unknown): boolean {
  const code = (e as { code?: unknown } | null)?.code;
  return code === "P2021" || code === "P2022";
}

async function tolerant<T>(full: () => Promise<T>, legacy: () => Promise<T>): Promise<T> {
  try {
    return await full();
  } catch (e) {
    if (isMissingSchema(e)) return legacy();
    throw e;
  }
}

const needsUpgrade = (feature: string): never => {
  throw new DomainError("FEATURE_PAUSED", { feature });
};

const CHAT_BASE = { id: true, userLow: true, userHigh: true, disappearSeconds: true, lastMessageAt: true, createdAt: true } as const;
const MEMBER_BASE = { chatId: true, userId: true, mutedAt: true, clearedAt: true, lastReadAt: true } as const;
const MSG_BASE = { id: true, chatId: true, senderId: true, ciphertext: true, nonce: true, keyVersion: true, createdAt: true, expiresAt: true, hiddenAt: true } as const;

const chatOld = <T extends object>(r: T): T & { pinnedMessageId: null } => ({ ...r, pinnedMessageId: null });
const memberOld = <T extends object>(r: T): T & { lastDeliveredAt: null; lastSeenReceiptAt: null } => ({ ...r, lastDeliveredAt: null, lastSeenReceiptAt: null });

function msg(r: {
  id: string;
  chatId: string;
  senderId: string;
  ciphertext: Uint8Array;
  nonce: Uint8Array;
  keyVersion: number;
  createdAt: Date;
  expiresAt: Date | null;
  hiddenAt: Date | null;
  replyToId: string | null;
  forwarded: boolean;
  imagePath: string | null;
  deletedAt: Date | null;
  deletedBy: string | null;
}): DirectMessageRow {
  return { ...r, ciphertext: bytes(r.ciphertext), nonce: bytes(r.nonce) };
}

const msgOld = (r: Omit<Parameters<typeof msg>[0], "replyToId" | "forwarded" | "imagePath" | "deletedAt" | "deletedBy">): DirectMessageRow =>
  msg({ ...r, replyToId: null, forwarded: false, imagePath: null, deletedAt: null, deletedBy: null });

/** Direct messages over squads-owned tables (r29). Ciphertext only; the key never reaches this layer. */
export class PrismaDirectStore implements DirectStore {
  constructor(private readonly prisma: PrismaClient) {}

  chat(id: string): Promise<DirectChatRow | null> {
    return tolerant(
      () => this.prisma.directChat.findUnique({ where: { id } }),
      async () => {
        const r = await this.prisma.directChat.findUnique({ where: { id }, select: CHAT_BASE });
        return r ? chatOld(r) : null;
      },
    );
  }

  chatOfPair(a: string, b: string): Promise<DirectChatRow | null> {
    const [userLow, userHigh] = a < b ? [a, b] : [b, a];
    const where = { userLow_userHigh: { userLow, userHigh } };
    return tolerant(
      () => this.prisma.directChat.findUnique({ where }),
      async () => {
        const r = await this.prisma.directChat.findUnique({ where, select: CHAT_BASE });
        return r ? chatOld(r) : null;
      },
    );
  }

  async createChat(low: string, high: string, disappearSeconds: number, at: Date): Promise<DirectChatRow> {
    const existing = await this.chatOfPair(low, high);
    if (existing) return existing;
    try {
      return await this.prisma.$transaction(async (tx) => {
        // Only the original columns are read back, so this also works before 064 is run; a new chat has no pin.
        const chat = chatOld(await tx.directChat.create({ data: { userLow: low, userHigh: high, disappearSeconds, createdAt: at }, select: CHAT_BASE }));
        await tx.directChatMember.createMany({
          data: [
            { chatId: chat.id, userId: low },
            { chatId: chat.id, userId: high },
          ],
        });
        return chat;
      });
    } catch (e) {
      // Two people opened the chat at the same moment: the unique pair wins, the loser reads it.
      const raced = await this.chatOfPair(low, high);
      if (raced) return raced;
      throw e;
    }
  }

  member(chatId: string, userId: string): Promise<DirectMemberRow | null> {
    const where = { chatId_userId: { chatId, userId } };
    return tolerant(
      () => this.prisma.directChatMember.findUnique({ where }),
      async () => {
        const r = await this.prisma.directChatMember.findUnique({ where, select: MEMBER_BASE });
        return r ? memberOld(r) : null;
      },
    );
  }

  async updateMember(
    chatId: string,
    userId: string,
    patch: { mutedAt?: Date | null; clearedAt?: Date | null; lastReadAt?: Date | null; lastDeliveredAt?: Date | null; lastSeenReceiptAt?: Date | null },
  ) {
    const where = { chatId_userId: { chatId, userId } };
    await tolerant(
      async () => {
        await this.prisma.directChatMember.update({ where, data: patch, select: { chatId: true } });
      },
      async () => {
        // Ticks need the 064 columns; mute, clear and read position work without them.
        const { lastDeliveredAt: _d, lastSeenReceiptAt: _s, ...old } = patch;
        if (Object.keys(old).length) await this.prisma.directChatMember.update({ where, data: old, select: { chatId: true } });
      },
    );
  }

  async setDisappear(chatId: string, seconds: number) {
    await this.prisma.directChat.update({ where: { id: chatId }, data: { disappearSeconds: seconds }, select: { id: true } });
  }

  async setPinned(chatId: string, messageId: string | null) {
    await tolerant(
      async () => {
        await this.prisma.directChat.update({ where: { id: chatId }, data: { pinnedMessageId: messageId }, select: { id: true } });
      },
      async () => needsUpgrade("chat_pin"),
    );
  }

  async addMessage(m: Omit<DirectMessageRow, "id" | "hiddenAt" | "deletedAt" | "deletedBy">): Promise<DirectMessageRow> {
    const base = { chatId: m.chatId, senderId: m.senderId, ciphertext: new Uint8Array(m.ciphertext), nonce: new Uint8Array(m.nonce), keyVersion: m.keyVersion, createdAt: m.createdAt, expiresAt: m.expiresAt };
    const touch = () => this.prisma.directChat.update({ where: { id: m.chatId }, data: { lastMessageAt: m.createdAt }, select: { id: true } });
    return tolerant(
      async () => {
        const [row] = await this.prisma.$transaction([
          this.prisma.directMessage.create({ data: { ...base, replyToId: m.replyToId, forwarded: m.forwarded, imagePath: m.imagePath } }),
          touch(),
        ]);
        return msg(row);
      },
      async () => {
        // Before 064: plain text only. Replies, forwards and photos need the new columns.
        if (m.replyToId || m.forwarded || m.imagePath) return needsUpgrade("chat_parity");
        const [row] = await this.prisma.$transaction([this.prisma.directMessage.create({ data: base, select: MSG_BASE }), touch()]);
        return msgOld(row);
      },
    );
  }

  async messages(chatId: string, q: { after: Date | null; since: Date | null; now: Date; limit: number }): Promise<DirectMessageRow[]> {
    const args = {
      where: {
        chatId,
        AND: [
          { OR: [{ expiresAt: null }, { expiresAt: { gt: q.now } }] },
          ...(q.after ? [{ createdAt: { gt: q.after } }] : []),
          ...(q.since ? [{ createdAt: { gt: q.since } }] : []),
        ],
      },
      orderBy: [{ createdAt: "desc" as const }, { id: "desc" as const }],
      take: q.limit,
    };
    return tolerant(
      async () => (await this.prisma.directMessage.findMany(args)).reverse().map(msg),
      async () => (await this.prisma.directMessage.findMany({ ...args, select: MSG_BASE })).reverse().map(msgOld),
    );
  }

  async message(id: string): Promise<DirectMessageRow | null> {
    return tolerant(
      async () => {
        const r = await this.prisma.directMessage.findUnique({ where: { id } });
        return r ? msg(r) : null;
      },
      async () => {
        const r = await this.prisma.directMessage.findUnique({ where: { id }, select: MSG_BASE });
        return r ? msgOld(r) : null;
      },
    );
  }

  async messagesByIds(ids: string[]): Promise<DirectMessageRow[]> {
    if (!ids.length) return [];
    const where = { id: { in: ids } };
    return tolerant(
      async () => (await this.prisma.directMessage.findMany({ where })).map(msg),
      async () => (await this.prisma.directMessage.findMany({ where, select: MSG_BASE })).map(msgOld),
    );
  }

  async markDeleted(messageId: string, by: string, at: Date) {
    await tolerant(
      async () => {
        await this.prisma.directMessage.update({ where: { id: messageId }, data: { deletedAt: at, deletedBy: by }, select: { id: true } });
      },
      async () => needsUpgrade("chat_parity"),
    );
  }

  // Reactions, stars and delete-for-me share the squad chat tables (no foreign key; message ids are unique).
  async reactions(ids: string[]) {
    if (!ids.length) return [];
    return tolerant(
      async () => (await this.prisma.chatMessageReaction.findMany({ where: { messageId: { in: ids } } })).map((r) => ({ messageId: r.messageId, userId: r.userId, emoji: r.emoji })),
      async () => [],
    );
  }

  async setReaction(messageId: string, userId: string, emoji: string | null) {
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

  async starredIds(userId: string, ids: string[]) {
    if (!ids.length) return new Set<string>();
    return tolerant(
      async () => new Set((await this.prisma.chatMessageStar.findMany({ where: { userId, messageId: { in: ids } }, select: { messageId: true } })).map((r) => r.messageId)),
      async () => new Set<string>(),
    );
  }

  async setStar(messageId: string, userId: string, on: boolean) {
    if (!on) {
      await this.prisma.chatMessageStar.deleteMany({ where: { messageId, userId } });
      return;
    }
    await this.prisma.chatMessageStar.upsert({ where: { messageId_userId: { messageId, userId } }, create: { messageId, userId }, update: {} });
  }

  async hiddenForMe(userId: string, ids: string[]) {
    if (!ids.length) return new Set<string>();
    return tolerant(
      async () => new Set((await this.prisma.chatMessageHidden.findMany({ where: { userId, messageId: { in: ids } }, select: { messageId: true } })).map((r) => r.messageId)),
      async () => new Set<string>(),
    );
  }

  async hideForMe(messageId: string, userId: string) {
    await this.prisma.chatMessageHidden.upsert({ where: { messageId_userId: { messageId, userId } }, create: { messageId, userId }, update: {} });
  }

  async imageUsed(path: string) {
    return tolerant(
      async () => (await this.prisma.directMessage.count({ where: { imagePath: path } })) > 0,
      async () => false,
    );
  }

  async privacy(userIds: string[]): Promise<Map<string, DirectPrivacyRow>> {
    // No privacy table yet (041 not run): everyone is on the defaults.
    return tolerant(
      async () => {
        const rows = await this.prisma.chatPrivacy.findMany({ where: { userId: { in: userIds } } });
        return new Map<string, DirectPrivacyRow>(
          rows.map((r) => [r.userId, { lastSeenAt: r.lastSeenAt, lastSeenVisibility: r.lastSeenVisibility as LastSeenVisibility, readReceipts: r.readReceipts }]),
        );
      },
      async () => new Map<string, DirectPrivacyRow>(),
    );
  }

  async hide(ids: string[], at: Date) {
    if (ids.length) await this.prisma.directMessage.updateMany({ where: { id: { in: ids } }, data: { hiddenAt: at } });
  }

  async inbox(userId: string, now: Date) {
    const members: DirectMemberRow[] = await tolerant(
      () => this.prisma.directChatMember.findMany({ where: { userId } }),
      async () => (await this.prisma.directChatMember.findMany({ where: { userId }, select: MEMBER_BASE })).map(memberOld),
    );
    if (!members.length) return [];
    const chatIds = { id: { in: members.map((m) => m.chatId) } };
    const chats: DirectChatRow[] = await tolerant(
      () => this.prisma.directChat.findMany({ where: chatIds }),
      async () => (await this.prisma.directChat.findMany({ where: chatIds, select: CHAT_BASE })).map(chatOld),
    );
    const byChat = new Map(chats.map((c) => [c.id, c]));
    const out: { chat: DirectChatRow; me: DirectMemberRow; last: DirectMessageRow | null; unread: number }[] = [];
    for (const me of members) {
      const chat = byChat.get(me.chatId);
      if (!chat) continue;
      const live = { OR: [{ expiresAt: null }, { expiresAt: { gt: now } }] };
      const since = me.clearedAt ? { createdAt: { gt: me.clearedAt } } : {};
      const lastWhere = { chatId: chat.id, hiddenAt: null, AND: [live, since] };
      const lastOrder = [{ createdAt: "desc" as const }, { id: "desc" as const }];
      const [last, unread] = await Promise.all([
        tolerant(
          async () => {
            const r = await this.prisma.directMessage.findFirst({ where: lastWhere, orderBy: lastOrder });
            return r ? msg(r) : null;
          },
          async () => {
            const r = await this.prisma.directMessage.findFirst({ where: lastWhere, orderBy: lastOrder, select: MSG_BASE });
            return r ? msgOld(r) : null;
          },
        ),
        this.prisma.directMessage.count({
          where: {
            chatId: chat.id,
            senderId: { not: userId },
            hiddenAt: null,
            AND: [live, since, me.lastReadAt ? { createdAt: { gt: me.lastReadAt } } : {}],
          },
        }),
      ]);
      // A chat with nothing left to show (never written in, or everything expired or cleared) is not listed.
      if (!last) continue;
      out.push({ chat, me, last, unread });
    }
    return out;
  }

  async purgeExpired(now: Date, limit: number): Promise<number> {
    const rows = await this.prisma.directMessage.findMany({ where: { expiresAt: { lte: now } }, select: { id: true }, orderBy: { expiresAt: "asc" }, take: limit });
    if (!rows.length) return 0;
    const r = await this.prisma.directMessage.deleteMany({ where: { id: { in: rows.map((x) => x.id) }, expiresAt: { lte: now } } });
    return r.count;
  }

  async imagePathsInChatsOf(userId: string): Promise<string[]> {
    return tolerant(
      async () => {
        const chats = await this.prisma.directChat.findMany({ where: { OR: [{ userLow: userId }, { userHigh: userId }] }, select: { id: true } });
        if (!chats.length) return [];
        const rows = await this.prisma.directMessage.findMany({ where: { chatId: { in: chats.map((c) => c.id) }, imagePath: { not: null } }, select: { imagePath: true } });
        return rows.flatMap((r) => (r.imagePath ? [r.imagePath] : []));
      },
      // Before 064 ran there is no imagePath column, so there are no photos.
      async () => [],
    );
  }

  async forgetUser(userId: string): Promise<number> {
    const chats = await this.prisma.directChat.findMany({ where: { OR: [{ userLow: userId }, { userHigh: userId }] }, select: { id: true } });
    const ids = chats.map((c) => c.id);
    if (!ids.length) return 0;
    const msgIds = (await this.prisma.directMessage.findMany({ where: { chatId: { in: ids } }, select: { id: true } })).map((x) => x.id);
    const [m] = await this.prisma.$transaction([
      this.prisma.directMessage.deleteMany({ where: { chatId: { in: ids } } }),
      this.prisma.directChatMember.deleteMany({ where: { chatId: { in: ids } } }),
      this.prisma.chatMessageReaction.deleteMany({ where: { messageId: { in: msgIds } } }),
      this.prisma.chatMessageStar.deleteMany({ where: { messageId: { in: msgIds } } }),
      this.prisma.chatMessageHidden.deleteMany({ where: { messageId: { in: msgIds } } }),
      this.prisma.directChat.deleteMany({ where: { id: { in: ids } } }),
    ]);
    return m.count;
  }
}
