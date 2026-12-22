import { describe, expect, it } from "vitest";
import {
  createChatModule,
  isReactionEmoji,
  tickOf,
  type ChatMemberState,
  type ChatMsg,
  type ChatStore,
  type MemberRow,
  type PrivacyRow,
  type SquadRow,
  type SquadStore,
} from "../../src/modules/squads/index.js";

const A = "00000000-0000-7000-8000-00000000000a";
const B = "00000000-0000-7000-8000-00000000000b";
const C = "00000000-0000-7000-8000-00000000000c";
const SQ = "00000000-0000-7000-8000-0000000000f1";
let clock = new Date("2026-12-04T10:00:00Z");
const tick = (ms: number) => (clock = new Date(clock.getTime() + ms));

function setup(opts: { minors?: string[]; contacts?: [string, string][]; images?: { remove(paths: string[]): Promise<void> } } = {}) {
  const squad: SquadRow = {
    id: SQ, name: "Night owls", description: "", examCode: "TNPSC", district: null, language: "en", isOpen: true,
    inviteCode: "ABCDEFGH", capacity: 30, memberCount: 0, ownerId: A, createdAt: clock,
  };
  const squads = new Map<string, SquadRow>([[SQ, squad]]);
  const members = new Map<string, MemberRow>();
  const states = new Map<string, ChatMemberState>();
  const msgs: ChatMsg[] = [];
  const reactions: { messageId: string; userId: string; emoji: string }[] = [];
  const hiddenFor = new Set<string>();
  const privacy = new Map<string, PrivacyRow>();
  let pinned: string | null = null;
  let icon = "lamp";
  let n = 0;
  const addMember = (userId: string, role: string, joinedAt = clock) => {
    members.set(userId, { userId, role, showStudying: true, joinedAt });
    states.set(userId, { userId, role, joinedAt, mutedAt: null, lastDeliveredAt: null, lastSeenReceiptAt: null });
    squad.memberCount++;
  };
  const squadStore = {
    get: async (id: string) => squads.get(id) ?? null,
    member: async (_s: string, u: string) => members.get(u) ?? null,
    members: async () => [...members.values()],
    mine: async (u: string) => (members.has(u) ? [squad] : []),
    join: async (_s: string, u: string, role: string, at: Date) => {
      addMember(u, role, at);
      return true;
    },
    leave: async (_s: string, u: string) => {
      squad.memberCount--;
      states.delete(u);
      return members.delete(u);
    },
    setCaptain: async (_s: string, u: string) => {
      const m = members.get(u);
      if (m) m.role = "captain";
      const st = states.get(u);
      if (st) st.role = "captain";
    },
    hide: async () => {},
    markRead: async () => {},
  } as unknown as SquadStore;
  const store: ChatStore = {
    squadMeta: async () => ({ iconKey: icon, pinnedMessageId: pinned }),
    setIcon: async (_s, k) => void (icon = k),
    setDescription: async (_s, t) => void (squad.description = t),
    setPinned: async (_s, id) => void (pinned = id),
    memberStates: async () => [...states.values()],
    setRole: async (_s, u, role) => {
      const m = members.get(u);
      const st = states.get(u);
      if (m) m.role = role;
      if (st) st.role = role;
    },
    setMuted: async (_s, u, at) => void (states.get(u)!.mutedAt = at),
    markDelivered: async (_s, u, at) => void (states.get(u)!.lastDeliveredAt = at),
    markSeen: async (_s, u, at) => void (states.get(u)!.lastSeenReceiptAt = at),
    deleteSquad: async () => {
      squads.delete(SQ);
      msgs.length = 0;
      return [];
    },
    insert: async (m) => {
      const row: ChatMsg = { ...m, id: `m${++n}`, hiddenAt: null, deletedAt: null, deletedBy: null };
      msgs.push(row);
      return row;
    },
    list: async (_s, viewer) => msgs.filter((m) => !hiddenFor.has(`${m.id}:${viewer}`)),
    get: async (id) => msgs.find((m) => m.id === id) ?? null,
    getMany: async (ids) => msgs.filter((m) => ids.includes(m.id)),
    reactions: async (ids) => reactions.filter((r) => ids.includes(r.messageId)),
    setReaction: async (messageId, userId, emoji) => {
      const i = reactions.findIndex((r) => r.messageId === messageId && r.userId === userId);
      if (i >= 0) reactions.splice(i, 1);
      if (emoji) reactions.push({ messageId, userId, emoji });
    },
    starredIds: async () => new Set<string>(),
    setStar: async () => {},
    starred: async () => [],
    hideForMe: async (id, u) => void hiddenFor.add(`${id}:${u}`),
    markDeleted: async (id, by, at) => {
      const m = msgs.find((x) => x.id === id);
      if (m) {
        m.deletedAt = at;
        m.deletedBy = by;
      }
    },
    imageUsed: async () => false,
    imagePathsOfUser: async (u) => msgs.flatMap((m) => (m.userId === u && m.imagePath ? [m.imagePath] : [])),
    markUserImagesDeleted: async (u, at) => {
      const hit = msgs.filter((m) => m.userId === u && m.imagePath && !m.deletedAt);
      for (const m of hit) {
        m.deletedAt = at;
        m.deletedBy = u;
      }
      return hit.length;
    },
    privacy: async (ids) => new Map([...privacy].filter(([k]) => ids.includes(k))),
    touch: async (u, at) => {
      privacy.set(u, { userId: u, lastSeenAt: at, lastSeenVisibility: privacy.get(u)?.lastSeenVisibility ?? "contacts", readReceipts: privacy.get(u)?.readReceipts ?? true });
      return true;
    },
    setPrivacy: async (u, p) => {
      const cur = privacy.get(u) ?? { userId: u, lastSeenAt: null, lastSeenVisibility: "contacts" as const, readReceipts: true };
      privacy.set(u, { ...cur, ...p });
    },
  };
  const contacts = opts.contacts ?? [];
  const chat = createChatModule({
    chatStore: store,
    squads: squadStore,
    moderation: { activeRestrictions: async () => [], fileReport: async () => ({ caseId: "c", isNew: true }), actionedTargets: async () => new Set<string>() },
    names: { displayNames: async (ids) => new Map(ids.map((i) => [i, i === A ? "Asha" : i === B ? "Bala" : "Chitra"])) },
    people: {
      isMinor: async (u) => (opts.minors ?? []).includes(u),
      exists: async () => true,
      mutualFollow: async (a, b) => contacts.some(([x, y]) => (x === a && y === b) || (x === b && y === a)),
    },
    images: opts.images ? { signUpload: async () => ({ url: "u", expiresAt: new Date() }), stat: async () => null, signRead: async () => new Map<string, string>(), remove: opts.images.remove } : null,
    direct: { openWith: async () => ({ chatId: "chat" }), sendText: async () => ({ id: "dm" }), sendShare: async () => ({ id: "dm" }) },
    now: () => clock,
  });
  addMember(A, "captain", new Date("2026-12-01T00:00:00Z"));
  addMember(B, "member", new Date("2026-12-02T00:00:00Z"));
  addMember(C, "member", new Date("2026-12-03T00:00:00Z"));
  return { chat, msgs, members, states, squads, privacy, get icon() { return icon; }, get pinned() { return pinned; } };
}

