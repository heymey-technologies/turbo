import type { PrismaClient } from "@heymey/db";
import type {
  CommentRow,
  Cursor,
  FeedStore,
  ImageRow,
  PostKind,
  PostRow,
  ReactionCounts,
  ReactionType,
  UploadRow,
} from "../application/feed-service.js";

type P = Omit<PostRow, "kind"> & { kind: string };
const post = (p: P): PostRow => ({ ...p, kind: p.kind as PostKind });

const beforeCursor = (c: Cursor | null) =>
  c ? { OR: [{ createdAt: { lt: c.at } }, { createdAt: c.at, id: { lt: c.id } }] } : {};

export class PrismaFeedStore implements FeedStore {
  constructor(private readonly prisma: PrismaClient) {}

  async create(
    p: Omit<PostRow, "id" | "likeCount" | "commentCount" | "repostCount" | "viewerCount" | "hiddenAt">,
    images: { uploadId: string; position: number; bytes: number; contentType: string }[] = [],
  ) {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.post.create({ data: p });
      if (p.repostOfId) await tx.post.update({ where: { id: p.repostOfId }, data: { repostCount: { increment: 1 } } });
      for (const img of images) {
        // Claim the upload only if it is still unused: two posts racing for one upload cannot both win.
        const claimed = await tx.postUpload.updateMany({
          where: { id: img.uploadId, userId: p.authorId, usedAt: null },
          data: { usedAt: p.createdAt, postId: row.id },
        });
        if (claimed.count !== 1) throw new Error("upload already used");
        const u = await tx.postUpload.findUniqueOrThrow({ where: { id: img.uploadId } });
        await tx.postImage.create({
          data: { postId: row.id, position: img.position, path: u.path, contentType: img.contentType, bytes: img.bytes, width: u.width, height: u.height },
        });
      }
      return post(row);
    });
  }

  async get(id: string) {
    const r = await this.prisma.post.findUnique({ where: { id } });
    return r ? post(r) : null;
  }

  async edit(id: string, body: string, at: Date): Promise<void> {
    await this.prisma.post.update({ where: { id }, data: { body, editedAt: at } });
  }

  async hide(id: string, at: Date) {
    const r = await this.prisma.post.update({ where: { id }, data: { hiddenAt: at } });
    if (r.repostOfId) await this.prisma.post.updateMany({ where: { id: r.repostOfId, repostCount: { gt: 0 } }, data: { repostCount: { decrement: 1 } } });
  }

  async page(f: { authors: string[] | null; track: string | null; before: Cursor | null; limit: number }) {
    const rows = await this.prisma.post.findMany({
      where: {
        hiddenAt: null,
        ...(f.authors ? { authorId: { in: f.authors } } : {}),
        ...(f.track ? { trackCode: f.track } : {}),
        ...beforeCursor(f.before),
      },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: f.limit,
    });
    return rows.map(post);
  }

  async deskSearch(f: Parameters<FeedStore["deskSearch"]>[0]) {
    const and: object[] = [];
    if (f.include) and.push({ id: { in: f.include } });
    if (f.exclude?.length) and.push({ id: { notIn: f.exclude } });
    const where = {
      hiddenAt: null,
      kind: f.kind ? f.kind : { not: "repost" },
      ...(f.track ? { trackCode: f.track } : {}),
      ...(f.authorIds ? { authorId: { in: f.authorIds } } : {}),
      ...(f.q ? { body: { contains: f.q, mode: "insensitive" as const } } : {}),
      ...(f.from || f.to ? { createdAt: { ...(f.from ? { gte: f.from } : {}), ...(f.to ? { lte: f.to } : {}) } } : {}),
      ...(and.length ? { AND: and } : {}),
    };
    const [rows, total] = await Promise.all([
      this.prisma.post.findMany({ where, orderBy: [{ createdAt: "desc" }, { id: "desc" }], skip: f.offset, take: f.limit }),
      this.prisma.post.count({ where }),
    ]);
    return { rows: rows.map(post), total };
  }

  async authorPostsSince(authorIds: string[], since: Date, kinds: readonly string[]) {
    if (!authorIds.length) return [];
    const rows = await this.prisma.post.findMany({
      where: { authorId: { in: authorIds }, hiddenAt: null, kind: { in: [...kinds] }, createdAt: { gte: since } },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: 2000,
    });
    return rows.map(post);
  }

  async byIds(ids: string[]) {
    if (!ids.length) return [];
    return (await this.prisma.post.findMany({ where: { id: { in: ids } } })).map(post);
  }

  async react(postId: string, userId: string, type: ReactionType | null) {
    await this.prisma.$transaction(async (tx) => {
      if (type === null) {
        const r = await tx.postReaction.deleteMany({ where: { postId, userId } });
        if (r.count > 0) await tx.post.updateMany({ where: { id: postId, likeCount: { gt: 0 } }, data: { likeCount: { decrement: 1 } } });
        return;
      }
      const added = await tx.postReaction.createMany({ data: [{ postId, userId, type }], skipDuplicates: true });
      if (added.count > 0) await tx.post.update({ where: { id: postId }, data: { likeCount: { increment: 1 } } });
      else await tx.postReaction.update({ where: { postId_userId: { postId, userId } }, data: { type } });
    });
  }

  async reactionsOf(userId: string, postIds: string[]) {
    if (!postIds.length) return new Map<string, ReactionType>();
    const r = await this.prisma.postReaction.findMany({ where: { userId, postId: { in: postIds } }, select: { postId: true, type: true } });
    return new Map(r.map((x) => [x.postId, x.type as ReactionType]));
  }

  async reactionCounts(postIds: string[]) {
    const out = new Map<string, Partial<ReactionCounts>>();
    if (!postIds.length) return out;
    const rows = await this.prisma.postReaction.groupBy({ by: ["postId", "type"], where: { postId: { in: postIds } }, _count: { _all: true } });
    for (const r of rows) out.set(r.postId, { ...(out.get(r.postId) ?? {}), [r.type]: r._count._all });
    return out;
  }

  async images(postIds: string[]): Promise<ImageRow[]> {
    if (!postIds.length) return [];
    return this.prisma.postImage.findMany({
      where: { postId: { in: postIds } },
      orderBy: [{ postId: "asc" }, { position: "asc" }],
      select: { postId: true, position: true, path: true, contentType: true, bytes: true, width: true, height: true },
    });
  }

  async createUpload(u: Omit<UploadRow, "usedAt">): Promise<UploadRow> {
    const r = await this.prisma.postUpload.create({ data: u });
    return { id: r.id, userId: r.userId, path: r.path, contentType: r.contentType, bytes: r.bytes, width: r.width, height: r.height, createdAt: r.createdAt, usedAt: r.usedAt };
  }

  async uploads(userId: string, ids: string[]): Promise<UploadRow[]> {
    if (!ids.length) return [];
    const rows = await this.prisma.postUpload.findMany({ where: { userId, id: { in: ids } } });
    return rows.map((r) => ({ id: r.id, userId: r.userId, path: r.path, contentType: r.contentType, bytes: r.bytes, width: r.width, height: r.height, createdAt: r.createdAt, usedAt: r.usedAt }));
  }

  async recordViews(viewerId: string, postIds: string[], day: string, at: Date) {
    if (!postIds.length) return 0;
    return this.prisma.$transaction(async (tx) => {
      const seenBefore = new Set(
        (await tx.postView.findMany({ where: { viewerId, postId: { in: postIds } }, select: { postId: true }, distinct: ["postId"] })).map((v) => v.postId),
      );
      const r = await tx.postView.createMany({ data: postIds.map((postId) => ({ postId, viewerId, day, createdAt: at })), skipDuplicates: true });
      const firstTime = postIds.filter((id) => !seenBefore.has(id));
      if (firstTime.length) await tx.post.updateMany({ where: { id: { in: firstTime } }, data: { viewerCount: { increment: 1 } } });
      return r.count;
    });
  }

  async searchPosts(term: string, limit: number, since: Date) {
    const rows = await this.prisma.post.findMany({
      where: {
        hiddenAt: null,
        kind: { not: "repost" },
        createdAt: { gte: since },
        OR: [{ body: { contains: term, mode: "insensitive" } }, { trackCode: term.toLowerCase() }],
      },
      orderBy: [{ createdAt: "desc" }, { id: "desc" }],
      take: Math.min(limit, 50),
    });
    return rows.map(post);
  }

  async staleUploads(before: Date, limit: number): Promise<UploadRow[]> {
    const rows = await this.prisma.postUpload.findMany({ where: { usedAt: null, createdAt: { lt: before } }, orderBy: { createdAt: "asc" }, take: limit });
    return rows.map((r) => ({ id: r.id, userId: r.userId, path: r.path, contentType: r.contentType, bytes: r.bytes, width: r.width, height: r.height, createdAt: r.createdAt, usedAt: r.usedAt }));
  }

  async deleteUploads(ids: string[]) {
    if (ids.length) await this.prisma.postUpload.deleteMany({ where: { id: { in: ids }, usedAt: null } });
  }

  async forgetUser(userId: string, at: Date): Promise<string[]> {
    return this.prisma.$transaction(async (tx) => {
      const posts = (await tx.post.findMany({ where: { authorId: userId }, select: { id: true } })).map((p) => p.id);
      const images = posts.length ? await tx.postImage.findMany({ where: { postId: { in: posts } }, select: { path: true } }) : [];
      const uploads = await tx.postUpload.findMany({ where: { userId }, select: { path: true } });
      if (posts.length) await tx.postImage.deleteMany({ where: { postId: { in: posts } } });
      await tx.postUpload.deleteMany({ where: { userId } });
      await tx.post.updateMany({ where: { authorId: userId, hiddenAt: null }, data: { hiddenAt: at } });
      await tx.postComment.updateMany({ where: { authorId: userId, hiddenAt: null }, data: { hiddenAt: at } });
      const reacted = await tx.postReaction.findMany({ where: { userId }, select: { postId: true } });
      if (reacted.length) {
        await tx.postReaction.deleteMany({ where: { userId } });
        await tx.post.updateMany({ where: { id: { in: reacted.map((r) => r.postId) }, likeCount: { gt: 0 } }, data: { likeCount: { decrement: 1 } } });
      }
      await tx.postView.deleteMany({ where: { viewerId: userId } });
      await tx.postSave.deleteMany({ where: { userId } });
      return [...new Set([...images, ...uploads].map((i) => i.path))];
    });
  }

  private async toggle(model: "postLike" | "postSave", postId: string, userId: string, on: boolean) {
    return this.prisma.$transaction(async (tx) => {
      const table = tx[model] as unknown as {
        createMany(a: { data: { postId: string; userId: string }[]; skipDuplicates: boolean }): Promise<{ count: number }>;
        deleteMany(a: { where: { postId: string; userId: string } }): Promise<{ count: number }>;
      };
      const r = on
        ? await table.createMany({ data: [{ postId, userId }], skipDuplicates: true })
        : await table.deleteMany({ where: { postId, userId } });
      if (r.count > 0 && model === "postLike") {
        await tx.post.update({ where: { id: postId }, data: { likeCount: { increment: on ? 1 : -1 } } });
      }
      return r.count > 0;
    });
  }

  save(postId: string, userId: string) {
    return this.toggle("postSave", postId, userId, true);
  }
  unsave(postId: string, userId: string) {
    return this.toggle("postSave", postId, userId, false);
  }

  async savedBy(userId: string, postIds: string[]) {
    if (!postIds.length) return new Set<string>();
    const r = await this.prisma.postSave.findMany({ where: { userId, postId: { in: postIds } }, select: { postId: true } });
    return new Set(r.map((x) => x.postId));
  }

  async repostedBy(userId: string, postIds: string[]) {
    if (!postIds.length) return new Set<string>();
    const r = await this.prisma.post.findMany({
      where: { authorId: userId, kind: "repost", hiddenAt: null, repostOfId: { in: postIds } },
      select: { repostOfId: true },
    });
    return new Set(r.map((x) => x.repostOfId).filter((x): x is string => !!x));
  }

  async repostIdOf(userId: string, originalId: string): Promise<string | null> {
    const r = await this.prisma.post.findFirst({
      where: { authorId: userId, kind: "repost", hiddenAt: null, repostOfId: originalId },
      select: { id: true },
    });
    return r?.id ?? null;
  }

  async saved(userId: string, before: Cursor | null, limit: number) {
    const marks = await this.prisma.postSave.findMany({
      where: { userId, ...(before ? { createdAt: { lt: before.at } } : {}) },
      orderBy: { createdAt: "desc" },
      take: limit,
    });
    const rows = await this.byIds(marks.map((m) => m.postId));
    const byId = new Map(rows.map((r) => [r.id, r]));
    // The cursor follows when it was saved, so the page keeps the saved order.
    return marks
      .map((m) => byId.get(m.postId))
      .filter((r): r is PostRow => !!r && !r.hiddenAt)
      .map((r, i) => ({ ...r, createdAt: marks[i]?.createdAt ?? r.createdAt }));
  }

  async addComment(c: { postId: string; authorId: string; body: string; createdAt: Date; parentCommentId?: string | null; replyToUserId?: string | null }) {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.postComment.create({ data: c });
      await tx.post.update({ where: { id: c.postId }, data: { commentCount: { increment: 1 } } });
      if (c.parentCommentId) await tx.postComment.update({ where: { id: c.parentCommentId }, data: { replyCount: { increment: 1 } } });
      return row as CommentRow;
    });
  }

  async comments(postId: string, after: Cursor | null, limit: number) {
    // Comments read oldest first, like a conversation.
    return (await this.prisma.postComment.findMany({
      where: {
        postId,
        parentCommentId: null,
        hiddenAt: null,
        ...(after ? { OR: [{ createdAt: { gt: after.at } }, { createdAt: after.at, id: { gt: after.id } }] } : {}),
      },
      orderBy: [{ createdAt: "asc" }, { id: "asc" }],
      take: limit,
    })) as CommentRow[];
  }

  async replies(parentCommentId: string, after: Cursor | null, limit: number) {
    return (await this.prisma.postComment.findMany({
      where: {
        parentCommentId,
        hiddenAt: null,
        ...(after ? { OR: [{ createdAt: { gt: after.at } }, { createdAt: after.at, id: { gt: after.id } }] } : {}),
      },
      orderBy: [{ createdAt: "asc" }, { id: "asc" }],
      take: limit,
    })) as CommentRow[];
  }

  async comment(id: string) {
    return (await this.prisma.postComment.findUnique({ where: { id } })) as CommentRow | null;
  }

  async hideComment(id: string, at: Date) {
    await this.prisma.$transaction(async (tx) => {
      const c = await tx.postComment.update({ where: { id }, data: { hiddenAt: at } });
      let gone = 1;
      if (c.parentCommentId) {
        await tx.postComment.updateMany({ where: { id: c.parentCommentId, replyCount: { gt: 0 } }, data: { replyCount: { decrement: 1 } } });
      } else {
        // The thread goes with its top-level comment: its live replies leave the post's count too.
        const r = await tx.postComment.updateMany({ where: { parentCommentId: id, hiddenAt: null }, data: { hiddenAt: at } });
        gone += r.count;
      }
      const post = await tx.post.findUnique({ where: { id: c.postId }, select: { commentCount: true } });
      if (post) await tx.post.update({ where: { id: c.postId }, data: { commentCount: Math.max(0, post.commentCount - gone) } });
    });
  }

  async setCommentLike(commentId: string, userId: string, on: boolean) {
    return this.prisma.$transaction(async (tx) => {
      const r = on
        ? await tx.postCommentLike.createMany({ data: [{ commentId, userId }], skipDuplicates: true })
        : await tx.postCommentLike.deleteMany({ where: { commentId, userId } });
      if (r.count > 0) {
        if (on) await tx.postComment.update({ where: { id: commentId }, data: { likeCount: { increment: 1 } } });
        else await tx.postComment.updateMany({ where: { id: commentId, likeCount: { gt: 0 } }, data: { likeCount: { decrement: 1 } } });
      }
      return r.count > 0;
    });
  }

  async likedComments(userId: string, commentIds: string[]) {
    if (!commentIds.length) return new Set<string>();
    const rows = await this.prisma.postCommentLike.findMany({ where: { userId, commentId: { in: commentIds } }, select: { commentId: true } });
    return new Set(rows.map((r) => r.commentId));
  }

  async follow(followerId: string, followeeId: string) {
    const r = await this.prisma.follow.createMany({ data: [{ followerId, followeeId }], skipDuplicates: true });
    return r.count > 0;
  }

  async unfollow(followerId: string, followeeId: string) {
    const r = await this.prisma.follow.deleteMany({ where: { followerId, followeeId } });
    return r.count > 0;
  }

  async following(userId: string) {
    const r = await this.prisma.follow.findMany({ where: { followerId: userId }, select: { followeeId: true }, take: 2000 });
    return r.map((x) => x.followeeId);
  }

  async isFollowing(followerId: string, followeeId: string) {
    return (await this.prisma.follow.count({ where: { followerId, followeeId } })) > 0;
  }

  async followCounts(userId: string) {
    const [followers, following, posts] = await Promise.all([
      this.prisma.follow.count({ where: { followeeId: userId } }),
      this.prisma.follow.count({ where: { followerId: userId } }),
      this.prisma.post.count({ where: { authorId: userId, hiddenAt: null, kind: { not: "repost" } } }),
    ]);
    return { followers, following, posts };
  }

  async followingAmong(viewer: string, ids: string[]) {
    if (!ids.length) return new Set<string>();
    const r = await this.prisma.follow.findMany({ where: { followerId: viewer, followeeId: { in: ids } }, select: { followeeId: true } });
    return new Set(r.map((x) => x.followeeId));
  }

  async followPage(kind: "followers" | "following", userId: string, before: Cursor | null, limit: number) {
    const followers = kind === "followers";
    // Keyset on (createdAt, other person's id), newest first, so a page never repeats or skips someone.
    const keyset = before
      ? followers
        ? { OR: [{ createdAt: { lt: before.at } }, { createdAt: before.at, followerId: { lt: before.id } }] }
        : { OR: [{ createdAt: { lt: before.at } }, { createdAt: before.at, followeeId: { lt: before.id } }] }
      : {};
    const rows = await this.prisma.follow.findMany({
      where: { ...(followers ? { followeeId: userId } : { followerId: userId }), ...keyset },
      orderBy: followers ? [{ createdAt: "desc" }, { followerId: "desc" }] : [{ createdAt: "desc" }, { followeeId: "desc" }],
      take: limit,
    });
    return rows.map((r) => ({ otherId: followers ? r.followerId : r.followeeId, createdAt: r.createdAt }));
  }
}
