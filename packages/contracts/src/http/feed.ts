import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** The learners' feed (plan v2 Phase 2). Display names and built-in avatars only. */
export const PostAuthor = z
  .object({ id: z.uuid(), displayName: z.string(), avatarId: z.int().nullable(), avatarKey: z.string().nullable().optional() })
  .openapi("PostAuthor");

/** Reactions (release 2.1). One per person per post; changing it replaces the old one. */
export const REACTION_TYPES = ["like", "support", "love", "insightful", "funny", "sad"] as const;
export const ReactionType = z.enum(REACTION_TYPES).openapi("ReactionType");

export const ReactionCounts = z
  .object({
    like: z.int(),
    support: z.int(),
    love: z.int(),
    insightful: z.int(),
    funny: z.int(),
    sad: z.int(),
  })
  .openapi("ReactionCounts");

/** An image on a post. url is a short-lived signed link (about an hour); fetch the post again for a fresh one. */
export const PostImage = z
  .object({ url: z.string(), width: z.int(), height: z.int() })
  .openapi("PostImage");

/** Image limits the server enforces (release 2.1). */
export const POST_IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;
export const POST_IMAGE_MAX_BYTES = 5 * 1024 * 1024;
export const POST_IMAGE_MAX_COUNT = 4;

const PostCore = z.object({
  id: z.uuid(),
  kind: z.enum(["text", "doubt", "question", "study_log", "milestone", "mock_score", "repost"]),
  body: z.string(),
  imageUrl: z.string().nullable(),
  images: z.array(PostImage),
  trackCode: z.string().nullable(),
  author: PostAuthor,
  /** Total reactions of every type (kept as likeCount for older app builds). */
  likeCount: z.int(),
  reactions: ReactionCounts,
  myReaction: ReactionType.nullable(),
  /** Unique viewers. Only the author gets a number; everyone else gets null. */
  impressions: z.int().nullable(),
  commentCount: z.int(),
  repostCount: z.int(),
  likedByMe: z.boolean(),
  savedByMe: z.boolean(),
  repostedByMe: z.boolean(),
  isMine: z.boolean(),
  createdAt: z.iso.datetime(),
  /** When the author last changed the text; null if never. The app shows "edited". */
  editedAt: z.iso.datetime().nullable(),
  /** A paid boost is running on this post. */
  boosted: z.boolean(),
});

export const FeedPost = PostCore.extend({ repostOf: PostCore.nullable() }).openapi("FeedPost");

export const FeedQuery = z.object({
  tab: z.enum(["for_you", "mates"]).default("for_you"),
  cursor: z.string().max(200).optional(),
  limit: z.coerce.number().int().min(1).max(30).default(15),
});

