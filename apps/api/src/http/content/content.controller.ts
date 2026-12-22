import { Controller, Get, Inject, Param, Req } from "@nestjs/common";
import { z } from "@heymey/contracts";
import type { ContentApi } from "@heymey/domain/modules/content";
import type { MasteryApi } from "@heymey/domain/modules/mastery";
import type { HmRequest } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { CONTENT_API, MASTERY_API } from "../../platform/tokens.js";

const TopicId = z.uuid();

/** Lessons (§10.6, §19.3). No Pro gating in Phase 1 (D-2026-10-20-13). */
@Controller()
export class ContentController {
  constructor(
    @Inject(CONTENT_API) private readonly content: ContentApi,
    @Inject(MASTERY_API) private readonly mastery: MasteryApi,
  ) {}

  @Get("v1/topics/:topicId/lesson")
  async lesson(@Req() req: HmRequest, @Param("topicId") topicId: string) {
    const id = parse(TopicId, topicId);
    // Signed-in learners follow the linear path: the lesson after an unlit topic stays closed (409 TOPIC_LOCKED).
    if (req.auth) await this.mastery.assertTopicOpen(req.auth.userId, id);
    return this.content.lesson(id);
  }
}