describe("ticks", () => {
  it("goes sent, delivered, then seen, and stays at delivered when I turned receipts off", async () => {
    const s = setup();
    const sent = await s.chat.post(A, SQ, { body: "hello team", replyToId: null, imageId: null });
    expect(sent.tick).toBe("sent");
    tick(1000);
    await s.chat.messages(B, SQ, null, null);
    expect((await s.chat.messages(A, SQ, null, null)).items[0]?.tick).toBe("sent");
    await s.chat.messages(C, SQ, null, null);
    tick(1000);
    expect((await s.chat.messages(A, SQ, null, null)).items[0]?.tick).toBe("delivered");
    await s.chat.markRead(B, SQ);
    expect((await s.chat.messages(A, SQ, null, null)).items[0]?.tick).toBe("delivered");
    await s.chat.markRead(C, SQ);
    expect((await s.chat.messages(A, SQ, null, null)).items[0]?.tick).toBe("seen");
    await s.chat.setPrivacy(A, { readReceipts: false });
    expect((await s.chat.messages(A, SQ, null, null)).items[0]?.tick).toBe("delivered");
  });

  it("does not send seen for a reader who turned receipts off", async () => {
    const s = setup();
    await s.chat.setPrivacy(B, { readReceipts: false });
    await s.chat.setPrivacy(C, { readReceipts: false });
    await s.chat.post(A, SQ, { body: "hi all", replyToId: null, imageId: null });
    tick(1000);
    await s.chat.markRead(B, SQ);
    await s.chat.markRead(C, SQ);
    expect(s.states.get(B)?.lastSeenReceiptAt).toBeNull();
    expect((await s.chat.messages(A, SQ, null, null)).items[0]?.tick).toBe("delivered");
  });

  it("tickOf ignores people who joined after the message", () => {
    const at = new Date("2026-12-01T00:00:00Z");
    const late: ChatMemberState = { userId: B, role: "member", joinedAt: new Date("2026-12-02T00:00:00Z"), mutedAt: null, lastDeliveredAt: null, lastSeenReceiptAt: null };
    expect(tickOf({ createdAt: at, userId: A }, [late], new Map())).toBe("sent");
  });
});

