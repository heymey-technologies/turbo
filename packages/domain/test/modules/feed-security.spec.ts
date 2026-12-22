import { describe, expect, it } from "vitest";
import { createFeedModule, type FeedStore, type PostRow } from "../../src/modules/feed/index.js";

const A = "00000000-0000-7000-8000-000000000001";
const B = "00000000-0000-7000-8000-000000000002";

const p1: PostRow = {
  id: "p1", authorId: B, trackCode: null, kind: "text", body: "hello", imageUrl: null, repostOfId: null,
  likeCount: 0, commentCount: 0, repostCount: 0, viewerCount: 0, hiddenAt: null, createdAt: new Date("2026-11-30T10:00:00Z"),
};

function setup(restricted: "suspend" | "mute" | null) {
  const likes: string[] = [];
  const follows: string[] = [];
  const store = {
    get: async (id: string) => (id === p1.id ? p1 : null),
    react: async (postId: string, userId: string, type: string | null) => void (type && likes.push(`${userId}:${postId}`)),
    reactionsOf: async () => new Map(),
    reactionCounts: async () => new Map(),
    images: async () => [],
    savedBy: async () => new Set(),
    repostedBy: async () => new Set(),
    byIds: async () => [],
    follow: async (a: string, b: string) => void follows.push(`${a}>${b}`),
  } as unknown as FeedStore;
  const feed = createFeedModule({
    store,
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: "Kavi", avatarId: null }])),
      search: async () => [],
      trackOf: async () => null,
    },
    moderation: {
      activeRestrictions: async (u: string) => (u === A && restricted ? [{ kind: restricted }] : []) as never,
      actionedTargets: async () => new Set<string>(),
      targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "x", isNew: true }),
    },
  });
  return { feed, likes, follows };
}

describe("feed: suspended accounts", () => {
  it("cannot like posts or follow people", async () => {
    const s = setup("suspend");
    await expect(s.feed.like(A, p1.id, true)).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
    await expect(s.feed.follow(A, B, true)).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
    expect(s.likes).toEqual([]);
    expect(s.follows).toEqual([]);
  });

  it("a muted account may still like and follow (mute only stops writing)", async () => {
    const s = setup("mute");
    await s.feed.like(A, p1.id, true).catch(() => undefined);
    await s.feed.follow(A, B, true).catch(() => undefined);
    expect(s.likes).toEqual([`${A}:p1`]);
    expect(s.follows).toEqual([`${A}>${B}`]);
  });
});
