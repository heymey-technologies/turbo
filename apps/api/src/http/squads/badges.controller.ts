import { Body, Controller, Get, HttpCode, Inject, Post, Req } from "@nestjs/common";
import { BadgesSeenBody } from "@heymey/contracts";
import type { BadgesApi } from "@heymey/domain/modules/notifications";
import { type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { BADGES_API } from "../../platform/tokens.js";

/** Unread counts for the app shell (release 2.1). Thin: the counting lives in the notifications module. */
@Controller()
export class BadgesController {
  constructor(@Inject(BADGES_API) private readonly badges: BadgesApi) {}

  @Get("v1/me/badges")
  get(@Req() req: HmRequest) {
    return this.badges.get(requireAuth(req).userId);
  }

  @Post("v1/me/badges/seen")
  @HttpCode(200)
  seen(@Req() req: HmRequest, @Body() body: unknown) {
    return this.badges.markSeen(requireAuth(req).userId, parse(BadgesSeenBody, body).kind);
  }
}
