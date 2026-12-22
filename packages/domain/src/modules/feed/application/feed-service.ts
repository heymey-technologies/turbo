import { DomainError } from "../../../shared/errors.js";
import type { SettingsPort } from "../../../shared/settings.js";

/**
 * The learners' feed (plan v2 §4 Today): For you and Mates. Real posts by real learners only, display names only.
 * Every post and comment passes the same safety rules as squad chat, and reports go to Desk Moderation.
 */
export type PostKind = "text" | "doubt" | "question" | "study_log" | "milestone" | "mock_score" | "repost";
export const USER_POST_KINDS = ["text", "doubt", "question"] as const;

export const REACTION_TYPES = ["like", "support", "love", "insightful", "funny", "sad"] as const;
export type ReactionType = (typeof REACTION_TYPES)[number];
export type ReactionCounts = Record<ReactionType, number>;

export const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;
export const IMAGE_MAX_BYTES = 5 * 1024 * 1024;
export const IMAGE_MAX_COUNT = 4;
/** An upload ticket must be claimed by a post within this long. */
const UPLOAD_CLAIM_WINDOW_MS = 60 * 60 * 1000;
/** Signed read links for post images. */
const IMAGE_READ_TTL_S = 60 * 60;

export interface ImageRow {
  postId: string;
  position: number;
  path: string;
  contentType: string;
  bytes: number;
  width: number;
  height: number;
}

export interface UploadRow {
  id: string;
  userId: string;
  path: string;
  contentType: string;
  bytes: number;
  width: number;
  height: number;
  createdAt: Date;
  usedAt: Date | null;
}

/**
 * Private object storage for post images (Supabase Storage, bucket post-images). Null in FeedDeps when the server has
 * no storage configured: image posting is then refused with IMAGE_UPLOADS_DISABLED and the app says so.
 */
export interface ImageStorage {
  /** A short-lived URL the app PUTs one object to, at exactly this path. */
  signUpload(path: string): Promise<{ url: string; expiresAt: Date }>;
  /** What actually landed at the path, or null when nothing did. */
  stat(path: string): Promise<{ bytes: number; contentType: string } | null>;
  /** Short-lived read links, by path. Paths that fail are left out. */
  signRead(paths: string[], ttlSeconds: number): Promise<Map<string, string>>;
  /** Deletes objects; missing ones are fine. */
  remove(paths: string[]): Promise<void>;
}

export interface PostRow {
  id: string;
  authorId: string;
  trackCode: string | null;
  kind: PostKind;
  body: string;
  imageUrl: string | null;
  repostOfId: string | null;
  likeCount: number;
  commentCount: number;
  repostCount: number;
  viewerCount: number;
  hiddenAt: Date | null;
  createdAt: Date;
  /** Set when the author changed the text after posting. */
  editedAt?: Date | null;
}

export interface BoostRow {
  id: string;
  postId: string;
  authorId: string;
  trackCode: string | null;
  sparks: number;
  startsAt: Date;
  endsAt: Date;
  refundedAt: Date | null;
}

export interface BoostStore {
  create(b: Omit<BoostRow, "id" | "refundedAt">): Promise<BoostRow>;
  /** Boosts of these posts that are running at `now`. */
  liveFor(postIds: string[], now: Date): Promise<BoostRow[]>;
  /** Post ids with a running boost for this exam track, newest boost first. */
  liveForTrack(track: string | null, now: Date, limit: number): Promise<string[]>;
  /** The latest boost of a post, running or not. */
  latestOf(postId: string): Promise<BoostRow | null>;
  /** True when this call set refundedAt (false when it was already set). */
  markRefunded(id: string, at: Date): Promise<boolean>;
}

export interface CommentRow {
  id: string;
  postId: string;
  authorId: string;
  body: string;
  hiddenAt: Date | null;
  createdAt: Date;
  /** The top-level comment this replies under; null on a top-level comment. */
  parentCommentId: string | null;
  /** Who this answers; null on a top-level comment. */
  replyToUserId: string | null;
  likeCount: number;
  /** Live replies, kept on the top-level comment. */
  replyCount: number;
}

export interface Cursor {
  at: Date;
  id: string;
}

export interface FeedStore {
  /** Creates the post; with images, also claims those uploads (marks them used) in the same transaction. */
  create(
    p: Omit<PostRow, "id" | "likeCount" | "commentCount" | "repostCount" | "viewerCount" | "hiddenAt">,
    images?: { uploadId: string; position: number; bytes: number; contentType: string }[],
  ): Promise<PostRow>;
  get(id: string): Promise<PostRow | null>;
  hide(id: string, at: Date): Promise<void>;
  /** Replace the text of a post and mark it edited. */
  edit(id: string, body: string, at: Date): Promise<void>;
  /** Visible posts, newest first, before the cursor. `authors` limits to those people; `track` puts nothing first, it filters. */
  page(f: { authors: string[] | null; track: string | null; before: Cursor | null; limit: number }): Promise<PostRow[]>;
  byIds(ids: string[]): Promise<PostRow[]>;
  /** Not hidden posts of these kinds by these authors created at or after `since`, newest first. */
  authorPostsSince(authorIds: string[], since: Date, kinds: readonly string[]): Promise<PostRow[]>;
  /** Set, change or (null) remove my reaction. Keeps Post.likeCount equal to the number of reactions. */
  react(postId: string, userId: string, type: ReactionType | null): Promise<void>;
  reactionsOf(userId: string, postIds: string[]): Promise<Map<string, ReactionType>>;
  reactionCounts(postIds: string[]): Promise<Map<string, Partial<ReactionCounts>>>;
  images(postIds: string[]): Promise<ImageRow[]>;
  createUpload(u: Omit<UploadRow, "usedAt">): Promise<UploadRow>;
  uploads(userId: string, ids: string[]): Promise<UploadRow[]>;
  /** One row per (post, viewer, IST day); bumps viewerCount the first time a viewer ever sees a post. Returns new rows. */
  recordViews(viewerId: string, postIds: string[], day: string, at: Date): Promise<number>;
  /** Visible, non-repost posts since a date whose body contains the term (any case) or whose track is the term. Newest first. */
  searchPosts(term: string, limit: number, since: Date): Promise<PostRow[]>;
  /** Desk filters: not deleted, non-repost posts, newest first, with the total before paging. */
  deskSearch(f: {
    from?: Date | undefined;
    to?: Date | undefined;
    kind?: string | undefined;
    track?: string | undefined;
    authorIds?: string[] | null;
    q?: string | undefined;
    include?: string[] | null;
    exclude?: string[] | null;
    offset: number;
    limit: number;
  }): Promise<{ rows: PostRow[]; total: number }>;
  /** Uploads never claimed by a post and created before `before`, oldest first. */
  staleUploads(before: Date, limit: number): Promise<UploadRow[]>;
  deleteUploads(ids: string[]): Promise<void>;
  /**
   * Account erasure: hides the person's posts and comments, removes their reactions and views (fixing counts), and
   * deletes their image and upload rows. Returns the storage paths to delete.
   */
  forgetUser(userId: string, at: Date): Promise<string[]>;
  save(postId: string, userId: string): Promise<boolean>;
  unsave(postId: string, userId: string): Promise<boolean>;
  savedBy(userId: string, postIds: string[]): Promise<Set<string>>;
  repostedBy(userId: string, postIds: string[]): Promise<Set<string>>;
  /** The id of this person's live repost of [originalId], if any. */
  repostIdOf(userId: string, originalId: string): Promise<string | null>;
  saved(userId: string, before: Cursor | null, limit: number): Promise<PostRow[]>;
  /** A reply carries the top-level comment it sits under and who it answers; the store raises that comment's replyCount. */
  addComment(c: { postId: string; authorId: string; body: string; createdAt: Date; parentCommentId?: string | null; replyToUserId?: string | null }): Promise<CommentRow>;
  /** Top-level comments only, oldest first. */
  comments(postId: string, after: Cursor | null, limit: number): Promise<CommentRow[]>;
  /** Replies under one top-level comment, oldest first. */
  replies(parentCommentId: string, after: Cursor | null, limit: number): Promise<CommentRow[]>;
  comment(id: string): Promise<CommentRow | null>;
  /** Hides a comment. A reply lowers its parent's replyCount; a top-level comment lowers the post's count by itself plus its live replies. */
  hideComment(id: string, at: Date): Promise<void>;
  /** True when the like was new (or the unlike removed one). Keeps likeCount in step. */
  setCommentLike(commentId: string, userId: string, on: boolean): Promise<boolean>;
  likedComments(userId: string, commentIds: string[]): Promise<Set<string>>;
  follow(followerId: string, followeeId: string): Promise<boolean>;
  unfollow(followerId: string, followeeId: string): Promise<boolean>;
  following(userId: string): Promise<string[]>;
  isFollowing(followerId: string, followeeId: string): Promise<boolean>;
  followCounts(userId: string): Promise<{ followers: number; following: number; posts: number }>;
  /** Which of these people does the viewer follow? */
  followingAmong(viewer: string, ids: string[]): Promise<Set<string>>;
  /** Followers (people who follow userId) or following (people userId follows), newest follow first. otherId is the other person. */
  followPage(kind: "followers" | "following", userId: string, before: Cursor | null, limit: number): Promise<{ otherId: string; createdAt: Date }[]>;
}

