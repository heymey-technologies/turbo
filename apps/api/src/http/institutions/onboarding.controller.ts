import { Body, Controller, Get, HttpCode, Inject, Param, Post, Req } from "@nestjs/common";
import { InviteBody, InvitePreviewBody, OnboardInstitutionBody, z } from "@heymey/contracts";
import type { Caller, InstitutionOnboardingApi, InstitutionsApi, InstitutionInviteRow } from "@heymey/domain/modules/institutions";
import type { RolesApi } from "@heymey/domain/modules/roles";
import type { UsersApi } from "@heymey/domain/modules/users";
import { DomainError } from "@heymey/domain/shared";
import { requirePermission } from "../../platform/permission.js";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { INSTITUTIONS_API, ONBOARDING_API, ROLES_API, USERS_API } from "../../platform/tokens.js";

const Id = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);

const inviteView = (i: InstitutionInviteRow) => ({
  id: i.id,
  email: i.email,
  contactName: i.contactName,
  role: i.role,
  status: i.status,
  createdAt: i.createdAt.toISOString(),
  expiresAt: i.expiresAt.toISOString(),
  lastSentAt: iso(i.lastSentAt),
  sendCount: i.sendCount,
  acceptedAt: iso(i.acceptedAt),
});

/**
 * Institution onboarding (r22): create with an administrator contact, optional first seat plan and mentors, then email
 * each invitation with a single-use expiring link. The institutions module decides who may touch which institution.
 * Learner consent is untouched: nothing here shares any learner's data.
 */
@Controller()
export class OnboardingController {
  constructor(
    @Inject(ONBOARDING_API) private readonly onboarding: InstitutionOnboardingApi,
    @Inject(INSTITUTIONS_API) private readonly institutions: InstitutionsApi,
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(USERS_API) private readonly users: UsersApi,
  ) {}

  private caller(req: HmRequest): Caller {
    const a = requireAuth(req);
    return { userId: a.userId, role: a.roles[0] ?? "ASPIRANT", roles: a.roles, ip: req.ip, requestId: String(req.id), ...(typeof req.headers["user-agent"] === "string" ? { userAgent: req.headers["user-agent"] } : {}) };
  }

  @Post("v1/desk/institutions/onboard")
  @HttpCode(200)
  async onboard(@Req() req: HmRequest, @Body() body: unknown) {
    await requirePermission(this.roles, req, "institutions.manage");
    const b = parse(OnboardInstitutionBody, body);
    const caller = this.caller(req);
    const created = (await this.institutions.create(caller, { name: b.name, type: b.type, contactName: b.contactName, contactEmail: b.contactEmail, contactPhone: b.contactPhone ?? null })).institution;
    let seatPlanCreated = false;
    if (b.seatPlan) {
      await this.institutions.createSeatPlan(caller, created.id, b.seatPlan);
      seatPlanCreated = true;
    }
    const invites = [];
    const admin = await this.onboarding.invite(caller, created.id, { email: b.contactEmail, contactName: b.contactName, role: "INSTITUTION_ADMIN" });
    invites.push({ invite: inviteView(admin.invite), delivered: admin.delivered });
    for (const m of b.mentors) {
      const r = await this.onboarding.invite(caller, created.id, { email: m.email, contactName: m.contactName ?? null, role: "MENTOR" });
      invites.push({ invite: inviteView(r.invite), delivered: r.delivered });
    }
    return { institutionId: created.id, seatPlanCreated, invites };
  }

  @Get("v1/desk/institutions/:institutionId/onboarding")
  async status(@Req() req: HmRequest, @Param("institutionId") id: string) {
    const s = await this.onboarding.status(this.caller(req), parse(Id, id));
    return { status: s.status, invites: s.invites.map(inviteView) };
  }

  @Post("v1/desk/institutions/:institutionId/invites")
  @HttpCode(200)
  async invite(@Req() req: HmRequest, @Param("institutionId") id: string, @Body() body: unknown) {
    const r = await this.onboarding.invite(this.caller(req), parse(Id, id), parse(InviteBody, body));
    return { invite: inviteView(r.invite), delivered: r.delivered };
  }

  @Post("v1/desk/institutions/:institutionId/invites/:inviteId/resend")
  @HttpCode(200)
  async resend(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("inviteId") inviteId: string) {
    const r = await this.onboarding.resend(this.caller(req), parse(Id, id), parse(Id, inviteId));
    return { invite: inviteView(r.invite), delivered: r.delivered };
  }

  @Post("v1/desk/institutions/:institutionId/invites/:inviteId/revoke")
  @HttpCode(200)
  revoke(@Req() req: HmRequest, @Param("institutionId") id: string, @Param("inviteId") inviteId: string) {
    return this.onboarding.revoke(this.caller(req), parse(Id, id), parse(Id, inviteId));
  }

  /** Public. The token is in the body so it never lands in a URL or an access log. */
  @Post("v1/institution-invites/preview")
  @HttpCode(200)
  async preview(@Body() body: unknown) {
    const p = await this.onboarding.preview(parse(InvitePreviewBody, body).token);
    return { ...p, expiresAt: p.expiresAt.toISOString() };
  }

  @Post("v1/institution-invites/accept")
  @HttpCode(200)
  async accept(@Req() req: HmRequest, @Body() body: unknown) {
    const auth = requireAuth(req);
    const me = await this.users.getById(auth.userId);
    if (!me || me.deletedAt) throw new DomainError("FORBIDDEN");
    return this.onboarding.accept({ userId: auth.userId, email: me.email }, parse(InvitePreviewBody, body).token);
  }
}
