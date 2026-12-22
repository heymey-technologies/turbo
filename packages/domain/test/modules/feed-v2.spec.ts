import { describe, expect, it } from "vitest";
import { createFeedModule, IMAGE_MAX_BYTES, istDay, searchTerm, type Person } from "../../src/modules/feed/index.js";
import { MemFeedStore, MemImageStorage } from "./feed-v2.fakes.js";

const A = "00000000-0000-7000-8000-00000000000a";
const B = "00000000-0000-7000-8000-00000000000b";
const C = "00000000-0000-7000-8000-00000000000c";
const NOW = new Date(Date.UTC(2026, 11, 1, 6, 30));

function setup(o: { storage?: boolean; restricted?: "suspend" | "mute"; people?: Person[]; now?: () => Date; pro?: string[] } = {}) {
  const store = new MemFeedStore();
  const storage = new MemImageStorage();
  let ids = 0;
  const feed = createFeedModule({
    store,
    images: o.storage === false ? null : storage,
    newId: () => `00000000-0000-7000-8000-${String(++ids).padStart(12, "0")}`,
    now: o.now ?? (() => NOW),
    ...(o.pro ? { entitlements: { isPro: async (u: string) => o.pro!.includes(u) } } : {}),
    people: {
      people: async (list) => new Map(list.map((i) => [i, { id: i, displayName: `P${i.slice(-1)}`, avatarId: null }])),
      search: async (_q, limit) => (o.people ?? []).slice(0, limit),
      trackOf: async () => "tnpsc-group-4",
    },
    moderation: {
      activeRestrictions: async (u) => (u === A && o.restricted ? [{ kind: o.restricted }] : []),
      actionedTargets: async () => new Set<string>(),
      targetsWithStatus: async () => [],
      fileReport: async (i) => ({ caseId: `case:${i.snapshot}`, isNew: true }),
    },
  });
  return { feed, store, storage };
}