/** Account privacy and bio (r29). A person with no row is public, has no bio and takes messages only from people they follow back. */
export interface SocialSettings {
  bio: string;
  isPrivate: boolean;
  allowDmFromAnyone: boolean;
}

export const SOCIAL_DEFAULTS: SocialSettings = { bio: "", isPrivate: false, allowDmFromAnyone: false };
export const BIO_MAX = 160;

export interface SocialStore {
  /** Settings of these people; people without a row are left out (use SOCIAL_DEFAULTS). */
  settingsOf(ids: string[]): Promise<Map<string, SocialSettings>>;
  save(userId: string, patch: Partial<SocialSettings>, at: Date): Promise<SocialSettings>;
  /** True when the request is new. */
  addRequest(requesterId: string, targetId: string): Promise<boolean>;
  removeRequest(requesterId: string, targetId: string): Promise<boolean>;
  /** Which of these people have a pending request from the requester? */
  requestedAmong(requesterId: string, ids: string[]): Promise<Set<string>>;
  /** Pending requests to targetId, newest first. otherId is the requester. */
  requestPage(targetId: string, before: Cursor | null, limit: number): Promise<{ otherId: string; createdAt: Date }[]>;
  requestCount(targetId: string): Promise<number>;
  /** Account erasure: settings, requests sent and received. */
  forgetUser(userId: string): Promise<void>;
}

export type FollowState = "none" | "following" | "requested";

export interface Person {
  id: string;
  displayName: string;
  avatarId: number | null;
  avatarKey?: string | null;
}

export interface FeedDeps {
  store: FeedStore;
  /** R31: post impressions are a Pro perk for the author. Absent = everyone sees them. */
  entitlements?: { isPro(userId: string): Promise<boolean> };
  people: {
    people(ids: string[]): Promise<Map<string, Person>>;
    search(q: string, limit: number): Promise<Person[]>;
    /** Real accounts for @handles (a nickname with spaces written as underscores), keyed by lower-case handle. A handle that matches nobody, or more than one person, is left out. */
    byHandles?(handles: string[]): Promise<Map<string, Person>>;
    trackOf(userId: string): Promise<string | null>;
    /** True for an approved under-18 account. Such people are never followable or listed (CLAUDE.md rule 3). */
    isMinor?(userId: string): Promise<boolean>;
    /** Real, adult, undeleted accounts (same exam first), never anyone in `excluding`. Used for "Suggested accounts". */
    suggest?(viewerId: string, trackCode: string | null, excluding: string[], limit: number): Promise<Person[]>;
  };
  /** Privacy, bio and follow requests (r29). Without it every account is public and a follow is always immediate. */
  social?: SocialStore;
  /** Side effects other modules care about. They must not throw; a failure here never fails the learner's action. */
  hooks?: {
    onFollowed?(followerId: string, followeeId: string): Promise<void>;
    onFollowRequested?(requesterId: string, targetId: string): Promise<void>;
    onFollowAccepted?(ownerId: string, requesterId: string): Promise<void>;
    onPosted?(userId: string): Promise<void>;
    /** Someone reacted to, commented on or reposted a post of someone else. `ref` makes the notice idempotent. */
    onPostActivity?(a: { kind: "reaction" | "comment" | "repost"; actorId: string; ownerId: string; postId: string; ref: string }): Promise<void>;
    /** Someone answered a comment of mine (`reply`) or @mentioned me in a comment (`mention`). One call per person per comment. */
    onCommentActivity?(a: { kind: "reply" | "mention"; actorId: string; recipientId: string; postId: string; commentId: string; snippet: string }): Promise<void>;
  };
  moderation: {
    activeRestrictions(userId: string): Promise<{ kind: string }[]>;
    actionedTargets(kind: string, ids: string[]): Promise<Set<string>>;
    targetsWithStatus(kind: string, status: "waiting" | "actioned"): Promise<string[]>;
    fileReport(input: {
      targetKind: string;
      targetId: string;
      targetUserId: string | null;
      snapshot: string;
      context: unknown;
      squadName: string | null;
      reporterId: string | null;
      reason: string;
      note: string | null;
      autoFlagged: boolean;
    }): Promise<{ caseId: string; isNew: boolean }>;
  };
  now: () => Date;
  settings: SettingsPort;
  /** Current Sparks balance of a learner, for the Boost offer. */
  sparksBalance?: (userId: string) => Promise<number>;
  /** Paid boosts (r30). Without it, or with boost.enabled off, Boost does not exist. */
  boosts?: BoostStore;
  /** The Sparks wallet, as far as boosts need it. Sparks are only bought; this only spends and refunds a spend. */
  sparks?: {
    spend(userId: string, amount: number, reference: string, key: string): Promise<boolean>;
    refundSpend(userId: string, amount: number, reference: string, key: string): Promise<boolean>;
  };
  images: ImageStorage | null;
  /** New ids for uploads (uuid v7 in production). */
  newId: () => string;
}

const MAX_POST = 1500;
const MAX_COMMENT = 600;

/** What blocks a post or comment, or null. Same spirit as squad chat: no phone numbers, emails or off-app handles. */
export function textProblem(body: string, max: number): string | null {
  const b = body.trim();
  if (b.length === 0) return "Write something first.";
  if (b.length > max) return `Keep it under ${max} characters.`;
  const digits = b.replace(/[\s\-().+]/g, "");
  if (/\d{10,}/.test(digits) || /(\+?91)?[6-9]\d{9}/.test(digits)) return "Phone numbers are not allowed.";
  if (/[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}/i.test(b)) return "Email addresses are not allowed.";
  if (/\b(telegram|whatsapp)\b/i.test(b) || /(t\.me|wa\.me|chat\.whatsapp)/i.test(b)) {
    return "Please keep conversations inside HeyMey.";
  }
  return null;
}

async function assertCanPost(d: FeedDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend" || l.kind === "mute")) throw new DomainError("FEED_RESTRICTED");
}

/** A suspended account cannot act on others (likes, follows): those reach other people as notifications and counts. */
async function assertNotSuspended(d: FeedDeps, userId: string) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend")) throw new DomainError("FEED_RESTRICTED");
}

function check(body: string, max: number) {
  const problem = textProblem(body, max);
  if (problem) throw new DomainError("VALIDATION_FAILED", { field: "body", reason: problem });
}

export function encodeCursor(c: Cursor): string {
  return Buffer.from(`${c.at.toISOString()}|${c.id}`).toString("base64url");
}

export function decodeCursor(s: string | null | undefined): Cursor | null {
  if (!s) return null;
  const [at, id] = Buffer.from(s, "base64url").toString("utf8").split("|");
  const date = new Date(at ?? "");
  if (!id || Number.isNaN(date.getTime())) throw new DomainError("VALIDATION_FAILED", { field: "cursor" });
  return { at: date, id };
}

