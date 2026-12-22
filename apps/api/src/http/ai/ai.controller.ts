import { Body, Controller, Get, HttpCode, Inject, Post, Query, Req } from "@nestjs/common";
import { AiUsageQuery, AskDoubtBody } from "@heymey/contracts";
import type { AiApi } from "@heymey/domain/modules/ai";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { requirePermission } from "../../platform/permission.js";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AI_API, ROLES_API } from "../../platform/tokens.js";

/**
 * AI doubt help and the Desk usage card. Thin: the plan limit, the guard layer and the written fallback live in the
 * `ai` module. PlatformGuard, the rate limit and Idempotency-Key come from the contract entry for each route.
 */
@Controller()
export class AiController {
  constructor(
    @Inject(AI_API) private readonly ai: AiApi,
    @Inject(ROLES_API) private readonly roles: RolesApi,
  ) {}

  @Post("v1/ai/doubt")
  @HttpCode(200)
  ask(@Req() req: HmRequest, @Body() body: unknown) {
    return this.ai.askDoubt(requireAuth(req).userId, parse(AskDoubtBody, body));
  }

  @Get("v1/desk/ai/usage")
  async usage(@Req() req: HmRequest, @Query() query: unknown) {
    // Spend is a Finance matter: FINANCE or ADMIN through the role permission matrix, checked on the server.
    await requirePermission(this.roles, req, "finance.view");
    return this.ai.usageOverview(parse(AiUsageQuery, query).days);
  }
}
