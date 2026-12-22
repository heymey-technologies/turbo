import { Body, Controller, Get, HttpCode, Inject, Post, Query, Req } from "@nestjs/common";
import {
  DeskChangesQuery,
  DeskNoticeQuery,
  DeskNoticeReadBody,
  DeskQuestionBulkBody,
  DeskQuestionListQuery,
  DeskTourSeenBody,
  MediaSignBody,
} from "@heymey/contracts";
import type { AuditReader } from "@heymey/domain/modules/audit";
import type { QuestionAdminApi } from "@heymey/domain/modules/content";
import type { DeskInboxApi } from "@heymey/domain/modules/liveops";
import { noticeSignals } from "@heymey/domain/modules/liveops";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { DomainError } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { parseCloudinaryUrl, signMediaUpload } from "../../platform/cloudinary.js";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_READER, CLOCK, DESK_INBOX_API, ENV, MODERATION_API, OPS_DESK_API, PAPERS_API, QUESTION_ADMIN_API, REVIEW_API, ROLES_API, SUPPORT_API } from "../../platform/tokens.js";
import type { Clock } from "@heymey/domain/shared";
import type { ModerationApi } from "@heymey/domain/modules/moderation";
import type { OpsDeskApi } from "@heymey/domain/modules/exams";
import type { PapersApi, ReviewApi } from "@heymey/domain/modules/content";
import type { SupportApi } from "@heymey/domain/modules/support";

const CONTENT_ROLES = ["CREATOR", "REVIEWER", "OPS", "ADMIN"];
const iso = (d: Date) => d.toISOString();

/**
 * Desk content tools (release 2.2). Thin: roles are checked here, every rule is in the domain modules. Content editors
 * see and touch only their own questions; reviewers and Ops see all; only reviewers and Admins verify or reject.
 */
@Controller()
export class DeskContentController {
  constructor(
    @Inject(QUESTION_ADMIN_API) private readonly questions: QuestionAdminApi,
    @Inject(DESK_INBOX_API) private readonly inbox: DeskInboxApi,
    @Inject(ENV) private readonly env: ApiEnv,
    @Inject(CLOCK) private readonly clock: Clock,
    @Inject(AUDIT_READER) private readonly audit: AuditReader,
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(SUPPORT_API) private readonly support: SupportApi,
    @Inject(MODERATION_API) private readonly mod: ModerationApi,
    @Inject(REVIEW_API) private readonly review: ReviewApi,
    @Inject(OPS_DESK_API) private readonly ops: OpsDeskApi,
    @Inject(PAPERS_API) private readonly papers: PapersApi,
  ) {}

