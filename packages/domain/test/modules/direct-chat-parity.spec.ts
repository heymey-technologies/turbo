// r32: one-to-one chat reaches the squad chat feature set: ticks, replies, reactions, stars, delete, pin, photos, presence.
import { randomBytes } from "node:crypto";
import { describe, expect, it } from "vitest";
import { createChatCipher, createDirectMessagesModule, DELETE_FOR_EVERYONE_MS } from "../../src/modules/squads/index.js";
import { id, MemStore } from "./direct-mem-store.js";

const [A, B, C] = [id(1), id(2), id(3)];
const T0 = new Date(Date.UTC(2026, 11, 5, 6, 0, 0));
const KEY = randomBytes(32).toString("hex");
const THUMB = "\u{1F44D}";
const HEART = "❤️";

function setup(o: { images?: boolean } = {}) {
  const store = new MemStore();
  let clock = T0;
  const objects = new Map<string, { bytes: number; contentType: string }>();
  const removed: string[] = [];
  const api = createDirectMessagesModule({
    store,
    cipher: createChatCipher(KEY),
    now: () => clock,
    images:
      o.images === false
        ? null
        : {
            signUpload: async (p) => ({ url: `https://up.example/${p}`, expiresAt: new Date(T0.getTime() + 600_000) }),
            stat: async (p) => objects.get(p) ?? null,
            signRead: async (ps) => new Map(ps.map((p) => [p, `https://read.example/${p}`])),
            remove: async (ps) => void removed.push(...ps),
          },
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: `Name ${i.slice(-2)}`, avatarId: null, avatarKey: null }])),
      isMinor: async () => false,
      mutualFollow: async () => true,
      allowsMessagesFromAnyone: async () => false,
    },
    moderation: {
      activeRestrictions: async () => [],
      actionedTargets: async () => new Set(),
      fileReport: async () => ({ caseId: "c", isNew: true }),
    },
  });
  return { api, store, objects, removed, advance: (ms: number) => { clock = new Date(clock.getTime() + ms); } };
}

async function chatOf(s: ReturnType<typeof setup>) {
  return (await s.api.open(A, B)).chatId;
}

describe("ticks", () => {
  it("goes sent, delivered when the other person fetches, seen when they read", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    await s.api.send(A, chatId, "hello");
    expect((await s.api.messages(A, chatId, null)).items[0]?.tick).toBe("sent");
    s.advance(1000);
    await s.api.messages(B, chatId, null);
    expect((await s.api.messages(A, chatId, null)).items[0]?.tick).toBe("delivered");
    s.advance(1000);
    await s.api.markRead(B, chatId);
    expect((await s.api.messages(A, chatId, null)).items[0]?.tick).toBe("seen");
  });
  it("never shows seen when the reader has receipts off, or when I have them off", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    await s.api.send(A, chatId, "hello");
    s.advance(1000);
    s.store.privacyRows.set(B, { lastSeenAt: null, lastSeenVisibility: "contacts", readReceipts: false });
    await s.api.markRead(B, chatId);
    expect((await s.api.messages(A, chatId, null)).items[0]?.tick).toBe("delivered");
    s.store.privacyRows.set(B, { lastSeenAt: null, lastSeenVisibility: "contacts", readReceipts: true });
    await s.api.markRead(B, chatId);
    s.store.privacyRows.set(A, { lastSeenAt: null, lastSeenVisibility: "contacts", readReceipts: false });
    expect((await s.api.messages(A, chatId, null)).items[0]?.tick).toBe("delivered");
  });
  it("shows no tick on the other person's messages", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    await s.api.send(B, chatId, "hi");
    expect((await s.api.messages(A, chatId, null)).items[0]?.tick).toBeNull();
  });
});

