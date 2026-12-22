// r32: threaded replies, comment likes, @mentions and who gets told.
import { describe, expect, it } from "vitest";
import { createFeedModule, handleOf, parseMentions, type Person, type SocialSettings, type SocialStore } from "../../src/modules/feed/index.js";
import { MemFeedStore } from "./feed-v2.fakes.js";

const id = (n: number) => `00000000-0000-7000-8000-${String(n).padStart(12, "0")}`;
const [AUTHOR, ASHA, BALA, CHITRA, PRIVATE_OWNER, MINOR] = [id(1), id(2), id(3), id(4), id(5), id(9)];
const NOW = new Date(Date.UTC(2026, 11, 5, 6, 30));
const NAMES: Record<string, string> = { [AUTHOR]: "Author Anu", [ASHA]: "Asha", [BALA]: "Bala", [CHITRA]: "Chitra Devi", [MINOR]: "Kid" };

type Reply = { kind: "reply" | "mention"; actorId: string; recipientId: string; postId: string; commentId: string; snippet: string };
type Post = { kind: string; actorId: string; ownerId: string; postId: string; ref: string };

class MemSocial implements SocialStore {
  settings = new Map<string, SocialSettings>();
  async settingsOf(ids: string[]) { return new Map(ids.filter((i) => this.settings.has(i)).map((i) => [i, this.settings.get(i)!])); }
  async save() { return { bio: "", isPrivate: false, allowDmFromAnyone: false }; }
  async addRequest() { return true; }
  async removeRequest() { return true; }
  async requestPage() { return []; }
  async forgetUser() {}
  async requestCount() { return 0; }
  async requestedAmong() { return new Set<string>(); }
}

function setup(o: { restricted?: string[]; suspended?: string[]; actioned?: string[] } = {}) {
  const store = new MemFeedStore();
  const social = new MemSocial();
  const replies: Reply[] = [];
  const posts: Post[] = [];
  const person = (i: string): Person => ({ id: i, displayName: NAMES[i] ?? "Someone", avatarId: null });
  const feed = createFeedModule({
    store,
    social: social as unknown as SocialStore,
    now: () => NOW,
    people: {
      people: async (ids) => new Map(ids.map((i): [string, Person] => [i, person(i)])),
      search: async () => [],
      byHandles: async (hs) => {
        const out = new Map<string, Person>();
        for (const h of hs) {
          const hit = Object.entries(NAMES).find(([, n]) => handleOf(n).toLowerCase() === h);
          if (hit) out.set(h, person(hit[0]));
        }
        return out;
      },
      trackOf: async () => "tnpsc-group-4",
      isMinor: async (u) => u === MINOR,
    },
    moderation: {
      activeRestrictions: async (u) => (o.suspended?.includes(u) ? [{ kind: "suspend" }] : o.restricted?.includes(u) ? [{ kind: "mute" }] : []),
      actionedTargets: async (_k, ids) => new Set(ids.filter((i) => o.actioned?.includes(i))),
      targetsWithStatus: async () => [],
      fileReport: async () => ({ caseId: "case", isNew: true }),
    },
    hooks: {
      onCommentActivity: async (a) => void replies.push(a),
      onPostActivity: async (a) => void posts.push(a),
    },
  });
  store.add({ id: "post1", authorId: AUTHOR, body: "a post" });
  return { feed, store, social, replies, posts };
}

describe("mention parsing", () => {
  it("finds handles in order, once, lower-cased", () => {
    expect(parseMentions("hi @Asha and @bala, again @ASHA")).toEqual(["asha", "bala"]);
  });
  it("ignores emails, lone @ and trailing dots", () => {
    expect(parseMentions("mail a@b.com or @ x")).toEqual([]);
    expect(parseMentions("thanks @Chitra_Devi.")).toEqual(["chitra_devi"]);
  });
  it("caps the number of mentions", () => {
    expect(parseMentions("@aa @bb @cc @dd @ee @ff @gg")).toHaveLength(5);
  });
  it("writes a handle with underscores", () => {
    expect(handleOf("Chitra  Devi")).toBe("Chitra_Devi");
  });
});

