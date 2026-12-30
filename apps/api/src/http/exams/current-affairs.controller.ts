import { Body, Controller, Get, HttpCode, Inject, Param, Patch, Post, Query, Req } from "@nestjs/common";
import { CurrentAffairsQuery, DeskCurrentAffairsQuery, PublishCurrentAffairsBody, SaveCurrentAffairsBody, z } from "@heymey/contracts";
import { canPublishCurrentAffairs, canWriteCurrentAffairs, type CurrentAffairsApi } from "@heymey/domain/modules/exams";
import { type Actor, DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { CURRENT_AFFAIRS_API } from "../../platform/tokens.js";

const CardId = z.uuid();

/** Current affairs cards. Thin: the role checks are here (the same people as Studio and Review); the rules are in the domain. */
@Controller()
export class CurrentAffairsController {
  constructor(@Inject(CURRENT_AFFAIRS_API) private readonly cards: CurrentAffairsApi) {}

  @Get("v1/me/current-affairs")
  mine(@Req() req: HmRequest, @Query() query: unknown) {
    return this.cards.mine(requireAuth(req).userId, parse(CurrentAffairsQuery, query));
  }

  @Get("v1/desk/current-affairs")
  list(@Req() req: HmRequest, @Query() query: unknown) {
    const actor = this.writer(req);
    return this.cards.desk(actor, parse(DeskCurrentAffairsQuery, query));
  }

  @Post("v1/desk/current-affairs")
  @HttpCode(200)
  create(@Req() req: HmRequest, @Body() body: unknown) {
    const actor = this.writer(req);
    return this.cards.create(actor, parse(SaveCurrentAffairsBody, body));
  }

  @Patch("v1/desk/current-affairs/:cardId")
  edit(@Req() req: HmRequest, @Param("cardId") cardId: string, @Body() body: unknown) {
    const actor = this.writer(req);
    return this.cards.edit(actor, parse(CardId, cardId), parse(SaveCurrentAffairsBody, body));
  }

  @Post("v1/desk/current-affairs/:cardId/publish")
  @HttpCode(200)
  publish(@Req() req: HmRequest, @Param("cardId") cardId: string, @Body() body: unknown) {
    const actor = this.publisher(req);
    return this.cards.publish(actor, parse(CardId, cardId), parse(PublishCurrentAffairsBody, body).updatedAt);
  }

  @Post("v1/desk/current-affairs/:cardId/withdraw")
  @HttpCode(200)
  withdraw(@Req() req: HmRequest, @Param("cardId") cardId: string) {
    const actor = this.publisher(req);
    return this.cards.withdraw(actor, parse(CardId, cardId));
  }

  /** The actor carries the role that lets them in, the widest one first, whatever order their roles are stored in. */
  private publisher(req: HmRequest): Actor {
    const { roles } = requireAuth(req);
    if (!canPublishCurrentAffairs(roles)) throw new DomainError("FORBIDDEN");
    return { ...actorOf(req), role: roles.includes("ADMIN") ? "ADMIN" : "REVIEWER" };
  }

  private writer(req: HmRequest): Actor {
    const { roles } = requireAuth(req);
    if (!canWriteCurrentAffairs(roles)) throw new DomainError("FORBIDDEN");
    return canPublishCurrentAffairs(roles) ? this.publisher(req) : { ...actorOf(req), role: "CREATOR" };
  }
}
