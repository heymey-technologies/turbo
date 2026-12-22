import { describe, expect, it } from "vitest";
import { createFeedModule, type FeedStore, type PostRow } from "../../src/modules/feed/index.js";

const A = "00000000-0000-7000-8000-000000000001";
const B = "00000000-0000-7000-8000-000000000002";

function post(id: string, authorId: string, minute: number, extra: Partial<PostRow> = {}): PostRow {
  return {
    id, authorId, trackCode: "TNPSC_G4", kind: "text", body: `body ${id}`, imageUrl: null, repostOfId: null,
    likeCount: 1, commentCount: 2, repostCount: 0, viewerCount: 0, hiddenAt: null, createdAt: new Date(Date.UTC(2026, 10, 30, 10, minute)), ...extra,
  };
}

function setup(rows: PostRow[], actioned: string[] = [], settings: Record<string, number> = {}) {
  const store = {
    page: async (f: { limit: number }) => rows.filter((r) => !r.hiddenAt).slice(0, f.limit),
    get: async (id: string) => rows.find((r) => r.id === id) ?? null,
    images: async () => [],
    comment: async (id: string) => (id === "c1" ? { id, postId: "p1", authorId: B, body: "a comment", hiddenAt: null, createdAt: new Date() } : null),
  } as unknown as FeedStore;
  return createFeedModule({
    store,
    people: {
      people: async (ids) => new Map(ids.filter((i) => i === A).map((i) => [i, { id: i, displayName: "Kavi", avatarId: null }])),
      search: async () => [],
      trackOf: async () => null,
    },
    settings: { int: async (k, f) => settings[k] ?? f, text: async (_k, f) => f },
    moderation: {
      activeRestrictions: async () => [],
      actionedTargets: async (_k, ids) => new Set(ids.filter((i) => actioned.includes(i))),
      targetsWithStatus: async (_k, status) => (status === "actioned" ? [...actioned] : []),
      fileReport: async () => ({ caseId: "x", isNew: true }),
    },
  });
}

describe("Feed for Desk moderators (plan v2 Phase 4)", () => {
  it("lists newest posts with display names, marks hidden ones and leaves out reposts", async () => {
    const feed = setup([post("p3", A, 3), post("p2", B, 2, { kind: "repost", repostOfId: "p1" }), post("p1", B, 1)], ["p1"]);
    const r = await feed.deskRecent({ limit: 10 });
    expect(r.items.map((i) => [i.id, i.authorName, i.hidden])).toEqual([
      ["p3", "Kavi", false],
      ["p1", "Learner", true],
    ]);
    expect(r.nextCursor).toBeNull();
    expect(Object.keys(r.items[0]!)).not.toContain("authorId");
  });

  it("gives a cursor when there is more", async () => {
    const feed = setup([post("p3", A, 3), post("p2", A, 2), post("p1", A, 1)]);
    const r = await feed.deskRecent({ limit: 2 });
    expect(r.items).toHaveLength(2);
    expect(r.nextCursor).not.toBeNull();
  });

  it("supplies the trusted snapshot and author for a moderator hide", async () => {
    const feed = setup([post("p1", A, 1), post("gone", A, 2, { hiddenAt: new Date() })]);
    expect(await feed.moderationTarget("post", "p1")).toEqual({ targetKind: "post", targetId: "p1", targetUserId: A, snapshot: "body p1" });
    expect(await feed.moderationTarget("post_comment", "c1")).toMatchObject({ targetUserId: B, snapshot: "a comment" });
    await expect(feed.moderationTarget("post", "gone")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
  });

  it("post and comment length limits come from settings", async () => {
    const feed = setup([post("p1", B, 1)], [], { "feed.post_max_length": 200, "feed.comment_max_length": 100 });
    await expect(feed.create(A, { kind: "text", body: "a".repeat(201) })).rejects.toMatchObject({ code: "VALIDATION_FAILED", details: { reason: "Keep it under 200 characters." } });
    await expect(feed.comment(A, "p1", "b".repeat(101))).rejects.toMatchObject({ code: "VALIDATION_FAILED", details: { reason: "Keep it under 100 characters." } });
  });
});
