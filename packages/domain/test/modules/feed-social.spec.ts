// r29: private accounts, follow requests, bios, suggested accounts and the profile the app shows.
import { describe, expect, it } from "vitest";
import { createFeedModule, type Person, type SocialSettings, type SocialStore } from "../../src/modules/feed/index.js";
import { MemFeedStore } from "./feed-v2.fakes.js";

const id = (n: number) => `00000000-0000-7000-8000-${String(n).padStart(12, "0")}`;
const [ME, OWNER, FRIEND, STRANGER, MINOR] = [id(1), id(2), id(3), id(4), id(99)];
const NOW = new Date(Date.UTC(2026, 11, 4, 6, 30));

class MemSocial implements SocialStore {
  settings = new Map<string, SocialSettings>();
  requests: { requesterId: string; targetId: string; createdAt: Date }[] = [];
  private tick = 0;
  async settingsOf(ids: string[]) { return new Map(ids.filter((i) => this.settings.has(i)).map((i) => [i, this.settings.get(i)!])); }
  async save(userId: string, patch: Partial<SocialSettings>) {
    const next = { bio: "", isPrivate: false, allowDmFromAnyone: false, ...this.settings.get(userId), ...patch };
    this.settings.set(userId, next);
    return next;
  }
  async addRequest(requesterId: string, targetId: string) {
    if (this.requests.some((r) => r.requesterId === requesterId && r.targetId === targetId)) return false;
    this.requests.push({ requesterId, targetId, createdAt: new Date(NOW.getTime() + this.tick++ * 1000) });
    return true;
  }
  async removeRequest(requesterId: string, targetId: string) {
    const n = this.requests.length;
    this.requests = this.requests.filter((r) => !(r.requesterId === requesterId && r.targetId === targetId));
    return this.requests.length < n;
  }
  async requestedAmong(requesterId: string, ids: string[]) { return new Set(this.requests.filter((r) => r.requesterId === requesterId && ids.includes(r.targetId)).map((r) => r.targetId)); }
  async requestPage(targetId: string) {
    return this.requests.filter((r) => r.targetId === targetId).sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime()).map((r) => ({ otherId: r.requesterId, createdAt: r.createdAt }));
  }
  async requestCount(targetId: string) { return this.requests.filter((r) => r.targetId === targetId).length; }
  async forgetUser(u: string) {
    this.settings.delete(u);
    this.requests = this.requests.filter((r) => r.requesterId !== u && r.targetId !== u);
  }
}

function setup(o: { directory?: Person[]; tracks?: Record<string, string | null> } = {}) {
  const store = new MemFeedStore();
  const social = new MemSocial();
  const events: string[] = [];
  const person = (i: string): Person => ({ id: i, displayName: `Name ${i.slice(-2)}`, avatarId: null });
  const feed = createFeedModule({
    store,
    social,
    now: () => NOW,
    people: {
      people: async (ids) => new Map(ids.map((i): [string, Person] => [i, person(i)])),
      search: async () => [person(OWNER), person(FRIEND), person(ME)],
      trackOf: async (u) => (o.tracks ?? {})[u] ?? "tnpsc-group-4",
      isMinor: async (u) => u === MINOR,
      suggest: async (_v, _t, excluding, limit) => (o.directory ?? []).filter((p) => !excluding.includes(p.id)).slice(0, limit),
    },
    moderation: {
      activeRestrictions: async () => [],
      actionedTargets: async () => new Set<string>(),
      targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "c", isNew: true }),
    },
    hooks: {
      onFollowed: async (f, t) => void events.push(`followed:${f}>${t}`),
      onFollowRequested: async (f, t) => void events.push(`requested:${f}>${t}`),
      onFollowAccepted: async (o2, r) => void events.push(`accepted:${o2}>${r}`),
    },
  });
  store.add({ id: "p-owner", authorId: OWNER, body: "owner secret post", trackCode: "tnpsc-group-4" });
  store.add({ id: "p-friend", authorId: FRIEND, body: "public post", trackCode: "tnpsc-group-4" });
  return { feed, store, social, events };
}