describe("reactions (release 2.1)", () => {
  it("one per person per post: set, change and remove, with counts by type", async () => {
    const s = setup();
    s.store.add({ id: "p1", authorId: B });
    let p = await s.feed.react(A, "p1", "insightful");
    expect(p?.myReaction).toBe("insightful");
    expect(p?.reactions).toEqual({ like: 0, support: 0, love: 0, insightful: 1, funny: 0, sad: 0 });
    expect(p?.likeCount).toBe(1);

    await s.feed.react(C, "p1", "insightful");
    p = await s.feed.react(A, "p1", "support");
    expect(p?.reactions.insightful).toBe(1);
    expect(p?.reactions.support).toBe(1);
    expect(p?.likeCount).toBe(2);

    p = await s.feed.react(A, "p1", null);
    expect(p?.myReaction).toBeNull();
    expect(p?.likedByMe).toBe(false);
    expect(p?.likeCount).toBe(1);
    // Removing twice changes nothing.
    p = await s.feed.react(A, "p1", null);
    expect(p?.likeCount).toBe(1);
  });

  it("the older like toggle sets and clears a like reaction", async () => {
    const s = setup();
    s.store.add({ id: "p1", authorId: B });
    expect((await s.feed.like(A, "p1", true))?.myReaction).toBe("like");
    expect((await s.feed.like(A, "p1", false))?.myReaction).toBeNull();
  });

  it("refuses unknown types and posts that are gone", async () => {
    const s = setup();
    s.store.add({ id: "p1", authorId: B });
    s.store.add({ id: "gone", authorId: B, hiddenAt: NOW });
    await expect(s.feed.react(A, "p1", "angry" as never)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.feed.react(A, "gone", "like")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
  });

  it("a suspended account cannot react, but can take a reaction back", async () => {
    const s = setup({ restricted: "suspend" });
    s.store.add({ id: "p1", authorId: B });
    await s.store.react("p1", A, "love");
    await expect(s.feed.react(A, "p1", "like")).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
    expect((await s.feed.react(A, "p1", null))?.myReaction).toBeNull();
  });
});

describe("impressions are private to the author (release 2.1)", () => {
  it("the author sees unique viewers; everyone else gets null", async () => {
    const s = setup();
    s.store.add({ id: "p1", authorId: A });
    await s.feed.recordViews(B, ["p1"]);
    await s.feed.recordViews(C, ["p1"]);
    expect((await s.feed.get(A, "p1"))?.impressions).toBe(2);
    expect((await s.feed.get(B, "p1"))?.impressions).toBeNull();
    const page = await s.feed.feed(C, { tab: "for_you", limit: 10 });
    expect(page.items.every((i) => i.impressions === null)).toBe(true);
    const search = await s.feed.search(B, "hello", "posts");
    expect(search.posts.map((p) => p.impressions)).toEqual([null]);
  });

  it("R31: impressions are a Pro perk; a free author sees null, a Pro author sees the number", async () => {
    const s = setup({ pro: [B] });
    s.store.add({ id: "p1", authorId: A });
    s.store.add({ id: "p2", authorId: B });
    await s.feed.recordViews(C, ["p1", "p2"]);
    expect((await s.feed.get(A, "p1"))?.impressions).toBeNull();
    expect((await s.feed.get(B, "p2"))?.impressions).toBe(1);
  });

  it("counts a viewer once a day and never twice across days; own and hidden posts are skipped", async () => {
    let now = NOW;
    const s = setup({ now: () => now });
    s.store.add({ id: "p1", authorId: A });
    s.store.add({ id: "mine", authorId: B });
    s.store.add({ id: "gone", authorId: A, hiddenAt: NOW });
    expect(await s.feed.recordViews(B, ["p1", "p1", "mine", "gone", "unknown"])).toEqual({ recorded: 1 });
    expect(await s.feed.recordViews(B, ["p1"])).toEqual({ recorded: 0 });
    now = new Date(NOW.getTime() + 86_400_000);
    expect(await s.feed.recordViews(B, ["p1"])).toEqual({ recorded: 1 });
    expect((await s.feed.get(A, "p1"))?.impressions).toBe(1);
    expect((await s.feed.get(B, "mine"))?.impressions).toBe(0);
  });

  it("days follow India time", () => {
    expect(istDay(new Date(Date.UTC(2026, 11, 1, 18, 29)))).toBe("2026-12-01");
    expect(istDay(new Date(Date.UTC(2026, 11, 1, 18, 31)))).toBe("2026-12-02");
  });
});

describe("search: people and posts (release 2.1)", () => {
  it("needs two characters and drops LIKE wildcards", async () => {
    const s = setup();
    s.store.add({ id: "p1", authorId: B, body: "100% sure" });
    expect(await s.feed.search(A, "a", "all")).toEqual({ people: [], posts: [] });
    expect(await s.feed.search(A, "%_", "all")).toEqual({ people: [], posts: [] });
    expect(searchTerm("  50%_off\\  ")).toBe("50 off");
    expect(s.store.searched).toEqual([]);
  });

  it("returns at most 20 of each, newest first, without reposts, hidden posts or me", async () => {
    const people = Array.from({ length: 30 }, (_, i) => ({ id: i === 0 ? A : `person-${i}`, displayName: `Kavi ${i}`, avatarId: null }));
    const s = setup({ people });
    for (let i = 0; i < 30; i++) s.store.add({ id: `p${i}`, authorId: B, body: `polity notes ${i}` });
    s.store.add({ id: "r", authorId: B, kind: "repost", body: "polity", repostOfId: "p1" });
    s.store.add({ id: "h", authorId: B, body: "polity hidden", hiddenAt: NOW });
    const r = await s.feed.search(A, "Polity", "all");
    expect(r.posts).toHaveLength(20);
    expect(r.posts[0]?.id).toBe("p29");
    expect(r.posts.some((p) => p.id === "r" || p.id === "h")).toBe(false);
    expect(r.people.length).toBeLessThanOrEqual(20);
    expect(r.people.some((p) => p.id === A)).toBe(false);
    expect(s.store.searched.at(-1)?.limit).toBe(20);
  });

  it("finds posts by exam code and can search one tab only", async () => {
    const s = setup({ people: [{ id: C, displayName: "Group Four Kavi", avatarId: null }] });
    s.store.add({ id: "p1", authorId: B, body: "mock today", trackCode: "tnpsc-group-4" });
    expect((await s.feed.search(A, "TNPSC-GROUP-4", "posts")).posts.map((p) => p.id)).toEqual(["p1"]);
    const people = await s.feed.search(A, "group", "people");
    expect(people.posts).toEqual([]);
    expect(people.people.map((p) => p.id)).toEqual([C]);
  });
});

describe("image posts (release 2.1)", () => {
  const ticket = { contentType: "image/jpeg", bytes: 200_000, width: 1080, height: 1350 };

  async function uploaded(s: ReturnType<typeof setup>, user = A, over: Partial<{ bytes: number; contentType: string }> = {}) {
    const t = await s.feed.requestUpload(user, ticket);
    const path = s.storage.signedUploads.at(-1)!;
    s.storage.objects.set(path, { bytes: over.bytes ?? 200_000, contentType: over.contentType ?? "image/jpeg" });
    return t.uploadId;
  }

  it("is switched off with a clear code when storage is not configured", async () => {
    const s = setup({ storage: false });
    await expect(s.feed.requestUpload(A, ticket)).rejects.toMatchObject({ code: "IMAGE_UPLOADS_DISABLED" });
    await expect(s.feed.create(A, { kind: "text", body: "hi", imageIds: [B] })).rejects.toMatchObject({ code: "IMAGE_UPLOADS_DISABLED" });
    expect(s.feed.imageUploadsEnabled()).toBe(false);
    expect((await s.feed.feed(A, { tab: "for_you", limit: 5 })).imageUploads).toBe(false);
  });

  it("validates type, size and dimensions before signing, and the server picks the path", async () => {
    const s = setup();
    await expect(s.feed.requestUpload(A, { ...ticket, contentType: "image/gif" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.feed.requestUpload(A, { ...ticket, bytes: IMAGE_MAX_BYTES + 1 })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.feed.requestUpload(A, { ...ticket, bytes: 0 })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.feed.requestUpload(A, { ...ticket, width: 9000 })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    const t = await s.feed.requestUpload(A, { ...ticket, contentType: "image/webp" });
    expect(s.storage.signedUploads).toEqual([`${A}/${t.uploadId}.webp`]);
    expect(t.uploadUrl).toContain(A);
  });

  it("muted or suspended learners cannot upload", async () => {
    const s = setup({ restricted: "mute" });
    await expect(s.feed.requestUpload(A, ticket)).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
  });

  it("posts up to 4 images in order with signed read links; a caption is optional", async () => {
    const s = setup();
    const ids = [await uploaded(s), await uploaded(s), await uploaded(s), await uploaded(s)];
    const p = await s.feed.create(A, { kind: "text", body: "  ", imageIds: ids });
    expect(p?.body).toBe("");
    expect(p?.images).toHaveLength(4);
    expect(p?.images[0]?.url).toContain(`${A}/${ids[0]}.jpg`);
    expect(p?.images[3]?.url).toContain(`${A}/${ids[3]}.jpg`);
    // The same upload cannot be posted twice.
    await expect(s.feed.create(A, { kind: "text", body: "again", imageIds: [ids[0]!] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
  });

  it("refuses a text post with no words, more than 4 images, and repeats", async () => {
    const s = setup();
    await expect(s.feed.create(A, { kind: "text", body: " " })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    const id = await uploaded(s);
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: [id, id] })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    const five = [id, await uploaded(s), await uploaded(s), await uploaded(s), await uploaded(s)];
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: five })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("the caption still follows the phone, email and off-app rules", async () => {
    const s = setup();
    const id = await uploaded(s);
    await expect(s.feed.create(A, { kind: "text", body: "call 9876543210", imageIds: [id] })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("refuses someone else's upload, a missing object, a wrong type, an oversize file and an old ticket", async () => {
    const s = setup();
    const theirs = await uploaded(s, B);
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: [theirs] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });

    const t = await s.feed.requestUpload(A, ticket); // never uploaded
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: [t.uploadId] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });

    const png = await uploaded(s, A, { contentType: "image/png" }); // declared jpeg, landed png
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: [png] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });

    const big = await uploaded(s, A, { bytes: IMAGE_MAX_BYTES + 1 });
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: [big] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });

    const old = await uploaded(s);
    s.store.ups.find((u) => u.id === old)!.createdAt = new Date(NOW.getTime() - 2 * 3_600_000);
    await expect(s.feed.create(A, { kind: "text", body: "x", imageIds: [old] })).rejects.toMatchObject({ code: "IMAGE_UPLOAD_INVALID" });
    expect(s.store.posts).toHaveLength(0);
  });

  it("photo posts are reportable and moderators see the images", async () => {
    const s = setup();
    const id = await uploaded(s);
    const p = await s.feed.create(A, { kind: "text", body: "", imageIds: [id] });
    const r = await s.feed.report(B, { kind: "post", id: p!.id }, "spam", null);
    expect(r.caseId).toContain(`post-images/${A}/${id}.jpg`);
    expect(r.caseId).toContain("(photo post, no caption)");
    const desk = await s.feed.deskRecent({ limit: 5 });
    expect(desk.items[0]).toMatchObject({ imageCount: 1 });
    expect(desk.items[0]?.images[0]?.url).toContain(id);
    const target = await s.feed.moderationTarget("post", p!.id);
    expect(target.snapshot).toContain("1 image");
  });

  it("unposted uploads are deleted after a day, and erasure deletes a person's photos", async () => {
    const s = setup();
    const stale = await uploaded(s);
    s.store.ups.find((u) => u.id === stale)!.createdAt = new Date(NOW.getTime() - 25 * 3_600_000);
    const fresh = await uploaded(s);
    expect(await s.feed.sweepUploads(50)).toBe(1);
    expect(s.storage.removed).toEqual([`${A}/${stale}.jpg`]);

    const p = await s.feed.create(A, { kind: "text", body: "", imageIds: [fresh] });
    const r = await s.feed.forgetUser(A);
    expect(r.imagesRemoved).toBe(1);
    expect(s.storage.removed).toContain(`${A}/${fresh}.jpg`);
    expect((await s.store.get(p!.id))?.hiddenAt).not.toBeNull();
  });
});

// CLAUDE.md 10a.1: no screen shows another exam's content. "For you" stays on the learner's exam even when it is empty.
describe("For you stays on the learner's exam (R24)", () => {
  it("never falls back to posts from other exams", async () => {
    const s = setup();
    s.store.add({ id: "other", authorId: B, trackCode: "ssc-cgl" });
    expect((await s.feed.feed(A, { tab: "for_you", limit: 10 })).items).toEqual([]);
    s.store.add({ id: "mine", authorId: C, trackCode: "tnpsc-group-4" });
    expect((await s.feed.feed(A, { tab: "for_you", limit: 10 })).items.map((i) => i.id)).toEqual(["mine"]);
  });
});
