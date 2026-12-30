import { Prisma, type PrismaClient } from "@heymey/db";
import type { AutomationKind, AutomationStore, BulkFilter, LogRow } from "../application/paper-automation.js";
import { paperNotReady } from "../application/past-papers.js";

type DraftRow = Awaited<ReturnType<PrismaClient["paperQuestionDraft"]["findUnique"]>>;

/**
 * Raw SQL over PaperDraftMeta and AutomationLog (sql 022; no Prisma model, the papers service owns them) plus the
 * Prisma draft and question tables. `publishQuestion` is paper-questions' publishAsQuestion, so the learner question
 * is built exactly as a reviewer's approval builds it.
 */
export class PrismaAutomationStore implements AutomationStore {
  constructor(
    private readonly prisma: PrismaClient,
    private readonly publishQuestion: (row: NonNullable<DraftRow>) => Promise<string | null>,
  ) {}

  async publishableAutoChecked(limit: number) {
    const rows = await this.prisma.$queryRaw<{ id: string }[]>`
      SELECT d."id"::text AS id FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
      WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked' AND m."takenDownAt" IS NULL
        AND d."kind" = 'single_choice' AND d."correctOptionId" IS NOT NULL AND d."answerKeySource" IS NOT NULL
        AND (cardinality(d."imageUrls") = 0 OR (cardinality(d."imageUrls") = 1
          AND EXISTS (SELECT 1 FROM "Setting" s WHERE s."key" = 'papers.publish_figures' AND btrim(s."value"::text, '"') = '1')))
      ORDER BY m."confidence" DESC, d."id" LIMIT ${limit}`;
    return rows.map((r) => r.id);
  }

  async publish(draftId: string, at: Date) {
    const claimed = await this.prisma.paperQuestionDraft.updateMany({
      where: { id: draftId, status: "pending", correctOptionId: { not: null }, answerKeySource: { not: null } },
      data: { status: "approved", reviewedAt: at, reviewNote: "Auto-checked from the official paper (automatic publishing)" },
    });
    if (claimed.count === 0) return null;
    let row = await this.prisma.paperQuestionDraft.findUnique({ where: { id: draftId } });
    if (!row) return null;
    const questionId = await this.publishQuestion(row);
    if (questionId && !row.questionId) row = await this.prisma.paperQuestionDraft.update({ where: { id: draftId }, data: { questionId } });
    await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "autoPublishedAt" = ${at}, "verifiedAt" = NULL, "takenDownAt" = NULL, "updatedAt" = now() WHERE "draftId"::text = ${draftId}`;
    return { examCode: row.examCode, questionId: row.questionId ?? null };
  }

  async autoDraftOfQuestion(questionId: string) {
    // Most reported questions never came from a paper draft: answer from the Prisma table without touching sql 022 columns.
    if (!(await this.prisma.paperQuestionDraft.findFirst({ where: { questionId }, select: { id: true } }))) return null;
    const rows = await this.prisma.$queryRaw<{ id: string; verified: boolean; down: boolean }[]>`
      SELECT d."id"::text AS id, m."verifiedAt" IS NOT NULL AS verified, (m."takenDownAt" IS NOT NULL AND d."status" <> 'approved') AS down
      FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
      WHERE d."questionId"::text = ${questionId} AND m."autoPublishedAt" IS NOT NULL LIMIT 1`;
    const r = rows[0];
    return r ? { draftId: r.id, verified: r.verified, takenDown: r.down } : null;
  }

  async reporters(questionId: string) {
    const rows = await this.prisma.questionReport.findMany({ where: { questionId, status: "received" }, distinct: ["userId"], select: { userId: true } });
    return rows.length;
  }

  async takeDown(draftId: string, reason: string, at: Date) {
    const moved = await this.prisma.paperQuestionDraft.updateMany({ where: { id: draftId, status: "approved" }, data: { status: "pending", reviewedBy: null, reviewedAt: null, reviewNote: reason } });
    if (moved.count === 0) return null;
    const row = await this.prisma.paperQuestionDraft.findUnique({ where: { id: draftId } });
    if (!row) return null;
    if (row.questionId) await this.prisma.question.updateMany({ where: { id: row.questionId, status: "published" }, data: { status: "in_review" } });
    await this.prisma.$executeRaw`
      UPDATE "PaperDraftMeta" SET "takenDownAt" = ${at}, "reviewState" = 'manual', "needsReview" = true,
        "autoCheckReasons" = array_append(array_remove("autoCheckReasons", ${reason}), ${reason}), "updatedAt" = now()
      WHERE "draftId"::text = ${draftId}`;
    return { examCode: row.examCode, questionId: row.questionId ?? null };
  }

  async republish(draftId: string, at: Date) {
    const moved = await this.prisma.paperQuestionDraft.updateMany({ where: { id: draftId, status: "pending" }, data: { status: "approved", reviewedAt: at } });
    if (moved.count === 0) return false;
    const row = await this.prisma.paperQuestionDraft.findUnique({ where: { id: draftId } });
    if (row?.questionId) await this.prisma.question.updateMany({ where: { id: row.questionId, status: "in_review" }, data: { status: "published" } });
    await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "takenDownAt" = NULL, "updatedAt" = now() WHERE "draftId"::text = ${draftId}`;
    return true;
  }

