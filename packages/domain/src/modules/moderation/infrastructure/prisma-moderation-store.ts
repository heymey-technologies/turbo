import type { PrismaClient } from "@heymey/db";
import type { AppealRow, CaseRow, ModAction, ModerationStore, ReportRow, SanctionRow } from "../application/moderation-service.js";

const caseInclude = { reports: { select: { reason: true } } } as const;

type CaseWithReports = Omit<CaseRow, "reasons"> & { reports: { reason: string }[]; updatedAt: Date };

function toCase(c: CaseWithReports): CaseRow {
  return {
    id: c.id,
    targetKind: c.targetKind,
    targetId: c.targetId,
    targetUserId: c.targetUserId,
    snapshot: c.snapshot,
    context: c.context,
    squadName: c.squadName,
    status: c.status,
    autoFlagged: c.autoFlagged,
    reporterCount: c.reporterCount,
    action: c.action,
    reasonShown: c.reasonShown,
    internalNote: c.internalNote,
    decidedBy: c.decidedBy,
    decidedAt: c.decidedAt,
    createdAt: c.createdAt,
    reasons: [...new Set(c.reports.map((r) => r.reason))],
  };
}

export class PrismaModerationStore implements ModerationStore {
  constructor(private readonly prisma: PrismaClient) {}

  async fileReport(input: Parameters<ModerationStore["fileReport"]>[0]) {
    return this.prisma.$transaction(async (tx) => {
      const existing = await tx.moderationCase.findUnique({
        where: { targetKind_targetId: { targetKind: input.targetKind, targetId: input.targetId } },
        select: { id: true },
      });
      const c =
        existing ??
        (await tx.moderationCase.create({
          data: {
            targetKind: input.targetKind,
            targetId: input.targetId,
            targetUserId: input.targetUserId,
            snapshot: input.snapshot,
            context: (input.context ?? undefined) as never,
            squadName: input.squadName,
            autoFlagged: input.autoFlagged,
          },
          select: { id: true },
        }));
      const dup = await tx.caseReport.findFirst({ where: { caseId: c.id, reporterId: input.reporterId }, select: { id: true } });
      if (!dup) {
        await tx.caseReport.create({ data: { caseId: c.id, reporterId: input.reporterId, reason: input.reason, note: input.note } });
        await tx.moderationCase.update({
          where: { id: c.id },
          data: { reporterCount: { increment: 1 }, ...(input.autoFlagged ? { autoFlagged: true } : {}) },
        });
      }
      return { caseId: c.id, isNew: !existing };
    });
  }

  async counts(dayStart: Date) {
    const [waiting, autoFlagged, actionedToday, appealsOpen] = await Promise.all([
      this.prisma.moderationCase.count({ where: { status: "waiting", autoFlagged: false } }),
      this.prisma.moderationCase.count({ where: { status: "waiting", autoFlagged: true } }),
      this.prisma.moderationCase.count({ where: { status: { not: "waiting" }, decidedAt: { gte: dayStart } } }),
      this.prisma.appeal.count({ where: { status: "open" } }),
    ]);
    return { waiting, autoFlagged, actionedToday, appealsOpen };
  }

  async cases(tab: "waiting" | "auto" | "done", offset: number, limit: number, kinds?: readonly string[] | null) {
    const kind = kinds?.length ? { targetKind: { in: [...kinds] } } : {};
    const where =
      tab === "done" ? { status: { not: "waiting" }, ...kind } : { status: "waiting", autoFlagged: tab === "auto", ...kind };
    const [rows, total] = await Promise.all([
      this.prisma.moderationCase.findMany({
        where,
        include: caseInclude,
        orderBy: tab === "done" ? { decidedAt: "desc" } : [{ reporterCount: "desc" }, { createdAt: "asc" }],
        skip: offset,
        take: limit,
      }),
      this.prisma.moderationCase.count({ where }),
    ]);
    return { items: rows.map((r) => toCase(r as CaseWithReports)), total };
  }

  async case(id: string) {
    const c = await this.prisma.moderationCase.findUnique({ where: { id }, include: caseInclude });
    return c ? toCase(c as CaseWithReports) : null;
  }

  async reports(caseId: string): Promise<ReportRow[]> {
    const rows = await this.prisma.caseReport.findMany({ where: { caseId }, orderBy: { createdAt: "asc" } });
    return rows.map((r) => ({ reason: r.reason, note: r.note, createdAt: r.createdAt, automatic: r.reporterId === null }));
  }