/** Posts as the app shows them: author, counts, my like/save/repost, and the original for a repost. */
async function present(d: FeedDeps, viewer: string, rows: PostRow[]) {
  const originals = await d.store.byIds([...new Set(rows.map((r) => r.repostOfId).filter((x): x is string => !!x))]);
  const all = [...rows, ...originals];
  const ids = all.map((r) => r.id);
  const canSeeImpressions = !d.entitlements || !all.some((r) => r.authorId === viewer) || (await d.entitlements.isPro(viewer));
  const [people, mine, counts, imageRows, saved, reposted, actioned] = await Promise.all([
    d.people.people([...new Set(all.map((r) => r.authorId))]),
    d.store.reactionsOf(viewer, ids),
    d.store.reactionCounts(ids),
    d.store.images(ids),
    d.store.savedBy(viewer, ids),
    d.store.repostedBy(viewer, ids),
    d.moderation.actionedTargets("post", ids),
  ]);
  const hidden = await hiddenAuthors(d, viewer, all.map((r) => r.authorId));
  const boosted = new Set((await liveBoosts(d, ids)).map((b) => b.postId));
  const urls = d.images && imageRows.length ? await d.images.signRead(imageRows.map((i) => i.path), IMAGE_READ_TTL_S) : new Map<string, string>();
  const imagesOf = new Map<string, { url: string; width: number; height: number }[]>();
  for (const i of [...imageRows].sort((a, b) => a.position - b.position)) {
    const url = urls.get(i.path);
    if (!url) continue;
    imagesOf.set(i.postId, [...(imagesOf.get(i.postId) ?? []), { url, width: i.width, height: i.height }]);
  }
  const one = (r: PostRow) => {
    const a = people.get(r.authorId);
    const c = counts.get(r.id) ?? {};
    return {
      id: r.id,
      kind: r.kind,
      body: r.body,
      imageUrl: r.imageUrl,
      images: imagesOf.get(r.id) ?? [],
      trackCode: r.trackCode,
      author: { id: r.authorId, displayName: a?.displayName ?? "Learner", avatarId: a?.avatarId ?? null, avatarKey: a?.avatarKey ?? null},
      likeCount: r.likeCount,
      reactions: Object.fromEntries(REACTION_TYPES.map((t) => [t, c[t] ?? 0])) as ReactionCounts,
      myReaction: mine.get(r.id) ?? null,
      // Impressions are private to the author (release 2.1): nobody else ever gets the number.
      impressions: r.authorId === viewer && canSeeImpressions ? r.viewerCount : null,
      commentCount: r.commentCount,
      repostCount: r.repostCount,
      likedByMe: mine.has(r.id),
      savedByMe: saved.has(r.id),
      repostedByMe: reposted.has(r.id),
      isMine: r.authorId === viewer,
      createdAt: r.createdAt.toISOString(),
      editedAt: r.editedAt ? r.editedAt.toISOString() : null,
      boosted: boosted.has(r.id),
    };
  };
  const byId = new Map(originals.map((o) => [o.id, o]));
  return rows
    .filter((r) => !actioned.has(r.id) && people.has(r.authorId) && !hidden.has(r.authorId))
    .map((r) => {
      const orig = r.repostOfId ? byId.get(r.repostOfId) : undefined;
      return { ...one(r), repostOf: orig && !orig.hiddenAt && !actioned.has(orig.id) && !hidden.has(orig.authorId) ? one(orig) : null };
    })
    .filter((p) => p.kind !== "repost" || p.repostOf !== null);
}

export async function feed(d: FeedDeps, viewer: string, q: { tab: "for_you" | "mates"; cursor?: string | null; limit: number }) {
  const before = decodeCursor(q.cursor);
  let rows: PostRow[];
  if (q.tab === "mates") {
    const following = await d.store.following(viewer);
    rows = await d.store.page({ authors: [viewer, ...following], track: null, before, limit: q.limit + 1 });
  } else {
    // For you: newest posts from learners on my exam track; everyone's posts only when I have no track yet. An empty
    // track stays empty: another exam's posts never fill it (CLAUDE.md 10a.1).
    const track = await d.people.trackOf(viewer);
    rows = await d.store.page({ authors: null, track, before, limit: q.limit + 1 });
    // A running boost lifts its post to the top of the first page for learners of the same exam, a few at most. It
    // never changes who may see a post, and a post moderation removed is dropped by present() like any other.
    if (!before && (await boostOn(d))) {
      const slots = await d.settings.int("boost.max_live_slots", 2);
      const ids = (await d.boosts?.liveForTrack(track, d.now(), Math.max(0, Math.min(slots, 5)))) ?? [];
      const lifted = (await d.store.byIds(ids)).filter((p) => !p.hiddenAt && !p.repostOfId);
      const liftedIds = new Set(lifted.map((p) => p.id));
      rows = [...lifted, ...rows.filter((r) => !liftedIds.has(r.id))];
    }
  }
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  return {
    items: await present(d, viewer, page),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
    imageUploads: d.images !== null,
  };
}

const EXT: Record<string, string> = { "image/jpeg": "jpg", "image/png": "png", "image/webp": "webp" };

/**
 * A signed URL for one image upload. The server picks the object path (the user's folder and a fresh id), so a
 * client can never write over someone else's file. The app strips EXIF and resizes before it uploads.
 */
async function boostOn(d: FeedDeps): Promise<boolean> {
  return !!d.boosts && !!d.sparks && (await d.settings.int("boost.enabled", 0)) === 1;
}

async function liveBoosts(d: FeedDeps, ids: string[]): Promise<BoostRow[]> {
  if (!d.boosts || !ids.length || (await d.settings.int("boost.enabled", 0)) !== 1) return [];
  return d.boosts.liveFor(ids, d.now());
}

/** What the app needs to decide whether to show Boost: on or off, the price, how long it runs and the balance. */
export async function boostOffer(d: FeedDeps, userId: string) {
  const enabled = await boostOn(d);
  const costSparks = await d.settings.int("boost.cost_sparks", 50);
  const hours = Math.max(1, Math.min(await d.settings.int("boost.hours", 24), 72));
  return { enabled, costSparks, hours, balance: enabled && d.sparksBalance ? await d.sparksBalance(userId) : 0 };
}

/**
 * Spend Sparks to boost one of my own posts. Sparks are only bought, so this is a spend and creates nothing worth
 * money: no cash-out, no transfer. Idempotent per `key`; a second boost while one is running is refused.
 */
export async function boostPost(d: FeedDeps, userId: string, postId: string, key: string) {
  if (!(await boostOn(d)) || !d.boosts || !d.sparks) throw new DomainError("BOOST_OFF");
  const p = await visible(d, postId, userId);
  if (p.authorId !== userId || p.repostOfId || p.kind === "repost") throw new DomainError("BOOST_NOT_ALLOWED");
  await assertCanPost(d, userId);
  const now = d.now();
  if ((await d.boosts.liveFor([postId], now)).length) throw new DomainError("BOOST_ALREADY_LIVE");
  const cost = await d.settings.int("boost.cost_sparks", 50);
  const hours = Math.max(1, Math.min(await d.settings.int("boost.hours", 24), 72));
  await d.sparks.spend(userId, cost, `boost:${postId}`, `boost:${postId}:${key}`);
  await d.boosts.create({ postId, authorId: userId, trackCode: p.trackCode, sparks: cost, startsAt: now, endsAt: new Date(now.getTime() + hours * 3_600_000) });
  return getPost(d, userId, postId);
}

/**
 * Moderation removed a boosted post: give the Sparks back, once. Runs whenever the author looks at their boost, so it
 * needs no moderation hook. Deleting your own post does not refund.
 */
export async function boostStatus(d: FeedDeps, userId: string, postId: string) {
  const p = await d.store.get(postId);
  if (!p || p.authorId !== userId || !d.boosts) throw new DomainError("POST_NOT_FOUND");
  const b = await d.boosts.latestOf(postId);
  if (!b) return { live: false, endsAt: null, refunded: false };
  const removed = (await d.moderation.actionedTargets("post", [postId])).has(postId);
  if (removed && !b.refundedAt && d.sparks && (await d.boosts.markRefunded(b.id, d.now()))) {
    await d.sparks.refundSpend(userId, b.sparks, `boost:${postId}`, `boost:${b.id}`);
    return { live: false, endsAt: b.endsAt.toISOString(), refunded: true };
  }
  return { live: !removed && b.endsAt > d.now() && !b.refundedAt, endsAt: b.endsAt.toISOString(), refunded: !!b.refundedAt };
}

