/**
 * Public API of the `feed` module (plan v2 Phase 2). Export use cases and types only.
 */
import { randomUUID } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type SettingsPort } from "../../shared/index.js";
import * as svc from "./application/feed-service.js";
import { PrismaFeedStore } from "./infrastructure/prisma-feed-store.js";
import { PrismaSocialStore } from "./infrastructure/prisma-social-store.js";
import { PrismaBoostStore } from "./infrastructure/prisma-boost-store.js";

export const FeedModule = { name: "feed" } as const;

export type {
  BoostRow,
  BoostStore,
  CommentRow,
  FeedDeps,
  FeedStore,
  ImageRow,
  ImageStorage,
  FollowState,
  Person,
  PostKind,
  PostRow,
  ReactionCounts,
  ReactionType,
  SocialSettings,
  SocialStore,
  UploadRow,
} from "./application/feed-service.js";
export {
  BIO_MAX,
  handleOf,
  parseMentions,
  SOCIAL_DEFAULTS,
  IMAGE_MAX_BYTES,
  IMAGE_MAX_COUNT,
  IMAGE_TYPES,
  istDay,
  REACTION_TYPES,
  SEARCH_LIMIT,
  searchTerm,
  textProblem,
  USER_POST_KINDS,
} from "./application/feed-service.js";