describe("private accounts", () => {
  it("turns a follow into a request, tells the owner, and shows 'requested'", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    const p = await s.feed.follow(ME, OWNER, true);
    expect(p).toMatchObject({ followState: "requested", followedByMe: false, isPrivate: true, postsHidden: true, recentPosts: [] });
    expect(s.events).toEqual([`requested:${ME}>${OWNER}`]);
    expect(await s.store.isFollowing(ME, OWNER)).toBe(false);
    expect(await s.feed.followRequestCount(OWNER)).toBe(1);
  });

  it("asking twice does not notify twice, and unfollow takes the request back", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    await s.feed.follow(ME, OWNER, true);
    await s.feed.follow(ME, OWNER, true);
    expect(s.events).toHaveLength(1);
    const p = await s.feed.follow(ME, OWNER, false);
    expect(p.followState).toBe("none");
    expect(await s.feed.followRequestCount(OWNER)).toBe(0);
  });

  it("hides the owner's posts from everyone but accepted followers and the owner", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    await s.store.follow(FRIEND, OWNER); // followed before the account went private: stays accepted
    const feedOf = async (v: string) => (await s.feed.feed(v, { tab: "for_you", limit: 20 })).items.map((i) => i.id);
    expect(await feedOf(ME)).toEqual(["p-friend"]);
    expect(await feedOf(FRIEND)).toContain("p-owner");
    expect(await feedOf(OWNER)).toContain("p-owner");
    await expect(s.feed.get(ME, "p-owner")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(s.feed.comments(ME, "p-owner", { limit: 10 })).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(s.feed.comment(ME, "p-owner", "hi")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(s.feed.react(ME, "p-owner", "like")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(s.feed.get(FRIEND, "p-owner")).resolves.toMatchObject({ id: "p-owner" });
    expect((await s.feed.profile(ME, OWNER)).recentPosts).toEqual([]);
    expect((await s.feed.profile(FRIEND, OWNER)).recentPosts.map((p) => p.id)).toEqual(["p-owner"]);
  });

  it("keeps a private account's posts out of search results", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    const found = await s.feed.search(ME, "secret", "posts");
    expect(found.posts).toEqual([]);
  });

  it("a public account is followed at once", async () => {
    const s = setup();
    const p = await s.feed.follow(ME, FRIEND, true);
    expect(p).toMatchObject({ followState: "following", followedByMe: true, postsHidden: false });
    expect(s.events).toEqual([`followed:${ME}>${FRIEND}`]);
  });
});

