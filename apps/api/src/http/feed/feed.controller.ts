import { Body, Controller, Delete, Get, HttpCode, Inject, Param, Patch, Post, Put, Query, Req } from "@nestjs/common";
import {
  CommentBody,
  CreatePostBody,
  DeskFeedBulkBody,
  DeskFeedHideBody,
  DeskFeedQuery,
  EditPostBody,
  FeedQuery,
  FollowRequestAnswerBody,
  PageQuery,
  PostUploadBody,
  PostViewsBody,
  PutSocialSettingsBody,
  ReactBody,
  ReportPostBody,
  SearchQuery,
  SharePostBody,
  ToggleBody,
  z,
} from "@heymey/contracts";
import type { FeedApi } from "@heymey/domain/modules/feed";
import { GUIDELINES, type ModerationApi } from "@heymey/domain/modules/moderation";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { FEED_API, MODERATION_API } from "../../platform/tokens.js";
import { bulkFeed } from "./desk-feed-bulk.js";

const Uuid = z.uuid();

/** The learners' feed (plan v2 Phase 2). Thin: every rule lives in the feed module. */
@Controller()
export class FeedController {
  constructor(
    @Inject(FEED_API) private readonly feed: FeedApi,
    @Inject(MODERATION_API) private readonly mod: ModerationApi,
  ) {}

