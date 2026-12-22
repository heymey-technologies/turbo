import { Body, Controller, Get, HttpCode, Inject, Param, Post, Query, Req } from "@nestjs/common";
import { AlertDraftBody, AlertDraftsQuery, AuditExportQuery, AuditQuery, SentAlertsQuery, SetFlagBody, SetSettingBody, SetSwitchBody, z } from "@heymey/contracts";
import { csvLine, type AuditApi, type AuditReader, type AuditRow } from "@heymey/domain/modules/audit";
import type { DraftRow, OpsDeskApi } from "@heymey/domain/modules/exams";
import type { LiveopsApi } from "@heymey/domain/modules/liveops";
import type { RolesApi } from "@heymey/domain/modules/roles";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { AUDIT_API, AUDIT_READER, LIVEOPS_API, OPS_DESK_API, ROLES_API } from "../../platform/tokens.js";

const Uuid = z.uuid();
const iso = (d: Date | null) => (d ? d.toISOString() : null);

/** Ops home, Exam Alert drafts, flags and switches (OPS or ADMIN), and the audit log (ADMIN). BOLT-0130. */
@Controller()
export class OpsController {
  constructor(
    @Inject(OPS_DESK_API) private readonly ops: OpsDeskApi,
    @Inject(LIVEOPS_API) private readonly liveops: LiveopsApi,
    @Inject(AUDIT_READER) private readonly audit: AuditReader,
    @Inject(ROLES_API) private readonly roles: RolesApi,
    @Inject(AUDIT_API) private readonly auditWriter: AuditApi,
  ) {}

  private opsRole(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("OPS") && !auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  /** Staff emails by user id, so "last changed by" shows a person staff know. Anyone no longer staff shows as unknown. */
  private async staffEmails() {
    return new Map((await this.roles.listStaff()).map((m) => [m.userId, m.email]));
  }

  private admin(req: HmRequest) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    return auth;
  }

  private draft(d: DraftRow, me: string) {
    return {
      id: d.id,
      examCode: d.examCode,
      kind: d.kind,
      title: d.title,
      summary: d.summary,
      officialUrl: d.officialUrl,
      status: d.status,
      createdBy: d.createdBy,
      createdAt: d.createdAt.toISOString(),
      decidedAt: iso(d.decidedAt),
      alertId: d.alertId,
      mine: d.createdBy === me,
    };
  }

  @Get("v1/desk/ops/summary")
  async summary(@Req() req: HmRequest) {
    this.opsRole(req);
    const [s, f] = await Promise.all([this.ops.summary(), this.liveops.list()]);
    return {
      pendingChanges: s.pendingChanges,
      draftsWaiting: s.draftsWaiting,
      sentThisWeek: s.sentThisWeek,
      flagsOn: f.flags.filter((x) => x.enabled).length,
      switchesOn: f.switches.filter((x) => x.on).length,
      sources: s.sources.map((x) => ({ ...x, lastChangeAt: x.lastChangeAt.toISOString() })),
    };
  }

  @Get("v1/desk/ops/alert-drafts")
  async drafts(@Req() req: HmRequest, @Query() query: unknown) {
    const me = this.opsRole(req).userId;
    const rows = await this.ops.drafts(parse(AlertDraftsQuery, query).status);
    return { items: rows.map((d) => this.draft(d, me)) };
  }

  @Post("v1/desk/ops/alert-drafts")
  @HttpCode(200)
  async createDraft(@Req() req: HmRequest, @Body() body: unknown) {
    const me = this.opsRole(req).userId;
    return this.draft(await this.ops.createDraft(actorOf(req), parse(AlertDraftBody, body)), me);
  }

  @Post("v1/desk/ops/alert-drafts/:draftId/approve")
  @HttpCode(200)
  approve(@Req() req: HmRequest, @Param("draftId") id: string) {
    this.opsRole(req);
    return this.ops.approve(actorOf(req), parse(Uuid, id));
  }

  @Post("v1/desk/ops/alert-drafts/:draftId/discard")
  @HttpCode(200)
  async discard(@Req() req: HmRequest, @Param("draftId") id: string) {
    this.opsRole(req);
    return { ...(await this.ops.discard(actorOf(req), parse(Uuid, id))), alertId: null };
  }

  @Get("v1/desk/ops/alerts")
  async sent(@Req() req: HmRequest, @Query() query: unknown) {
    this.opsRole(req);
    const q = parse(SentAlertsQuery, query);
    const rows = await this.ops.sent(q.before ? new Date(q.before) : null);
    return { items: rows.map((a) => ({ ...a, publishedAt: a.publishedAt.toISOString() })) };
  }