describe("messages", () => {
  it("quotes the message a reply points to and blocks phone numbers and links", async () => {
    const s = setup();
    const first = await s.chat.post(A, SQ, { body: "chapter 4 notes done", replyToId: null, imageId: null });
    const reply = await s.chat.post(B, SQ, { body: "nice work", replyToId: first.id, imageId: null });
    expect(reply.replyTo).toMatchObject({ id: first.id, displayName: "Asha", snippet: "chapter 4 notes done" });
    await expect(s.chat.post(B, SQ, { body: "call 9876543210", replyToId: null, imageId: null })).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
    await expect(s.chat.post(B, SQ, { body: "see www.example.com", replyToId: null, imageId: null })).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
  });

  it("refuses an empty message and an image when storage is off", async () => {
    const s = setup();
    await expect(s.chat.post(A, SQ, { body: "  ", replyToId: null, imageId: null })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.chat.post(A, SQ, { body: "", replyToId: null, imageId: "00000000-0000-7000-8000-000000000001.jpg" })).rejects.toMatchObject({ code: "IMAGE_UPLOADS_DISABLED" });
  });

  it("toggles a reaction off when the same emoji is chosen again and swaps it for another", async () => {
    const s = setup();
    const m = await s.chat.post(A, SQ, { body: "good morning", replyToId: null, imageId: null });
    await s.chat.react(B, m.id, "👍");
    expect((await s.chat.messages(B, SQ, null, null)).items[0]?.reactions).toEqual([{ emoji: "👍", count: 1, mine: true }]);
    await s.chat.react(B, m.id, "❤️");
    expect((await s.chat.messages(B, SQ, null, null)).items[0]?.reactions[0]?.emoji).toBe("❤️");
    await s.chat.react(B, m.id, "❤️");
    expect((await s.chat.messages(B, SQ, null, null)).items[0]?.reactions).toEqual([]);
    await expect(s.chat.react(B, m.id, "abc")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("accepts emoji and rejects letters", () => {
    expect(isReactionEmoji("🙏")).toBe(true);
    expect(isReactionEmoji("👍🏽")).toBe(true);
    expect(isReactionEmoji("a")).toBe(false);
    expect(isReactionEmoji("1")).toBe(false);
  });

  it("deletes for me without touching others, and for everyone within 48 hours", async () => {
    const s = setup();
    const m = await s.chat.post(B, SQ, { body: "oops wrong chat", replyToId: null, imageId: null });
    await s.chat.deleteMessage(B, m.id, "me");
    expect((await s.chat.messages(B, SQ, null, null)).items).toHaveLength(0);
    expect((await s.chat.messages(C, SQ, null, null)).items).toHaveLength(1);
    await s.chat.deleteMessage(B, m.id, "everyone");
    expect((await s.chat.messages(C, SQ, null, null)).items[0]).toMatchObject({ deleted: true, body: null });
  });

  it("stops a sender after 48 hours but lets an admin delete any time, and refuses other members", async () => {
    const s = setup();
    const m = await s.chat.post(B, SQ, { body: "an old note", replyToId: null, imageId: null });
    await expect(s.chat.deleteMessage(C, m.id, "everyone")).rejects.toMatchObject({ code: "CHAT_NOT_ADMIN" });
    tick(49 * 3600 * 1000);
    await expect(s.chat.deleteMessage(B, m.id, "everyone")).rejects.toMatchObject({ code: "CHAT_DELETE_EXPIRED" });
    await s.chat.deleteMessage(A, m.id, "everyone");
  });

  it("lets only admins pin, shows the pinned message, and unpins it when it is deleted", async () => {
    const s = setup();
    const m = await s.chat.post(B, SQ, { body: "exam on Monday", replyToId: null, imageId: null });
    await expect(s.chat.pin(B, SQ, m.id)).rejects.toMatchObject({ code: "CHAT_NOT_ADMIN" });
    await s.chat.pin(A, SQ, m.id);
    expect((await s.chat.messages(C, SQ, null, null)).pinned?.id).toBe(m.id);
    await s.chat.deleteMessage(B, m.id, "everyone");
    expect(s.pinned).toBeNull();
  });

  it("shows message info with who has it and who has seen it", async () => {
    const s = setup();
    const m = await s.chat.post(A, SQ, { body: "who is in tonight", replyToId: null, imageId: null });
    tick(1000);
    await s.chat.messages(B, SQ, null, null);
    await s.chat.markRead(C, SQ);
    const info = await s.chat.messageInfo(A, m.id);
    expect(info.seen.map((x) => x.userId)).toEqual([C]);
    expect(info.delivered.map((x) => x.userId)).toEqual([B]);
    await expect(s.chat.messageInfo(B, m.id)).rejects.toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("group admin and system messages", () => {
  it("assigns a default icon, lets an admin change it, and posts a system line", async () => {
    const s = setup();
    const r = await s.chat.initSquad(A, SQ);
    expect(r.iconKey).toBe(s.icon);
    await s.chat.updateInfo(A, SQ, { iconKey: "rocket", description: "Study together every night" });
    expect(s.icon).toBe("rocket");
    expect(s.squads.get(SQ)?.description).toBe("Study together every night");
    expect(s.msgs.some((m) => m.kind === "system" && m.body === "Asha changed the group icon")).toBe(true);
    await expect(s.chat.updateInfo(B, SQ, { iconKey: "star" })).rejects.toMatchObject({ code: "CHAT_NOT_ADMIN" });
    await expect(s.chat.updateInfo(A, SQ, { iconKey: "not-an-icon" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("adds only mutual contacts and skips under-18 accounts", async () => {
    const D = "00000000-0000-7000-8000-00000000000d";
    const E = "00000000-0000-7000-8000-00000000000e";
    const F = "00000000-0000-7000-8000-00000000000f";
    const s = setup({ minors: [F], contacts: [[A, D], [A, F]] });
    const r = await s.chat.addMembers(A, SQ, [D, E, F]);
    expect(r.added).toEqual([D]);
    expect(r.skipped).toEqual([{ userId: E, reason: "not_contact" }, { userId: F, reason: "not_available" }]);
    expect(s.msgs.at(-1)?.body).toBe("Asha added Chitra");
    await expect(s.chat.addMembers(B, SQ, [E])).rejects.toMatchObject({ code: "CHAT_NOT_ADMIN" });
  });

  it("removes a member, protects the captain, and lets an admin be made and removed", async () => {
    const s = setup();
    await s.chat.setAdmin(A, SQ, B, true);
    await expect(s.chat.removeMember(B, SQ, A)).rejects.toMatchObject({ code: "CHAT_NOT_ADMIN" });
    await s.chat.removeMember(B, SQ, C);
    expect(s.members.has(C)).toBe(false);
    expect(s.msgs.at(-1)?.body).toBe("Bala removed Chitra");
    await s.chat.setAdmin(A, SQ, B, false);
    expect(s.members.get(B)?.role).toBe("member");
  });

  it("promotes the member who has been here longest when the last admin leaves", async () => {
    const s = setup();
    await s.chat.leave(A, SQ);
    expect(s.members.get(B)?.role).toBe("captain");
    expect(s.members.get(C)?.role).toBe("member");
    expect(s.msgs.map((m) => m.body)).toContain("Asha left");
  });

  it("deletes the squad when the last member leaves, and lets only an admin delete it outright", async () => {
    const s = setup();
    await expect(s.chat.deleteSquad(B, SQ)).rejects.toMatchObject({ code: "CHAT_NOT_ADMIN" });
    await s.chat.leave(B, SQ);
    await s.chat.leave(C, SQ);
    const last = await s.chat.leave(A, SQ);
    expect(last.squadDeleted).toBe(true);
    expect(s.squads.has(SQ)).toBe(false);
  });
});

describe("presence", () => {
  it("shows active and last seen to mutual follows by default, never to strangers", async () => {
    const s = setup({ contacts: [[A, B]] });
    await s.chat.touch(B);
    const forA = await s.chat.presence(A, [B, C]);
    expect(forA.find((p) => p.userId === B)).toMatchObject({ online: true });
    expect(forA.find((p) => p.userId === B)?.lastSeenAt).not.toBeNull();
    await s.chat.touch(C);
    expect((await s.chat.presence(A, [C]))[0]).toMatchObject({ online: false, lastSeenAt: null });
    tick(5 * 60 * 1000);
    expect((await s.chat.presence(A, [B]))[0]).toMatchObject({ online: false });
    expect((await s.chat.presence(A, [B]))[0]?.lastSeenAt).not.toBeNull();
  });

  it("hides last seen from everyone who is not allowed, and from me when I hide mine", async () => {
    const s = setup({ contacts: [[A, B]] });
    await s.chat.touch(B);
    await s.chat.setPrivacy(B, { lastSeenVisibility: "nobody" });
    expect((await s.chat.presence(A, [B]))[0]?.lastSeenAt).toBeNull();
    await s.chat.setPrivacy(B, { lastSeenVisibility: "everyone" });
    expect((await s.chat.presence(C, [B]))[0]?.lastSeenAt).not.toBeNull();
    await s.chat.setPrivacy(C, { lastSeenVisibility: "nobody" });
    expect((await s.chat.presence(C, [B]))[0]?.lastSeenAt).toBeNull();
  });

  it("shows nothing about under-18 accounts and nothing to them", async () => {
    const s = setup({ minors: [B], contacts: [[A, B]] });
    await s.chat.touch(B);
    await s.chat.setPrivacy(B, { lastSeenVisibility: "everyone" });
    expect((await s.chat.presence(A, [B]))[0]?.lastSeenAt).toBeNull();
    await s.chat.touch(A);
    expect((await s.chat.presence(B, [A]))[0]?.lastSeenAt).toBeNull();
  });
});

describe("share", () => {
  it("posts a preview card into a squad and refuses links in the card", async () => {
    const s = setup();
    const r = await s.chat.share(A, { target: { targetType: "squad", targetId: SQ }, objectType: "post", objectId: "p1", title: "Polity revision tips", subtitle: null, note: "worth a read" });
    expect(r.targetType).toBe("squad");
    const shared = (await s.chat.messages(B, SQ, null, null)).items.find((m) => m.kind === "share");
    expect(shared?.share).toMatchObject({ objectType: "post", objectId: "p1", title: "Polity revision tips" });
    await expect(
      s.chat.share(A, { target: { targetType: "squad", targetId: SQ }, objectType: "post", objectId: "p2", title: "visit www.spam.com", subtitle: null, note: null }),
    ).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
  });

  it("sends to a person through the direct chat and blocks under-18 accounts", async () => {
    const s = setup({ minors: [C] });
    const r = await s.chat.share(A, { target: { targetType: "person", targetId: B }, objectType: "doubt", objectId: "d1", title: "Why is the Preamble not enforceable", subtitle: null, note: null });
    expect(r).toMatchObject({ targetType: "direct", targetId: "chat" });
    await expect(
      s.chat.share(C, { target: { targetType: "person", targetId: B }, objectType: "doubt", objectId: "d1", title: "A doubt", subtitle: null, note: null }),
    ).rejects.toMatchObject({ code: "MINOR_RESTRICTED" });
  });
});

describe("squad chat photos on account erasure (DPDP)", () => {
  const photo = (s: ReturnType<typeof setup>, userId: string, path: string) =>
    void s.msgs.push({
      id: path, squadId: SQ, userId, body: "", createdAt: clock, hiddenAt: null, kind: "image", replyToId: null, forwarded: false, imagePath: path,
      shareType: null, shareId: null, shareTitle: null, shareSubtitle: null, deletedAt: null, deletedBy: null,
    });

  it("deletes only that person's photos from storage and marks those messages deleted", async () => {
    const removed: string[][] = [];
    const s = setup({ images: { remove: async (p) => void removed.push(p) } });
    photo(s, A, `${SQ}/a1.jpg`);
    photo(s, B, `${SQ}/b1.jpg`);
    expect(await s.chat.forgetUserImages(A)).toEqual({ imagesRemoved: 1 });
    expect(removed).toEqual([[`${SQ}/a1.jpg`]]);
    expect(s.msgs.find((m) => m.id === `${SQ}/a1.jpg`)?.deletedAt).not.toBeNull();
    expect(s.msgs.find((m) => m.id === `${SQ}/b1.jpg`)?.deletedAt).toBeNull();
    // Repeating is safe: removing an object that is already gone is fine.
    await expect(s.chat.forgetUserImages(A)).resolves.toEqual({ imagesRemoved: 1 });
  });

  it("a storage failure throws and leaves the messages alone, so the account stays due", async () => {
    const s = setup({ images: { remove: async () => { throw new Error("storage down"); } } });
    photo(s, A, `${SQ}/a1.jpg`);
    await expect(s.chat.forgetUserImages(A)).rejects.toThrow("storage down");
    expect(s.msgs[0]?.deletedAt).toBeNull();
  });

  it("with photos on record but no storage configured it fails instead of pretending", async () => {
    const s = setup();
    photo(s, A, `${SQ}/a1.jpg`);
    await expect(s.chat.forgetUserImages(A)).rejects.toThrow("not configured");
  });

  it("with no photos it needs no storage", async () => {
    expect(await setup().chat.forgetUserImages(A)).toEqual({ imagesRemoved: 0 });
  });
});