  private held(req: HmRequest, allowed: string[]) {
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => allowed.includes(r))) throw new DomainError("FORBIDDEN");
    return auth;
  }

  // ------------------------------------------------------------------ questions

  @Get("v1/desk/questions")
  async list(@Req() req: HmRequest, @Query() query: unknown) {
    const auth = this.held(req, CONTENT_ROLES);
    const { offset, limit, ...filter } = parse(DeskQuestionListQuery, query);
    // A content editor who is not also a reviewer, Ops or Admin sees only what they wrote.
    const sees = auth.roles.some((r) => r !== "CREATOR" && CONTENT_ROLES.includes(r));
    const page = await this.questions.list(filter, offset, limit, sees ? null : auth.userId);
    return { ...page, items: page.items.map((i) => ({ ...i, createdAt: iso(i.createdAt) })) };
  }

  @Post("v1/desk/questions/bulk")
  @HttpCode(200)
  bulk(@Req() req: HmRequest, @Body() body: unknown) {
    // The widest role check runs before the body is read, so a role with no access learns nothing about the request shape.
    this.held(req, ["REVIEWER", "OPS", "ADMIN"]);
    const b = parse(DeskQuestionBulkBody, body);
    if (b.action !== "retrack") this.held(req, ["REVIEWER", "ADMIN"]);
    return this.questions.bulk(actorOf(req), b, null);
  }

  // ------------------------------------------------------------------ pictures

  /** A signed Cloudinary upload. The API secret is read here and never returned. */
  @Post("v1/desk/media/sign")
  @HttpCode(200)
  sign(@Req() req: HmRequest, @Body() body: unknown) {
    this.held(req, CONTENT_ROLES);
    const { purpose } = parse(MediaSignBody, body);
    const account = parseCloudinaryUrl(this.env.CLOUDINARY_URL);
    if (!account) throw new DomainError("MEDIA_UPLOADS_DISABLED");
    return signMediaUpload(account, purpose, this.clock.now());
  }

  // ------------------------------------------------------------------ notices

  /** Builds today's notices from the queue counts the caller can read, then writes them. A queue that fails to load is skipped. */
  private async refresh(req: HmRequest) {
    const auth = requireAuth(req);
    const has = (...r: string[]) => auth.roles.includes("ADMIN") || auth.roles.some((x) => r.includes(x));
    const safe = async <T>(on: boolean, load: () => Promise<T>): Promise<T | null> => {
      if (!on) return null;
      try {
        return await load();
      } catch {
        return null;
      }
    };
    const [support, moderation, review, ops, papers] = await Promise.all([
      safe(has("SUPPORT_AGENT"), () => this.support.summary(auth.userId)),
      safe(has("MODERATOR"), () => this.mod.summary()),
      safe(has("REVIEWER"), () => this.review.summary()),
      safe(has("OPS"), () => this.ops.summary()),
      safe(has("OPS"), async () => ({ hidden: (await this.papers.all(null)).counts.hidden })),
    ]);
    await this.inbox.refresh(
      noticeSignals({
        support: support as never,
        moderation: moderation as never,
        review: review as never,
        ops: ops as never,
        papers,
      }),
    );
  }

  @Get("v1/desk/notifications")
  async notices(@Req() req: HmRequest, @Query() query: unknown) {
    const auth = requireAuth(req);
    const q = parse(DeskNoticeQuery, query);
    await this.refresh(req);
    const page = await this.inbox.list(auth.userId, auth.roles, {
      state: q.state,
      type: q.type,
      from: q.from ? new Date(q.from) : undefined,
      to: q.to ? new Date(q.to) : undefined,
      offset: q.offset,
      limit: q.limit,
    });
    return { ...page, items: page.items.map((n) => ({ ...n, createdAt: iso(n.createdAt), updatedAt: iso(n.updatedAt) })) };
  }

  @Get("v1/desk/notifications/unread")
  async unread(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    await this.refresh(req);
    return { unread: await this.inbox.unread(auth.userId, auth.roles) };
  }

  @Post("v1/desk/notifications/read")
  @HttpCode(200)
  read(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    return this.inbox.markRead(auth.userId, auth.roles, parse(DeskNoticeReadBody, body));
  }

  // ------------------------------------------------------------------ tours

  @Get("v1/desk/tours")
  async tours(@Req() req: HmRequest) {
    return { seen: await this.inbox.toursSeen(requireAuth(req).userId) };
  }

  @Post("v1/desk/tours/seen")
  @HttpCode(200)
  async seen(@Req() req: HmRequest, @Body() body: unknown) {
    return { seen: await this.inbox.markTourSeen(requireAuth(req).userId, parse(DeskTourSeenBody, body).tour) };
  }

  // ------------------------------------------------------------------ change trail

  @Get("v1/desk/ops/changes")
  async changes(@Req() req: HmRequest, @Query() query: unknown) {
    this.held(req, ["OPS", "ADMIN"]);
    const q = parse(DeskChangesQuery, query);
    const page = await this.audit.search({ target: `${q.kind}:${q.key}`, limit: q.limit });
    const staff = new Map((await this.roles.listStaff()).map((m) => [m.userId, m.email]));
    return {
      items: page.items
        .filter((r) => r.target === `${q.kind}:${q.key}`)
        .map((r) => ({
          at: iso(r.at),
          by: r.actorId ? (staff.get(r.actorId) ?? null) : null,
          action: r.action,
          before: r.before ?? null,
          after: r.after ?? null,
        })),
    };
  }
}
