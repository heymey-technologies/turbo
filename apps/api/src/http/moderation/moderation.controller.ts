import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { AppealBody, ModAppealDecideBody, ModAppealsQuery, ModCasesQuery, ModDecideBody, ModLiftBody, ModLookupBody, z } from "@heymey/contracts";
import { GUIDELINES, type AppealRow, type CaseRow, type ModerationApi, type SanctionRow } from "@heymey/domain/modules/moderation";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { MODERATION_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);
const kase = (c: CaseRow) => ({
  id: c.id,
  targetKind: c.targetKind,
  snapshot: c.snapshot,
  context: c.context ?? null,
  squadName: c.squadName,
  status: c.status,
  autoFlagged: c.autoFlagged,
  reporterCount: c.reporterCount,
  reasons: c.reasons,
  action: c.action,
  reasonShown: c.reasonShown,
  internalNote: c.internalNote,
  decidedAt: iso(c.decidedAt),
  createdAt: c.createdAt.toISOString(),
  targetUserId: c.targetUserId,
});
const sanction = (s: SanctionRow & { active?: boolean }) => ({
  id: s.id,
  kind: s.kind,
  reason: s.reason,
  until: iso(s.until),
  createdAt: s.createdAt.toISOString(),
  liftedAt: iso(s.liftedAt),
  ...(s.active === undefined ? {} : { active: s.active }),
});
const appeal = (a: AppealRow) => ({ ...a, decidedAt: iso(a.decidedAt), createdAt: a.createdAt.toISOString() });

/** Moderation (BOLT-0129). Thin: the MODERATOR or ADMIN check is here; rules and audit are in the module. */
@Controller()
export class ModerationController {
  constructor(@Inject(MODERATION_API) private readonly mod: ModerationApi) {}

  private moderator(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("MODERATOR") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  @Get("v1/me/sanctions")
  async mine(@Req() req: HmRequest) {
    const rows = await this.mod.mySanctions(requireAuth(req).userId);
    return { items: rows.map((s) => ({ ...sanction(s), appeal: s.appeal ? appeal(s.appeal) : null })) };
  }

  @Post("v1/me/sanctions/:sanctionId/appeal")
  @HttpCode(200)
  async appeal(@Req() req: HmRequest, @Param("sanctionId") id: string, @Body() body: unknown) {
    return appeal(await this.mod.appeal(requireAuth(req).userId, parse(Uuid, id), parse(AppealBody, body).message));
  }

  @Get("v1/desk/moderation/summary")
  summary(@Req() req: HmRequest) {
    this.moderator(req);
    return this.mod.summary();
  }

  @Get("v1/desk/moderation/cases")
  async cases(@Req() req: HmRequest, @Query() query: unknown) {
    this.moderator(req);
    const q = parse(ModCasesQuery, query);
    const page = await this.mod.cases(q.tab, q.offset, q.limit, q.scope);
    return { items: page.items.map(kase), total: page.total, guidelines: [...GUIDELINES] };
  }

  @Get("v1/desk/moderation/cases/:caseId")
  async case(@Req() req: HmRequest, @Param("caseId") id: string) {
    this.moderator(req);
    const d = await this.mod.caseDetail(parse(Uuid, id));
    return {
      case: kase(d.case),
      authorName: d.authorName,
      reports: d.reports.map((r) => ({ ...r, createdAt: r.createdAt.toISOString() })),
      previous: d.previous.map(kase),
      guidelines: [...GUIDELINES],
    };
  }

  @Post("v1/desk/moderation/cases/:caseId/decide")
  @HttpCode(200)
  async decide(@Req() req: HmRequest, @Param("caseId") id: string, @Body() body: unknown) {
    this.moderator(req);
    const r = await this.mod.decide(actorOf(req), parse(Uuid, id), parse(ModDecideBody, body));
    return { id: r.id, status: r.status, sanction: r.sanction ? sanction(r.sanction) : null };
  }

  @Get("v1/desk/moderation/users/:userId")
  async record(@Req() req: HmRequest, @Param("userId") id: string) {
    this.moderator(req);
    const r = await this.mod.userRecord(parse(Uuid, id));
    return {
      user: { ...r.user, joinedAt: iso(r.user.joinedAt) },
      cases: r.cases.map(kase),
      sanctions: r.sanctions.map(sanction),
      appeals: r.appeals.map(appeal),
    };
  }

  @Post("v1/desk/moderation/lookup")
  @HttpCode(200)
  lookup(@Req() req: HmRequest, @Body() body: unknown) {
    this.moderator(req);
    return this.mod.lookupUser(actorOf(req), parse(ModLookupBody, body).email);
  }

  @Post("v1/desk/moderation/sanctions/:sanctionId/lift")
  @HttpCode(200)
  lift(@Req() req: HmRequest, @Param("sanctionId") id: string, @Body() body: unknown) {
    this.moderator(req);
    return this.mod.lift(actorOf(req), parse(Uuid, id), parse(ModLiftBody, body).note ?? null);
  }

  @Get("v1/desk/moderation/appeals")
  async appeals(@Req() req: HmRequest, @Query() query: unknown) {
    this.moderator(req);
    const q = parse(ModAppealsQuery, query);
    const page = await this.mod.appeals(q.status ?? null, q.offset, q.limit);
    return { items: page.items.map(appeal), total: page.total };
  }

  @Post("v1/desk/moderation/appeals/:appealId/decide")
  @HttpCode(200)
  decideAppeal(@Req() req: HmRequest, @Param("appealId") id: string, @Body() body: unknown) {
    this.moderator(req);
    const b = parse(ModAppealDecideBody, body);
    return this.mod.decideAppeal(actorOf(req), parse(Uuid, id), b.decision, b.note ?? null);
  }
}
