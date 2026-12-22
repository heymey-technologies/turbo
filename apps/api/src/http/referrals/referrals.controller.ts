import { Body, Controller, Get, HttpCode, Inject, Post, Req } from "@nestjs/common";
import { ClaimReferralBody } from "@heymey/contracts";
import type { ReferralsApi } from "@heymey/domain/modules/referrals";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { REFERRALS_API } from "../../platform/tokens.js";

/** Invite friends (plan v2 Phase 4). Thin: every rule lives in the referrals module. */
@Controller()
export class ReferralsController {
  constructor(@Inject(REFERRALS_API) private readonly referrals: ReferralsApi) {}

  @Get("v1/me/referral")
  mine(@Req() req: HmRequest) {
    return this.referrals.mine(requireAuth(req).userId);
  }

  @Post("v1/referrals/claim")
  @HttpCode(200)
  claim(@Req() req: HmRequest, @Body() body: unknown) {
    return this.referrals.claim(requireAuth(req).userId, parse(ClaimReferralBody, body).code);
  }
}