  @Get("v1/desk/ops/flags")
  async flags(@Req() req: HmRequest) {
    this.opsRole(req);
    const [f, staff] = await Promise.all([this.liveops.list(), this.staffEmails()]);
    return {
      flags: f.flags.map((x) => ({
        key: x.key,
        description: x.description,
        effect: x.effect,
        group: x.group,
        enabled: x.enabled,
        default: x.default,
        locked: x.locked,
        enforced: x.enforced,
        updatedBy: x.updatedBy ? (staff.get(x.updatedBy) ?? null) : null,
        updatedAt: iso(x.updatedAt),
      })),
      switches: f.switches.map((x) => ({
        key: x.key,
        description: x.description,
        effect: x.effect,
        group: x.group,
        on: x.on,
        enforced: x.enforced,
        reason: x.reason,
        updatedBy: x.updatedBy ? (staff.get(x.updatedBy) ?? null) : null,
        updatedAt: iso(x.updatedAt),
      })),
    };
  }

  @Post("v1/desk/ops/flags")
  @HttpCode(200)
  setFlag(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const b = parse(SetFlagBody, body);
    return this.liveops.setFlag(actorOf(req), b.key, b.enabled);
  }

  @Post("v1/desk/ops/switches")
  @HttpCode(200)
  setSwitch(@Req() req: HmRequest, @Body() body: unknown) {
    this.opsRole(req);
    const b = parse(SetSwitchBody, body);
    return this.liveops.setSwitch(actorOf(req), b.key, b.on, b.reason ?? null);
  }

  @Get("v1/desk/ops/settings")
  async settings(@Req() req: HmRequest) {
    this.opsRole(req);
    const [items, staff] = await Promise.all([this.liveops.settings(), this.staffEmails()]);
    return { items: items.map((s) => ({ ...s, updatedBy: s.updatedBy ? (staff.get(s.updatedBy) ?? null) : null, updatedAt: iso(s.updatedAt) })) };
  }

  @Post("v1/desk/ops/settings")
  @HttpCode(200)
  setSetting(@Req() req: HmRequest, @Body() body: unknown) {
    this.admin(req);
    const b = parse(SetSettingBody, body);
    return this.liveops.setSetting({ ...actorOf(req), role: "ADMIN" }, b.key, b.value);
  }

  @Get("v1/desk/admin/audit")
  async search(@Req() req: HmRequest, @Query() query: unknown) {
    this.admin(req);
    const q = parse(AuditQuery, query);
    const page = await this.audit.search({
      action: q.action,
      actorId: q.actorId,
      target: q.target,
      entityType: q.entityType,
      severity: q.severity,
      q: q.q,
      from: q.from ? new Date(q.from) : undefined,
      to: q.to ? new Date(q.to) : undefined,
      beforeId: q.before ? BigInt(q.before) : undefined,
      limit: q.limit,
    });
    // Staff emails only (actors are staff or the system); aspirants are never actors of Desk actions.
    const staff = new Map((await this.roles.listStaff()).map((m) => [m.userId, m.email]));
    return {
      items: page.items.map((r) => ({
        id: r.id.toString(),
        at: r.at.toISOString(),
        actorId: r.actorId,
        actorEmail: r.actorId ? (staff.get(r.actorId) ?? null) : null,
        actorRole: r.actorRole,
        action: r.action,
        target: r.target,
        before: r.before ?? null,
        after: r.after ?? null,
        severity: r.severity,
        entityType: r.entityType,
        entityId: r.entityId,
        ipHash: r.ipHash,
        userAgent: r.userAgent,
        requestId: r.requestId,
      })),
      nextBefore: page.nextBeforeId?.toString() ?? null,
    };
  }

  /** CSV of the matching rows, newest first, up to 5,000. ADMIN only; the export is itself an audit row. */
  @Get("v1/desk/admin/audit/export")
  async exportAudit(@Req() req: HmRequest, @Query() query: unknown) {
    this.admin(req);
    const q = parse(AuditExportQuery, query);
    const MAX = 5000;
    const page = await this.audit.search({
      action: q.action,
      actorId: q.actorId,
      entityType: q.entityType,
      severity: q.severity,
      q: q.q,
      from: q.from ? new Date(q.from) : undefined,
      to: q.to ? new Date(q.to) : undefined,
      limit: MAX,
    });
    const staff = new Map((await this.roles.listStaff()).map((m) => [m.userId, m.email]));
    const head = csvLine(["Time (UTC)", "Actor", "Role", "Action", "Severity", "Target", "Network hash", "Device", "Before", "After", "Request"]);
    const line = (r: AuditRow) => csvLine([r.at.toISOString(), r.actorId ? (staff.get(r.actorId) ?? r.actorId) : "system", r.actorRole, r.action, r.severity, r.target, r.ipHash, r.userAgent, r.before, r.after, r.requestId]);
    await this.auditWriter.record({ actor: actorOf(req), action: "audit.export", target: "audit:csv", after: { rows: page.items.length } });
    return { filename: `heymey-audit-${new Date().toISOString().slice(0, 10)}.csv`, rows: page.items.length, truncated: page.nextBeforeId !== null, csv: [head, ...page.items.map(line)].join("\r\n") + "\r\n" };
  }
}
