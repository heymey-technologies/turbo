import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { ReportStatusBody, ReviewDecisionBody, ReviewQueueQuery, ReviewReportQuery, z } from "@heymey/contracts";
import type { ReviewApi } from "@heymey/domain/modules/content";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { REVIEW_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = <T extends { createdAt: Date }>(x: T) => ({ ...x, createdAt: x.createdAt.toISOString() });

/** Review Desk (BOLT-0126). Thin: the REVIEWER or ADMIN check is here; decisions are audited in the content module. */
@Controller()
export class ReviewController {
  constructor(@Inject(REVIEW_API) private readonly review: ReviewApi) {}

  private reviewer(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("REVIEWER") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/desk/review/summary")
  summary(@Req() req: HmRequest) {
    this.reviewer(req);
    return this.review.summary();
  }

  @Get("v1/desk/review/queue")
  async queue(@Req() req: HmRequest, @Query() query: unknown) {
    this.reviewer(req);
    const page = await this.review.queue(parse(ReviewQueueQuery, query));
    return { items: page.items.map(iso), total: page.total };
  }

  @Get("v1/desk/review/questions/:questionId")
  async question(@Req() req: HmRequest, @Param("questionId") id: string) {
    this.reviewer(req);
    return iso(await this.review.question(parse(Uuid, id)));
  }

  @Get("v1/desk/review/lessons/:lessonId")
  async lesson(@Req() req: HmRequest, @Param("lessonId") id: string) {
    this.reviewer(req);
    return iso(await this.review.lesson(parse(Uuid, id)));
  }

  @Post("v1/desk/review/decisions")
  @HttpCode(200)
  decide(@Req() req: HmRequest, @Body() body: unknown) {
    this.reviewer(req);
    return this.review.decide(actorOf(req), parse(ReviewDecisionBody, body));
  }

  @Get("v1/desk/review/reports")
  async reports(@Req() req: HmRequest, @Query() query: unknown) {
    this.reviewer(req);
    const q = parse(ReviewReportQuery, query);
    const page = await this.review.reports(q.status ?? null, q.offset, q.limit);
    return { items: page.items.map(iso), total: page.total };
  }

  @Post("v1/desk/review/reports/:reportId/status")
  @HttpCode(200)
  setReportStatus(@Req() req: HmRequest, @Param("reportId") id: string, @Body() body: unknown) {
    this.reviewer(req);
    return this.review.setReportStatus(actorOf(req), parse(Uuid, id), parse(ReportStatusBody, body).status);
  }
}