/** The author changes the words of a post. It keeps its place and gets an "edited" mark; the usual rules apply again. */
export async function editPost(d: FeedDeps, userId: string, postId: string, body: string) {
  const p = await d.store.get(postId);
  if (!p || p.hiddenAt || p.authorId !== userId) throw new DomainError("POST_NOT_FOUND");
  if (!(USER_POST_KINDS as readonly string[]).includes(p.kind)) throw new DomainError("POST_NOT_EDITABLE");
  const images = (await d.store.images([postId])).length;
  if (body.trim().length > 0 || images === 0) check(body, await d.settings.int("feed.post_max_length", MAX_POST));
  await assertCanPost(d, userId);
  await d.store.edit(postId, body.trim(), d.now());
  return getPost(d, userId, postId);
}

export async function requestUpload(
  d: FeedDeps,
  userId: string,
  input: { contentType: string; bytes: number; width: number; height: number },
) {
  if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
  if (!(IMAGE_TYPES as readonly string[]).includes(input.contentType)) throw new DomainError("VALIDATION_FAILED", { field: "contentType" });
  if (!Number.isInteger(input.bytes) || input.bytes < 1 || input.bytes > IMAGE_MAX_BYTES) throw new DomainError("VALIDATION_FAILED", { field: "bytes" });
  for (const f of ["width", "height"] as const) {
    if (!Number.isInteger(input[f]) || input[f] < 1 || input[f] > 8000) throw new DomainError("VALIDATION_FAILED", { field: f });
  }
  await assertCanPost(d, userId);
  const id = d.newId();
  const path = `${userId}/${id}.${EXT[input.contentType]}`;
  const signed = await d.images.signUpload(path);
  await d.store.createUpload({ id, userId, path, contentType: input.contentType, bytes: input.bytes, width: input.width, height: input.height, createdAt: d.now() });
  return { uploadId: id, uploadUrl: signed.url, expiresAt: signed.expiresAt.toISOString() };
}

/** Checks each upload is mine, unused and recent, and that what landed in storage is an allowed type and size. */
async function claimImages(d: FeedDeps, userId: string, imageIds: readonly string[]) {
  if (!imageIds.length) return [];
  if (!d.images) throw new DomainError("IMAGE_UPLOADS_DISABLED");
  const ids = [...new Set(imageIds)];
  if (ids.length !== imageIds.length || ids.length > IMAGE_MAX_COUNT) throw new DomainError("VALIDATION_FAILED", { field: "imageIds" });
  const rows = new Map((await d.store.uploads(userId, ids)).map((u) => [u.id, u]));
  const now = d.now().getTime();
  const out: { uploadId: string; position: number; bytes: number; contentType: string }[] = [];
  for (const [position, id] of ids.entries()) {
    const u = rows.get(id);
    if (!u || u.userId !== userId || u.usedAt || now - u.createdAt.getTime() > UPLOAD_CLAIM_WINDOW_MS) {
      throw new DomainError("IMAGE_UPLOAD_INVALID", { field: "imageIds", index: position });
    }
    const st = await d.images.stat(u.path);
    if (
      !st ||
      st.bytes < 1 ||
      st.bytes > IMAGE_MAX_BYTES ||
      !(IMAGE_TYPES as readonly string[]).includes(st.contentType) ||
      st.contentType !== u.contentType
    ) {
      throw new DomainError("IMAGE_UPLOAD_INVALID", { field: "imageIds", index: position });
    }
    out.push({ uploadId: id, position, bytes: st.bytes, contentType: st.contentType });
  }
  return out;
}

export async function createPost(
  d: FeedDeps,
  userId: string,
  input: { kind: string; body: string; imageIds?: readonly string[] | undefined },
) {
  if (!(USER_POST_KINDS as readonly string[]).includes(input.kind)) throw new DomainError("VALIDATION_FAILED", { field: "kind" });
  const imageIds = input.imageIds ?? [];
  // A photo post may go without a caption; a caption, when written, follows the usual rules.
  if (input.body.trim().length > 0 || imageIds.length === 0) check(input.body, await d.settings.int("feed.post_max_length", MAX_POST));
  await assertCanPost(d, userId);
  const images = await claimImages(d, userId, imageIds);
  const row = await d.store.create(
    {
      authorId: userId,
      trackCode: await d.people.trackOf(userId),
      kind: input.kind as PostKind,
      body: input.body.trim(),
      imageUrl: null,
      repostOfId: null,
      createdAt: d.now(),
    },
    images,
  );
  await notify(() => d.hooks?.onPosted?.(userId));
  return (await present(d, userId, [row]))[0];
}

/**
 * A post written by the system from a real event (lamp lit, mock submitted, study session). Opt-in by the user from
 * the result screen: nothing is posted on anyone's behalf without a tap.
 */
export async function shareActivity(
  d: FeedDeps,
  userId: string,
  input: { kind: "study_log" | "milestone" | "mock_score"; body: string },
  max = 280,
) {
  check(input.body, max);
  await assertCanPost(d, userId);
  const row = await d.store.create({
    authorId: userId,
    trackCode: await d.people.trackOf(userId),
    kind: input.kind,
    body: input.body.trim(),
    imageUrl: null,
    repostOfId: null,
    createdAt: d.now(),
  });
  await notify(() => d.hooks?.onPosted?.(userId));
  return (await present(d, userId, [row]))[0];
}

/** What a moderator reads for a post: the caption plus the stored image paths (the case keeps them after a hide). */
async function postSnapshot(d: FeedDeps, p: PostRow): Promise<string> {
  const imgs = await d.store.images([p.id]);
  if (!imgs.length) return p.body;
  const list = [...imgs].sort((a, b) => a.position - b.position).map((i) => `post-images/${i.path}`).join(", ");
  return `${p.body || "(photo post, no caption)"}\n[${imgs.length} image${imgs.length === 1 ? "" : "s"}: ${list}]`;
}

/**
 * The post, or POST_NOT_FOUND when it is hidden, actioned, or (with a viewer) belongs to a private account the viewer
 * has not been accepted by. A private account's posts do not exist for anyone else.
 */
