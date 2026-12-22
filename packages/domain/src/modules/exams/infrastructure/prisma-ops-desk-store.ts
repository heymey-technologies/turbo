import type { PrismaClient } from "@heymey/db";
import type { DraftRow, OpsDeskStore, SentAlertRow } from "../application/ops-desk.js";

/** Ops Desk over exams-owned tables (BOLT-0130). */
export class PrismaOpsDeskStore implements OpsDeskStore {
  constructor(private readonly prisma: PrismaClient) {}

  async examIdByCode(code: string) {
    const e = await this.prisma.exam.findFirst({ where: { code }, select: { id: true } });
    return e?.id ?? null;
  }

  createDraft(d: Omit<DraftRow, "id" | "status" | "decidedBy" | "decidedAt" | "alertId">): Promise<DraftRow> {
    return this.prisma.examAlertDraft.create({ data: d });
  }

  draft(id: string): Promise<DraftRow | null> {
    return this.prisma.examAlertDraft.findUnique({ where: { id } });
  }

  drafts(status: string, limit: number): Promise<DraftRow[]> {
    return this.prisma.examAlertDraft.findMany({ where: { status }, orderBy: { createdAt: "desc" }, take: limit });
  }

  async publishDraft(id: string, examId: string, approverId: string, at: Date) {
    return this.prisma.$transaction(async (tx) => {
      const draft = await tx.examAlertDraft.findUnique({ where: { id } });
      if (!draft || draft.status !== "waiting") return null;
      const claimed = await tx.examAlertDraft.updateMany({
        where: { id, status: "waiting" },
        data: { status: "published", decidedBy: approverId, decidedAt: at },
      });
      if (claimed.count !== 1) return null;
      const alert = await tx.examAlert.create({
        data: {
          examId,
          kind: draft.kind,
          title: draft.title,
          summary: draft.summary,
          officialUrl: draft.officialUrl,
          publishedBy: approverId,
          publishedAt: at,
        },
        select: { id: true },
      });
      await tx.examAlertDraft.update({ where: { id }, data: { alertId: alert.id } });
      return { alertId: alert.id };
    });
  }

  async discardDraft(id: string, by: string, at: Date) {
    const r = await this.prisma.examAlertDraft.updateMany({
      where: { id, status: "waiting" },
      data: { status: "discarded", decidedBy: by, decidedAt: at },
    });
    return r.count > 0;
  }

  async sent(limit: number, before: Date | null): Promise<SentAlertRow[]> {
    const rows = await this.prisma.examAlert.findMany({
      where: before ? { publishedAt: { lt: before } } : {},
      orderBy: { publishedAt: "desc" },
      take: limit,
      include: { exam: { select: { code: true } } },
    });
    return rows.map((a) => ({
      id: a.id,
      examCode: a.exam.code,
      kind: a.kind,
      title: a.title,
      summary: a.summary,
      officialUrl: a.officialUrl,
      publishedAt: a.publishedAt,
      fromWatcher: a.changeId !== null,
    }));
  }

  async counts(weekStart: Date) {
    const [pendingChanges, draftsWaiting, sentThisWeek] = await Promise.all([
      this.prisma.examWatchChange.count({ where: { status: "pending" } }),
      this.prisma.examAlertDraft.count({ where: { status: "waiting" } }),
      this.prisma.examAlert.count({ where: { publishedAt: { gte: weekStart } } }),
    ]);
    return { pendingChanges, draftsWaiting, sentThisWeek };
  }

  async sources() {
    const [all, pending] = await Promise.all([
      this.prisma.examWatchChange.groupBy({ by: ["watchUrl"], _count: { _all: true }, _max: { receivedAt: true } }),
      this.prisma.examWatchChange.groupBy({ by: ["watchUrl"], where: { status: "pending" }, _count: { _all: true } }),
    ]);
    const p = new Map(pending.map((r) => [r.watchUrl, r._count._all]));
    return all
      .map((r) => ({ url: r.watchUrl, lastChangeAt: r._max.receivedAt ?? new Date(0), changes: r._count._all, pending: p.get(r.watchUrl) ?? 0 }))
      .sort((a, b) => b.lastChangeAt.getTime() - a.lastChangeAt.getTime());
  }
}
