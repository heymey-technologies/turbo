import { Body, Controller, Get, HttpCode, Inject, Post, Req } from "@nestjs/common";
import { BuildMocksBody } from "@heymey/contracts";
import type { AuditApi } from "@heymey/domain/modules/audit";
import type { ExamHallApi } from "@heymey/domain/modules/exam-hall";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_API, EXAM_HALL_API } from "../../platform/tokens.js";

/** Well under the Vercel function limit; `done: false` means press again. */
const BUDGET_MS = 15_000;

/** Desk (OPS or ADMIN): mock coverage and "Build mocks now" (R25). */
@Controller()
export class DeskMocksController {
  constructor(
    @Inject(EXAM_HALL_API) private readonly hall: ExamHallApi,
    @Inject(AUDIT_API) private readonly audit: AuditApi,
  ) {}

  private opsRole(req: HmRequest) {
    const { roles } = requireAuth(req);
    if (!roles.includes("OPS") && !roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
  }

  @Get("v1/desk/ops/mocks")
  coverage(@Req() req: HmRequest) {
    this.opsRole(req);
    return this.hall.mockCoverage();
  }

  @Post("v1/desk/ops/mocks/build")
  @HttpCode(200)
  async build(@Req() req: HmRequest, @Body() body: unknown) {
    this.opsRole(req);
    const { examCode } = parse(BuildMocksBody, body ?? {});
    const result = await this.hall.buildMocks({ budgetMs: BUDGET_MS, ...(examCode ? { examCode } : {}) });
    await this.audit.record({ actor: actorOf(req), action: "mocks.build", target: `mocks:${examCode ?? "all"}`, after: result });
    return result;
  }
}