  async casesForUser(userId: string) {
    const rows = await this.prisma.moderationCase.findMany({ where: { targetUserId: userId }, include: caseInclude, orderBy: { createdAt: "desc" }, take: 50 });
    return rows.map((r) => toCase(r as CaseWithReports));
  }

  async decide(id: string, d: { status: string; action: ModAction; reasonShown: string | null; internalNote: string | null; by: string | null; at: Date }) {
    const r = await this.prisma.moderationCase.updateMany({
      where: { id, status: "waiting" },
      data: { status: d.status, action: d.action, reasonShown: d.reasonShown, internalNote: d.internalNote, decidedBy: d.by, decidedAt: d.at },
    });
    return r.count > 0;
  }

  async addSanction(s: Omit<SanctionRow, "id" | "liftedAt"> & { createdBy: string | null }): Promise<SanctionRow> {
    const r = await this.prisma.sanction.create({ data: s });
    return { id: r.id, userId: r.userId, kind: r.kind, reason: r.reason, until: r.until, caseId: r.caseId, createdAt: r.createdAt, liftedAt: r.liftedAt };
  }

  async sanction(id: string): Promise<SanctionRow | null> {
    return this.prisma.sanction.findUnique({
      where: { id },
      select: { id: true, userId: true, kind: true, reason: true, until: true, caseId: true, createdAt: true, liftedAt: true },
    });
  }

  async sanctionsForUser(userId: string): Promise<SanctionRow[]> {
    return this.prisma.sanction.findMany({
      where: { userId },
      orderBy: { createdAt: "desc" },
      select: { id: true, userId: true, kind: true, reason: true, until: true, caseId: true, createdAt: true, liftedAt: true },
    });
  }

  async liftSanction(id: string, by: string | null, at: Date) {
    const r = await this.prisma.sanction.updateMany({ where: { id, liftedAt: null }, data: { liftedAt: at, liftedBy: by } });
    return r.count > 0;
  }

  private readonly appealSelect = {
    id: true,
    sanctionId: true,
    userId: true,
    message: true,
    status: true,
    note: true,
    decidedAt: true,
    createdAt: true,
  } as const;

  async appeals(status: string | null, offset: number, limit: number): Promise<{ items: AppealRow[]; total: number }> {
    const where = status ? { status } : {};
    const [items, total] = await Promise.all([
      this.prisma.appeal.findMany({ where, orderBy: { createdAt: "asc" }, skip: offset, take: limit, select: this.appealSelect }),
      this.prisma.appeal.count({ where }),
    ]);
    return { items, total };
  }

  appeal(id: string): Promise<AppealRow | null> {
    return this.prisma.appeal.findUnique({ where: { id }, select: this.appealSelect });
  }

  appealsForUser(userId: string): Promise<AppealRow[]> {
    return this.prisma.appeal.findMany({ where: { userId }, orderBy: { createdAt: "desc" }, select: this.appealSelect });
  }

  async createAppeal(a: { sanctionId: string; userId: string; message: string; at: Date }): Promise<AppealRow | null> {
    const existing = await this.prisma.appeal.findUnique({ where: { sanctionId: a.sanctionId }, select: { id: true } });
    if (existing) return null;
    return this.prisma.appeal.create({
      data: { sanctionId: a.sanctionId, userId: a.userId, message: a.message, createdAt: a.at },
      select: this.appealSelect,
    });
  }

  async decideAppeal(id: string, status: "upheld" | "overturned", by: string | null, note: string | null, at: Date) {
    const r = await this.prisma.appeal.updateMany({ where: { id, status: "open" }, data: { status, decidedBy: by, note, decidedAt: at } });
    return r.count > 0;
  }

  async actionedTargets(kind: string, ids: string[]) {
    const rows = await this.prisma.moderationCase.findMany({
      where: { targetKind: kind, targetId: { in: ids }, status: "actioned" },
      select: { targetId: true },
    });
    return rows.map((r) => r.targetId);
  }

  async targetsWithStatus(kind: string, status: "waiting" | "actioned", cap: number) {
    const rows = await this.prisma.moderationCase.findMany({
      where: { targetKind: kind, status },
      select: { targetId: true },
      orderBy: { createdAt: "desc" },
      take: cap,
    });
    return rows.map((r) => r.targetId);
  }

  async restoreTarget(kind: string, id: string, by: string | null, at: Date, note: string | null) {
    const r = await this.prisma.moderationCase.updateMany({
      where: { targetKind: kind, targetId: id, status: "actioned" },
      data: { status: "dismissed", action: "restore", decidedBy: by, decidedAt: at, ...(note ? { internalNote: note } : {}) },
    });
    return r.count > 0;
  }
}
