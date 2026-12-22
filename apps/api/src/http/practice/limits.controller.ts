import { Controller, Get, Inject, Req } from "@nestjs/common";
import type { LimitsService } from "@heymey/domain/modules/billing";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { LIMITS_API } from "../../platform/tokens.js";

/** GET /v1/me/limits (R31): Free vs Pro caps and my usage. Thin: one use case. */
@Controller()
export class LimitsController {
  constructor(@Inject(LIMITS_API) private readonly limits: LimitsService) {}

  @Get("v1/me/limits")
  mine(@Req() req: HmRequest) {
    return this.limits.forUser(requireAuth(req).userId);
  }
}
