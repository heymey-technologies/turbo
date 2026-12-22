import { Body, Controller, Get, Headers, HttpCode, Inject, Param, Post, Req } from "@nestjs/common";
import {
  CreateGuardianRequestBody,
  DeskGuardianRevokeBody,
  GuardianApproveBody,
  GuardianDeclineBody,
  GuardianDeleteChildBody,
  z,
} from "@heymey/contracts";
import type { GuardianApi } from "@heymey/domain/modules/guardian";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, requireAuth, type HmRequest } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { GUARDIAN_API } from "../../platform/tokens.js";

const Uuid = z.uuid();

/** Guardians and under-18 accounts (plan v2 Phase 7). Thin: every rule lives in the guardian module. */
@Controller()
export class GuardianController {
  constructor(@Inject(GUARDIAN_API) private readonly guardian: GuardianApi) {}

  private agent(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("SUPPORT_AGENT") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/guardian/notice")
  notice() {
    return this.guardian.notice();
  }

  @Post("v1/guardian/requests")
  @HttpCode(200)
  create(@Body() body: unknown) {
    return this.guardian.createRequest(parse(CreateGuardianRequestBody, body));
  }

  @Get("v1/guardian/requests/status")
  status(@Headers("x-guardian-pairing") pairing: string | undefined) {
    return this.guardian.requestStatus(pairing ?? "");
  }

  @Post("v1/guardian/approve")
  @HttpCode(200)
  approve(@Req() req: HmRequest, @Body() body: unknown) {
    return this.guardian.approve(requireAuth(req).userId, parse(GuardianApproveBody, body));
  }

  @Post("v1/guardian/decline")
  @HttpCode(200)
  decline(@Req() req: HmRequest, @Body() body: unknown) {
    return this.guardian.decline(requireAuth(req).userId, parse(GuardianDeclineBody, body).code);
  }

  @Get("v1/guardian/children")
  children(@Req() req: HmRequest) {
    return this.guardian.listChildren(requireAuth(req).userId);
  }

  @Get("v1/guardian/children/:childId/summary")
  summary(@Req() req: HmRequest, @Param("childId") childId: string) {
    return this.guardian.childSummary(requireAuth(req).userId, parse(Uuid, childId));
  }

  @Post("v1/guardian/children/:childId/pause")
  @HttpCode(200)
  pause(@Req() req: HmRequest, @Param("childId") childId: string) {
    return this.guardian.pause(requireAuth(req).userId, parse(Uuid, childId));
  }

  @Post("v1/guardian/children/:childId/resume")
  @HttpCode(200)
  resume(@Req() req: HmRequest, @Param("childId") childId: string) {
    return this.guardian.resume(requireAuth(req).userId, parse(Uuid, childId));
  }

  @Post("v1/guardian/children/:childId/delete")
  @HttpCode(200)
  remove(@Req() req: HmRequest, @Param("childId") childId: string, @Body() body: unknown) {
    return this.guardian.deleteChild(requireAuth(req).userId, parse(Uuid, childId), parse(GuardianDeleteChildBody, body).code);
  }

  @Get("v1/me/guardian")
  mine(@Req() req: HmRequest) {
    return this.guardian.myGuardian(requireAuth(req).userId);
  }

  @Get("v1/desk/guardian/:childId")
  deskLink(@Req() req: HmRequest, @Param("childId") childId: string) {
    this.agent(req);
    return this.guardian.deskLink(parse(Uuid, childId));
  }

  @Post("v1/desk/guardian/:childId/revoke")
  @HttpCode(200)
  deskRevoke(@Req() req: HmRequest, @Param("childId") childId: string, @Body() body: unknown) {
    this.agent(req);
    return this.guardian.deskRevoke(actorOf(req), parse(Uuid, childId), parse(DeskGuardianRevokeBody, body).reason);
  }
}
