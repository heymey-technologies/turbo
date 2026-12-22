import type { PrismaClient } from "@heymey/db";
import {
  REVIEWABLE,
  statusAfter,
  type LessonForReview,
  type QuestionForReview,
  type ReportRow,
  type ReportStatus,
  type ReviewDecision,
  type ReviewKind,
  type ReviewQueueFilter,
  type ReviewQueueRow,
  type ReviewStore,
} from "../application/review.js";

const waiting = [...REVIEWABLE];

/** Review Desk over content-owned tables (BOLT-0126). */
export class PrismaReviewStore implements ReviewStore {
  constructor(private readonly prisma: PrismaClient) {}

  async summary(since: Date) {
    const [questionsWaiting, lessonsWaiting, qVerified, lVerified, reportsOpen, qRejected] = await Promise.all([
      this.prisma.question.count({ where: { status: { in: waiting } } }),
      this.prisma.lesson.count({ where: { status: { in: waiting } } }),
      this.prisma.questionVersion.count({ where: { status: "published", publishedAt: { gte: since }, reviewedBy: { not: null } } }),
      this.prisma.lesson.count({ where: { status: "published", publishedAt: { gte: since }, reviewedBy: { not: null } } }),
      this.prisma.questionReport.count({ where: { status: { in: ["received", "triaged"] } } }),
      this.prisma.question.count({ where: { status: "retired" } }),
    ]);
    return {
      questionsWaiting,
      lessonsWaiting,
      verifiedThisWeek: qVerified + lVerified,
      rejectedTotal: qRejected,
      reportsOpen,
    };
  }