async function visible(d: FeedDeps, postId: string, viewer?: string) {
  const p = await d.store.get(postId);
  if (!p || p.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  if ((await d.moderation.actionedTargets("post", [p.id])).has(p.id)) throw new DomainError("POST_NOT_FOUND");
  if (viewer && (await hiddenAuthors(d, viewer, [p.authorId])).has(p.authorId)) throw new DomainError("POST_NOT_FOUND");
  return p;
}

/** Of these authors, the private ones the viewer may not see (not the viewer, not accepted followers). */
async function hiddenAuthors(d: FeedDeps, viewer: string, authorIds: string[]): Promise<Set<string>> {
  const out = new Set<string>();
  if (!d.social) return out;
  const others = [...new Set(authorIds)].filter((a) => a !== viewer);
  if (!others.length) return out;
  const settings = await d.social.settingsOf(others);
  const privates = others.filter((a) => settings.get(a)?.isPrivate);
  if (!privates.length) return out;
  const following = await d.store.followingAmong(viewer, privates);
  for (const a of privates) if (!following.has(a)) out.add(a);
  return out;
}

export async function getPost(d: FeedDeps, viewer: string, postId: string) {
  const p = await visible(d, postId);
  return (await present(d, viewer, [p]))[0] ?? (() => { throw new DomainError("POST_NOT_FOUND"); })();
}

export async function deletePost(d: FeedDeps, userId: string, postId: string) {
  const p = await d.store.get(postId);
  if (!p || p.hiddenAt || p.authorId !== userId) throw new DomainError("POST_NOT_FOUND");
  await d.store.hide(postId, d.now());
  return { deleted: true };
}

/** The older like toggle: on sets a "like" reaction, off removes whatever reaction I had. */
export async function setLike(d: FeedDeps, userId: string, postId: string, on: boolean) {
  return setReaction(d, userId, postId, on ? "like" : null);
}

export async function setReaction(d: FeedDeps, userId: string, postId: string, type: ReactionType | null) {
  if (type !== null && !(REACTION_TYPES as readonly string[]).includes(type)) throw new DomainError("VALIDATION_FAILED", { field: "type" });
  const target = await visible(d, postId, userId);
  if (type) await assertNotSuspended(d, userId);
  await d.store.react(postId, userId, type);
  if (type && target.authorId !== userId) await notify(() => d.hooks?.onPostActivity?.({ kind: "reaction", actorId: userId, ownerId: target.authorId, postId, ref: userId }));
  return getPost(d, userId, postId);
}

/** IST calendar day, yyyy-mm-dd (blueprint §37: days are Asia/Kolkata). */
export function istDay(at: Date): string {
  return new Date(at.getTime() + 330 * 60_000).toISOString().slice(0, 10);
}

/**
 * Posts that stayed on the viewer's screen for a second. Own posts, hidden posts and unknown ids are skipped.
 * Counted once per viewer per IST day; the post's number is unique viewers, shown only to its author.
 */
export async function recordViews(d: FeedDeps, viewerId: string, postIds: readonly string[]) {
  const ids = [...new Set(postIds)].slice(0, 30);
  if (!ids.length) return { recorded: 0 };
  const rows = await d.store.byIds(ids);
  const countable = rows.filter((r) => !r.hiddenAt && r.authorId !== viewerId).map((r) => r.id);
  if (!countable.length) return { recorded: 0 };
  const now = d.now();
  return { recorded: await d.store.recordViews(viewerId, countable, istDay(now), now) };
}

export async function setSave(d: FeedDeps, userId: string, postId: string, on: boolean) {
  await visible(d, postId, userId);
  if (on) await d.store.save(postId, userId);
  else await d.store.unsave(postId, userId);
  return getPost(d, userId, postId);
}

/** Reposting a repost shares the original. One repost per person per post. */
export async function repost(d: FeedDeps, userId: string, postId: string) {
  const target = await visible(d, postId, userId);
  const originalId = target.repostOfId ?? target.id;
  const original = await visible(d, originalId, userId);
  if ((await d.store.repostedBy(userId, [original.id])).has(original.id)) return getPost(d, userId, original.id);
  await assertCanPost(d, userId);
  const row = await d.store.create({
    authorId: userId,
    trackCode: await d.people.trackOf(userId),
    kind: "repost",
    body: "",
    imageUrl: null,
    repostOfId: original.id,
    createdAt: d.now(),
  });
  if (original.authorId !== userId) await notify(() => d.hooks?.onPostActivity?.({ kind: "repost", actorId: userId, ownerId: original.authorId, postId: original.id, ref: userId }));
  return (await present(d, userId, [row]))[0];
}

/** Taking a repost back: the repost is hidden (its count on the original goes down) and the original is returned. */
export async function unrepost(d: FeedDeps, userId: string, postId: string) {
  const target = await visible(d, postId, userId);
  const originalId = target.repostOfId ?? target.id;
  const repostId = await d.store.repostIdOf(userId, originalId);
  if (repostId) await d.store.hide(repostId, d.now());
  return getPost(d, userId, originalId);
}

export async function saved(d: FeedDeps, userId: string, q: { cursor?: string | null; limit: number }) {
  const rows = await d.store.saved(userId, decodeCursor(q.cursor), q.limit + 1);
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  return { items: await present(d, userId, page), nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null };
}

/** A viewer's view of comments: replies carry who they answer; the Author badge and delete right are worked out here. */
async function presentComments(d: FeedDeps, viewer: string, post: PostRow, rows: CommentRow[]) {
  const ids = rows.map((c) => c.id);
  const peopleIds = [...new Set(rows.flatMap((c) => (c.replyToUserId ? [c.authorId, c.replyToUserId] : [c.authorId])))];
  const [people, actioned, liked] = await Promise.all([
    d.people.people(peopleIds),
    d.moderation.actionedTargets("post_comment", ids),
    d.store.likedComments(viewer, ids),
  ]);
  return rows
    .filter((c) => !c.hiddenAt && !actioned.has(c.id) && people.has(c.authorId))
    .map((c) => {
      const a = people.get(c.authorId);
      const to = c.replyToUserId ? people.get(c.replyToUserId) : undefined;
      return {
        id: c.id,
        body: c.body,
        author: { id: c.authorId, displayName: a?.displayName ?? "Learner", avatarId: a?.avatarId ?? null, avatarKey: a?.avatarKey ?? null },
        isMine: c.authorId === viewer,
        createdAt: c.createdAt.toISOString(),
        parentCommentId: c.parentCommentId,
        replyTo: c.replyToUserId ? { id: c.replyToUserId, displayName: to?.displayName ?? "Learner" } : null,
        replyCount: c.parentCommentId ? 0 : Math.max(0, c.replyCount),
        likeCount: Math.max(0, c.likeCount),
        likedByMe: liked.has(c.id),
        isPostAuthor: c.authorId === post.authorId,
        canDelete: c.authorId === viewer || post.authorId === viewer,
      };
    });
}

export async function comments(d: FeedDeps, viewer: string, postId: string, q: { cursor?: string | null; limit: number }) {
  const post = await visible(d, postId, viewer);
  const rows = await d.store.comments(postId, decodeCursor(q.cursor), q.limit + 1);
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  return {
    items: await presentComments(d, viewer, post, page),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
  };
}

/** A live comment on a post the viewer may see, or POST_NOT_FOUND (a private account's post shows only to followers). */
async function liveComment(d: FeedDeps, viewer: string, commentId: string) {
  const c = await d.store.comment(commentId);
  if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  if ((await d.moderation.actionedTargets("post_comment", [c.id])).has(c.id)) throw new DomainError("POST_NOT_FOUND");
  const post = await visible(d, c.postId, viewer);
  return { c, post };
}

/** Replies under a top-level comment, oldest first, paged. Asking for the replies of a reply gives its thread's. */
export async function replies(d: FeedDeps, viewer: string, commentId: string, q: { cursor?: string | null; limit: number }) {
  const { c, post } = await liveComment(d, viewer, commentId);
  const rootId = c.parentCommentId ?? c.id;
  if (rootId !== c.id) await liveComment(d, viewer, rootId);
  const rows = await d.store.replies(rootId, decodeCursor(q.cursor), q.limit + 1);
  const page = rows.slice(0, q.limit);
  const last = page.at(-1);
  return {
    items: await presentComments(d, viewer, post, page),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
  };
}

const MENTION_MAX = 5;

/** `@handle` tokens in a comment, lower-cased, in order, no repeats. Not preceded by a word character, so emails never match. */
export function parseMentions(body: string): string[] {
  const out: string[] = [];
  for (const m of body.matchAll(/(?<![\w@])@([A-Za-z0-9][A-Za-z0-9_.]{1,23})/g)) {
    const h = (m[1] ?? "").replace(/[._]+$/, "").toLowerCase();
    if (h.length >= 2 && !out.includes(h)) out.push(h);
  }
  return out.slice(0, MENTION_MAX);
}

/** The @handle for a display name: runs of spaces become one underscore. */
export const handleOf = (displayName: string) => displayName.trim().replace(/\s+/g, "_");

const snippetOf = (body: string) => {
  const t = body.replace(/\s+/g, " ").trim();
  return t.length > 80 ? `${t.slice(0, 79)}…` : t;
};

export async function addComment(d: FeedDeps, userId: string, postId: string, body: string, replyToCommentId?: string) {
  const post = await visible(d, postId, userId);
  let parent: CommentRow | null = null;
  if (replyToCommentId) {
    const found = await liveComment(d, userId, replyToCommentId);
    if (found.post.id !== postId) throw new DomainError("POST_NOT_FOUND");
    parent = found.c;
  }
  check(body, await d.settings.int("feed.comment_max_length", MAX_COMMENT));
  await assertCanPost(d, userId);
  // One level only: a reply to a reply sits under the same top-level comment and names who it answers.
  let rootId: string | null = null;
  if (parent) {
    rootId = parent.parentCommentId ?? parent.id;
    if (rootId !== parent.id) await liveComment(d, userId, rootId);
  }
  const c = await d.store.addComment({
    postId,
    authorId: userId,
    body: body.trim(),
    createdAt: d.now(),
    ...(parent ? { parentCommentId: rootId, replyToUserId: parent.authorId } : {}),
  });
  await tellAboutComment(d, userId, post, c, parent);
  const view = (await presentComments(d, userId, post, [c]))[0];
  if (view) return view;
  const a = (await d.people.people([userId])).get(userId);
  return {
    id: c.id,
    body: c.body,
    author: { id: userId, displayName: a?.displayName ?? "Learner", avatarId: a?.avatarId ?? null, avatarKey: a?.avatarKey ?? null },
    isMine: true,
    createdAt: c.createdAt.toISOString(),
    parentCommentId: c.parentCommentId,
    replyTo: null,
    replyCount: 0,
    likeCount: 0,
    likedByMe: false,
    isPostAuthor: post.authorId === userId,
    canDelete: true,
  };
}

/**
 * Who hears about a new comment. Each person gets one notice at most, the most specific first: a reply to their comment,
 * then an @mention, then (the post author only) a plain comment. Never the writer. Mentions go only to real accounts that
 * may see the post (a private account's post: the owner and followers) and never to under-18 accounts.
 */
async function tellAboutComment(d: FeedDeps, actor: string, post: PostRow, c: CommentRow, parent: CommentRow | null) {
  if (!d.hooks) return;
  const told = new Set<string>([actor]);
  const snippet = snippetOf(c.body);
  if (parent && !told.has(parent.authorId)) {
    told.add(parent.authorId);
    await notify(() => d.hooks?.onCommentActivity?.({ kind: "reply", actorId: actor, recipientId: parent.authorId, postId: post.id, commentId: c.id, snippet }));
  }
  const handles = parseMentions(c.body);
  if (handles.length && d.people.byHandles) {
    let found = new Map<string, Person>();
    try {
      found = await d.people.byHandles(handles);
    } catch {
      // A failed lookup only means no mention notices; the comment is already saved.
    }
    for (const h of handles) {
      const person = found.get(h);
      if (!person || told.has(person.id)) continue;
      if (d.people.isMinor && (await d.people.isMinor(person.id))) continue;
      if ((await hiddenAuthors(d, person.id, [post.authorId])).has(post.authorId)) continue;
      told.add(person.id);
      await notify(() => d.hooks?.onCommentActivity?.({ kind: "mention", actorId: actor, recipientId: person.id, postId: post.id, commentId: c.id, snippet }));
    }
  }
  if (!told.has(post.authorId)) {
    await notify(() => d.hooks?.onPostActivity?.({ kind: "comment", actorId: actor, ownerId: post.authorId, postId: post.id, ref: c.id }));
  }
}

/** Reply to a comment or to a reply: the post is the comment's own. */
export async function replyTo(d: FeedDeps, userId: string, commentId: string, body: string) {
  const c = await d.store.comment(commentId);
  if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  return addComment(d, userId, c.postId, body, commentId);
}

/** Like or unlike a comment or reply. Anyone who can see the post may; the counts are the server's. */
export async function setCommentLike(d: FeedDeps, userId: string, commentId: string, on: boolean) {
  const { c } = await liveComment(d, userId, commentId);
  if (on) await assertNotSuspended(d, userId);
  await d.store.setCommentLike(commentId, userId, on);
  const fresh = (await d.store.comment(commentId)) ?? c;
  return { likeCount: Math.max(0, fresh.likeCount), likedByMe: on };
}

export async function deleteComment(d: FeedDeps, userId: string, commentId: string) {
  const c = await d.store.comment(commentId);
  if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  const post = await d.store.get(c.postId);
  // The comment's author or the post's author may remove it. Removing a top-level comment takes its replies with it.
  if (c.authorId !== userId && post?.authorId !== userId) throw new DomainError("FORBIDDEN");
  await d.store.hideComment(commentId, d.now());
  return { deleted: true };
}

export async function report(
  d: FeedDeps,
  userId: string,
  target: { kind: "post" | "post_comment"; id: string },
  reason: string,
  note: string | null,
) {
  let snapshot: string;
  let author: string;
  if (target.kind === "post") {
    const p = await visible(d, target.id, userId);
    snapshot = await postSnapshot(d, p);
    author = p.authorId;
  } else {
    const { c } = await liveComment(d, userId, target.id);
    snapshot = c.body;
    author = c.authorId;
  }
  if (author === userId) throw new DomainError("VALIDATION_FAILED", { field: "targetId" });
  const r = await d.moderation.fileReport({
    targetKind: target.kind,
    targetId: target.id,
    targetUserId: author,
    snapshot,
    context: null,
    squadName: null,
    reporterId: userId,
    reason,
    note: note?.trim() || null,
    autoFlagged: false,
  });
  return { reported: true, caseId: r.caseId };
}

/** A hook may fail (push down, notices table slow); the learner's action has already happened and must not fail. */
async function notify(f: () => Promise<void> | undefined): Promise<void> {
  try {
    await f();
  } catch {
    // shortcut: a lost side effect is not retried; the trophy list re-checks real counts when opened.
  }
}

const isMinor = async (d: FeedDeps, userId: string) => (d.people.isMinor ? d.people.isMinor(userId) : false);

export async function setFollow(d: FeedDeps, userId: string, targetId: string, on: boolean) {
  if (targetId === userId) throw new DomainError("VALIDATION_FAILED", { field: "userId" });
  const people = await d.people.people([targetId]);
  if (!people.has(targetId)) throw new DomainError("USER_NOT_FOUND");
  // Under-18 accounts have no public presence: to everyone else they simply do not exist.
  if (on && (await isMinor(d, targetId))) throw new DomainError("USER_NOT_FOUND");
  if (on) await assertNotSuspended(d, userId);
  if (on) {
    const settings = d.social ? (await d.social.settingsOf([targetId])).get(targetId) : undefined;
    if (d.social && settings?.isPrivate && !(await d.store.isFollowing(userId, targetId))) {
      // A private account decides: the follow waits as a request until the owner accepts.
      if (await d.social.addRequest(userId, targetId)) await notify(() => d.hooks?.onFollowRequested?.(userId, targetId));
    } else if (await d.store.follow(userId, targetId)) await notify(() => d.hooks?.onFollowed?.(userId, targetId));
  } else {
    await d.store.unfollow(userId, targetId);
    // "Requested" is also how a request is taken back.
    await d.social?.removeRequest(userId, targetId);
  }
  return profile(d, userId, targetId);
}

/** Real counts for trophies: posts (not reposts), followers, following. */
export const counts = (d: FeedDeps, userId: string) => d.store.followCounts(userId);

/** Followers or following of a person, newest first. Display names only; deleted and under-18 accounts are left out. */
export async function listFollow(
  d: FeedDeps,
  viewer: string,
  userId: string,
  kind: "followers" | "following",
  q: { cursor?: string | null | undefined; limit: number },
) {
  const cursor = decodeCursor(q.cursor);
  if (!(await d.people.people([userId])).has(userId)) throw new DomainError("USER_NOT_FOUND");
  const rows = await d.store.followPage(kind, userId, cursor, q.limit + 1);
  const page = rows.slice(0, q.limit);
  const ids = page.map((r) => r.otherId);
  const [people, mineSet] = await Promise.all([d.people.people(ids), d.store.followingAmong(viewer, ids)]);
  const items = [];
  for (const r of page) {
    const p = people.get(r.otherId);
    if (!p || (await isMinor(d, r.otherId))) continue;
    items.push({
      id: p.id,
      displayName: p.displayName,
      avatarId: p.avatarId,
      avatarKey: p.avatarKey ?? null,
      trackCode: await d.people.trackOf(p.id),
      followedByMe: mineSet.has(p.id),
      isMe: p.id === viewer,
    });
  }
  const last = page.at(-1);
  return { items, nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.otherId }) : null };
}

