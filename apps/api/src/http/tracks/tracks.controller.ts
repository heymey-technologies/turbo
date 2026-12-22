import { Body, Controller, Get, Inject, Param, Patch, Req } from "@nestjs/common";
import { DeskTrackPatch, z } from "@heymey/contracts";
import type { TracksDeskApi } from "@heymey/domain/modules/exams";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { TRACKS_DESK_API } from "../../platform/tokens.js";

const Code = z.string().regex(/^[a-z0-9-]{2,40}$/);

/** Desk Tracks (plan v2 Phase 3). OPS or ADMIN. */
@Controller()
export class TracksController {
  constructor(@Inject(TRACKS_DESK_API) private readonly tracks: TracksDeskApi) {}

  private ops(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("OPS") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/desk/tracks")
  list(@Req() req: HmRequest) {
    this.ops(req);
    return this.tracks.list();
  }

  @Patch("v1/desk/tracks/:code")
  update(@Req() req: HmRequest, @Param("code") code: string, @Body() body: unknown) {
    this.ops(req);
    return this.tracks.update(actorOf(req), parse(Code, code), parse(DeskTrackPatch, body));
  }
}
