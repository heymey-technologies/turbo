// Stall checklist step 2 (D-2026-11-30-10): which feed post counts, through the feed module's public API.
import { describe, expect, it } from "vitest";
import { createFeedModule, type FeedStore, type PostRow } from "../../src/modules/feed/index.js";

const A = "00000000-0000-7000-8000-000000000001";
const B = "00000000-0000-7000-8000-000000000002";
const LONG = "Two hours of Group 4 polity today";

function post(id: string, authorId: string, minute: number, extra: Partial<PostRow> = {}): PostRow {
  return {
    id, authorId, trackCode: null, kind: "text", body: LONG, imageUrl: null, repostOfId: null,
    likeCount: 0, commentCount: 0, repostCount: 0, viewerCount: 0, hiddenAt: null, createdAt: new Date(Date.UTC(2026, 11, 9, 10, minute)), ...extra,
  };
}

function setup(rows: PostRow[], opts: { actioned?: string[]; restricted?: boolean } = {}) {
  const created: PostRow[] = [];
  const store = {
    // Same contract as the Prisma store: not hidden, kind in list, at or after `since`.
    authorPostsSince: async (authors: string[], since: Date, kinds: readonly string[]) =>
      rows.filter((r) => authors.includes(r.authorId) && !r.hiddenAt && kinds.includes(r.kind) && r.createdAt >= since),
    create: async (p: Omit<PostRow, "id" | "likeCount" | "commentCount" | "repostCount" | "hiddenAt">) => {
      const row = { ...p, id: `new${created.length}`, likeCount: 0, commentCount: 0, repostCount: 0, viewerCount: 0, hiddenAt: null };
      created.push(row);
      return row;
    },
    byIds: async () => [],
    reactionsOf: async () => new Map(),
    reactionCounts: async () => new Map(),
    images: async () => [],
    savedBy: async () => new Set(),
    repostedBy: async () => new Set(),
    isFollowing: async () => false,
  } as unknown as FeedStore;
  const feed = createFeedModule({
    store,
    now: () => new Date(Date.UTC(2026, 11, 9, 11)),
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: "Kavi", avatarId: null }])),
      search: async () => [],
      trackOf: async () => "TNPSC_G4",
    },
    moderation: {
      activeRestrictions: async () => (opts.restricted ? [{ kind: "mute" }] : []),
      actionedTargets: async (_k, ids) => new Set(ids.filter((i) => opts.actioned?.includes(i))),
      targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "x", isNew: true }),
    },
  });
  return { feed, created };
}

const RULE = { kinds: ["milestone", "study_log", "text", "doubt", "question"] as const, minChars: 20 };
const since = new Date(Date.UTC(2026, 11, 9, 10, 5));

describe("feed: qualifying posts for the stall checklist", () => {
  it("returns each author's newest post after the time, long enough and of an allowed kind", async () => {
    const { feed } = setup([
      post("before", A, 4),
      post("short", A, 6, { body: "too short" }),
      post("mock", A, 7, { kind: "mock_score" }),
      post("ok1", A, 8),
      post("ok2", A, 9, { kind: "study_log" }),
      post("b1", B, 10, { kind: "doubt" }),
    ]);
    const r = await feed.latestPostsSince([{ userId: A, since }, { userId: B, since }], RULE);
    expect(r.get(A)?.id).toBe("ok2");
    expect(r.get(B)?.id).toBe("b1");
  });

  it("does not count reposts, deleted posts or posts a moderator hid", async () => {
    const { feed } = setup(
      [post("rp", A, 8, { kind: "repost", repostOfId: "x" }), post("del", A, 9, { hiddenAt: new Date() }), post("mod", A, 10)],
      { actioned: ["mod"] },
    );
    expect((await feed.latestPostsSince([{ userId: A, since }], RULE)).size).toBe(0);
  });

  it("uses each author's own start time", async () => {
    const { feed } = setup([post("a", A, 6), post("b", B, 6)]);
    const later = new Date(Date.UTC(2026, 11, 9, 10, 7));
    const r = await feed.latestPostsSince([{ userId: A, since }, { userId: B, since: later }], RULE);
    expect([...r.keys()]).toEqual([A]);
  });

  it("returns nothing for no authors", async () => {
    expect((await setup([]).feed.latestPostsSince([], RULE)).size).toBe(0);
  });

  it("posts a server-written milestone with the same text rules and the mute check", async () => {
    const { feed, created } = setup([]);
    await feed.shareComposed(A, `I scored 8/10 in the Expo Challenge on HeyMey.\n\n${"x".repeat(200)}`);
    expect(created[0]).toMatchObject({ kind: "milestone", authorId: A, trackCode: "TNPSC_G4" });
    await expect(feed.shareComposed(A, "Reach me on whatsapp please")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(setup([], { restricted: true }).feed.shareComposed(A, LONG)).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
  });
});
