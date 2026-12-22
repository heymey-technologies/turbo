import { Body, Controller, Get, HttpCode, Inject, Param, Patch, Post, Req } from "@nestjs/common";
import { DeskSubjectCreate, DeskSubjectPatch, DeskTopicCreate, DeskTopicPatch, ExamCode, z } from "@heymey/contracts";
import type { SyllabusDeskApi } from "@heymey/domain/modules/syllabus";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { SYLLABUS_DESK_API } from "../../platform/tokens.js";

const Code = z.string().regex(/^[a-z0-9-]{2,40}$/);
const Id = z.uuid();

/** Desk syllabus editor (r21 bolt B). OPS, CREATOR or ADMIN edit; lesson drafts need CREATOR or ADMIN. All writes are audited. */
@Controller()
export class SyllabusDeskController {
  constructor(@Inject(SYLLABUS_DESK_API) private readonly desk: SyllabusDeskApi) {}

  private staff(req: HmRequest, roles: string[]) {
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => roles.includes(r))) throw new DomainError("FORBIDDEN");
  }

  @Get("v1/desk/syllabus/:examCode")
  syllabus(@Req() req: HmRequest, @Param("examCode") examCode: string) {
    this.staff(req, ["OPS", "CREATOR", "ADMIN"]);
    return this.desk.syllabus(parse(ExamCode, examCode));
  }

  @Post("v1/desk/syllabus/subjects")
  @HttpCode(201)
  createSubject(@Req() req: HmRequest, @Body() body: unknown) {
    this.staff(req, ["OPS", "ADMIN"]);
    return this.desk.createSubject(actorOf(req), parse(DeskSubjectCreate, body));
  }

  @Patch("v1/desk/syllabus/subjects/:code")
  updateSubject(@Req() req: HmRequest, @Param("code") code: string, @Body() body: unknown) {
    this.staff(req, ["OPS", "ADMIN"]);
    return this.desk.updateSubject(actorOf(req), parse(Code, code), parse(DeskSubjectPatch, body));
  }

  @Post("v1/desk/syllabus/topics")
  @HttpCode(201)
  createTopic(@Req() req: HmRequest, @Body() body: unknown) {
    this.staff(req, ["OPS", "CREATOR", "ADMIN"]);
    return this.desk.createTopic(actorOf(req), parse(DeskTopicCreate, body));
  }

  @Patch("v1/desk/syllabus/topics/:topicId")
  updateTopic(@Req() req: HmRequest, @Param("topicId") id: string, @Body() body: unknown) {
    this.staff(req, ["OPS", "CREATOR", "ADMIN"]);
    return this.desk.updateTopic(actorOf(req), parse(Id, id), parse(DeskTopicPatch, body));
  }

  @Post("v1/desk/syllabus/topics/:topicId/lesson-draft")
  @HttpCode(201)
  draft(@Req() req: HmRequest, @Param("topicId") id: string) {
    this.staff(req, ["CREATOR", "ADMIN"]);
    return this.desk.draftLesson(actorOf(req), parse(Id, id));
  }
}