export interface FeedApi {
  feed(viewer: string, q: { tab: "for_you" | "mates"; cursor?: string | null; limit: number }): ReturnType<typeof svc.feed>;
  create(userId: string, input: { kind: string; body: string; imageIds?: readonly string[] | undefined }): ReturnType<typeof svc.createPost>;
  /** A signed URL for one image upload (release 2.1). */
  requestUpload(userId: string, input: { contentType: string; bytes: number; width: number; height: number }): ReturnType<typeof svc.requestUpload>;
  /** Whether image posting is configured on this server. */
  imageUploadsEnabled(): boolean;
  react(userId: string, postId: string, type: svc.ReactionType | null): ReturnType<typeof svc.setReaction>;
  recordViews(viewerId: string, postIds: readonly string[]): ReturnType<typeof svc.recordViews>;
  /** Cleanup job: deletes photos uploaded but never posted (older than a day). */
  sweepUploads(limit: number): Promise<number>;
  /** Deletion flow: hides the person's posts and comments and deletes their photos. */
  forgetUser(userId: string): Promise<{ imagesRemoved: number }>;
  share(userId: string, input: { kind: "study_log" | "milestone" | "mock_score"; body: string }): ReturnType<typeof svc.shareActivity>;
  /** A server-written milestone post (e.g. the stall result) with a longer limit for the user's optional own line. */
  shareComposed(userId: string, body: string): ReturnType<typeof svc.shareActivity>;
  /** Stall checklist (D-2026-11-30-10): each user's newest qualifying post since a time. */
  latestPostsSince(
    pairs: readonly { userId: string; since: Date }[],
    rule: { kinds: readonly svc.PostKind[]; minChars: number },
  ): ReturnType<typeof svc.latestPostsSince>;
  get(viewer: string, postId: string): ReturnType<typeof svc.getPost>;
  remove(userId: string, postId: string): Promise<{ deleted: boolean }>;
  like(userId: string, postId: string, on: boolean): ReturnType<typeof svc.setLike>;
  save(userId: string, postId: string, on: boolean): ReturnType<typeof svc.setSave>;
  repost(userId: string, postId: string): ReturnType<typeof svc.repost>;
  /** The author changes the words of a post; it is marked edited. */
  edit(userId: string, postId: string, body: string): ReturnType<typeof svc.editPost>;
  /** Is Boost on, what does it cost and what is my balance. */
  boostOffer(userId: string): ReturnType<typeof svc.boostOffer>;
  /** Spend Sparks to boost my own post. Idempotent per key. */
  boost(userId: string, postId: string, key: string): ReturnType<typeof svc.boostPost>;
  /** Is my boost running; refunds it once if moderation removed the post. */
  boostStatus(userId: string, postId: string): ReturnType<typeof svc.boostStatus>;
  /** Undo a repost. Safe to call when there is none. */
  unrepost(userId: string, postId: string): ReturnType<typeof svc.unrepost>;
  saved(userId: string, q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.saved>;
  comments(viewer: string, postId: string, q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.comments>;
  /** A top-level comment, or (with replyTo) a reply under that comment's thread. */
  comment(userId: string, postId: string, body: string, replyTo?: string): ReturnType<typeof svc.addComment>;
  /** A reply to a comment or reply; it attaches to the top-level comment. The post is the comment's own post. */
  reply(userId: string, commentId: string, body: string): ReturnType<typeof svc.replyTo>;
  replies(viewer: string, commentId: string, q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.replies>;
  likeComment(userId: string, commentId: string, on: boolean): ReturnType<typeof svc.setCommentLike>;
  removeComment(userId: string, commentId: string): Promise<{ deleted: boolean }>;
  report(userId: string, target: { kind: "post" | "post_comment"; id: string }, reason: string, note: string | null): ReturnType<typeof svc.report>;
  follow(userId: string, targetId: string, on: boolean): ReturnType<typeof svc.setFollow>;
  /** People who follow userId, newest first (display names only; deleted and under-18 accounts left out). */
  followers(viewer: string, userId: string, q: { cursor?: string | null | undefined; limit: number }): ReturnType<typeof svc.listFollow>;
  /** People userId follows, newest first. */
  following(viewer: string, userId: string, q: { cursor?: string | null | undefined; limit: number }): ReturnType<typeof svc.listFollow>;
  /** Real post (not reposts), follower and following counts, for trophies. */
  counts(userId: string): ReturnType<typeof svc.counts>;
  profile(viewer: string, userId: string): ReturnType<typeof svc.profile>;
  /** My bio, private-account switch and who may message me. */
  mySocial(userId: string): ReturnType<typeof svc.mySocial>;
  saveSocial(userId: string, patch: Partial<svc.SocialSettings>): ReturnType<typeof svc.saveSocial>;
  /** Follow requests waiting for me (private account). */
  followRequests(owner: string, q: { cursor?: string | null | undefined; limit: number }): ReturnType<typeof svc.listFollowRequests>;
  followRequestCount(owner: string): Promise<number>;
  answerFollowRequest(owner: string, requesterId: string, accept: boolean): ReturnType<typeof svc.answerFollowRequest>;
  /** Real adult accounts to follow, same exam first. */
  suggested(viewer: string): ReturnType<typeof svc.suggested>;
  /** Used by direct messages: do these two follow each other, and does one of them take messages from anyone? */
  relation(a: string, b: string): ReturnType<typeof svc.relation>;
  allowsMessagesFromAnyone(userId: string): Promise<boolean>;
  search(viewer: string, q: string, type?: "all" | "people" | "posts"): ReturnType<typeof svc.search>;
  /** Desk (MODERATOR, ADMIN): newest posts, read-only, with whether a moderator hid each. */
  deskRecent(q: { cursor?: string | null; limit: number }): ReturnType<typeof svc.deskRecent>;
  /** Filtered, paged Desk feed with a total. */
  deskSearch(f: svc.DeskFeedFilter): ReturnType<typeof svc.deskSearch>;
  /** Desk: trusted snapshot and author for a moderator hide. */
  moderationTarget(kind: "post" | "post_comment", id: string): ReturnType<typeof svc.moderationTarget>;
}

export function createFeedModule(
  deps: ({ prisma: PrismaClient } | { store: svc.FeedStore }) &
    Omit<svc.FeedDeps, "store" | "now" | "settings" | "images" | "newId" | "hooks"> & {
      hooks?: svc.FeedDeps["hooks"];
      now?: () => Date;
      settings?: SettingsPort;
      /** Post image storage; omit or null to switch image posting off. */
      images?: svc.ImageStorage | null;
      newId?: () => string;
      /** Privacy, bio and follow requests. With a Prisma client the database store is used. */
      social?: svc.SocialStore;
    },
): FeedApi {
  const d: svc.FeedDeps = {
    store: "prisma" in deps ? new PrismaFeedStore(deps.prisma) : deps.store,
    people: deps.people,
    ...(deps.entitlements ? { entitlements: deps.entitlements } : {}),
    moderation: deps.moderation,
    now: deps.now ?? (() => new Date()),
    settings: deps.settings ?? codeDefaults,
    images: deps.images ?? null,
    newId: deps.newId ?? randomUUID,
    ...("prisma" in deps ? { social: deps.social ?? new PrismaSocialStore(deps.prisma) } : deps.social ? { social: deps.social } : {}),
    ...(deps.hooks ? { hooks: deps.hooks } : {}),
    ...(deps.sparks ? { sparks: deps.sparks } : {}),
    ...(deps.sparksBalance ? { sparksBalance: deps.sparksBalance } : {}),
    ...("prisma" in deps ? { boosts: deps.boosts ?? new PrismaBoostStore(deps.prisma) } : deps.boosts ? { boosts: deps.boosts } : {}),
  };
  return {
    feed: (v, q) => svc.feed(d, v, q),
    create: (u, i) => svc.createPost(d, u, i),
    requestUpload: (u, i) => svc.requestUpload(d, u, i),
    imageUploadsEnabled: () => d.images !== null,
    react: (u, id, t) => svc.setReaction(d, u, id, t),
    recordViews: (v, ids) => svc.recordViews(d, v, ids),
    sweepUploads: (n) => svc.sweepUploads(d, n),
    forgetUser: (u) => svc.forgetUser(d, u),
    share: (u, i) => svc.shareActivity(d, u, i),
    shareComposed: (u, body) => svc.shareActivity(d, u, { kind: "milestone", body }, 500),
    latestPostsSince: (pairs, rule) => svc.latestPostsSince(d, pairs, rule),
    get: (v, id) => svc.getPost(d, v, id),
    remove: (u, id) => svc.deletePost(d, u, id),
    like: (u, id, on) => svc.setLike(d, u, id, on),
    save: (u, id, on) => svc.setSave(d, u, id, on),
    repost: (u, id) => svc.repost(d, u, id),
    unrepost: (u, id) => svc.unrepost(d, u, id),
    edit: (u, id, b) => svc.editPost(d, u, id, b),
    boostOffer: (u) => svc.boostOffer(d, u),
    boost: (u, id, k) => svc.boostPost(d, u, id, k),
    boostStatus: (u, id) => svc.boostStatus(d, u, id),
    saved: (u, q) => svc.saved(d, u, q),
    comments: (v, id, q) => svc.comments(d, v, id, q),
    comment: (u, id, b, r) => svc.addComment(d, u, id, b, r),
    reply: (u, id, b) => svc.replyTo(d, u, id, b),
    replies: (v, id, q) => svc.replies(d, v, id, q),
    likeComment: (u, id, on) => svc.setCommentLike(d, u, id, on),
    removeComment: (u, id) => svc.deleteComment(d, u, id),
    report: (u, t, r, n) => svc.report(d, u, t, r, n),
    follow: (u, t, on) => svc.setFollow(d, u, t, on),
    followers: (v, u, q) => svc.listFollow(d, v, u, "followers", q),
    following: (v, u, q) => svc.listFollow(d, v, u, "following", q),
    counts: (u) => svc.counts(d, u),
    profile: (v, u) => svc.profile(d, v, u),
    mySocial: (u) => svc.mySocial(d, u),
    saveSocial: (u, p) => svc.saveSocial(d, u, p),
    followRequests: (o, q) => svc.listFollowRequests(d, o, q),
    followRequestCount: (o) => svc.followRequestCount(d, o),
    answerFollowRequest: (o, r, a) => svc.answerFollowRequest(d, o, r, a),
    suggested: (v) => svc.suggested(d, v),
    relation: (a, b) => svc.relation(d, a, b),
    allowsMessagesFromAnyone: (u) => svc.allowsMessagesFromAnyone(d, u),
    search: (v, q, t) => svc.search(d, v, q, t),
    deskRecent: (q) => svc.deskRecent(d, q),
    deskSearch: (f) => svc.deskSearch(d, f),
    moderationTarget: (k, id) => svc.moderationTarget(d, k, id),
  };
}
export * from "./infrastructure/growth-reads.js";
export { suggestPeople } from "./infrastructure/suggest-people.js";
