import { Body, Controller, Get, HttpCode, Inject, Post, Req, Res } from "@nestjs/common";
import type { FastifyReply } from "fastify";
import { RemoveDistractingAppBody, SaveDistractingAppBody } from "@heymey/contracts";
import type { DistractingAppRow, DistractingAppsApi } from "@heymey/domain/modules/focus";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { DISTRACTING_APPS_API } from "../../platform/tokens.js";

const desk = (r: DistractingAppRow) => ({
  packageName: r.packageName,
  name: r.name,
  category: r.category,
  defaultBlocked: r.defaultBlocked,
  active: r.active,
  updatedBy: r.updatedBy,
  updatedAt: r.updatedAt.toISOString(),
});

/**
 * The distracting apps list for Focus blocking (CLAUDE.md section 10a, item 10). The app reads it to sort installed
 * apps into categories; Ops and Admin edit it in Desk. Every change is audited by the focus module.
 */
@Controller()
export class FocusAppsController {
  constructor(@Inject(DISTRACTING_APPS_API) private readonly apps: DistractingAppsApi) {}

  private ops(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("OPS") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  /** The same list for everyone, so phones and the CDN may keep it for an hour. */
  @Get("v1/focus/distracting-apps")
  async list(@Req() req: HmRequest, @Res({ passthrough: true }) reply: FastifyReply) {
    requireAuth(req);
    const out = await this.apps.list();
    void reply.header("Cache-Control", "private, max-age=3600");
    return { items: out.items, updatedAt: out.updatedAt ? out.updatedAt.toISOString() : null };
  }

  @Get("v1/desk/ops/distracting-apps")
  async deskList(@Req() req: HmRequest) {
    this.ops(req);
    return { items: (await this.apps.deskList()).map(desk) };
  }

  @Post("v1/desk/ops/distracting-apps")
  @HttpCode(200)
  async save(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    return desk(await this.apps.save(actorOf(req), parse(SaveDistractingAppBody, body)));
  }

  @Post("v1/desk/ops/distracting-apps/remove")
  @HttpCode(200)
  async remove(@Req() req: HmRequest, @Body() body: unknown) {
    this.ops(req);
    return this.apps.remove(actorOf(req), parse(RemoveDistractingAppBody, body).packageName);
  }
}