describe("replies, reactions, stars", () => {
  it("quotes the replied message and refuses a reply to a message of another chat", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const first = await s.api.send(B, chatId, "what time?");
    const reply = await s.api.send(A, chatId, { body: "five", replyToId: first.id });
    expect(reply.replyTo).toMatchObject({ id: first.id, snippet: "what time?", mine: false });
    const other = await s.api.open(A, C);
    const foreign = await s.api.send(A, other.chatId, "x");
    await expect(s.api.send(A, chatId, { body: "no", replyToId: foreign.id })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
  it("one reaction per person, the same emoji again removes it, letters are refused", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const m = await s.api.send(A, chatId, "ok");
    await s.api.react(B, m.id, THUMB);
    let got = (await s.api.messages(A, chatId, null)).items[0]!;
    expect(got.reactions).toEqual([{ emoji: THUMB, count: 1, mine: false }]);
    await s.api.react(B, m.id, HEART);
    got = (await s.api.messages(B, chatId, null)).items[0]!;
    expect(got.reactions).toEqual([{ emoji: HEART, count: 1, mine: true }]);
    await s.api.react(B, m.id, HEART);
    expect((await s.api.messages(A, chatId, null)).items[0]!.reactions).toEqual([]);
    await expect(s.api.react(B, m.id, "abc")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
  it("stars are private to the person who starred", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const m = await s.api.send(A, chatId, "keep");
    await s.api.star(B, m.id, true);
    expect((await s.api.messages(B, chatId, null)).items[0]!.starred).toBe(true);
    expect((await s.api.messages(A, chatId, null)).items[0]!.starred).toBe(false);
  });
  it("keeps strangers out of every message action", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const m = await s.api.send(A, chatId, "private");
    await expect(s.api.react(C, m.id, THUMB)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(s.api.star(C, m.id, true)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(s.api.deleteMessage(C, m.id, "me")).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(s.api.pin(C, chatId, m.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("delete and pin", () => {
  it("delete for me hides it from me only", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const m = await s.api.send(A, chatId, "bye");
    await s.api.deleteMessage(B, m.id, "me");
    expect((await s.api.messages(B, chatId, null)).items).toHaveLength(0);
    expect((await s.api.messages(A, chatId, null)).items).toHaveLength(1);
  });
  it("delete for everyone is for the sender, within 48 hours, and no longer returns the text", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const m = await s.api.send(A, chatId, "oops");
    await expect(s.api.deleteMessage(B, m.id, "everyone")).rejects.toMatchObject({ code: "FORBIDDEN" });
    await s.api.deleteMessage(A, m.id, "everyone");
    const seen = (await s.api.messages(B, chatId, null)).items[0]!;
    expect(seen).toMatchObject({ deleted: true, body: null });
    expect(JSON.stringify(seen)).not.toContain("oops");
    const late = await s.api.send(A, chatId, "late");
    s.advance(DELETE_FOR_EVERYONE_MS + 1000);
    await expect(s.api.deleteMessage(A, late.id, "everyone")).rejects.toMatchObject({ code: "CHAT_DELETE_EXPIRED" });
  });
  it("either person pins one message, and deleting it unpins", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const m = await s.api.send(A, chatId, "remember");
    await s.api.pin(B, chatId, m.id);
    expect((await s.api.messages(A, chatId, null)).pinned?.id).toBe(m.id);
    await s.api.deleteMessage(A, m.id, "everyone");
    expect((await s.api.messages(A, chatId, null)).pinned).toBeNull();
    await s.api.pin(A, chatId, null);
  });
});

describe("photos", () => {
  const imageId = "11111111-1111-4111-8111-111111111111.jpg";
  it("signs an upload only for a real image type, and refuses without storage", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const up = await s.api.imageUploadUrl(A, chatId, "image/jpeg");
    expect(up.imageId).toMatch(/\.jpg$/);
    expect(up.uploadUrl).toContain(`direct/${chatId}/`);
    await expect(s.api.imageUploadUrl(A, chatId, "image/gif")).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    const off = setup({ images: false });
    await expect(off.api.imageUploadUrl(A, await chatOf(off), "image/jpeg")).rejects.toMatchObject({ code: "IMAGE_UPLOADS_DISABLED" });
  });
  it("sends a photo with an encrypted caption, once, and returns a signed url", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    s.objects.set(`direct/${chatId}/${imageId}`, { bytes: 1000, contentType: "image/jpeg" });
    const sent = await s.api.send(A, chatId, { body: "my notes", imageId });
    expect(sent).toMatchObject({ kind: "image", body: "my notes", imageUrl: `https://read.example/direct/${chatId}/${imageId}` });
    expect(s.store.rows[0]!.ciphertext.toString("utf8")).not.toContain("notes");
    await expect(s.api.send(A, chatId, { body: "", imageId })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
  });
  it("refuses a photo never uploaded, an oversize one, a bad name, and a phone number in the caption", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    await expect(s.api.send(A, chatId, { body: "", imageId })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    s.objects.set(`direct/${chatId}/${imageId}`, { bytes: 6 * 1024 * 1024, contentType: "image/jpeg" });
    await expect(s.api.send(A, chatId, { body: "", imageId })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    await expect(s.api.send(A, chatId, { body: "", imageId: "../etc/passwd" })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    s.objects.set(`direct/${chatId}/${imageId}`, { bytes: 10, contentType: "image/jpeg" });
    await expect(s.api.send(A, chatId, { body: "call 9876543210", imageId })).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
  });
  it("the inbox previews a photo as Photo", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    s.objects.set(`direct/${chatId}/${imageId}`, { bytes: 10, contentType: "image/jpeg" });
    await s.api.send(A, chatId, { body: "", imageId });
    expect((await s.api.chats(B)).items[0]!.last?.body).toBe("Photo");
  });
});

describe("last seen and active", () => {
  it("shows the other person's presence only as they and I allow", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    s.store.privacyRows.set(B, { lastSeenAt: new Date(T0.getTime() - 30_000), lastSeenVisibility: "contacts", readReceipts: true });
    let p = (await s.api.messages(A, chatId, null)).presence;
    expect(p).toMatchObject({ online: true });
    const hour = new Date(T0.getTime() - 3_600_000);
    s.store.privacyRows.set(B, { lastSeenAt: hour, lastSeenVisibility: "everyone", readReceipts: true });
    p = (await s.api.messages(A, chatId, null)).presence;
    expect(p).toEqual({ online: false, lastSeenAt: hour });
    s.store.privacyRows.set(B, { lastSeenAt: hour, lastSeenVisibility: "nobody", readReceipts: true });
    expect((await s.api.messages(A, chatId, null)).presence).toEqual({ online: false, lastSeenAt: null });
    s.store.privacyRows.set(B, { lastSeenAt: hour, lastSeenVisibility: "everyone", readReceipts: true });
    s.store.privacyRows.set(A, { lastSeenAt: null, lastSeenVisibility: "nobody", readReceipts: true });
    expect((await s.api.messages(A, chatId, null)).presence).toEqual({ online: false, lastSeenAt: null });
  });
});

describe("forwarded text", () => {
  it("marks a forwarded message and still applies the text rules", async () => {
    const s = setup();
    const chatId = await chatOf(s);
    const sent = await s.api.send(A, chatId, { body: "from elsewhere", forwarded: true });
    expect(sent.forwarded).toBe(true);
    await expect(s.api.send(A, chatId, { body: "mail me a@b.com", forwarded: true })).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
  });
});
