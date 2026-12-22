// r29: direct messages. Encryption at rest, disappearing messages, who may message whom, moderation, the purge job.
import { randomBytes } from "node:crypto";
import { describe, expect, it } from "vitest";
import {
  createChatCipher,
  createDirectMessagesModule,
  parseChatKey,
} from "../../src/modules/squads/index.js";
import { DomainError } from "../../src/shared/index.js";
import { id, MemStore } from "./direct-mem-store.js";

const [A, B, C, MINOR] = [id(1), id(2), id(3), id(99)];
const T0 = new Date(Date.UTC(2026, 11, 4, 6, 0, 0));
const KEY = randomBytes(32).toString("hex");

function setup(o: { follows?: [string, string][]; open?: string[]; restricted?: Record<string, string>; actioned?: string[]; images?: { remove(paths: string[]): Promise<void> } } = {}) {
  const store = new MemStore();
  let clock = T0;
  const reports: { snapshot: string; targetKind: string; targetUserId: string | null; context: unknown }[] = [];
  const follows = o.follows ?? [[A, B], [B, A]];
  const api = createDirectMessagesModule({
    store,
    cipher: createChatCipher(KEY),
    now: () => clock,
    ...(o.images ? { images: { signUpload: async () => ({ url: "u", expiresAt: new Date() }), stat: async () => null, signRead: async () => new Map<string, string>(), remove: o.images.remove } } : {}),
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: `Name ${i.slice(-2)}`, avatarId: null, avatarKey: null }])),
      isMinor: async (u) => u === MINOR,
      mutualFollow: async (a, b) => follows.some(([x, y]) => x === a && y === b) && follows.some(([x, y]) => x === b && y === a),
      allowsMessagesFromAnyone: async (u) => (o.open ?? []).includes(u),
    },
    moderation: {
      activeRestrictions: async (u) => (o.restricted?.[u] ? [{ kind: o.restricted[u]! }] : []),
      actionedTargets: async (_k, ids) => new Set(ids.filter((i) => (o.actioned ?? []).includes(i))),
      fileReport: async (r) => { reports.push(r); return { caseId: "case-1", isNew: true }; },
    },
  });
  return { api, store, reports, advance: (ms: number) => { clock = new Date(clock.getTime() + ms); } };
}

describe("chat encryption", () => {
  const c = createChatCipher(KEY);
  it("round-trips text and never stores it readable", () => {
    const e = c.encrypt("see you at the mock at 5", "chat:a");
    expect(e.ciphertext.toString("utf8")).not.toContain("mock");
    expect(c.decrypt(e, "chat:a")).toBe("see you at the mock at 5");
  });
  it("uses a fresh nonce for every message, so equal text gives different ciphertext", () => {
    const x = c.encrypt("same", "k");
    const y = c.encrypt("same", "k");
    expect(x.nonce.equals(y.nonce)).toBe(false);
    expect(x.ciphertext.equals(y.ciphertext)).toBe(false);
  });
  it("refuses changed data and data moved to another chat or sender", () => {
    const e = c.encrypt("hello", "chat1:alice");
    expect(c.decrypt(e, "chat2:alice")).toBeNull();
    expect(c.decrypt(e, "chat1:bob")).toBeNull();
    const flipped = Buffer.from(e.ciphertext);
    flipped[0] = flipped[0]! ^ 1;
    expect(c.decrypt({ ...e, ciphertext: flipped }, "chat1:alice")).toBeNull();
  });
  it("cannot read what another key wrote, and refuses a key of the wrong size", () => {
    const e = c.encrypt("hello", "k");
    expect(createChatCipher(randomBytes(32).toString("base64")).decrypt(e, "k")).toBeNull();
    expect(() => parseChatKey("short")).toThrow(/32 bytes/);
    expect(parseChatKey(randomBytes(32).toString("base64"))).toHaveLength(32);
  });
});

