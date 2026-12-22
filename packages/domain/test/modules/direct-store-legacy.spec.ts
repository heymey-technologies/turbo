// Direct chat keeps working on a database that has not had 064_direct_chat_parity.sql yet (r32 columns missing).
import { randomBytes } from "node:crypto";
import { describe, expect, it } from "vitest";
import type { PrismaClient } from "@heymey/db";
import { createChatCipher, createDirectMessagesModule } from "../../src/modules/squads/index.js";
import { PrismaDirectStore } from "../../src/modules/squads/infrastructure/prisma-direct-store.js";
import { id } from "./direct-mem-store.js";

const [A, B] = [id(1), id(2)];
const T0 = new Date(Date.UTC(2026, 12 - 1, 4, 6));
const missing = () => Object.assign(new Error("The column `DirectChat.pinnedMessageId` does not exist"), { code: "P2022" });

/** A fake client for a database from before 064: any query that reads or writes a new column fails with P2022. */
function oldDatabase() {
  const chat = { id: id(50), userLow: A, userHigh: B, disappearSeconds: 604800, lastMessageAt: null as Date | null, createdAt: T0 };
  const members = [A, B].map((u) => ({ chatId: chat.id, userId: u, mutedAt: null, clearedAt: null, lastReadAt: null }));
  const msgs: Record<string, unknown>[] = [];
  const needSelect = (a: { select?: unknown } | undefined) => {
    if (!a?.select) throw missing();
  };
  const prisma = {
    directChat: {
      findUnique: async (a: { select?: unknown }) => (needSelect(a), chat),
      findMany: async (a: { select?: unknown }) => (needSelect(a), [chat]),
      create: async (a: { select?: unknown }) => (needSelect(a), chat),
      update: async (a: { select?: unknown; data: Record<string, unknown> }) => {
        if ("pinnedMessageId" in a.data) throw missing();
        return chat;
      },
    },
    directChatMember: {
      findUnique: async (a: { select?: unknown; where: { chatId_userId: { userId: string } } }) => (needSelect(a), members.find((m) => m.userId === a.where.chatId_userId.userId) ?? null),
      findMany: async (a: { select?: unknown; where: { userId: string } }) => (needSelect(a), members.filter((m) => m.userId === a.where.userId)),
      update: async (a: { data: Record<string, unknown> }) => {
        if ("lastDeliveredAt" in a.data || "lastSeenReceiptAt" in a.data) throw missing();
        return members[0];
      },
      createMany: async () => ({ count: 2 }),
    },
    directMessage: {
      create: async (a: { select?: unknown; data: Record<string, unknown> }) => {
        needSelect(a);
        const row = { id: id(60 + msgs.length), hiddenAt: null, ...a.data };
        msgs.push(row);
        return row;
      },
      findFirst: async (a: { select?: unknown }) => (needSelect(a), msgs.at(-1) ?? null),
      findMany: async (a: { select?: unknown }) => (needSelect(a), [...msgs].reverse()),
      findUnique: async (a: { select?: unknown }) => (needSelect(a), msgs.at(-1) ?? null),
      count: async (a: { where?: { imagePath?: string } }) => (a.where?.imagePath ? (() => { throw missing(); })() : 0),
    },
    chatMessageReaction: { findMany: async () => { throw Object.assign(new Error("relation does not exist"), { code: "P2021" }); } },
    chatMessageStar: { findMany: async () => { throw Object.assign(new Error("relation does not exist"), { code: "P2021" }); } },
    chatMessageHidden: { findMany: async () => { throw Object.assign(new Error("relation does not exist"), { code: "P2021" }); } },
    chatPrivacy: { findMany: async () => { throw Object.assign(new Error("relation does not exist"), { code: "P2021" }); } },
    $transaction: async (x: unknown) => (typeof x === "function" ? (x as (t: unknown) => unknown)(prisma) : Promise.all(x as Promise<unknown>[])),
  };
  return prisma as unknown as PrismaClient;
}

function api(prisma: PrismaClient) {
  return createDirectMessagesModule({
    prisma,
    cipher: createChatCipher(randomBytes(32).toString("hex")),
    now: () => T0,
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: "Name", avatarId: null, avatarKey: null }])),
      isMinor: async () => false,
      mutualFollow: async () => true,
      allowsMessagesFromAnyone: async () => false,
    },
    moderation: { activeRestrictions: async () => [], actionedTargets: async () => new Set(), fileReport: async () => ({ caseId: "c", isNew: true }) },
  });
}

describe("direct chat before 064_direct_chat_parity.sql", () => {
  it("opens the chat, sends text and lists it instead of failing", async () => {
    const dm = api(oldDatabase());
    const chat = await dm.open(A, B);
    expect(chat).toMatchObject({ chatId: id(50), person: { id: B } });
    const sent = await dm.send(A, chat.chatId, "hello there");
    expect(sent).toMatchObject({ body: "hello there", mine: true, tick: "sent" });
    const inbox = await dm.chats(A);
    expect(inbox.items).toHaveLength(1);
    expect(inbox.items[0]?.last?.body).toBe("hello there");
    const page = await dm.messages(B, chat.chatId, null);
    expect(page.items.map((m) => m.body)).toEqual(["hello there"]);
  });

  it("says plainly that photos and replies need the update, rather than failing with a bare error", async () => {
    const dm = api(oldDatabase());
    const chat = await dm.open(A, B);
    await expect(dm.send(A, chat.chatId, { body: "x", forwarded: true })).rejects.toMatchObject({ code: "FEATURE_PAUSED", details: { feature: "chat_parity" } });
  });

  it("still throws real database failures", async () => {
    const prisma = oldDatabase();
    (prisma as unknown as { directChat: { findUnique: () => never } }).directChat.findUnique = () => {
      throw Object.assign(new Error("connection reset"), { code: "P1001" });
    };
    await expect(new PrismaDirectStore(prisma).chat(id(50))).rejects.toMatchObject({ code: "P1001" });
  });
});
