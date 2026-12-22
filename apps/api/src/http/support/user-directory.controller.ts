import { Body, Controller, Get, Header, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { DeskUserRevealBody, DeskUsersQuery, z } from "@heymey/contracts";
import type { UserDirectoryApi } from "@heymey/domain/modules/support";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { USER_DIRECTORY_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);
/** The only roles that may look at learners. Checked before the query or body is read. */
const USER_VIEW_ROLES = ["SUPPORT_AGENT", "OPS", "ADMIN"];
/** Unmasking an email address is for Support (who answer the learner) and Admin. Ops sees masked emails only (least privilege). */
const EMAIL_REVEAL_ROLES = ["SUPPORT_AGENT", "ADMIN"];
const PRIVATE = "private, no-store";

/** Desk Users: staff-only learner directory. Every response is private; email is masked unless revealed with a reason. */
@Controller()
export class UserDirectoryController {
  constructor(@Inject(USER_DIRECTORY_API) private readonly users: UserDirectoryApi) {}

  private staff(req: HmRequest, allowed: readonly string[] = USER_VIEW_ROLES) {
    const auth = requireAuth(req);
    if (!auth.roles.some((r) => allowed.includes(r))) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/desk/users")
  @Header("Cache-Control", PRIVATE)
  @Header("Vary", "Authorization")
  async list(@Req() req: HmRequest, @Query() query: unknown) {
    this.staff(req);
    const page = await this.users.list(actorOf(req), parse(DeskUsersQuery, query));
    return { items: page.items.map((u) => ({ ...u, joinedAt: u.joinedAt.toISOString(), lastActiveAt: iso(u.lastActiveAt) })), nextCursor: page.nextCursor };
  }

  @Get("v1/desk/users/:userId")
  @Header("Cache-Control", PRIVATE)
  @Header("Vary", "Authorization")
  async detail(@Req() req: HmRequest, @Param("userId") id: string) {
    this.staff(req);
    const d = await this.users.detail(actorOf(req), parse(Uuid, id));
    const a = d.activity;
    return {
      profile: { ...d.profile, joinedAt: d.profile.joinedAt.toISOString(), lastActiveAt: iso(d.profile.lastActiveAt), planEndsAt: iso(d.profile.planEndsAt) },
      tracks: d.tracks,
      activity: a && {
        ...a,
        mocks: { taken: a.mocks.taken, recent: a.mocks.recent.map((m) => ({ ...m, submittedAt: m.submittedAt.toISOString() })) },
        timeline: a.timeline.map((t) => ({ ...t, at: t.at.toISOString() })),
      },
      squads: d.squads.map((s) => ({ ...s, joinedAt: s.joinedAt.toISOString() })),
      tickets: d.tickets,
    };
  }

  @Post("v1/desk/users/:userId/reveal-email")
  @HttpCode(200)
  @Header("Cache-Control", PRIVATE)
  reveal(@Req() req: HmRequest, @Param("userId") id: string, @Body() body: unknown) {
    this.staff(req, EMAIL_REVEAL_ROLES);
    return this.users.revealEmail(actorOf(req), parse(Uuid, id), parse(DeskUserRevealBody, body).reason);
  }
}