  private moderator(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("MODERATOR") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  /** Desk Feed (plan v2 Phase 4): newest posts, read-only. */
  @Get("v1/desk/feed")
  async deskFeed(@Req() req: HmRequest, @Query() query: unknown) {
    this.moderator(req);
    const q = parse(DeskFeedQuery, query);
    // With an offset (or any filter) the page is searched and counted; without, the newest-first cursor page is used.
    const filtered = q.offset !== undefined || q.from || q.to || q.kind || q.trackCode || q.status || q.author || q.q;
    if (filtered) {
      const page = await this.feed.deskSearch({
        from: q.from ? new Date(q.from) : undefined,
        to: q.to ? new Date(q.to) : undefined,
        kind: q.kind,
        trackCode: q.trackCode,
        status: q.status,
        author: q.author,
        q: q.q,
        offset: q.offset ?? 0,
        limit: q.limit,
      });
      return { ...page, nextCursor: null, guidelines: [...GUIDELINES] };
    }
    return { ...(await this.feed.deskRecent({ cursor: q.cursor ?? null, limit: q.limit })), guidelines: [...GUIDELINES] };
  }

  /** Hide or restore up to 100 posts, each through the same audited path as a single hide. */
  @Post("v1/desk/feed/bulk")
  @HttpCode(200)
  deskBulk(@Req() req: HmRequest, @Body() body: unknown) {
    this.moderator(req);
    return bulkFeed({ feed: this.feed, mod: this.mod }, actorOf(req), parse(DeskFeedBulkBody, body));
  }

  /** The feed supplies the trusted snapshot and author; moderation files, decides and audits the hide. */
  @Post("v1/desk/feed/hide")
  @HttpCode(200)
  async deskHide(@Req() req: HmRequest, @Body() body: unknown) {
    this.moderator(req);
    const b = parse(DeskFeedHideBody, body);
    const target = await this.feed.moderationTarget(b.targetKind, b.targetId);
    const r = await this.mod.staffHide(actorOf(req), { ...target, reasonShown: b.reasonShown, internalNote: b.internalNote ?? null });
    return { caseId: r.id, status: r.status };
  }

  @Get("v1/feed")
  list(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(FeedQuery, query);
    return this.feed.feed(requireAuth(req).userId, { tab: q.tab, cursor: q.cursor ?? null, limit: q.limit });
  }

  @Post("v1/posts")
  @HttpCode(200)
  create(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.create(requireAuth(req).userId, parse(CreatePostBody, body));
  }

  @Post("v1/posts/uploads")
  @HttpCode(200)
  upload(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.requestUpload(requireAuth(req).userId, parse(PostUploadBody, body));
  }

  @Post("v1/posts/views")
  @HttpCode(200)
  views(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.recordViews(requireAuth(req).userId, parse(PostViewsBody, body).postIds);
  }

  @Post("v1/posts/share")
  @HttpCode(200)
  share(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.share(requireAuth(req).userId, parse(SharePostBody, body));
  }

  @Post("v1/posts/report")
  @HttpCode(200)
  report(@Req() req: HmRequest, @Body() body: unknown) {
    const b = parse(ReportPostBody, body);
    return this.feed.report(requireAuth(req).userId, { kind: b.targetKind, id: b.targetId }, b.reason, b.note ?? null);
  }

  @Get("v1/posts/:postId")
  get(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.get(requireAuth(req).userId, parse(Uuid, id));
  }

  @Delete("v1/posts/:postId")
  remove(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.remove(requireAuth(req).userId, parse(Uuid, id));
  }

  @Patch("v1/posts/:postId")
  edit(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.edit(requireAuth(req).userId, parse(Uuid, id), parse(EditPostBody, body).body);
  }

  @Get("v1/boost/offer")
  boostOffer(@Req() req: HmRequest) {
    return this.feed.boostOffer(requireAuth(req).userId);
  }

  @Post("v1/posts/:postId/boost")
  @HttpCode(200)
  boost(@Req() req: HmRequest, @Param("postId") id: string) {
    const key = req.headers["idempotency-key"];
    return this.feed.boost(requireAuth(req).userId, parse(Uuid, id), typeof key === "string" && key ? key : "none");
  }

  @Get("v1/posts/:postId/boost")
  boostStatus(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.boostStatus(requireAuth(req).userId, parse(Uuid, id));
  }

  @Post("v1/posts/:postId/like")
  @HttpCode(200)
  like(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.like(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Post("v1/posts/:postId/react")
  @HttpCode(200)
  react(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.react(requireAuth(req).userId, parse(Uuid, id), parse(ReactBody, body).type);
  }

  @Post("v1/posts/:postId/save")
  @HttpCode(200)
  save(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.save(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Post("v1/posts/:postId/repost")
  @HttpCode(200)
  repost(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.repost(requireAuth(req).userId, parse(Uuid, id));
  }

  @Delete("v1/posts/:postId/repost")
  unrepost(@Req() req: HmRequest, @Param("postId") id: string) {
    return this.feed.unrepost(requireAuth(req).userId, parse(Uuid, id));
  }

  @Get("v1/me/saved-posts")
  saved(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.saved(requireAuth(req).userId, { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Get("v1/posts/:postId/comments")
  comments(@Req() req: HmRequest, @Param("postId") id: string, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.comments(requireAuth(req).userId, parse(Uuid, id), { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Post("v1/posts/:postId/comments")
  @HttpCode(200)
  comment(@Req() req: HmRequest, @Param("postId") id: string, @Body() body: unknown) {
    return this.feed.comment(requireAuth(req).userId, parse(Uuid, id), parse(CommentBody, body).body);
  }

  @Get("v1/comments/:commentId/replies")
  replies(@Req() req: HmRequest, @Param("commentId") id: string, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.replies(requireAuth(req).userId, parse(Uuid, id), { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Post("v1/comments/:commentId/replies")
  @HttpCode(200)
  reply(@Req() req: HmRequest, @Param("commentId") id: string, @Body() body: unknown) {
    return this.feed.reply(requireAuth(req).userId, parse(Uuid, id), parse(CommentBody, body).body);
  }

  @Post("v1/comments/:commentId/like")
  @HttpCode(200)
  likeComment(@Req() req: HmRequest, @Param("commentId") id: string, @Body() body: unknown) {
    return this.feed.likeComment(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Delete("v1/comments/:commentId")
  removeComment(@Req() req: HmRequest, @Param("commentId") id: string) {
    return this.feed.removeComment(requireAuth(req).userId, parse(Uuid, id));
  }

  @Get("v1/people/:userId/followers")
  followers(@Req() req: HmRequest, @Param("userId") id: string, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.followers(requireAuth(req).userId, parse(Uuid, id), { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Get("v1/people/:userId/following")
  following(@Req() req: HmRequest, @Param("userId") id: string, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.following(requireAuth(req).userId, parse(Uuid, id), { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Post("v1/people/:userId/follow")
  @HttpCode(200)
  follow(@Req() req: HmRequest, @Param("userId") id: string, @Body() body: unknown) {
    return this.feed.follow(requireAuth(req).userId, parse(Uuid, id), parse(ToggleBody, body).on);
  }

  @Get("v1/people/suggested")
  suggested(@Req() req: HmRequest) {
    return this.feed.suggested(requireAuth(req).userId);
  }

  @Get("v1/me/social")
  mySocial(@Req() req: HmRequest) {
    return this.feed.mySocial(requireAuth(req).userId);
  }

  @Put("v1/me/social")
  @HttpCode(200)
  saveSocial(@Req() req: HmRequest, @Body() body: unknown) {
    return this.feed.saveSocial(requireAuth(req).userId, parse(PutSocialSettingsBody, body));
  }

  @Get("v1/me/follow-requests")
  followRequests(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(PageQuery, query);
    return this.feed.followRequests(requireAuth(req).userId, { cursor: q.cursor ?? null, limit: q.limit });
  }

  @Get("v1/me/follow-requests/count")
  async followRequestCount(@Req() req: HmRequest) {
    return { count: await this.feed.followRequestCount(requireAuth(req).userId) };
  }

  @Post("v1/me/follow-requests/:userId")
  @HttpCode(200)
  answerFollowRequest(@Req() req: HmRequest, @Param("userId") id: string, @Body() body: unknown) {
    return this.feed.answerFollowRequest(requireAuth(req).userId, parse(Uuid, id), parse(FollowRequestAnswerBody, body).accept);
  }

  @Get("v1/people/:userId")
  profile(@Req() req: HmRequest, @Param("userId") id: string) {
    return this.feed.profile(requireAuth(req).userId, parse(Uuid, id));
  }

  @Get("v1/search")
  search(@Req() req: HmRequest, @Query() query: unknown) {
    const q = parse(SearchQuery, query);
    return this.feed.search(requireAuth(req).userId, q.q, q.type);
  }
}