export const PageQuery = z.object({
  cursor: z.string().max(200).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

export const FeedPage = z
  .object({
    items: z.array(FeedPost),
    nextCursor: z.string().nullable(),
    /** False when the server has no image storage configured: the composer then says image posts are off. */
    imageUploads: z.boolean(),
  })
  .openapi("FeedPage");

export const CreatePostBody = z
  .object({
    kind: z.enum(["text", "doubt", "question"]),
    /** The caption. May be empty only when the post has at least one image. */
    body: z.string().max(1500),
    /** Uploads from POST /v1/posts/uploads, in display order. */
    imageIds: z.array(z.uuid()).max(POST_IMAGE_MAX_COUNT).optional(),
  })
  .strict()
  .openapi("CreatePostBody");

export const SharePostBody = z
  .object({ kind: z.enum(["study_log", "milestone", "mock_score"]), body: z.string().min(1).max(280) })
  .strict()
  .openapi("SharePostBody");

export const ReactBody = z
  .object({ type: ReactionType.nullable() })
  .strict()
  .openapi("ReactBody");

export const PostUploadBody = z
  .object({
    contentType: z.enum(POST_IMAGE_TYPES),
    bytes: z.int().min(1).max(POST_IMAGE_MAX_BYTES),
    width: z.int().min(1).max(8000),
    height: z.int().min(1).max(8000),
  })
  .strict()
  .openapi("PostUploadBody");

export const PostUploadTicket = z
  .object({
    uploadId: z.uuid(),
    /** PUT the bytes here with the same Content-Type. Valid for a few minutes. */
    uploadUrl: z.string(),
    expiresAt: z.iso.datetime(),
  })
  .openapi("PostUploadTicket");

export const PostViewsBody = z
  .object({ postIds: z.array(z.uuid()).min(1).max(30) })
  .strict()
  .openapi("PostViewsBody");

export const PostViewsRecorded = z.object({ recorded: z.int() }).openapi("PostViewsRecorded");

export const ToggleBody = z.object({ on: z.boolean() }).strict().openapi("ToggleBody");

export const PostComment = z
  .object({
    id: z.uuid(),
    body: z.string(),
    author: PostAuthor,
    isMine: z.boolean(),
    createdAt: z.iso.datetime(),
    /** The top-level comment this sits under; null for a top-level comment. Threads are one level deep. */
    parentCommentId: z.uuid().nullable(),
    /** Who this answers, shown as "@name"; null for a top-level comment. */
    replyTo: z.object({ id: z.uuid(), displayName: z.string() }).nullable(),
    /** Live replies under a top-level comment; 0 on a reply. */
    replyCount: z.int().min(0),
    likeCount: z.int().min(0),
    likedByMe: z.boolean(),
    /** True when the comment is by the author of the post ("Author" badge). */
    isPostAuthor: z.boolean(),
    /** The viewer may delete it: their own, or any comment on their own post. */
    canDelete: z.boolean(),
  })
  .openapi("PostComment");

export const CommentLikeState = z.object({ likeCount: z.int().min(0), likedByMe: z.boolean() }).openapi("CommentLikeState");

export const CommentPage = z
  .object({ items: z.array(PostComment), nextCursor: z.string().nullable() })
  .openapi("CommentPage");

export const EditPostBody = z.object({ body: z.string().max(2000) }).strict().openapi("EditPostBody");

export const BoostOffer = z
  .object({
    /** False until the founder switches boosting on (Setting boost.enabled). The app hides Boost then. */
    enabled: z.boolean(),
    costSparks: z.int().min(0),
    hours: z.int().min(1),
    /** The learner's Sparks balance, 0 while boosting is off. */
    balance: z.int(),
  })
  .openapi("BoostOffer");

export const BoostStatus = z
  .object({ live: z.boolean(), endsAt: z.iso.datetime().nullable(), refunded: z.boolean() })
  .openapi("BoostStatus");

export const CommentBody = z.object({ body: z.string().min(1).max(600) }).strict().openapi("CommentBody");

export const ReportPostBody = z
  .object({
    targetKind: z.enum(["post", "post_comment"]),
    targetId: z.uuid(),
    reason: z.enum(["harassment", "spam", "hate", "self_harm", "cheating", "other"]),
    note: z.string().max(500).optional(),
  })
  .strict()
  .openapi("ReportPostBody");

/** My follow of someone: none, following, or requested (they have a private account and have not answered). */
export const FollowState = z.enum(["none", "following", "requested"]).openapi("FollowState");

export const PublicProfile = z
  .object({
    id: z.uuid(),
    displayName: z.string(),
    avatarId: z.int().nullable(),
    avatarKey: z.string().nullable().optional(),
    trackCode: z.string().nullable(),
    followers: z.int(),
    following: z.int(),
    posts: z.int(),
    followedByMe: z.boolean(),
    /** Drives the Follow, Requested and Following button. */
    followState: FollowState,
    /** Short bio, empty when they wrote none. */
    bio: z.string(),
    isPrivate: z.boolean(),
    /** True when I may start or continue a message chat with them. */
    canMessage: z.boolean(),
    /** True for a private account I have not been accepted by: no posts are shown. */
    postsHidden: z.boolean(),
    isMe: z.boolean(),
    recentPosts: z.array(FeedPost),
  })
  .openapi("PublicProfile");

/** One person in a followers or following list. Display name and avatar only. */
export const PersonRow = z
  .object({
    id: z.uuid(),
    displayName: z.string(),
    avatarId: z.int().nullable(),
    avatarSeed: z.string().nullable().optional(),
    avatarStyle: z.string().nullable().optional(),
    avatarKey: z.string().nullable().optional(),
    /** Their exam, when they have chosen one. */
    trackCode: z.string().nullable(),
    followedByMe: z.boolean(),
    /** Present on follow requests and suggestions so the button can say Requested. */
    followState: FollowState.optional(),
    isMe: z.boolean(),
  })
  .openapi("PersonRow");

export const PersonPage = z.object({ items: z.array(PersonRow), nextCursor: z.string().nullable() }).openapi("PersonPage");

export const SearchQuery = z.object({
  q: z.string().max(60),
  /** people: learners by display name; posts: posts by words or exam; all: both. */
  type: z.enum(["all", "people", "posts"]).default("all"),
});

/** A person in search results: name, avatar and how I follow them, so each row has a working Follow button. */
export const SearchPerson = z
  .object({
    id: z.uuid(),
    displayName: z.string(),
    avatarId: z.int().nullable(),
    avatarKey: z.string().nullable().optional(),
    followState: FollowState,
  })
  .openapi("SearchPerson");

export const SearchResult = z
  .object({ people: z.array(SearchPerson), posts: z.array(FeedPost) })
  .openapi("SearchResult");

/** My own bio and privacy switches (r29). Private account and messages from anyone both start off. */
export const SocialSettings = z
  .object({ bio: z.string().max(160), isPrivate: z.boolean(), allowDmFromAnyone: z.boolean() })
  .openapi("SocialSettings");

export const PutSocialSettingsBody = z
  .object({ bio: z.string().max(160).optional(), isPrivate: z.boolean().optional(), allowDmFromAnyone: z.boolean().optional() })
  .strict()
  .openapi("PutSocialSettingsBody");

export const FollowRequestAnswerBody = z.object({ accept: z.boolean() }).strict().openapi("FollowRequestAnswerBody");
export const FollowRequestAnswer = z.object({ accepted: z.boolean() }).openapi("FollowRequestAnswer");
export const FollowRequestCount = z.object({ count: z.int() }).openapi("FollowRequestCount");

export const Deleted = z.object({ deleted: z.boolean() }).openapi("Deleted");
export const ReportedResult = z.object({ reported: z.boolean(), caseId: z.uuid() }).openapi("ReportedResult");

// ------------------------------------------------------------------ Desk (plan v2 Phase 4)

export const DeskFeedQuery = z.object({
  cursor: z.string().max(200).nullish(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
  /** Page by position (with filters). When set, the page also reports the total. */
  offset: z.coerce.number().int().min(0).optional(),
  from: z.iso.datetime().optional(),
  to: z.iso.datetime().optional(),
  kind: z.enum(["text", "doubt", "question", "study_log", "milestone", "mock_score"]).optional(),
  trackCode: z.string().max(64).optional(),
  status: z.enum(["visible", "hidden", "reported"]).optional(),
  /** Part of the author display name. */
  author: z.string().max(60).optional(),
  q: z.string().max(100).optional(),
});

export const DeskFeedPost = z
  .object({
    id: z.uuid(),
    kind: z.string(),
    body: z.string(),
    /** How many images the post carries (moderators open the post to see them). */
    imageCount: z.int(),
    images: z.array(PostImage),
    trackCode: z.string().nullable(),
    authorName: z.string(),
    likeCount: z.int(),
    commentCount: z.int(),
    hidden: z.boolean(),
    /** A learner reported it and no moderator has decided yet. */
    reported: z.boolean().default(false),
    createdAt: z.iso.datetime(),
  })
  .openapi("DeskFeedPost");

export const DeskFeedPage = z
  .object({
    items: z.array(DeskFeedPost),
    nextCursor: z.string().nullable(),
    /** Posts matching the filters; only sent when the page was asked for by offset. */
    total: z.int().nullish(),
    guidelines: z.array(z.string()),
  })
  .openapi("DeskFeedPage");

export const DeskFeedHideBody = z
  .object({
    targetKind: z.enum(["post", "post_comment"]),
    targetId: z.uuid(),
    reasonShown: z.string().min(1).max(300),
    internalNote: z.string().max(2000).nullish(),
  })
  .strict()
  .openapi("DeskFeedHideBody");

export const DeskFeedHidden = z
  .object({ caseId: z.uuid(), status: z.string() })
  .openapi("DeskFeedHidden");

export const DeskGrowthSeries = z
  .object({
    key: z.enum(["signups", "activeLearners", "posts", "comments", "focusMinutes", "proPurchases"]),
    label: z.string(),
    points: z.array(z.int()),
    total: z.int(),
    totalKind: z.enum(["sum", "peak"]),
  })
  .openapi("DeskGrowthSeries");

export const DeskGrowth = z
  .object({ days: z.array(z.string()), series: z.array(DeskGrowthSeries), generatedAt: z.iso.datetime() })
  .openapi("DeskGrowth");

// ------------------------------------------------------------------ Badges (release 2.1 app shell)

/** Unread counts for the app shell. Polled about once a minute while the app is open. */
export const MeBadges = z
  .object({
    /** Published Exam Alerts for my exams since I last opened Alerts. */
    alerts: z.int(),
    /** Unread squad chat messages. */
    chats: z.int(),
    /** Unseen in-app notifications (squad nudges). */
    notifications: z.int(),
  })
  .openapi("MeBadges");

export const BadgesSeenBody = z.object({ kind: z.enum(["alerts"]) }).strict().openapi("BadgesSeenBody");