  private where(f: BulkFilter & { onlyUnverified: boolean }) {
    return Prisma.sql`m."autoPublishedAt" IS NOT NULL AND d."status" = 'approved'
      ${f.examCode ? Prisma.sql`AND d."examCode" = ${f.examCode}` : Prisma.empty}
      ${f.year ? Prisma.sql`AND d."year" = ${f.year}` : Prisma.empty}
      ${f.sourceUrl ? Prisma.sql`AND d."sourceUrl" = ${f.sourceUrl}` : Prisma.empty}
      ${f.onlyUnverified ? Prisma.sql`AND m."verifiedAt" IS NULL` : Prisma.empty}`;
  }

  async matching(f: BulkFilter & { onlyUnverified: boolean }, limit: number) {
    const rows = await this.prisma.$queryRaw<{ id: string }[]>`
      SELECT d."id"::text AS id FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE ${this.where(f)} LIMIT ${limit}`;
    return rows.map((r) => r.id);
  }

  async verify(draftIds: string[], by: string | null, at: Date) {
    if (draftIds.length === 0) return 0;
    return this.prisma.$executeRaw`
      UPDATE "PaperDraftMeta" SET "verifiedAt" = ${at}, "verifiedBy" = ${by}::uuid, "updatedAt" = now()
      WHERE "draftId"::text IN (${Prisma.join(draftIds)}) AND "verifiedAt" IS NULL`;
  }

  async log(e: Omit<LogRow, "id" | "createdAt" | "undoneAt">) {
    await this.prisma.$executeRaw`
      INSERT INTO "AutomationLog" ("kind", "ref", "examCode", "summary", "payload")
      VALUES (${e.kind}, ${e.ref}, ${e.examCode}, ${e.summary}, ${JSON.stringify(e.payload)}::jsonb)`;
  }

  async listLog(f: { kind?: AutomationKind | undefined; undone?: boolean | undefined; limit: number; offset: number }) {
    const where = Prisma.sql`TRUE
      ${f.kind ? Prisma.sql`AND "kind" = ${f.kind}` : Prisma.empty}
      ${f.undone === true ? Prisma.sql`AND "undoneAt" IS NOT NULL` : f.undone === false ? Prisma.sql`AND "undoneAt" IS NULL` : Prisma.empty}`;
    const [items, total] = await Promise.all([
      this.prisma.$queryRaw<(Omit<LogRow, "id"> & { id: bigint })[]>`
        SELECT "id", "kind", "ref", "examCode", "summary", "payload", "createdAt", "undoneAt" FROM "AutomationLog" WHERE ${where}
        ORDER BY "id" DESC LIMIT ${f.limit} OFFSET ${f.offset}`,
      this.prisma.$queryRaw<{ n: bigint }[]>`SELECT count(*) AS n FROM "AutomationLog" WHERE ${where}`,
    ]);
    return { items: items.map((r) => ({ ...r, id: Number(r.id) })), total: Number(total[0]?.n ?? 0) };
  }

  async logRows(ids: number[]) {
    if (ids.length === 0) return [];
    const rows = await this.prisma.$queryRaw<(Omit<LogRow, "id"> & { id: bigint })[]>`
      SELECT "id", "kind", "ref", "examCode", "summary", "payload", "createdAt", "undoneAt" FROM "AutomationLog" WHERE "id" IN (${Prisma.join(ids)})`;
    return rows.map((r) => ({ ...r, id: Number(r.id) }));
  }

  async markUndone(id: number, by: string | null, at: Date) {
    await this.prisma.$executeRaw`UPDATE "AutomationLog" SET "undoneAt" = ${at}, "undoneBy" = ${by}::uuid WHERE "id" = ${id}`;
  }

  async clearTopic(draftId: string) {
    return (await this.prisma.$executeRaw`UPDATE "PaperDraftMeta" SET "topicId" = NULL, "mapConfidence" = NULL, "mapMethod" = NULL, "updatedAt" = now() WHERE "draftId"::text = ${draftId}`) > 0;
  }

  async publishablePapers(limit: number) {
    const rows = await this.prisma.pastPaper.findMany({
      where: { status: "hidden", kind: "question_paper", examCode: { not: { endsWith: "-other" } } },
      orderBy: { fetchedAt: "asc" },
      take: limit,
    });
    return rows.filter((r) => paperNotReady(r) === null).map((r) => ({ id: r.id, examCode: r.examCode, title: r.title }));
  }

  async setPaperStatus(paperId: string, status: "hidden" | "published") {
    const r = await this.prisma.pastPaper.updateMany({
      where: { id: paperId, status: status === "published" ? "hidden" : "published" },
      data: { status, ...(status === "published" ? { reviewedAt: new Date(), reviewedBy: null } : {}) },
    });
    return r.count > 0;
  }

  /** `ref` is the ExamAlert id the automation published: the alert is removed and its change goes back to pending. */
  async undoAlert(ref: string) {
    const alert = await this.prisma.examAlert.findUnique({ where: { id: ref }, select: { id: true, changeId: true } });
    if (!alert) return false;
    await this.prisma.$transaction([
      ...(alert.changeId ? [this.prisma.examWatchChange.updateMany({ where: { id: alert.changeId }, data: { status: "pending", reviewedBy: null, reviewedAt: null, alertId: null } })] : []),
      this.prisma.examAlert.delete({ where: { id: alert.id } }),
    ]);
    return true;
  }
}
