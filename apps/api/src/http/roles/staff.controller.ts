import { Body, Controller, Get, HttpCode, Inject, Post, Req } from "@nestjs/common";
import { GrantStaffRoleBody, ResetStaffTotpBody, RevokeStaffRoleBody, SetRolePermissionsBody, SetStaffEnabledBody, StaffLookupBody } from "@heymey/contracts";
import type { AuthApi } from "@heymey/domain/modules/auth";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUTH_API, ROLES_API } from "../../platform/tokens.js";

/** Admin-grade actions need an authenticator sign-in from the last half hour (a session left open cannot hand out ADMIN). */
export const ADMIN_FRESH_SESSION_MS = 30 * 60 * 1000;

/**
 * Admin Desk staff management (BOLT-0123, r22). Thin: Desk session, rate limits and Idempotency-Key come from the contract
 * entry; the ADMIN check is here; grants, revokes, role definitions and switching staff off are audited with before and
 * after in the roles module. Nobody can switch off, demote or re-key themselves, or remove the last Admin; the roles module
 * re-reads the caller's roles from the database, so a stale token does not count. Order in every handler: ADMIN check,
 * then body parsing, then the fresh-session check where the action is admin-grade.
 */
@Controller()
export class StaffController {
  constructor(
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(AUTH_API) private readonly auth: AuthApi,
  ) {}

  private admin(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  /** Throws DESK_REAUTH_REQUIRED unless the Desk session began (authenticator accepted) in the last 30 minutes. */
  private async fresh(req: HmRequest) {
    const auth = requireAuth(req);
    if (!(await this.auth.isFreshDeskSession(auth.sessionId, ADMIN_FRESH_SESSION_MS))) throw new DomainError("DESK_REAUTH_REQUIRED");
  }

  @Get("v1/desk/admin/staff")
  async list(@Req() req: HmRequest) {
    this.admin(req);
    const members = await this.roles.listStaff();
    const off = await this.roles.disabledAmong(members.map((m) => m.userId));
    return {
      members: members.map((m) => ({
        ...m,
        roles: m.roles.map((r) => ({ role: r.role, grantedAt: r.grantedAt.toISOString() })),
        disabled: off.has(m.userId),
        disabledAt: off.get(m.userId)?.at.toISOString() ?? null,
        disabledReason: off.get(m.userId)?.reason ?? null,
      })),
    };
  }

  @Post("v1/desk/admin/staff/grant")
  @HttpCode(200)
  async grant(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { email, role, reason } = parse(GrantStaffRoleBody, body);
    if (role === "ADMIN") await this.fresh(req);
    return { changed: await this.roles.grantByEmail(actorOf(req), email, role, reason) };
  }

  /** Exact-email lookup of one account, to give it a role. Rate limited by the contract, audited without the email. */
  @Post("v1/desk/admin/staff/lookup")
  @HttpCode(200)
  async lookup(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { email } = parse(StaffLookupBody, body);
    return this.roles.lookupByEmail(actorOf(req), email);
  }

  @Post("v1/desk/admin/staff/reset-authenticator")
  @HttpCode(200)
  async resetAuthenticator(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { userId } = parse(ResetStaffTotpBody, body);
    if (userId === requireAuth(req).userId) throw new DomainError("SELF_ROLE_EDIT");
    await this.fresh(req);
    return this.auth.resetDeskTotp(userId, actorOf(req));
  }

  @Post("v1/desk/admin/staff/revoke")
  @HttpCode(200)
  async revoke(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const { userId, role, reason } = parse(RevokeStaffRoleBody, body);
    if (role === "ADMIN") await this.fresh(req);
    const actor = actorOf(req);
    const changed = await this.roles.revoke(actor, userId, role, reason);
    // The access token carries the roles, so end the person's sessions: the removed role stops working at once.
    if (changed) await this.auth.revokeAllForUser(userId, "role_removed", actor);
    return { changed };
  }

  /** Switch a staff member off or on. Switching off also ends their sessions, so it takes effect at once. */
  @Post("v1/desk/admin/staff/status")
  @HttpCode(200)
  async setEnabled(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const b = parse(SetStaffEnabledBody, body);
    const actor = actorOf(req);
    const r = await this.roles.setStaffEnabled(actor, b.userId, b.enabled, b.reason ?? null);
    if (r.changed && !b.enabled) await this.auth.revokeAllForUser(b.userId, "logout_all", actor);
    return r;
  }

  @Get("v1/desk/admin/role-permissions")
  async matrix(@Req() req: HmRequest) {
    this.admin(req);
    return this.roles.matrix();
  }

  @Post("v1/desk/admin/role-permissions")
  @HttpCode(200)
  async setPermissions(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const b = parse(SetRolePermissionsBody, body);
    await this.fresh(req);
    return this.roles.setPermissions(actorOf(req), b.role, b.permissions);
  }
}