describe("starting a chat", () => {
  it("lets two people who follow each other start one, and returns the same chat the second time", async () => {
    const s = setup();
    const first = await s.api.open(A, B);
    const again = await s.api.open(B, A);
    expect(again.chatId).toBe(first.chatId);
    expect(first).toMatchObject({ disappearSeconds: 604_800, muted: false, person: { id: B } });
  });
  it("refuses a stranger with a calm code, unless they allow messages from anyone", async () => {
    await expect(setup({ follows: [[A, B]] }).api.open(A, B)).rejects.toMatchObject({ code: "DM_NOT_ALLOWED" });
    await expect(setup({ follows: [], open: [B] }).api.open(A, B)).resolves.toMatchObject({ person: { id: B } });
  });
  it("tells the app why a refusal happened: which side of the follow is missing", async () => {
    const s = setup({ follows: [[A, B]] });
    await expect(s.api.open(A, B)).rejects.toMatchObject({ code: "DM_NOT_ALLOWED", details: { reason: "not_mutual_follow" } });
  });
  it("treats an under-18 account as not existing, and refuses messaging yourself", async () => {
    const s = setup({ follows: [], open: [MINOR] });
    await expect(s.api.open(A, MINOR)).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
    await expect(s.api.open(A, A)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
  it("stops a suspended or muted person from starting or sending", async () => {
    await expect(setup({ restricted: { [A]: "suspend" } }).api.open(A, B)).rejects.toMatchObject({ code: "SQUAD_RESTRICTED" });
    const s = setup({ restricted: { [A]: "mute" } });
    await expect(s.api.open(A, B)).rejects.toMatchObject({ code: "SQUAD_RESTRICTED" });
  });
});

describe("sending and disappearing", () => {
  it("stores ciphertext only and stamps the 7 day default", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    const m = await s.api.send(A, chat.chatId, "  Revise polity tonight  ");
    expect(m).toMatchObject({ mine: true, body: "Revise polity tonight", hidden: false });
    expect(m.expiresAt?.getTime()).toBe(T0.getTime() + 7 * 86_400_000);
    const stored = s.store.rows[0]!;
    expect(JSON.stringify(stored)).not.toContain("polity");
    expect(stored.ciphertext.toString("latin1")).not.toContain("polity");
  });
  it("follows the chat timer: 24 hours, off", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.settings(A, chat.chatId, { disappearSeconds: 86_400 });
    const day = await s.api.send(A, chat.chatId, "one");
    expect(day.expiresAt?.getTime()).toBe(T0.getTime() + 86_400_000);
    await s.api.settings(B, chat.chatId, { disappearSeconds: 0 });
    const never = await s.api.send(A, chat.chatId, "two");
    expect(never.expiresAt).toBeNull();
    await expect(s.api.settings(A, chat.chatId, { disappearSeconds: 5 })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
  it("hides expired messages on read before the purge job runs", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.settings(A, chat.chatId, { disappearSeconds: 86_400 });
    await s.api.send(A, chat.chatId, "old one");
    s.advance(23 * 3_600_000);
    await s.api.send(B, chat.chatId, "newer one");
    s.advance(2 * 3_600_000);
    const read = await s.api.messages(B, chat.chatId, null);
    expect(read.items.map((i) => i.body)).toEqual(["newer one"]);
    expect(s.store.rows).toHaveLength(2); // still stored; only the job deletes
  });
  it("applies the squad chat text rules and the permission check on every send", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await expect(s.api.send(A, chat.chatId, "call me 9876543210")).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
    await expect(s.api.send(A, chat.chatId, "   ")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    const stranger = setup({ follows: [[A, B], [B, A]] });
    const c2 = await stranger.api.open(A, B);
    // B unfollows A: the existing chat can be read but not written to.
    const after = setup({ follows: [[A, B]] });
    after.store.chats = stranger.store.chats;
    after.store.members = stranger.store.members;
    await expect(after.api.send(A, c2.chatId, "hello")).rejects.toMatchObject({ code: "DM_NOT_ALLOWED" });
    await expect(after.api.messages(A, c2.chatId, null)).resolves.toMatchObject({ items: [] });
  });
  it("keeps outsiders out of a chat", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await expect(s.api.messages(C, chat.chatId, null)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(s.api.send(C, chat.chatId, "hi")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
  it("hides a message a moderator acted on, for both people", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    const m = await s.api.send(A, chat.chatId, "rude words");
    const flagged = setup({ actioned: [m.id] });
    flagged.store.chats = s.store.chats; flagged.store.members = s.store.members; flagged.store.rows = s.store.rows;
    for (const u of [A, B]) {
      const read = await flagged.api.messages(u, chat.chatId, null);
      expect(read.items[0]).toMatchObject({ body: null, hidden: true });
    }
    expect(flagged.store.rows[0]!.hiddenAt).not.toBeNull(); // remembered, so the check is not repeated
  });
});

describe("the chat list", () => {
  it("lists chats newest first with unread counts, and clears them when read", async () => {
    const s = setup({ follows: [[A, B], [B, A], [A, C], [C, A]] });
    const ab = await s.api.open(A, B);
    const ac = await s.api.open(A, C);
    await s.api.send(B, ab.chatId, "one"); s.advance(1000);
    await s.api.send(B, ab.chatId, "two"); s.advance(1000);
    await s.api.send(C, ac.chatId, "hello"); s.advance(1000);
    const list = await s.api.chats(A);
    expect(list.items.map((i) => i.person.id)).toEqual([C, B]);
    expect(list.items.map((i) => i.unread)).toEqual([1, 2]);
    expect(list.totalUnread).toBe(3);
    await s.api.markRead(A, ab.chatId);
    expect((await s.api.chats(A)).totalUnread).toBe(1);
  });
  it("leaves a chat with no messages out, and lets muting quiet the badge but not the list", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    expect((await s.api.chats(A)).items).toEqual([]);
    await s.api.send(B, chat.chatId, "hi");
    expect((await s.api.settings(A, chat.chatId, { muted: true })).muted).toBe(true);
    const list = await s.api.chats(A);
    expect(list.items).toHaveLength(1);
    expect(list.items[0]).toMatchObject({ muted: true, unread: 1 });
    expect(list.totalUnread).toBe(0);
  });
  it("shows a moderated preview as hidden", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    const m = await s.api.send(B, chat.chatId, "bad");
    const f = setup({ actioned: [m.id] });
    f.store.chats = s.store.chats; f.store.members = s.store.members; f.store.rows = s.store.rows;
    expect((await f.api.chats(A)).items[0]?.last).toMatchObject({ body: null, hidden: true });
  });
  it("delete chat clears it for me only, and a new message brings it back", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.send(B, chat.chatId, "before");
    s.advance(1000);
    await s.api.remove(A, chat.chatId);
    expect((await s.api.chats(A)).items).toEqual([]);
    expect((await s.api.messages(A, chat.chatId, null)).items).toEqual([]);
    expect((await s.api.messages(B, chat.chatId, null)).items).toHaveLength(1);
    s.advance(1000);
    await s.api.send(B, chat.chatId, "after");
    const back = await s.api.messages(A, chat.chatId, null);
    expect(back.items.map((i) => i.body)).toEqual(["after"]);
    expect((await s.api.chats(A)).items).toHaveLength(1);
  });
});

describe("reports and the purge job", () => {
  it("files the stored text for moderation, never one's own message", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    const m = await s.api.send(B, chat.chatId, "you are useless");
    await s.api.send(A, chat.chatId, "that was rude");
    await expect(s.api.report(A, m.id, "harassment", " note ")).resolves.toEqual({ reported: true, caseId: "case-1" });
    expect(s.reports[0]).toMatchObject({ targetKind: "direct_message", targetUserId: B, snapshot: "you are useless" });
    expect(JSON.stringify(s.reports[0]!.context)).toContain("that was rude");
    await expect(s.api.report(B, m.id, "spam", null)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.api.report(C, m.id, "spam", null)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
  it("purges only expired messages, in chunks, and a second run changes nothing", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.settings(A, chat.chatId, { disappearSeconds: 86_400 });
    for (const t of ["a", "b", "c"]) await s.api.send(A, chat.chatId, t);
    await s.api.settings(A, chat.chatId, { disappearSeconds: 0 });
    await s.api.send(A, chat.chatId, "keeps");
    s.advance(25 * 3_600_000);
    expect(await s.api.purgeExpired(2)).toEqual({ purged: 2, done: false });
    expect(await s.api.purgeExpired(2)).toEqual({ purged: 1, done: true });
    expect(await s.api.purgeExpired(2)).toEqual({ purged: 0, done: true });
    expect(s.store.rows.map((r) => r.expiresAt)).toEqual([null]);
  });
  it("account erasure removes the person's chats and messages", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.send(A, chat.chatId, "bye");
    expect(await s.api.forgetUser(A)).toBe(1);
    expect(s.store.chats).toEqual([]);
  });

  it("account erasure deletes the photos of those chats from storage before the rows go (DPDP)", async () => {
    const removed: string[][] = [];
    const s = setup({ images: { remove: async (p) => void removed.push(p) } });
    const chat = await s.api.open(A, B);
    await s.api.send(A, chat.chatId, "hi");
    s.store.rows[0]!.imagePath = `direct/${chat.chatId}/mine.jpg`;
    s.store.rows.push({ ...s.store.rows[0]!, id: "other", senderId: B, imagePath: `direct/${chat.chatId}/theirs.jpg` });
    expect(await s.api.forgetUser(A)).toBe(2);
    expect(removed).toEqual([[`direct/${chat.chatId}/mine.jpg`, `direct/${chat.chatId}/theirs.jpg`]]);
    expect(s.store.chats).toEqual([]);
  });

  it("a storage failure keeps the chat rows, so the account stays due; missing storage does the same", async () => {
    const s = setup({ images: { remove: async () => { throw new Error("storage down"); } } });
    const chat = await s.api.open(A, B);
    await s.api.send(A, chat.chatId, "hi");
    s.store.rows[0]!.imagePath = `direct/${chat.chatId}/mine.jpg`;
    await expect(s.api.forgetUser(A)).rejects.toThrow("storage down");
    expect(s.store.chats).toHaveLength(1);
    const none = setup();
    const c2 = await none.api.open(A, B);
    await none.api.send(A, c2.chatId, "hi");
    none.store.rows[0]!.imagePath = `direct/${c2.chatId}/mine.jpg`;
    await expect(none.api.forgetUser(A)).rejects.toThrow("not configured");
    expect(none.store.chats).toHaveLength(1);
  });

  it("a chat with no photos needs no storage at all", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.send(A, chat.chatId, "hi");
    expect(await s.api.forgetUser(A)).toBe(1);
  });
});

describe("chat list when messaging is paused", () => {
  it("still lists chats, with the last line hidden, when there is no encryption key", async () => {
    const s = setup();
    const chat = await s.api.open(A, B);
    await s.api.send(A, chat.chatId, "hello");
    const paused = createDirectMessagesModule({
      store: s.store,
      cipher: { keyVersion: 1, encrypt: () => { throw new DomainError("FEATURE_PAUSED"); }, decrypt: () => { throw new DomainError("FEATURE_PAUSED"); } },
      now: () => T0,
      people: {
        people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: "N", avatarId: null, avatarKey: null }])),
        isMinor: async () => false,
        mutualFollow: async () => true,
        allowsMessagesFromAnyone: async () => false,
      },
      moderation: { activeRestrictions: async () => [], actionedTargets: async () => new Set(), fileReport: async () => ({ caseId: "c", isNew: true }) },
    });
    const list = await paused.chats(B);
    expect(list.items).toHaveLength(1);
    expect(list.items[0]?.last?.body).toBeNull();
    await expect(paused.send(B, chat.chatId, "reply")).rejects.toMatchObject({ code: "FEATURE_PAUSED" });
  });
});
