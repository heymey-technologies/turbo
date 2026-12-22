import type { CommentRow, FeedStore, ImageRow, ImageStorage, PostRow, ReactionType, UploadRow } from "../../src/modules/feed/index.js";

/** A whole in-memory FeedStore for release 2.1 feed tests (reactions, images, uploads, views, search). */
export class MemFeedStore implements FeedStore {
  posts: PostRow[] = [];
  reactions = new Map<string, ReactionType>(); // `${postId}|${userId}`
  imgs: ImageRow[] = [];
  ups: UploadRow[] = [];
  views = new Set<string>(); // `${postId}|${viewerId}|${day}`
  saves = new Set<string>();
  private seq = 0;

  add(p: Partial<PostRow> & { id: string; authorId: string }): PostRow {
    const row: PostRow = {
      trackCode: null, kind: "text", body: "hello", imageUrl: null, repostOfId: null, likeCount: 0, commentCount: 0,
      repostCount: 0, viewerCount: 0, hiddenAt: null, createdAt: new Date(Date.UTC(2026, 11, 1, 6, this.posts.length)), ...p,
    };
    this.posts.push(row);
    return row;
  }

  async create(p: Omit<PostRow, "id" | "likeCount" | "commentCount" | "repostCount" | "viewerCount" | "hiddenAt">, images: { uploadId: string; position: number; bytes: number; contentType: string }[] = []) {
    const row = this.add({ ...p, id: `post${++this.seq}` });
    for (const i of images) {
      const u = this.ups.find((x) => x.id === i.uploadId && !x.usedAt);
      if (!u) throw new Error("upload already used");
      u.usedAt = p.createdAt;
      this.imgs.push({ postId: row.id, position: i.position, path: u.path, contentType: i.contentType, bytes: i.bytes, width: u.width, height: u.height });
    }
    return row;
  }
  async get(id: string) { return this.posts.find((p) => p.id === id) ?? null; }
  async hide(id: string, at: Date) { const p = await this.get(id); if (p) p.hiddenAt = at; }
  async page(f: { authors: string[] | null; track?: string | null; limit: number }) {
    return this.posts
      .filter((p) => !p.hiddenAt && (!f.authors || f.authors.includes(p.authorId)) && (!f.track || p.trackCode === f.track))
      .reverse()
      .slice(0, f.limit);
  }
  async byIds(ids: string[]) { return this.posts.filter((p) => ids.includes(p.id)); }
  async authorPostsSince() { return []; }
  async deskSearch(f: Parameters<FeedStore["deskSearch"]>[0]) {
    const rows = this.posts
      .filter((p) => !p.hiddenAt && p.kind !== "repost" && (!f.kind || p.kind === f.kind) && (!f.track || p.trackCode === f.track))
      .filter((p) => !f.authorIds || f.authorIds.includes(p.authorId))
      .filter((p) => !f.q || p.body.toLowerCase().includes(f.q.toLowerCase()))
      .filter((p) => (!f.from || p.createdAt >= f.from) && (!f.to || p.createdAt <= f.to))
      .filter((p) => !f.include || f.include.includes(p.id))
      .filter((p) => !f.exclude || !f.exclude.includes(p.id))
      .reverse();
    return { rows: rows.slice(f.offset, f.offset + f.limit), total: rows.length };
  }
  async react(postId: string, userId: string, type: ReactionType | null) {
    const k = `${postId}|${userId}`;
    const p = (await this.get(postId))!;
    if (type === null) { if (this.reactions.delete(k)) p.likeCount--; return; }
    if (!this.reactions.has(k)) p.likeCount++;
    this.reactions.set(k, type);
  }
  async reactionsOf(userId: string, postIds: string[]) {
    const out = new Map<string, ReactionType>();
    for (const [k, t] of this.reactions) { const [pid, uid] = k.split("|"); if (uid === userId && postIds.includes(pid!)) out.set(pid!, t); }
    return out;
  }
  async reactionCounts(postIds: string[]) {
    const out = new Map<string, Partial<Record<ReactionType, number>>>();
    for (const [k, t] of this.reactions) {
      const pid = k.split("|")[0]!;
      if (!postIds.includes(pid)) continue;
      const c = out.get(pid) ?? {};
      c[t] = (c[t] ?? 0) + 1;
      out.set(pid, c);
    }
    return out;
  }
  async images(postIds: string[]) { return this.imgs.filter((i) => postIds.includes(i.postId)); }
  async createUpload(u: Omit<UploadRow, "usedAt">) { const r = { ...u, usedAt: null }; this.ups.push(r); return r; }
  async uploads(userId: string, ids: string[]) { return this.ups.filter((u) => u.userId === userId && ids.includes(u.id)); }
  async recordViews(viewerId: string, postIds: string[], day: string) {
    let n = 0;
    for (const id of postIds) {
      const ever = [...this.views].some((v) => v.startsWith(`${id}|${viewerId}|`));
      const k = `${id}|${viewerId}|${day}`;
      if (this.views.has(k)) continue;
      this.views.add(k);
      n++;
      if (!ever) (await this.get(id))!.viewerCount++;
    }
    return n;
  }
  searched: { term: string; limit: number }[] = [];
  async searchPosts(term: string, limit: number) {
    this.searched.push({ term, limit });
    return this.posts.filter((p) => !p.hiddenAt && p.kind !== "repost" && (p.body.toLowerCase().includes(term.toLowerCase()) || p.trackCode === term.toLowerCase())).reverse().slice(0, limit);
  }
  async staleUploads(before: Date, limit: number) { return this.ups.filter((u) => !u.usedAt && u.createdAt < before).slice(0, limit); }
  async deleteUploads(ids: string[]) { this.ups = this.ups.filter((u) => !ids.includes(u.id)); }
  async forgetUser(userId: string, at: Date) {
    const mine = this.posts.filter((p) => p.authorId === userId);
    const paths = [...this.imgs.filter((i) => mine.some((p) => p.id === i.postId)).map((i) => i.path), ...this.ups.filter((u) => u.userId === userId).map((u) => u.path)];
    for (const p of mine) p.hiddenAt ??= at;
    this.imgs = this.imgs.filter((i) => !mine.some((p) => p.id === i.postId));
    this.ups = this.ups.filter((u) => u.userId !== userId);
    return [...new Set(paths)];
  }
  async like() { return true; }
  async unlike() { return true; }
  async save(postId: string, userId: string) { this.saves.add(`${postId}|${userId}`); return true; }
  async unsave(postId: string, userId: string) { return this.saves.delete(`${postId}|${userId}`); }
  async savedBy(userId: string, ids: string[]) { return new Set(ids.filter((i) => this.saves.has(`${i}|${userId}`))); }
  async repostedBy() { return new Set<string>(); }
  async repostIdOf() { return null; }
  async edit(id: string, body: string, at: Date) { const p = this.posts.find((x) => x.id === id); if (p) Object.assign(p, { body, editedAt: at }); }
  async saved() { return []; }
  cmts: CommentRow[] = [];
  commentLikes = new Set<string>(); // `${commentId}|${userId}`
  private cseq = 0;
  async addComment(c: { postId: string; authorId: string; body: string; createdAt: Date; parentCommentId?: string | null; replyToUserId?: string | null }) {
    const row: CommentRow = { id: `c${++this.cseq}`, hiddenAt: null, parentCommentId: null, replyToUserId: null, likeCount: 0, replyCount: 0, ...c };
    this.cmts.push(row);
    const post = await this.get(c.postId);
    if (post) post.commentCount++;
    if (row.parentCommentId) { const p = this.cmts.find((x) => x.id === row.parentCommentId); if (p) p.replyCount++; }
    return row;
  }
  async comments(postId: string, _after: unknown, limit: number) { return this.cmts.filter((c) => c.postId === postId && !c.parentCommentId && !c.hiddenAt).slice(0, limit); }
  async replies(parentId: string, _after: unknown, limit: number) { return this.cmts.filter((c) => c.parentCommentId === parentId && !c.hiddenAt).slice(0, limit); }
  async comment(id: string) { return this.cmts.find((c) => c.id === id) ?? null; }
  async hideComment(id: string, at: Date) {
    const c = this.cmts.find((x) => x.id === id);
    if (!c) return;
    c.hiddenAt = at;
    let gone = 1;
    if (c.parentCommentId) { const p = this.cmts.find((x) => x.id === c.parentCommentId); if (p && p.replyCount > 0) p.replyCount--; }
    else for (const r of this.cmts) if (r.parentCommentId === id && !r.hiddenAt) { r.hiddenAt = at; gone++; }
    const post = await this.get(c.postId);
    if (post) post.commentCount = Math.max(0, post.commentCount - gone);
  }
  async setCommentLike(commentId: string, userId: string, on: boolean) {
    const k = `${commentId}|${userId}`;
    const c = this.cmts.find((x) => x.id === commentId);
    if (on) { if (this.commentLikes.has(k)) return false; this.commentLikes.add(k); if (c) c.likeCount++; return true; }
    if (!this.commentLikes.delete(k)) return false;
    if (c && c.likeCount > 0) c.likeCount--;
    return true;
  }
  async likedComments(userId: string, ids: string[]) { return new Set(ids.filter((i) => this.commentLikes.has(`${i}|${userId}`))); }
  follows: { followerId: string; followeeId: string; createdAt: Date }[] = [];
  private tick = 0;
  async follow(followerId: string, followeeId: string) {
    if (this.follows.some((f) => f.followerId === followerId && f.followeeId === followeeId)) return false;
    this.follows.push({ followerId, followeeId, createdAt: new Date(Date.UTC(2026, 11, 1, 7, 0, this.tick++)) });
    return true;
  }
  async unfollow(followerId: string, followeeId: string) {
    const n = this.follows.length;
    this.follows = this.follows.filter((f) => !(f.followerId === followerId && f.followeeId === followeeId));
    return this.follows.length < n;
  }
  async following(userId: string) { return this.follows.filter((f) => f.followerId === userId).map((f) => f.followeeId); }
  async isFollowing(followerId: string, followeeId: string) { return this.follows.some((f) => f.followerId === followerId && f.followeeId === followeeId); }
  async followingAmong(viewer: string, ids: string[]) { return new Set(ids.filter((i) => this.follows.some((f) => f.followerId === viewer && f.followeeId === i))); }
  async followCounts(userId: string) {
    return {
      followers: this.follows.filter((f) => f.followeeId === userId).length,
      following: this.follows.filter((f) => f.followerId === userId).length,
      posts: this.posts.filter((x) => x.authorId === userId && !x.hiddenAt).length,
    };
  }
  async followPage(kind: "followers" | "following", userId: string, before: { at: Date; id: string } | null, limit: number) {
    return this.follows
      .filter((f) => (kind === "followers" ? f.followeeId === userId : f.followerId === userId))
      .map((f) => ({ otherId: kind === "followers" ? f.followerId : f.followeeId, createdAt: f.createdAt }))
      .sort((x, y) => y.createdAt.getTime() - x.createdAt.getTime() || y.otherId.localeCompare(x.otherId))
      .filter((r) => !before || r.createdAt < before.at || (r.createdAt.getTime() === before.at.getTime() && r.otherId < before.id))
      .slice(0, limit);
  }
}

/** Fake Supabase Storage: objects are whatever the test says landed. */
export class MemImageStorage implements ImageStorage {
  objects = new Map<string, { bytes: number; contentType: string }>();
  removed: string[] = [];
  signedUploads: string[] = [];
  async signUpload(path: string) { this.signedUploads.push(path); return { url: `https://storage.test/upload/${path}?token=t`, expiresAt: new Date(Date.UTC(2026, 11, 1, 7)) }; }
  async stat(path: string) { return this.objects.get(path) ?? null; }
  async signRead(paths: string[]) { return new Map(paths.map((p) => [p, `https://storage.test/read/${p}?token=r`])); }
  async remove(paths: string[]) { this.removed.push(...paths); }
}