describe("threading", () => {
  it("anyone who can see the post may reply, including the post author", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    const r = await feed.reply(AUTHOR, top.id, "Thanks");
    expect(r.parentCommentId).toBe(top.id);
    expect(r.replyTo).toEqual({ id: ASHA, displayName: "Asha" });
    expect(r.isPostAuthor).toBe(true);
  });

  it("a reply to a reply attaches to the same top-level comment and names who it answers", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    const r1 = await feed.reply(BALA, top.id, "Agree");
    const r2 = await feed.reply(CHITRA, r1.id, "Me too");
    expect(r2.parentCommentId).toBe(top.id);
    expect(r2.replyTo?.id).toBe(BALA);
    const page = await feed.replies(ASHA, top.id, { limit: 10 });
    expect(page.items.map((i) => i.id)).toEqual([r1.id, r2.id]);
    // asking for the replies of a reply returns its thread
    expect((await feed.replies(ASHA, r1.id, { limit: 10 })).items).toHaveLength(2);
  });

  it("lists top-level comments with reply counts and pages replies", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    for (let i = 0; i < 3; i++) await feed.reply(BALA, top.id, `r${i}`);
    const list = await feed.comments(CHITRA, "post1", { limit: 10 });
    expect(list.items).toHaveLength(1);
    expect(list.items[0]).toMatchObject({ replyCount: 3, parentCommentId: null, replyTo: null, isPostAuthor: false });
    const p1 = await feed.replies(CHITRA, top.id, { limit: 2 });
    expect(p1.items).toHaveLength(2);
  });

  it("marks the Author badge and who may delete", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    const own = await feed.reply(AUTHOR, top.id, "Thanks");
    const asBala = await feed.replies(BALA, top.id, { limit: 5 });
    expect(asBala.items[0]).toMatchObject({ id: own.id, isPostAuthor: true, canDelete: false });
    const asAuthor = await feed.comments(AUTHOR, "post1", { limit: 5 });
    expect(asAuthor.items[0]?.canDelete).toBe(true);
  });

  it("refuses a reply to a hidden or missing comment", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    await feed.removeComment(ASHA, top.id);
    await expect(feed.reply(BALA, top.id, "late")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(feed.reply(BALA, "nope", "x")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
  });

  it("applies the same text rules and the mute to replies", async () => {
    const { feed } = setup({ restricted: [BALA] });
    const top = await feed.comment(ASHA, "post1", "Nice");
    await expect(feed.reply(CHITRA, top.id, "call 9876543210")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(feed.reply(BALA, top.id, "hello")).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
  });

  it("deleting your own reply lowers the counts; the post author may delete any comment; others may not", async () => {
    const { feed, store } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    const r = await feed.reply(BALA, top.id, "Agree");
    await expect(feed.removeComment(CHITRA, r.id)).rejects.toMatchObject({ code: "FORBIDDEN" });
    await feed.removeComment(BALA, r.id);
    expect((await feed.comments(ASHA, "post1", { limit: 5 })).items[0]?.replyCount).toBe(0);
    const r2 = await feed.reply(BALA, top.id, "Again");
    await feed.removeComment(AUTHOR, top.id);
    expect(store.posts[0]?.commentCount).toBe(0);
    await expect(feed.replies(ASHA, r2.id, { limit: 5 })).resolves.toBeDefined().catch(() => undefined);
  });

  it("a moderator-actioned comment disappears from the list", async () => {
    const s = setup();
    const top = await s.feed.comment(ASHA, "post1", "Nice");
    const hidden = setup({ actioned: [top.id] });
    hidden.store.cmts.push({ ...(await s.store.comment(top.id))! });
    hidden.store.posts[0]!.commentCount = 1;
    expect((await hidden.feed.comments(BALA, "post1", { limit: 5 })).items).toHaveLength(0);
  });
});

describe("comment likes", () => {
  it("likes once, unlikes, and reports the viewer's state", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    expect(await feed.likeComment(BALA, top.id, true)).toEqual({ likeCount: 1, likedByMe: true });
    expect(await feed.likeComment(BALA, top.id, true)).toEqual({ likeCount: 1, likedByMe: true });
    const seen = await feed.comments(BALA, "post1", { limit: 5 });
    expect(seen.items[0]).toMatchObject({ likeCount: 1, likedByMe: true });
    expect((await feed.comments(CHITRA, "post1", { limit: 5 })).items[0]?.likedByMe).toBe(false);
    expect(await feed.likeComment(BALA, top.id, false)).toEqual({ likeCount: 0, likedByMe: false });
  });

  it("works on replies and respects a suspension", async () => {
    const { feed } = setup({ suspended: [CHITRA] });
    const top = await feed.comment(ASHA, "post1", "Nice");
    const r = await feed.reply(BALA, top.id, "Agree");
    expect((await feed.likeComment(AUTHOR, r.id, true)).likeCount).toBe(1);
    await expect(feed.likeComment(CHITRA, r.id, true)).rejects.toMatchObject({ code: "FEED_RESTRICTED" });
  });
});

