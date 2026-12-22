import { Body, Controller, Get, HttpCode, Inject, Param, Post, Req } from "@nestjs/common";
import {
  AddInstitutionAdminBody,
  CreateBatchBody,
  CreateInstitutionBody,
  CreateSeatPlanBody,
  InstituteCodeBody,
  JoinInstituteBody,
  RotateInviteBody,
  SeatPlanCheckoutBody,
  UpdateBatchBody,
  UpdateInstitutionBody,
  z,
} from "@heymey/contracts";
import type { Caller, InstitutionsApi } from "@heymey/domain/modules/institutions";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { INSTITUTIONS_API } from "../../platform/tokens.js";

const Id = z.uuid();

/**
 * Institutions and seat plans (plan v2 Phase 8). Thin: the institutions module decides who may touch which institution
 * from the database on every call, so nothing here trusts a role claim for scope.
 */
@Controller()
export class InstitutionsController {
  constructor(@Inject(INSTITUTIONS_API) private readonly institutions: InstitutionsApi) {}

  private caller(req: HmRequest): Caller {
    const a = requireAuth(req);
    return { userId: a.userId, role: a.roles[0] ?? "ASPIRANT", roles: a.roles, ip: req.ip, requestId: String(req.id) };
  }

  // ------------------------------------------------------------------------------------------ learner

  @Post("v1/institutes/preview")
  @HttpCode(200)
  preview(@Req() req: HmRequest, @Body() body: unknown) {
    return this.institutions.preview(requireAuth(req).userId, parse(InstituteCodeBody, body).code);
  }

  @Post("v1/institutes/join")
  @HttpCode(200)
  join(@Req() req: HmRequest, @Body() body: unknown) {
    return this.institutions.join(requireAuth(req).userId, parse(JoinInstituteBody, body));
  }

  @Get("v1/me/institute")
  mine(@Req() req: HmRequest) {
    return this.institutions.mine(requireAuth(req).userId);
  }

  @Post("v1/me/institute/leave")
  @HttpCode(200)
  leave(@Req() req: HmRequest) {
    return this.institutions.leave(requireAuth(req).userId);
  }

  // ------------------------------------------------------------------------------------------ Desk

  @Get("v1/desk/institutions")
  list(@Req() req: HmRequest) {
    return this.institutions.list(this.caller(req));
  }

  @Post("v1/desk/institutions")
  @HttpCode(200)
  create(@Req() req: HmRequest, @Body() body: unknown) {
    return this.institutions.create(this.caller(req), parse(CreateInstitutionBody, body));
  }

  @Get("v1/desk/institutions/:institutionId")
  get(@Req() req: HmRequest, @Param("institutionId") id: string) {
    return this.institutions.get(this.caller(req), parse(Id, id));
  }

  @Post("v1/desk/institutions/:institutionId")
  @HttpCode(200)
  update(@Req() req: HmRequest, @Param("institutionId") id: string, @Body() body: unknown) {
    return this.institutions.update(this.caller(req), parse(Id, id), parse(UpdateInstitutionBody, body));
  }

  @Post("v1/desk/institutions/:institutionId/batches")
  @HttpCode(200)
  createBatch(@Req() req: HmRequest, @Param("institutionId") id: string, @Body() body: unknown) {
    return this.institutions.createBatch(this.caller(req), parse(Id, id), parse(CreateBatchBody, body));
  }

  @Post("v1/desk/institutions/:institutionId/batches/:batchId")
  @HttpCode(200)
  updateBatch(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("batchId") batchId: string, @Body() body: unknown) {
    return this.institutions.updateBatch(this.caller(req), parse(Id, id), parse(Id, batchId), parse(UpdateBatchBody, body));
  }

  @Post("v1/desk/institutions/:institutionId/batches/:batchId/invite")
  @HttpCode(200)
  rotate(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("batchId") batchId: string, @Body() body: unknown) {
    return this.institutions.rotateInvite(this.caller(req), parse(Id, id), parse(Id, batchId), parse(RotateInviteBody, body ?? {}).expiresInDays);
  }

  /** Online seat purchase. Scope (this institution only) and the amount are decided in the module, never here. */
  @Post("v1/institutes/:institutionId/seat-plans/checkout")
  @HttpCode(200)
  checkoutPlan(@Req() req: HmRequest, @Param("institutionId") id: string, @Body() body: unknown) {
    return this.institutions.checkoutSeatPlan(this.caller(req), parse(Id, id), parse(SeatPlanCheckoutBody, body));
  }

  @Post("v1/desk/institutions/:institutionId/seat-plans")
  @HttpCode(200)
  createPlan(@Req() req: HmRequest, @Param("institutionId") id: string, @Body() body: unknown) {
    return this.institutions.createSeatPlan(this.caller(req), parse(Id, id), parse(CreateSeatPlanBody, body));
  }

  @Post("v1/desk/institutions/:institutionId/seat-plans/:planId/cancel")
  @HttpCode(200)
  cancelPlan(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("planId") planId: string) {
    return this.institutions.cancelSeatPlan(this.caller(req), parse(Id, id), parse(Id, planId));
  }

  @Post("v1/desk/institutions/:institutionId/admins")
  @HttpCode(200)
  addAdmin(@Req() req: HmRequest, @Param("institutionId") id: string, @Body() body: unknown) {
    return this.institutions.addAdmin(this.caller(req), parse(Id, id), parse(AddInstitutionAdminBody, body).email);
  }

  @Post("v1/desk/institutions/:institutionId/admins/:userId/remove")
  @HttpCode(200)
  removeAdmin(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("userId") userId: string) {
    return this.institutions.removeAdmin(this.caller(req), parse(Id, id), parse(Id, userId));
  }

  @Post("v1/desk/institutions/:institutionId/seats/:seatId/remove")
  @HttpCode(200)
  removeSeat(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("seatId") seatId: string) {
    return this.institutions.removeSeat(this.caller(req), parse(Id, id), parse(Id, seatId));
  }

  @Get("v1/desk/institutions/:institutionId/batches/:batchId/progress")
  progress(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("batchId") batchId: string) {
    return this.institutions.progress(this.caller(req), parse(Id, id), parse(Id, batchId));
  }

  @Get("v1/desk/institutions/:institutionId/batches/:batchId/export")
  export(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("batchId") batchId: string) {
    return this.institutions.exportProgress(this.caller(req), parse(Id, id), parse(Id, batchId));
  }
}