  async queue(f: ReviewQueueFilter): Promise<{ items: ReviewQueueRow[]; total: number }> {
    const statuses = f.status ? [f.status] : waiting;
    const q = f.q?.trim();
    const wantQ = f.kind !== "lesson";
    const wantL = f.kind !== "question";
    const qWhere = {
      status: { in: statuses },
      ...(q ? { versions: { some: { stem: { contains: q, mode: "insensitive" as const } } } } : {}),
    };
    const lWhere = { status: { in: statuses }, ...(q ? { title: { contains: q, mode: "insensitive" as const } } : {}) };
    const take = f.offset + f.limit;
    const [questions, qTotal, lessons, lTotal] = await Promise.all([
      wantQ
        ? this.prisma.question.findMany({
            where: qWhere,
            orderBy: { createdAt: "asc" },
            take,
            select: { id: true, topicId: true, status: true, createdAt: true, currentVersion: true, versions: { select: { version: true, stem: true, sourceId: true } } },
          })
        : Promise.resolve([]),
      wantQ ? this.prisma.question.count({ where: qWhere }) : Promise.resolve(0),
      wantL
        ? this.prisma.lesson.findMany({ where: lWhere, orderBy: { createdAt: "asc" }, take, select: { id: true, topicId: true, status: true, createdAt: true, title: true } })
        : Promise.resolve([]),
      wantL ? this.prisma.lesson.count({ where: lWhere }) : Promise.resolve(0),
    ]);
    const sourceIds = questions.flatMap((x) => x.versions.map((v) => v.sourceId)).filter((s): s is string => !!s);
    const sources = sourceIds.length
      ? await this.prisma.source.findMany({ where: { id: { in: sourceIds } }, select: { id: true, kind: true } })
      : [];
    const kindOf = new Map(sources.map((s) => [s.id, s.kind]));
    const rows: ReviewQueueRow[] = [
      ...questions.map((x) => {
        const v = x.versions.find((v) => v.version === x.currentVersion) ?? x.versions.at(-1);
        return {
          id: x.id,
          kind: "question" as const,
          preview: v?.stem ?? "",
          topicId: x.topicId,
          sourceKind: v?.sourceId ? (kindOf.get(v.sourceId) ?? null) : null,
          status: x.status,
          createdAt: x.createdAt,
        };
      }),
      ...lessons.map((l) => ({
        id: l.id,
        kind: "lesson" as const,
        preview: l.title,
        topicId: l.topicId,
        sourceKind: "textbook",
        status: l.status,
        createdAt: l.createdAt,
      })),
    ].sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime());
    return { items: rows.slice(f.offset, f.offset + f.limit), total: qTotal + lTotal };
  }

  async question(id: string): Promise<QuestionForReview | null> {
    const q = await this.prisma.question.findUnique({ where: { id }, include: { versions: true } });
    if (!q) return null;
    const v = q.versions.find((x) => x.version === q.currentVersion) ?? q.versions.sort((a, b) => b.version - a.version)[0];
    if (!v) return null;
    const source = v.sourceId ? await this.prisma.source.findUnique({ where: { id: v.sourceId } }) : null;
    const options = Array.isArray(v.options)
      ? (v.options as unknown[]).flatMap((o) =>
          o && typeof o === "object" && "id" in o && "text" in o
            ? [
                {
                  id: String(o.id),
                  text: String(o.text),
                  imageUrl: "imageUrl" in o && typeof o.imageUrl === "string" ? o.imageUrl : null,
                  imageAlt: "imageAlt" in o && typeof o.imageAlt === "string" ? o.imageAlt : null,
                },
              ]
            : [],
        )
      : [];
    return {
      id: q.id,
      topicId: q.topicId,
      status: q.status,
      difficulty: q.difficulty,
      language: q.language,
      pyq: { examCode: q.pyqExamCode, paperCode: q.pyqPaperCode, year: q.pyqYear, number: q.pyqNumber },
      version: v.version,
      stem: v.stem,
      imageUrl: v.imageUrl,
      imageAlt: v.imageAlt,
      options,
      correctOptionIds: v.correctOptionIds,
      explanationMarkdown: v.explanationMarkdown,
      source: source ? { citation: source.citation, url: source.url, kind: source.kind, answerKeySource: source.answerKeySource } : null,
      createdAt: q.createdAt,
    };
  }

  async lesson(id: string): Promise<LessonForReview | null> {
    const l = await this.prisma.lesson.findUnique({ where: { id } });
    return l
      ? {
          id: l.id,
          topicId: l.topicId,
          status: l.status,
          version: l.version,
          title: l.title,
          bodyMarkdown: l.bodyMarkdown,
          readingMinutes: l.readingMinutes,
          sourceCitation: l.sourceCitation,
          sourceUrl: l.sourceUrl,
          createdAt: l.createdAt,
        }
      : null;
  }

  async decide(kind: ReviewKind, id: string, decision: ReviewDecision, reviewerId: string | null, at: Date, note: string | null) {
    const status = statusAfter(kind, decision);
    const published = decision === "verify";
    if (kind === "lesson") {
      const r = await this.prisma.lesson.updateMany({
        where: { id, status: { in: waiting } },
        data: { status, reviewNote: note, reviewedBy: reviewerId, publishedAt: published ? at : null },
      });
      return r.count > 0;
    }
    return this.prisma.$transaction(async (tx) => {
      const q = await tx.question.findUnique({ where: { id }, select: { currentVersion: true } });
      if (!q) return false;
      const r = await tx.question.updateMany({ where: { id, status: { in: waiting } }, data: { status, reviewNote: note } });
      if (r.count === 0) return false;
      await tx.questionVersion.updateMany({
        where: { questionId: id, version: q.currentVersion },
        data: {
          status: published ? "published" : decision === "needs_changes" ? "draft" : "superseded",
          reviewedBy: reviewerId,
          publishedAt: published ? at : null,
        },
      });
      return true;
    });
  }

  async reports(status: ReportStatus | null, offset: number, limit: number): Promise<{ items: ReportRow[]; total: number }> {
    const where = status ? { status } : {};
    const [rows, total] = await Promise.all([
      this.prisma.questionReport.findMany({ where, orderBy: { createdAt: "desc" }, skip: offset, take: limit }),
      this.prisma.questionReport.count({ where }),
    ]);
    const versions = rows.length
      ? await this.prisma.questionVersion.findMany({
          where: { OR: rows.map((r) => ({ questionId: r.questionId, version: r.questionVersion })) },
          select: { questionId: true, version: true, stem: true },
        })
      : [];
    const stem = new Map(versions.map((v) => [`${v.questionId}:${v.version}`, v.stem]));
    return {
      items: rows.map((r) => ({
        id: r.id,
        questionId: r.questionId,
        questionVersion: r.questionVersion,
        reason: r.reason,
        note: r.note,
        status: r.status,
        createdAt: r.createdAt,
        stem: stem.get(`${r.questionId}:${r.questionVersion}`) ?? null,
      })),
      total,
    };
  }

  async setReportStatus(id: string, status: ReportStatus) {
    const r = await this.prisma.questionReport.updateMany({ where: { id }, data: { status } });
    return r.count > 0;
  }
}