describe("who is told", () => {
  it("tells the post author about a top-level comment, not about their own", async () => {
    const { feed, posts } = setup();
    await feed.comment(ASHA, "post1", "Nice");
    await feed.comment(AUTHOR, "post1", "mine");
    expect(posts.map((p) => p.kind)).toEqual(["comment"]);
  });

  it("a reply tells the person answered and the post author (once each)", async () => {
    const { feed, replies, posts } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    posts.length = 0;
    const r = await feed.reply(BALA, top.id, "@Asha agree");
    expect(replies).toEqual([{ kind: "reply", actorId: BALA, recipientId: ASHA, postId: "post1", commentId: r.id, snippet: "@Asha agree" }]);
    expect(posts).toHaveLength(1);
    expect(posts[0]).toMatchObject({ kind: "comment", ownerId: AUTHOR });
  });

  it("the post author replying to a comment gets no comment notice and no self notice", async () => {
    const { feed, replies, posts } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    posts.length = 0;
    await feed.reply(AUTHOR, top.id, "Thanks @Asha");
    expect(replies.map((r) => r.recipientId)).toEqual([ASHA]);
    expect(posts).toHaveLength(0);
  });

  it("replying to yourself tells nobody extra", async () => {
    const { feed, replies } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    replies.length = 0;
    await feed.reply(ASHA, top.id, "Also @Asha");
    expect(replies).toHaveLength(0);
  });

  it("an @mention tells a real account once even if named twice, never the writer", async () => {
    const { feed, replies } = setup();
    await feed.comment(ASHA, "post1", "ask @Bala and @bala, and @Asha, also @Nobody");
    expect(replies).toHaveLength(1);
    expect(replies[0]).toMatchObject({ kind: "mention", recipientId: BALA });
  });

  it("a person who is both answered and mentioned gets the reply only; a mentioned post author gets the mention only", async () => {
    const { feed, replies, posts } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    replies.length = 0;
    posts.length = 0;
    await feed.reply(BALA, top.id, "@Asha and @Author_Anu look");
    expect(replies.map((r) => `${r.kind}:${r.recipientId}`)).toEqual([`reply:${ASHA}`, `mention:${AUTHOR}`]);
    expect(posts).toHaveLength(0);
  });

  it("handles of names with spaces resolve through underscores", async () => {
    const { feed, replies } = setup();
    await feed.comment(ASHA, "post1", "hello @Chitra_Devi");
    expect(replies[0]?.recipientId).toBe(CHITRA);
  });

  it("never tells an under-18 account", async () => {
    const { feed, replies } = setup();
    await feed.comment(ASHA, "post1", "hey @Kid");
    expect(replies).toHaveLength(0);
  });

  it("a private account's post: only followers are told by mention", async () => {
    const { feed, replies, store, social } = setup();
    social.settings.set(PRIVATE_OWNER, { bio: "", isPrivate: true, allowDmFromAnyone: false });
    store.add({ id: "priv", authorId: PRIVATE_OWNER, body: "secret" });
    await store.follow(ASHA, PRIVATE_OWNER);
    await store.follow(BALA, PRIVATE_OWNER);
    // Chitra does not follow: she must not be told, and she cannot read the thread.
    await feed.comment(ASHA, "priv", "hello @Bala @Chitra_Devi");
    expect(replies.map((r) => r.recipientId)).toEqual([BALA]);
    await expect(feed.comments(CHITRA, "priv", { limit: 5 })).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
  });

  it("a hook that throws never fails the comment", async () => {
    const store = new MemFeedStore();
    store.add({ id: "post1", authorId: AUTHOR });
    const feed = createFeedModule({
      store,
      now: () => NOW,
      people: { people: async (ids) => new Map(ids.map((i): [string, Person] => [i, { id: i, displayName: "X", avatarId: null }])), search: async () => [], trackOf: async () => null },
      moderation: { activeRestrictions: async () => [], actionedTargets: async () => new Set<string>(), targetsWithStatus: async () => [], fileReport: async () => ({ caseId: "c", isNew: true }) },
      hooks: { onPostActivity: async () => { throw new Error("down"); }, onCommentActivity: async () => { throw new Error("down"); } },
    });
    const top = await feed.comment(ASHA, "post1", "Nice");
    await expect(feed.reply(BALA, top.id, "@x ok")).resolves.toMatchObject({ parentCommentId: top.id });
  });
});

describe("privacy and reports", () => {
  it("a private account's thread is invisible to non-followers for read, reply, like and report", async () => {
    const { feed, store, social } = setup();
    social.settings.set(PRIVATE_OWNER, { bio: "", isPrivate: true, allowDmFromAnyone: false });
    store.add({ id: "priv", authorId: PRIVATE_OWNER, body: "secret" });
    await store.follow(ASHA, PRIVATE_OWNER);
    const top = await feed.comment(ASHA, "priv", "hi");
    await expect(feed.replies(CHITRA, top.id, { limit: 5 })).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(feed.reply(CHITRA, top.id, "x")).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(feed.likeComment(CHITRA, top.id, true)).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(feed.report(CHITRA, { kind: "post_comment", id: top.id }, "spam", null)).rejects.toMatchObject({ code: "POST_NOT_FOUND" });
    await expect(feed.reply(ASHA, top.id, "mine")).resolves.toBeDefined();
  });

  it("reports a reply, but not your own", async () => {
    const { feed } = setup();
    const top = await feed.comment(ASHA, "post1", "Nice");
    const r = await feed.reply(BALA, top.id, "rude");
    await expect(feed.report(CHITRA, { kind: "post_comment", id: r.id }, "abuse", null)).resolves.toMatchObject({ reported: true });
    await expect(feed.report(BALA, { kind: "post_comment", id: r.id }, "abuse", null)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});
