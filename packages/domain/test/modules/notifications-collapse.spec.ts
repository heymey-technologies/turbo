// r30: reactions, comments and reposts on a post reach the author once each and collapse into one inbox line.
import { describe, expect, it } from "vitest";
import { collapse } from "../../src/modules/notifications/application/notifications-service.js";
import type { NoticeRow } from "../../src/modules/notifications/index.js";

const row = (id: string, kind: string, name: string, route: string | null, minute: number, read = false): NoticeRow => ({
  id,
  userId: "owner",
  kind,
  actorId: `actor-${id}`,
  title: name,
  body: `${name} reacted to your post.`,
  dedupeKey: `${kind}:${id}`,
  createdAt: new Date(Date.UTC(2026, 11, 3, 10, 60 - minute)),
  readAt: read ? new Date() : null,
  route,
});

describe("collapse", () => {
  it("turns five likes on one post into one line, newest name first", () => {
    const rows = ["Asha", "Bala", "Chitra", "Dev", "Esha"].map((n, i) => row(`l${i}`, "post_reaction", n, "/post/p1", i));
    const items = collapse(rows);
    expect(items).toHaveLength(1);
    expect(items[0]).toMatchObject({ count: 5, body: "Asha and 4 others reacted to your post" });
  });

  it("says 'other' for two people and keeps different posts and kinds apart", () => {
    const items = collapse([
      row("a", "post_reaction", "Asha", "/post/p1", 1),
      row("b", "post_reaction", "Bala", "/post/p1", 2),
      row("c", "post_reaction", "Chitra", "/post/p2", 3),
      row("d", "post_comment", "Dev", "/post/p1", 4),
    ]);
    expect(items.map((i) => i.count)).toEqual([2, 1, 1]);
    expect(items[0]?.body).toBe("Asha and 1 other reacted to your post");
  });

  it("is unread when any one of them is unread, and leaves follow rows alone", () => {
    const items = collapse([
      row("a", "post_repost", "Asha", "/post/p1", 1, true),
      row("b", "post_repost", "Bala", "/post/p1", 2, false),
      row("f1", "new_follower", "Fay", null, 3),
      row("f2", "new_follower", "Gus", null, 4),
    ]);
    expect(items[0]?.read).toBe(false);
    expect(items.filter((i) => i.kind === "new_follower")).toHaveLength(2);
  });
});
