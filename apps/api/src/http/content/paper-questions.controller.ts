import { createHash, timingSafeEqual } from "node:crypto";
import { Body, Controller, Get, Headers, HttpCode, Inject, Param, Patch, Post, Query, Req } from "@nestjs/common";
import {
  ContentPublishBody,
  DeskAutomationQuery,
  DeskAutomationUndoBody,
  DeskPaperBulkFilter,
  PaperAutoPublishBody,
  PaperSetQuery,
  DeskPaperAutoApproveBody,
  DeskPaperQuestionDecision,
  DeskPaperQuestionPatch,
  DeskPaperQuestionQuery,
  DeskPaperSourceEnableBody,
  DeskPaperAddBody,
  DeskPaperAssignBody,
  DeskUnplacedQuery,
  DeskPaperTopicBody,
  PAPERS_SECRET_HEADER,
  PaperQuestionIngestBody,
  PaperQuestionsQuery,
  z,
} from "@heymey/contracts";
import type { PaperPipelineApi, PaperQuestionsApi } from "@heymey/domain/modules/content";
import { DomainError } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { ENV, PAPER_PIPELINE_API, PAPER_QUESTIONS_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const digest = (v: string) => createHash("sha256").update(v, "utf8").digest();

/**
 * Questions read from official papers (r21 bolt D). The papers service reports drafts with the shared secret; Desk
 * reviewers edit, approve or reject; learners see only approved ones.
 */
@Controller()
export class PaperQuestionsController {
  constructor(
    @Inject(PAPER_QUESTIONS_API) private readonly api: PaperQuestionsApi,
    @Inject(PAPER_PIPELINE_API) private readonly pipeline: PaperPipelineApi,
    @Inject(ENV) private readonly env: ApiEnv,
  ) {}

  private reviewer(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => r === "REVIEWER" || r === "OPS" || r === "ADMIN")) throw new DomainError("FORBIDDEN");
  }

  private ops(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => r === "OPS" || r === "ADMIN")) throw new DomainError("FORBIDDEN");
  }

  @Post("v1/internal/papers/questions")
  @HttpCode(200)
  ingest(@Headers(PAPERS_SECRET_HEADER) secret: string | undefined, @Body() body: unknown) {
    const expected = this.env.PAPERS_SERVICE_SECRET;
    if (!expected || !secret || !timingSafeEqual(digest(expected), digest(secret))) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    return this.api.ingest(parse(PaperQuestionIngestBody, body).items);
  }

  /** Papers service, daily: publishes auto-checked questions only when papers.auto_publish is 1 (D-2026-12-02-02). */
  @Post("v1/internal/papers/auto-publish")
  @HttpCode(200)
  autoPublish(@Headers(PAPERS_SECRET_HEADER) secret: string | undefined, @Body() body: unknown) {
    const expected = this.env.PAPERS_SERVICE_SECRET;
    if (!expected || !secret || !timingSafeEqual(digest(expected), digest(secret))) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    return this.api.autoPublish(parse(PaperAutoPublishBody, body));
  }

  @Post("v1/desk/paper-questions/bulk-verify")
  @HttpCode(200)
  bulkVerify(@Req() req: HmRequest, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.bulkVerify(actorOf(req), parse(DeskPaperBulkFilter, body));
  }

  @Post("v1/desk/paper-questions/bulk-unpublish")
  @HttpCode(200)
  bulkUnpublish(@Req() req: HmRequest, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.bulkUnpublish(actorOf(req), parse(DeskPaperBulkFilter, body));
  }

  /** R30 Ops: Content coverage per exam, sorted by the largest gap. */
  @Get("v1/desk/ops/content-coverage")
  contentCoverage(@Req() req: HmRequest) {
    this.ops(req);
    return this.api.contentCoverage();
  }

  /** R30 Ops: one chunk of bulk publishing for one exam. Topics: OPS or ADMIN; lessons and questions: ADMIN (checked in the domain). */
  @Post("v1/desk/ops/content-publish")
  @HttpCode(200)
  contentPublish(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    const auth = requireAuth(req);
    return this.api.contentPublish(actorOf(req), auth.roles, parse(ContentPublishBody, body));
  }

  @Get("v1/desk/automation-log")
  automationLog(@Req() req: HmRequest, @Query() query: unknown) {
    this.ops(req);
    return this.api.automationLog(parse(DeskAutomationQuery, query));
  }

  @Post("v1/desk/automation-log/undo")
  @HttpCode(200)
  undoAutomation(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    return this.api.undoAutomation(actorOf(req), parse(DeskAutomationUndoBody, body).ids);
  }

  /** UPSC Mains and other descriptive stages: the official papers of one year, read-only (no mock on a phone). */
  @Get("v1/papers/sets")
  paperSet(@Req() req: HmRequest, @Query() query: unknown) {
    requireAuth(req);
    return this.api.paperSet(parse(PaperSetQuery, query));
  }

  @Get("v1/desk/paper-questions")
  list(@Req() req: HmRequest, @Query() query: unknown) {
    this.reviewer(req);
    return this.api.list(parse(DeskPaperQuestionQuery, query));
  }

  /** One reviewer click approves the auto-checked batch; the service never approves on its own. */
  @Post("v1/desk/paper-questions/approve-auto-checked")
  @HttpCode(200)
  approveAutoChecked(@Req() req: HmRequest, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.approveAutoChecked(actorOf(req), parse(DeskPaperAutoApproveBody, body));
  }

  @Patch("v1/desk/paper-questions/:id")
  update(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.patch(actorOf(req), parse(Uuid, id), parse(DeskPaperQuestionPatch, body));
  }

  @Post("v1/desk/paper-questions/:id/decision")
  @HttpCode(200)
  decide(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    this.reviewer(req);
    return this.api.decide(actorOf(req), parse(Uuid, id), parse(DeskPaperQuestionDecision, body));
  }

  @Post("v1/desk/paper-questions/:id/topic")
  @HttpCode(200)
  topic(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    this.reviewer(req);
    return this.pipeline.confirmTopic(actorOf(req), parse(Uuid, id), parse(DeskPaperTopicBody, body).topicId);
  }

  @Get("v1/desk/paper-sources")
  sources(@Req() req: HmRequest) {
    this.ops(req);
    return this.pipeline.sources();
  }

  @Post("v1/desk/paper-sources/:id/enabled")
  @HttpCode(200)
  setEnabled(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    this.ops(req);
    return this.pipeline.setEnabled(actorOf(req), id.slice(0, 64), parse(DeskPaperSourceEnableBody, body).enabled);
  }

  @Post("v1/desk/paper-sources/:id/run")
  @HttpCode(200)
  run(@Req() req: HmRequest, @Param("id") id: string) {
    this.ops(req);
    return this.pipeline.runNow(actorOf(req), id.slice(0, 64));
  }

  @Get("v1/desk/papers/coverage")
  coverage(@Req() req: HmRequest) {
    this.ops(req);
    return this.pipeline.coverage();
  }

  @Get("v1/desk/papers/unplaced")
  unplaced(@Req() req: HmRequest, @Query() query: unknown) {
    this.ops(req);
    return this.pipeline.unplaced(parse(DeskUnplacedQuery, query));
  }

  @Post("v1/desk/papers/assign")
  @HttpCode(200)
  assign(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    return this.pipeline.assign(actorOf(req), parse(DeskPaperAssignBody, body));
  }

  /** Enqueue only: the papers service downloads it on its next tick, so this request never waits on Render. */
  @Post("v1/desk/papers/add")
  @HttpCode(200)
  add(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    return this.pipeline.addPaper(actorOf(req), parse(DeskPaperAddBody, body));
  }

  @Get("v1/papers/questions")
  forLearners(@Req() req: HmRequest, @Query() query: unknown) {
    requireAuth(req);
    return this.api.forLearners(parse(PaperQuestionsQuery, query));
  }
}