describe("follow requests", () => {
  it("lists requests newest first with names, and accepting makes a follower and tells them", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    await s.feed.follow(ME, OWNER, true);
    await s.feed.follow(FRIEND, OWNER, true);
    const list = await s.feed.followRequests(OWNER, { limit: 10 });
    expect(list.items.map((i) => i.id)).toEqual([FRIEND, ME]);
    expect(list.items[0]).toMatchObject({ displayName: "Name 03", followState: "none" });
    expect(await s.feed.answerFollowRequest(OWNER, ME, true)).toEqual({ accepted: true });
    expect(await s.store.isFollowing(ME, OWNER)).toBe(true);
    expect(s.events).toContain(`accepted:${OWNER}>${ME}`);
    expect((await s.feed.profile(ME, OWNER)).followState).toBe("following");
    expect((await s.feed.profile(ME, OWNER)).recentPosts.map((p) => p.id)).toEqual(["p-owner"]);
  });

  it("rejecting removes the request and nothing else; a request that is gone is not found", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    await s.feed.follow(ME, OWNER, true);
    expect(await s.feed.answerFollowRequest(OWNER, ME, false)).toEqual({ accepted: false });
    expect(await s.store.isFollowing(ME, OWNER)).toBe(false);
    expect((await s.feed.profile(ME, OWNER)).followState).toBe("none");
    await expect(s.feed.answerFollowRequest(OWNER, ME, true)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(s.feed.answerFollowRequest(OWNER, STRANGER, true)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("an empty list is an empty page", async () => {
    expect(await setup().feed.followRequests(OWNER, { limit: 10 })).toEqual({ items: [], nextCursor: null });
  });

  it("only the owner's own requests are ever listed or answered", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true });
    await s.feed.follow(ME, OWNER, true);
    expect((await s.feed.followRequests(STRANGER, { limit: 10 })).items).toEqual([]);
    await expect(s.feed.answerFollowRequest(STRANGER, ME, true)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("bio and message settings", () => {
  it("saves, trims and returns my settings; defaults are private for messages", async () => {
    const s = setup();
    expect(await s.feed.mySocial(ME)).toEqual({ bio: "", isPrivate: false, allowDmFromAnyone: false });
    expect(await s.feed.saveSocial(ME, { bio: "  Prepping for Group 4  " })).toMatchObject({ bio: "Prepping for Group 4" });
    expect((await s.feed.profile(OWNER, ME)).bio).toBe("Prepping for Group 4");
  });
  it("refuses a long bio, phone numbers and emails", async () => {
    const s = setup();
    await expect(s.feed.saveSocial(ME, { bio: "x".repeat(161) })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.feed.saveSocial(ME, { bio: "call 9876543210" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.feed.saveSocial(ME, { bio: "me@example.com" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
  it("canMessage is true for people who follow each other, or when the recipient allows anyone, never for under-18s", async () => {
    const s = setup();
    expect((await s.feed.profile(ME, FRIEND)).canMessage).toBe(false);
    await s.store.follow(ME, FRIEND);
    expect((await s.feed.profile(ME, FRIEND)).canMessage).toBe(false);
    await s.store.follow(FRIEND, ME);
    expect((await s.feed.profile(ME, FRIEND)).canMessage).toBe(true);
    await s.feed.saveSocial(STRANGER, { allowDmFromAnyone: true });
    expect((await s.feed.profile(ME, STRANGER)).canMessage).toBe(true);
    await s.feed.saveSocial(MINOR, { allowDmFromAnyone: true });
    expect((await s.feed.profile(ME, MINOR)).canMessage).toBe(false);
    expect((await s.feed.profile(ME, ME)).canMessage).toBe(false);
    expect(await s.feed.relation(ME, FRIEND)).toMatchObject({ mutual: true });
    expect(await s.feed.allowsMessagesFromAnyone(STRANGER)).toBe(true);
  });
  it("erasing an account removes its settings and requests", async () => {
    const s = setup();
    await s.feed.saveSocial(OWNER, { isPrivate: true, bio: "hello" });
    await s.feed.follow(ME, OWNER, true);
    await s.feed.forgetUser(OWNER);
    expect(s.social.settings.has(OWNER)).toBe(false);
    expect(s.social.requests).toEqual([]);
  });
});

describe("suggested accounts", () => {
  const dir = (n: number): Person => ({ id: id(n), displayName: `Person ${n}`, avatarId: null });
  it("puts the same exam first and leaves out me, people I follow and under-18s", async () => {
    const s = setup({
      directory: [dir(10), dir(11), dir(12), { id: MINOR, displayName: "Kid", avatarId: null }, { id: ME, displayName: "Me", avatarId: null }],
      tracks: { [ME]: "ssc-cgl", [id(10)]: "upsc", [id(11)]: "ssc-cgl", [id(12)]: "ssc-cgl" },
    });
    await s.store.follow(ME, id(12));
    const r = await s.feed.suggested(ME);
    expect(r.items.map((i) => i.id)).toEqual([id(11), id(10)]);
    expect(r.items[0]).toMatchObject({ followState: "none", trackCode: "ssc-cgl" });
  });
  it("shows a pending request as requested, and is empty when there is no one real to suggest", async () => {
    const s = setup({ directory: [dir(10)] });
    await s.social.addRequest(ME, id(10));
    expect((await s.feed.suggested(ME)).items[0]).toMatchObject({ followState: "requested" });
    expect(await setup().feed.suggested(ME)).toEqual({ items: [], nextCursor: null });
  });
  it("search results carry the follow state for the button", async () => {
    const s = setup();
    await s.store.follow(ME, FRIEND);
    await s.social.addRequest(ME, OWNER);
    const people = (await s.feed.search(ME, "na", "people")).people;
    expect(people.map((p) => [p.id, p.followState])).toEqual([[OWNER, "requested"], [FRIEND, "following"]]);
  });
});