export async function profile(d: FeedDeps, viewer: string, userId: string) {
  const people = await d.people.people([userId]);
  const p = people.get(userId);
  if (!p) throw new DomainError("USER_NOT_FOUND");
  const [counts, following, track, settings, requested, followsMe, minor] = await Promise.all([
    d.store.followCounts(userId),
    viewer === userId ? Promise.resolve(false) : d.store.isFollowing(viewer, userId),
    d.people.trackOf(userId),
    d.social ? d.social.settingsOf([userId]) : Promise.resolve(new Map<string, SocialSettings>()),
    d.social && viewer !== userId ? d.social.requestedAmong(viewer, [userId]) : Promise.resolve(new Set<string>()),
    viewer === userId ? Promise.resolve(false) : d.store.isFollowing(userId, viewer),
    viewer === userId ? Promise.resolve(false) : isMinor(d, userId),
  ]);
  const social = settings.get(userId) ?? SOCIAL_DEFAULTS;
  const postsHidden = social.isPrivate && viewer !== userId && !following;
  const posts = postsHidden ? [] : await d.store.page({ authors: [userId], track: null, before: null, limit: 20 });
  const followState: FollowState = following ? "following" : requested.has(userId) ? "requested" : "none";
  return {
    id: p.id,
    displayName: p.displayName,
    avatarId: p.avatarId,
    avatarKey: p.avatarKey ?? null,
    trackCode: track,
    followers: counts.followers,
    following: counts.following,
    posts: counts.posts,
    followedByMe: following,
    followState,
    bio: social.bio,
    isPrivate: social.isPrivate,
    // Messages: people who follow each other, or someone who takes messages from anyone. Never to or from an under-18.
    canMessage: viewer !== userId && !minor && ((following && followsMe) || social.allowDmFromAnyone),
    postsHidden,
    isMe: viewer === userId,
    recentPosts: await present(d, viewer, posts),
  };
}

