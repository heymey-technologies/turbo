// r22: follower and following lists, counts, and the new-follower hook.
import { describe, expect, it } from "vitest";
import { createFeedModule, type Person } from "../../src/modules/feed/index.js";
import { MemFeedStore } from "./feed-v2.fakes.js";

const id = (n: number) => `00000000-0000-7000-8000-${String(n).padStart(12, "0")}`;
const [A, B, C, D, MINOR] = [id(1), id(2), id(3), id(4), id(99)];
const NOW = new Date(Date.UTC(2026, 11, 1, 6, 30));

function setup(o: { restricted?: string; gone?: string[] } = {}) {
  const store = new MemFeedStore();
  const followed: [string, string][] = [];
  const posted: string[] = [];
  const feed = createFeedModule({
    store,
    now: () => NOW,
    people: {
      people: async (ids) =>
        new Map(ids.filter((i) => !(o.gone ?? []).includes(i)).map((i): [string, Person] => [i, { id: i, displayName: `Name ${i.slice(-2)}`, avatarId: null }])),
      search: async () => [],
      trackOf: async (u) => (u === C ? null : "tnpsc-group-4"),
      isMinor: async (u) => u === MINOR,
    },
    moderation: {
      activeRestrictions: async (u) => (u === A && o.restricted ? [{ kind: o.restricted }] : []),
      actionedTargets: async () => new Set<string>(), targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "c", isNew: true }),
    },
    hooks: {
      onFollowed: async (f, t) => void followed.push([f, t]),
      onPosted: async (u) => void posted.push(u),
    },
  });
  return { feed, store, followed, posted };
}

describe("follower and following lists", () => {
  it("lists my followers newest first with display names, exam and whether I follow them back", async () => {
    const s = setup();
    await s.feed.follow(B, A, true);
    await s.feed.follow(C, A, true);
    await s.feed.follow(A, B, true);
    const page = await s.feed.followers(A, A, { limit: 10 });
    expect(page.items.map((p) => p.id)).toEqual([C, B]);
    expect(page.items[0]).toMatchObject({ displayName: "Name 03", trackCode: null, followedByMe: false, isMe: false });
    expect(page.items[1]).toMatchObject({ trackCode: "tnpsc-group-4", followedByMe: true });
    expect(page.nextCursor).toBeNull();
  });

  it("lists who a person follows", async () => {
    const s = setup();
    await s.feed.follow(A, B, true);
    await s.feed.follow(A, C, true);
    expect((await s.feed.following(D, A, { limit: 10 })).items.map((p) => p.id)).toEqual([C, B]);
  });

  it("pages with a cursor and never repeats or skips a person", async () => {
    const s = setup();
    for (const f of [B, C, D]) await s.feed.follow(f, A, true);
    const p1 = await s.feed.followers(A, A, { limit: 2 });
    expect(p1.items.map((p) => p.id)).toEqual([D, C]);
    expect(p1.nextCursor).not.toBeNull();
    const p2 = await s.feed.followers(A, A, { limit: 2, cursor: p1.nextCursor });
    expect(p2.items.map((p) => p.id)).toEqual([B]);
    expect(p2.nextCursor).toBeNull();
  });

  it("an empty list is an empty page, not an error", async () => {
    const s = setup();
    expect(await s.feed.followers(A, A, { limit: 10 })).toEqual({ items: [], nextCursor: null });
  });

  it("leaves out deleted accounts and accounts of under-18s", async () => {
    const s = setup({ gone: [C] });
    for (const f of [B, C, MINOR]) await s.store.follow(f, A);
    expect((await s.feed.followers(A, A, { limit: 10 })).items.map((p) => p.id)).toEqual([B]);
  });

  it("marks myself in someone else's list", async () => {
    const s = setup();
    await s.feed.follow(A, B, true);
    const page = await s.feed.followers(A, B, { limit: 10 });
    expect(page.items[0]).toMatchObject({ id: A, isMe: true, followedByMe: false });
  });

  it("asking for a person who does not exist is USER_NOT_FOUND", async () => {
    const s = setup({ gone: [B] });
    await expect(s.feed.followers(A, B, { limit: 10 })).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
  });

  it("a garbled cursor is a validation error", async () => {
    const s = setup();
    await expect(s.feed.followers(A, A, { limit: 10, cursor: "!!" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("following a person", () => {
  it("tells the hook once for a new follow, never again for a repeat, and not for an unfollow", async () => {
    const s = setup();
    await s.feed.follow(A, B, true);
    await s.feed.follow(A, B, true);
    await s.feed.follow(A, B, false);
    await s.feed.follow(A, B, true);
    expect(s.followed).toEqual([[A, B], [A, B]]);
  });

  it("the profile shows real counts", async () => {
    const s = setup();
    await s.feed.follow(B, A, true);
    await s.feed.follow(C, A, true);
    await s.feed.follow(A, B, true);
    expect(await s.feed.profile(A, A)).toMatchObject({ followers: 2, following: 1 });
  });

  it("a person under 18 cannot be followed, and looks like an account that does not exist", async () => {
    const s = setup();
    await expect(s.feed.follow(A, MINOR, true)).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
    expect(s.store.follows).toEqual([]);
    expect(s.followed).toEqual([]);
  });

  it("a hook that fails never fails the follow", async () => {
    const s = setup();
    const feed = createFeedModule({
      store: s.store,
      now: () => NOW,
      people: { people: async (ids) => new Map(ids.map((i): [string, Person] => [i, { id: i, displayName: "N", avatarId: null }])), search: async () => [], trackOf: async () => null },
      moderation: { activeRestrictions: async () => [], actionedTargets: async () => new Set<string>(), targetsWithStatus: async () => [], fileReport: async () => ({ caseId: "c", isNew: true }) },
      hooks: { onFollowed: async () => { throw new Error("push is down"); } },
    });
    await expect(feed.follow(A, B, true)).resolves.toMatchObject({ followedByMe: true });
  });
});

describe("counts for trophies", () => {
  it("reports real post and follower counts", async () => {
    const s = setup();
    s.store.add({ id: "p1", authorId: A });
    await s.feed.follow(B, A, true);
    expect(await s.feed.counts(A)).toEqual({ posts: 1, followers: 1, following: 0 });
  });
});
