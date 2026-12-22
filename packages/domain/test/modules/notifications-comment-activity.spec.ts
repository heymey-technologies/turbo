// r32: a reply to my comment and an @mention of me are one inbox row each, once per comment, that open the thread.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createNotificationsModule, type NoticeRepository, type NoticeRow } from "../../src/modules/notifications/index.js";

const [ME, YOU] = ["0199f5a0-0000-7000-8000-00000000000a", "0199f5a0-0000-7000-8000-00000000000b"];

function setup() {
  const rows: NoticeRow[] = [];
  const notices = {
    async create(n: Omit<NoticeRow, "id" | "readAt">) {
      if (rows.some((r) => r.dedupeKey === n.dedupeKey)) return false;
      rows.push({ ...n, id: `n${rows.length + 1}`, readAt: null });
      return true;
    },
    page: async (u: string) => rows.filter((r) => r.userId === u).reverse(),
    unread: async (u: string) => rows.filter((r) => r.userId === u && !r.readAt).length,
  } as unknown as NoticeRepository;
  const api = createNotificationsModule({
    repositories: { tokens: {} as never, prefs: {} as never, sendLog: {} as never, notices },
    clock: new FakeClock(new Date("2026-12-05T06:30:00.000Z")),
    consent: { offersGranted: async () => false },
    dispatcher: { dispatch: async () => undefined },
  });
  return { api, rows };
}

const base = { actorId: YOU, recipientId: ME, postId: "p1", commentId: "c1", snippet: "Good point about the cutoff", actorName: "Kavi" };

describe("comment activity notices", () => {
  it("a reply names the person, shows a snippet and opens the thread at that comment", async () => {
    const { api } = setup();
    expect(await api.notifyCommentActivity({ ...base, kind: "reply" })).toEqual({ notice: true });
    const page = await api.notices(ME, { limit: 10, all: true });
    expect(page.items[0]).toMatchObject({
      kind: "comment_reply",
      body: "Kavi replied to your comment: Good point about the cutoff",
      route: "/post/p1?comment=c1",
    });
  });

  it("a mention says so and is told once per comment even if replayed", async () => {
    const { api, rows } = setup();
    await api.notifyCommentActivity({ ...base, kind: "mention" });
    expect(await api.notifyCommentActivity({ ...base, kind: "mention" })).toEqual({ notice: false });
    expect(rows).toHaveLength(1);
    expect(rows[0]?.body).toBe("Kavi mentioned you in a comment: Good point about the cutoff");
  });

  it("never writes a notice for yourself, and trims long snippets", async () => {
    const { api, rows } = setup();
    expect(await api.notifyCommentActivity({ ...base, kind: "reply", recipientId: YOU })).toEqual({ notice: false });
    await api.notifyCommentActivity({ ...base, kind: "reply", snippet: "x".repeat(300) });
    expect(rows).toHaveLength(1);
    expect(rows[0]!.body.length).toBeLessThan(140);
  });

  it("rows for different comments are not folded together", async () => {
    const { api } = setup();
    await api.notifyCommentActivity({ ...base, kind: "reply", commentId: "c1" });
    await api.notifyCommentActivity({ ...base, kind: "reply", commentId: "c2" });
    expect((await api.notices(ME, { limit: 10, all: true })).items).toHaveLength(2);
  });
});