/** My own switches: bio, private account, who may message me. */
export async function mySocial(d: FeedDeps, userId: string): Promise<SocialSettings> {
  return (await d.social?.settingsOf([userId]))?.get(userId) ?? SOCIAL_DEFAULTS;
}

export async function saveSocial(d: FeedDeps, userId: string, patch: Partial<SocialSettings>): Promise<SocialSettings> {
  if (!d.social) throw new DomainError("FEATURE_PAUSED");
  if (patch.bio !== undefined) {
    const bio = patch.bio.trim();
    if (bio.length > BIO_MAX) throw new DomainError("VALIDATION_FAILED", { field: "bio", reason: `Keep it under ${BIO_MAX} characters.` });
    const problem = bio ? textProblem(bio, BIO_MAX) : null;
    if (problem) throw new DomainError("VALIDATION_FAILED", { field: "bio", reason: problem });
    patch = { ...patch, bio };
  }
  return d.social.save(userId, patch, d.now());
}

/** People waiting for me to accept their follow, newest first. Deleted and under-18 accounts are left out. */
export async function listFollowRequests(d: FeedDeps, owner: string, q: { cursor?: string | null | undefined; limit: number }) {
  if (!d.social) return { items: [], nextCursor: null as string | null };
  const rows = await d.social.requestPage(owner, decodeCursor(q.cursor), q.limit + 1);
  const page = rows.slice(0, q.limit);
  const people = await d.people.people(page.map((r) => r.otherId));
  const items = [];
  for (const r of page) {
    const p = people.get(r.otherId);
    if (!p || (await isMinor(d, r.otherId))) continue;
    items.push({
      id: p.id,
      displayName: p.displayName,
      avatarId: p.avatarId,
      avatarKey: p.avatarKey ?? null,
      trackCode: await d.people.trackOf(p.id),
      followedByMe: false,
      followState: "none" as FollowState,
      isMe: false,
    });
  }
  const last = page.at(-1);
  return { items, nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.otherId }) : null };
}

export const followRequestCount = async (d: FeedDeps, owner: string) => (d.social ? d.social.requestCount(owner) : 0);

/** Accept makes them my follower; reject just removes the request. A request that is already gone is NOT_FOUND. */
export async function answerFollowRequest(d: FeedDeps, owner: string, requesterId: string, accept: boolean) {
  if (!d.social) throw new DomainError("NOT_FOUND");
  const was = await d.social.removeRequest(requesterId, owner);
  if (!was) throw new DomainError("NOT_FOUND");
  if (!accept) return { accepted: false };
  const people = await d.people.people([requesterId]);
  if (!people.has(requesterId) || (await isMinor(d, requesterId))) return { accepted: false };
  await d.store.follow(requesterId, owner);
  await notify(() => d.hooks?.onFollowAccepted?.(owner, requesterId));
  return { accepted: true };
}

const SUGGESTED_LIMIT = 12;

/**
 * "Suggested accounts": real adult accounts, same exam first, never me, never people I follow, never anyone under 18.
 * Nothing is made up: with no one to suggest the list is empty and the app says so.
 */
export async function suggested(d: FeedDeps, viewer: string) {
  if (!d.people.suggest) return { items: [], nextCursor: null as string | null };
  const [following, track] = await Promise.all([d.store.following(viewer), d.people.trackOf(viewer)]);
  const candidates = await d.people.suggest(viewer, track, [viewer, ...following], SUGGESTED_LIMIT * 2);
  const ids = candidates.map((p) => p.id);
  const asked = d.social && ids.length ? await d.social.requestedAmong(viewer, ids) : new Set<string>();
  const items = [];
  for (const p of candidates) {
    if (items.length >= SUGGESTED_LIMIT) break;
    if (p.id === viewer || following.includes(p.id) || (await isMinor(d, p.id))) continue;
    items.push({
      id: p.id,
      displayName: p.displayName,
      avatarId: p.avatarId,
      avatarKey: p.avatarKey ?? null,
      trackCode: await d.people.trackOf(p.id),
      followedByMe: false,
      followState: (asked.has(p.id) ? "requested" : "none") as FollowState,
      isMe: false,
    });
  }
  // Same exam first, then everyone else, each group in the order the directory gave.
  const same = (t: string | null) => (t !== null && t === track ? 1 : 0);
  items.sort((a, b) => same(b.trackCode) - same(a.trackCode));
  return { items, nextCursor: null as string | null };
}

/** How two people are connected, for the messages module. */
export async function relation(d: FeedDeps, a: string, b: string) {
  const [aFollowsB, bFollowsA] = await Promise.all([d.store.isFollowing(a, b), d.store.isFollowing(b, a)]);
  return { mutual: aFollowsB && bFollowsA, aFollowsB, bFollowsA };
}

export async function allowsMessagesFromAnyone(d: FeedDeps, userId: string) {
  return (await mySocial(d, userId)).allowDmFromAnyone;
}

export const SEARCH_LIMIT = 20;
/** Post search looks back this far, so a short word never scans the whole table. */
const SEARCH_POSTS_DAYS = 365;

/** LIKE wildcards and the escape character are dropped, so a search for "%" is not "everything". */
export function searchTerm(q: string): string {
  return q.replace(/[%_\\]/g, " ").replace(/\s+/g, " ").trim().slice(0, 60);
}

export async function search(d: FeedDeps, viewer: string, q: string, type: "all" | "people" | "posts" = "all") {
  const term = searchTerm(q);
  if (term.length < 2) return { people: [], posts: [] };
  const [found, posts] = await Promise.all([
    type === "posts" ? Promise.resolve([]) : d.people.search(term, SEARCH_LIMIT),
    type === "people"
      ? Promise.resolve([])
      : d.store.searchPosts(term, SEARCH_LIMIT, new Date(d.now().getTime() - SEARCH_POSTS_DAYS * 86_400_000)),
  ]);
  const shown = found.filter((p) => p.id !== viewer).slice(0, SEARCH_LIMIT);
  const [mineSet, askedSet] = await Promise.all([
    shown.length ? d.store.followingAmong(viewer, shown.map((p) => p.id)) : Promise.resolve(new Set<string>()),
    d.social && shown.length ? d.social.requestedAmong(viewer, shown.map((p) => p.id)) : Promise.resolve(new Set<string>()),
  ]);
  return {
    people: shown.map((p) => ({
      id: p.id,
      displayName: p.displayName,
      avatarId: p.avatarId,
      avatarKey: p.avatarKey ?? null,
      followState: (mineSet.has(p.id) ? "following" : askedSet.has(p.id) ? "requested" : "none") as FollowState,
    })),
    posts: await present(d, viewer, posts.filter((r) => !r.hiddenAt && r.kind !== "repost").slice(0, SEARCH_LIMIT)),
  };
}

