import { describe, expect, it } from "vitest";
import { createFeedModule, type FeedStore, type PostRow } from "../../src/modules/feed/index.js";

const A = "00000000-0000-7000-8000-000000000001";
const B = "00000000-0000-7000-8000-000000000002";

const original: PostRow = {
  id: "orig", authorId: B, trackCode: null, kind: "text", body: "hello", imageUrl: null, repostOfId: null,
  likeCount: 0, commentCount: 0, repostCount: 1, viewerCount: 0, hiddenAt: null, createdAt: new Date("2026-11-30T10:00:00Z"),
};
const mine: PostRow = { ...original, id: "mine", authorId: A, kind: "repost", repostOfId: "orig", repostCount: 0 };

function setup(hasRepost: boolean) {
  const hidden: string[] = [];
  const store = {
    get: async (id: string) => (id === original.id ? original : id === mine.id ? mine : null),
    byIds: async (ids: string[]) => [original].filter((p) => ids.includes(p.id)),
    repostIdOf: async () => (hasRepost ? mine.id : null),
    hide: async (id: string) => void hidden.push(id),
    reactionsOf: async () => new Map(),
    reactionCounts: async () => new Map(),
    images: async () => [],
    savedBy: async () => new Set(),
    repostedBy: async () => new Set(),
  } as unknown as FeedStore;
  const feed = createFeedModule({
    store,
    people: {
      people: async (ids) => new Map(ids.map((i) => [i, { id: i, displayName: "Kavi", avatarId: null }])),
      search: async () => [],
      trackOf: async () => null,
    },
    moderation: {
      activeRestrictions: async () => [],
      actionedTargets: async () => new Set<string>(),
      targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "x", isNew: true }),
    },
  });
  return { feed, hidden };
}

describe("feed: undoing a repost", () => {
  it("hides my repost and returns the original", async () => {
    const s = setup(true);
    const r = await s.feed.unrepost(A, "orig");
    expect(s.hidden).toEqual(["mine"]);
    expect(r?.id).toBe("orig");
  });

  it("is safe when there is nothing to undo", async () => {
    const s = setup(false);
    await s.feed.unrepost(A, "orig");
    expect(s.hidden).toEqual([]);
  });

  it("undoing from the repost card undoes the repost of the original", async () => {
    const s = setup(true);
    await s.feed.unrepost(A, "mine");
    expect(s.hidden).toEqual(["mine"]);
  });
});
