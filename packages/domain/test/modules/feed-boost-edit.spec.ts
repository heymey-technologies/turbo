// r30: edit a post (author only, marked edited) and boost a post with Sparks (off by default, a spend, refunded once).
import { describe, expect, it } from "vitest";
import { createFeedModule, type BoostRow, type BoostStore, type FeedStore, type PostRow } from "../../src/modules/feed/index.js";

const A = "00000000-0000-7000-8000-000000000001";
const B = "00000000-0000-7000-8000-000000000002";
const NOW = new Date("2026-12-04T10:00:00Z");

const base: PostRow = {
  id: "p1", authorId: A, trackCode: "tnpsc", kind: "text", body: "first words", imageUrl: null, repostOfId: null,
  likeCount: 0, commentCount: 0, repostCount: 0, viewerCount: 0, hiddenAt: null, createdAt: new Date("2026-12-04T08:00:00Z"),
};

function setup(opts: { settings?: Record<string, number>; post?: Partial<PostRow>; removed?: boolean; balance?: number } = {}) {
  const post: PostRow = { ...base, ...opts.post };
  const ledger: { delta: number; key: string }[] = [];
  const boosts: BoostRow[] = [];
  let balance = opts.balance ?? 500;
  const store = {
    get: async (id: string) => (id === post.id ? post : null),
    byIds: async (ids: string[]) => (ids.includes(post.id) ? [post] : []),
    edit: async (_id: string, body: string, at: Date) => void Object.assign(post, { body, editedAt: at }),
    reactionsOf: async () => new Map(),
    reactionCounts: async () => new Map(),
    images: async () => [],
    savedBy: async () => new Set(),
    repostedBy: async () => new Set(),
  } as unknown as FeedStore;
  const boostStore: BoostStore = {
    create: async (b) => {
      const row = { ...b, id: `b${boosts.length + 1}`, refundedAt: null };
      boosts.push(row);
      return row;
    },
    liveFor: async (ids, now) => boosts.filter((b) => ids.includes(b.postId) && b.endsAt > now && !b.refundedAt),
    liveForTrack: async () => boosts.map((b) => b.postId),
    latestOf: async () => boosts.at(-1) ?? null,
    markRefunded: async (id, at) => {
      const b = boosts.find((x) => x.id === id);
      if (!b || b.refundedAt) return false;
      b.refundedAt = at;
      return true;
    },
  };
  const feed = createFeedModule({
    store,
    boosts: boostStore,
    now: () => NOW,
    settings: { int: async (k, f) => opts.settings?.[k] ?? f, text: async (_k, f) => f },
    sparksBalance: async () => balance,
    sparks: {
      spend: async (_u, amount, _ref, key) => {
        if (balance < amount) throw Object.assign(new Error("NOT_ENOUGH_SPARKS"), { code: "NOT_ENOUGH_SPARKS" });
        if (ledger.some((l) => l.key === key)) return false;
        balance -= amount;
        ledger.push({ delta: -amount, key });
        return true;
      },
      refundSpend: async (_u, amount, _ref, key) => {
        if (ledger.some((l) => l.key === `refund:${key}`)) return false;
        balance += amount;
        ledger.push({ delta: amount, key: `refund:${key}` });
        return true;
      },
    },
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: "Kavi", avatarId: null }])),
      search: async () => [],
      trackOf: async () => "tnpsc",
    },
    moderation: {
      activeRestrictions: async () => [],
      actionedTargets: async () => (opts.removed ? new Set(["p1"]) : new Set<string>()),
      targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "x", isNew: true }),
    },
  });
  return { feed, post, ledger, boosts, balance: () => balance };
}

describe("feed: edit a post", () => {
  it("the author changes the text and the post is marked edited", async () => {
    const s = setup();
    const r = await s.feed.edit(A, "p1", "better words");
    expect(r?.body).toBe("better words");
    expect(r?.editedAt).toBe(NOW.toISOString());
  });

  it("someone else cannot edit it", async () => {
    const s = setup();
    await expect(s.feed.edit(B, "p1", "mine now")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    expect(s.post.body).toBe("first words");
  });

  it("system posts and reposts cannot be edited", async () => {
    const s = setup({ post: { kind: "milestone" } });
    await expect(s.feed.edit(A, "p1", "changed")).rejects.toMatchObject({ code: "POST_NOT_EDITABLE" });
  });

  it("the usual length rules apply again", async () => {
    const s = setup();
    await expect(s.feed.edit(A, "p1", "   ")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("feed: boost a post", () => {
  it("is off by default and spends nothing", async () => {
    const s = setup();
    await expect(s.feed.boost(A, "p1", "k1")).rejects.toMatchObject({ code: "BOOST_OFF" });
    expect((await s.feed.boostOffer(A)).enabled).toBe(false);
    expect(s.ledger).toEqual([]);
  });

  it("when on, debits the price once and marks the post boosted", async () => {
    const s = setup({ settings: { "boost.enabled": 1, "boost.cost_sparks": 40 } });
    const r = await s.feed.boost(A, "p1", "k1");
    expect(r?.boosted).toBe(true);
    expect(s.ledger).toEqual([{ delta: -40, key: "boost:p1:k1" }]);
    expect(s.balance()).toBe(460);
    expect((s.boosts[0]?.endsAt.getTime() ?? 0) - NOW.getTime()).toBe(24 * 3_600_000);
  });

  it("refuses a second boost while one is running", async () => {
    const s = setup({ settings: { "boost.enabled": 1 } });
    await s.feed.boost(A, "p1", "k1");
    await expect(s.feed.boost(A, "p1", "k2")).rejects.toMatchObject({ code: "BOOST_ALREADY_LIVE" });
    expect(s.ledger).toHaveLength(1);
  });

  it("refuses when Sparks are short and leaves no boost behind", async () => {
    const s = setup({ settings: { "boost.enabled": 1, "boost.cost_sparks": 40 }, balance: 10 });
    await expect(s.feed.boost(A, "p1", "k1")).rejects.toMatchObject({ code: "NOT_ENOUGH_SPARKS" });
    expect(s.boosts).toEqual([]);
  });

  it("only the author can boost, and never a repost", async () => {
    const s = setup({ settings: { "boost.enabled": 1 } });
    await expect(s.feed.boost(B, "p1", "k1")).rejects.toMatchObject({ code: "BOOST_NOT_ALLOWED" });
    const r = setup({ settings: { "boost.enabled": 1 }, post: { kind: "repost", repostOfId: "orig" } });
    await expect(r.feed.boost(A, "p1", "k1")).rejects.toMatchObject({ code: "BOOST_NOT_ALLOWED" });
  });

  it("gives the Sparks back once when moderation removed the post", async () => {
    const s = setup({ settings: { "boost.enabled": 1, "boost.cost_sparks": 40 } });
    await s.feed.boost(A, "p1", "k1");
    const removed = setup({ settings: { "boost.enabled": 1, "boost.cost_sparks": 40 }, removed: true });
    removed.boosts.push({ ...s.boosts[0]! });
    const first = await removed.feed.boostStatus(A, "p1");
    const again = await removed.feed.boostStatus(A, "p1");
    expect(first).toMatchObject({ live: false, refunded: true });
    expect(again).toMatchObject({ live: false, refunded: true });
    expect(removed.ledger.filter((l) => l.delta > 0)).toHaveLength(1);
  });
});