// ------------------------------------------------------------------ Desk (moderators, read-only)

/**
 * Newest posts for the Desk feed view (MODERATOR, ADMIN), whatever the track. Display names only. Posts the author
 * deleted are left out; posts a moderator acted on are listed with `hidden: true` so staff can see what learners no
 * longer see. Reposts are left out: the original is what gets moderated.
 */
export async function deskRecent(d: FeedDeps, q: { cursor?: string | null; limit: number }) {
  const rows = await d.store.page({ authors: null, track: null, before: decodeCursor(q.cursor), limit: q.limit + 1 });
  const page = rows.slice(0, q.limit);
  const posts = page.filter((r) => r.kind !== "repost");
  const actioned = await d.moderation.actionedTargets("post", posts.map((r) => r.id));
  const last = page.at(-1);
  return {
    items: await deskItems(d, posts, actioned, new Set<string>()),
    nextCursor: rows.length > q.limit && last ? encodeCursor({ at: last.createdAt, id: last.id }) : null,
  };
}

/** Desk rows for these posts: display names, images moderators can open, and whether each is hidden or reported. */
async function deskItems(d: FeedDeps, posts: PostRow[], actioned: Set<string>, reported: Set<string>) {
  const ids = posts.map((r) => r.id);
  const [people, imageRows] = await Promise.all([d.people.people([...new Set(posts.map((r) => r.authorId))]), d.store.images(ids)]);
  // Moderators see the images too, so a photo post can be judged and hidden like any other.
  const urls = d.images && imageRows.length ? await d.images.signRead(imageRows.map((i) => i.path), 15 * 60) : new Map<string, string>();
  return posts.map((r) => ({
    id: r.id,
    kind: r.kind,
    body: r.body,
    imageCount: imageRows.filter((i) => i.postId === r.id).length,
    images: imageRows
      .filter((i) => i.postId === r.id && urls.has(i.path))
      .sort((a, b) => a.position - b.position)
      .map((i) => ({ url: urls.get(i.path) ?? "", width: i.width, height: i.height })),
    trackCode: r.trackCode,
    authorName: people.get(r.authorId)?.displayName ?? "Learner",
    likeCount: r.likeCount,
    commentCount: r.commentCount,
    hidden: actioned.has(r.id),
    reported: !actioned.has(r.id) && reported.has(r.id),
    createdAt: r.createdAt.toISOString(),
  }));
}

export interface DeskFeedFilter {
  from?: Date | undefined;
  to?: Date | undefined;
  kind?: string | undefined;
  trackCode?: string | undefined;
  status?: "visible" | "hidden" | "reported" | undefined;
  author?: string | undefined;
  q?: string | undefined;
  offset: number;
  limit: number;
}

/**
 * Filtered, paged Desk feed (MODERATOR, ADMIN): post date range, track, kind, status (visible, hidden by a moderator,
 * reported and waiting), author name and text. Returns the total so the page can show "21 to 40 of 312".
 */
export async function deskSearch(d: FeedDeps, f: DeskFeedFilter) {
  let authorIds: string[] | null = null;
  if (f.author?.trim()) {
    authorIds = (await d.people.search(f.author.trim(), 50)).map((p) => p.id);
    if (!authorIds.length) return { items: [], total: 0 };
  }
  const [hiddenIds, reportedIds] = await Promise.all([
    d.moderation.targetsWithStatus("post", "actioned"),
    d.moderation.targetsWithStatus("post", "waiting"),
  ]);
  const hidden = new Set(hiddenIds);
  const reported = new Set(reportedIds);
  let include: string[] | null = null;
  let exclude: string[] | null = null;
  if (f.status === "hidden") include = hiddenIds;
  else if (f.status === "reported") include = reportedIds.filter((id) => !hidden.has(id));
  else if (f.status === "visible") exclude = hiddenIds;
  if (include && !include.length) return { items: [], total: 0 };
  const { rows, total } = await d.store.deskSearch({
    from: f.from,
    to: f.to,
    kind: f.kind,
    track: f.trackCode,
    authorIds,
    q: f.q?.trim() || undefined,
    include,
    exclude,
    offset: f.offset,
    limit: f.limit,
  });
  return { items: await deskItems(d, rows, hidden, reported), total };
}

/** The trusted snapshot and author of a post or comment, for a moderator's hide. */
export async function moderationTarget(d: FeedDeps, kind: "post" | "post_comment", id: string) {
  if (kind === "post") {
    const p = await d.store.get(id);
    if (!p || p.hiddenAt) throw new DomainError("POST_NOT_FOUND");
    return { targetKind: kind, targetId: p.id, targetUserId: p.authorId, snapshot: await postSnapshot(d, p) };
  }
  const c = await d.store.comment(id);
  if (!c || c.hiddenAt) throw new DomainError("POST_NOT_FOUND");
  return { targetKind: kind, targetId: c.id, targetUserId: c.authorId, snapshot: c.body };
}

/**
 * For each `{ userId, since }`, that author's newest post of one of `kinds`, created at or after `since`, with at least
 * `minChars` characters, not deleted and not hidden by a moderator. Used by the stall checklist (D-2026-11-30-10).
 */
export async function latestPostsSince(
  d: FeedDeps,
  pairs: readonly { userId: string; since: Date }[],
  rule: { kinds: readonly PostKind[]; minChars: number },
): Promise<Map<string, { id: string; kind: PostKind; body: string; createdAt: Date }>> {
  const out = new Map<string, { id: string; kind: PostKind; body: string; createdAt: Date }>();
  if (!pairs.length) return out;
  const since = new Map(pairs.map((p) => [p.userId, p.since]));
  const earliest = new Date(Math.min(...pairs.map((p) => p.since.getTime())));
  const rows = (await d.store.authorPostsSince([...since.keys()], earliest, rule.kinds)).filter((r) => {
    const from = since.get(r.authorId);
    return (
      !!from &&
      r.kind !== "repost" &&
      !r.repostOfId &&
      !r.hiddenAt &&
      (rule.kinds as readonly string[]).includes(r.kind) &&
      r.createdAt.getTime() >= from.getTime() &&
      r.body.trim().length >= rule.minChars
    );
  });
  const actioned = await d.moderation.actionedTargets("post", rows.map((r) => r.id));
  for (const r of rows) {
    if (actioned.has(r.id)) continue;
    const prev = out.get(r.authorId);
    if (!prev || prev.createdAt.getTime() < r.createdAt.getTime()) {
      out.set(r.authorId, { id: r.id, kind: r.kind, body: r.body, createdAt: r.createdAt });
    }
  }
  return out;
}

// ------------------------------------------------------------------ Housekeeping

/** Unclaimed uploads are deleted (object and row) after this long. */
export const STALE_UPLOAD_MS = 24 * 60 * 60 * 1000;

/** Cleanup job: photos picked but never posted. Returns how many were removed. */
export async function sweepUploads(d: FeedDeps, limit: number) {
  const stale = await d.store.staleUploads(new Date(d.now().getTime() - STALE_UPLOAD_MS), limit);
  if (!stale.length) return 0;
  if (d.images) await d.images.remove(stale.map((u) => u.path));
  await d.store.deleteUploads(stale.map((u) => u.id));
  return stale.length;
}

/** Deletion flow: the person's posts disappear and their photos are deleted from storage. */
export async function forgetUser(d: FeedDeps, userId: string) {
  const paths = await d.store.forgetUser(userId, d.now());
  await d.social?.forgetUser(userId);
  if (paths.length && d.images) await d.images.remove(paths);
  return { imagesRemoved: paths.length };
}
