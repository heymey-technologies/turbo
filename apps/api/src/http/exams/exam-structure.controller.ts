import { Controller, Get, Header, Inject, Param } from "@nestjs/common";
import { ExamCode } from "@heymey/contracts";
import type { ExamCatalogueApi } from "@heymey/domain/modules/exams";
import { parse } from "../../platform/zod.js";
import { EXAM_CATALOGUE_API } from "../../platform/tokens.js";

/** GET /v1/exams/{code}/structure (ADR-0013, §1a, §22). Public. BOLT-0011. */
@Controller()
export class ExamStructureController {
  constructor(@Inject(EXAM_CATALOGUE_API) private readonly catalogue: ExamCatalogueApi) {}

  @Get("v1/exams/:code/structure")
  // Same for every caller: let the Vercel edge serve repeats so the Hobby function budget is spent once.
  @Header("Cache-Control", "public, max-age=300, s-maxage=3600, stale-while-revalidate=86400")
  structure(@Param("code") code: string) {
    return this.catalogue.structure(parse(ExamCode, code));
  }
}
