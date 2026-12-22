import { Controller, Get, Header, Inject, Param, Query, Req, Res } from "@nestjs/common";
import type { FastifyReply } from "fastify";
import { ExamCode, GlossaryQuery } from "@heymey/contracts";
import type { ContentApi } from "@heymey/domain/modules/content";
import type { ExamsApi } from "@heymey/domain/modules/exams";
import type { MasteryApi } from "@heymey/domain/modules/mastery";
import type { SyllabusApi } from "@heymey/domain/modules/syllabus";
import { parse } from "../../platform/zod.js";
import type { HmRequest } from "../../platform/request-context.js";
import { CONTENT_API, EXAMS_API, MASTERY_API, SYLLABUS_API } from "../../platform/tokens.js";

/**
 * Study Map + glossary (§5.1, §10.2). syllabus is a leaf module, so this composition root hands it the two
 * facts it needs from other modules' PUBLIC APIs: which exams are published, which topics have a lesson.
 */
@Controller()
export class SyllabusController {
  constructor(
    @Inject(SYLLABUS_API) private readonly syllabus: SyllabusApi,
    @Inject(EXAMS_API) private readonly exams: ExamsApi,
    @Inject(CONTENT_API) private readonly content: ContentApi,
    @Inject(MASTERY_API) private readonly mastery: MasteryApi,
  ) {}

  /**
   * The map is the same for everyone except the lamps: a signed-in learner gets their own rings (lit, steady, Gold,
   * dimming) from `mastery`. Without them every lamp showed as unlit, so Mey never moved after a finished Lit check.
   * Anonymous callers still get the shared, edge-cached map; a personal one is never cached.
   */
  @Get("v1/exams/:code/study-map")
  async studyMap(@Param("code") code: string, @Req() req: HmRequest, @Res({ passthrough: true }) reply: FastifyReply) {
    const map = await this.syllabus.studyMap(parse(ExamCode, code), {
      publishedExamCodes: () => this.exams.publishedCodes(),
      topicsWithLesson: (ids) => this.content.topicsWithPublishedLesson(ids),
    });
    const userId = req.auth?.userId;
    if (!userId) {
      void reply.header("Cache-Control", "public, max-age=300, s-maxage=3600, stale-while-revalidate=86400");
      return map;
    }
    void reply.header("Cache-Control", "private, no-store").header("Vary", "Authorization");
    const ids = map.subjects.flatMap((s) => s.topics.map((t) => t.id));
    const states = await this.mastery.statesOf(userId, ids);
    const ring = new Map(states.map((s) => [s.topicId, s.ring]));
    return {
      ...map,
      subjects: map.subjects.map((s) => ({ ...s, topics: s.topics.map((t) => ({ ...t, ring: ring.get(t.id) ?? t.ring })) })),
    };
  }

  @Get("v1/glossary")
  // Not per user: cache at the Vercel edge.
  @Header("Cache-Control", "public, max-age=300, s-maxage=3600, stale-while-revalidate=86400")
  glossary(@Query() query: unknown) {
    return this.syllabus.glossary(parse(GlossaryQuery, query).q);
  }
}
