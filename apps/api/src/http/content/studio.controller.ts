import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { SaveLessonBody, SaveQuestionBody, StudioImportBody, StudioListQuery, StudioSubmitBody, StudioTopicsQuery, z } from "@heymey/contracts";
import type { StudioApi } from "@heymey/domain/modules/content";
import { DomainError, type Actor } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { STUDIO_API } from "../../platform/tokens.js";

const Uuid = z.uuid();

/** Studio (BOLT-0127). Thin: the CREATOR or ADMIN check is here; ownership and drafts-only rules are in the domain. */
@Controller()
export class StudioController {
  constructor(@Inject(STUDIO_API) private readonly studio: StudioApi) {}

  /** The actor, with role ADMIN when the caller holds it (Admins see and edit every draft). */
  private creator(req: HmRequest): Actor {
    const auth = requireAuth(req);
    const admin = auth.roles.includes("ADMIN");
    if (!admin && !auth.roles.includes("CREATOR")) throw new DomainError("FORBIDDEN");
    return { ...actorOf(req), role: admin ? "ADMIN" : "CREATOR" };
  }

  @Get("v1/desk/studio/summary")
  summary(@Req() req: HmRequest) {
    return this.studio.counts(this.creator(req));
  }

  @Get("v1/desk/studio/items")
  async items(@Req() req: HmRequest, @Query() query: unknown) {
    const actor = this.creator(req);
    const q = parse(StudioListQuery, query);
    const page = await this.studio.list(actor, q.status ?? null, q.offset, q.limit);
    return { items: page.items.map((i) => ({ ...i, updatedAt: i.updatedAt.toISOString() })), total: page.total };
  }

  @Get("v1/desk/studio/topics")
  async topics(@Req() req: HmRequest, @Query() query: unknown) {
    // Reviewers and Ops need the topic list too (question filters and moving questions), so it is not creator-only.
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => ["CREATOR", "REVIEWER", "OPS", "ADMIN"].includes(r))) throw new DomainError("FORBIDDEN");
    return { topics: await this.studio.topics(parse(StudioTopicsQuery, query).examCode) };
  }

  @Get("v1/desk/studio/questions/:questionId")
  async question(@Req() req: HmRequest, @Param("questionId") id: string) {
    const q = await this.studio.question(this.creator(req), parse(Uuid, id));
    return { ...q, createdAt: q.createdAt.toISOString() };
  }

  @Get("v1/desk/studio/lessons/:lessonId")
  async lesson(@Req() req: HmRequest, @Param("lessonId") id: string) {
    const l = await this.studio.lesson(this.creator(req), parse(Uuid, id));
    return { ...l, createdAt: l.createdAt.toISOString() };
  }

  @Post("v1/desk/studio/questions")
  @HttpCode(200)
  saveQuestion(@Req() req: HmRequest, @Body() body: unknown) {
    const actor = this.creator(req);
    const b = parse(SaveQuestionBody, body);
    return this.studio.saveQuestion(actor, b.draft, b.id ?? undefined, b.submit);
  }

  @Post("v1/desk/studio/lessons")
  @HttpCode(200)
  saveLesson(@Req() req: HmRequest, @Body() body: unknown) {
    const actor = this.creator(req);
    const b = parse(SaveLessonBody, body);
    return this.studio.saveLesson(actor, b.draft, b.id ?? undefined, b.submit);
  }

  @Post("v1/desk/studio/submit")
  @HttpCode(200)
  submit(@Req() req: HmRequest, @Body() body: unknown) {
    const actor = this.creator(req);
    const b = parse(StudioSubmitBody, body);
    return this.studio.submit(actor, b.kind, b.id);
  }

  @Post("v1/desk/studio/import")
  @HttpCode(200)
  import(@Req() req: HmRequest, @Body() body: unknown) {
    return this.studio.importQuestions(this.creator(req), parse(StudioImportBody, body).questions);
  }
}
