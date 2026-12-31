import type { PrismaClient } from "@heymey/db";
import type { ReviewKind } from "../application/review.js";
import type { LessonDraftInput, QuestionDraftInput, StudioRow, StudioStore } from "../application/studio.js";

const sourceData = (input: QuestionDraftInput, at: Date) => ({
  citation: input.source.citation.trim(),
  url: input.source.url || null,
  kind: input.source.kind,
  answerKeySource: input.source.answerKeySource?.trim() || null,
  retrievedAt: at,
});

const optionsJson = (input: QuestionDraftInput) =>
  input.options.map((o) => ({
    id: o.id,
    text: o.text.trim(),
    ...(o.imageUrl ? { imageUrl: o.imageUrl, imageAlt: o.imageAlt?.trim() || null } : {}),
  }));

/** Studio over content-owned tables (BOLT-0127). Edits replace the draft's current version in place. */
export class PrismaStudioStore implements StudioStore {
  constructor(private readonly prisma: PrismaClient) {}

  async counts(authorId: string | null) {
    const by = authorId ? { createdBy: authorId } : { createdBy: { not: null } };
    const [qd, qn, qr, qp, ld, ln, lr, lp] = await Promise.all([
      this.prisma.question.count({ where: { ...by, status: "draft", reviewNote: null } }),
      this.prisma.question.count({ where: { ...by, status: "draft", reviewNote: { not: null } } }),
      this.prisma.question.count({ where: { ...by, status: "in_review" } }),
      this.prisma.question.count({ where: { ...by, status: "published" } }),
      this.prisma.lesson.count({ where: { ...by, status: "draft", reviewNote: null } }),
      this.prisma.lesson.count({ where: { ...by, status: "draft", reviewNote: { not: null } } }),
      this.prisma.lesson.count({ where: { ...by, status: "in_review" } }),
      this.prisma.lesson.count({ where: { ...by, status: "published" } }),
    ]);
    return { drafts: qd + ld, needsChanges: qn + ln, inReview: qr + lr, verified: qp + lp };
  }

  async list(authorId: string | null, status: string | null, offset: number, limit: number) {
    const where = {
      ...(authorId ? { createdBy: authorId } : { createdBy: { not: null } }),
      ...(status ? { status } : {}),
    };
    const take = offset + limit;
    const [qs, qt, ls, lt] = await Promise.all([
      this.prisma.question.findMany({
        where,
        orderBy: { createdAt: "desc" },
        take,
        select: { id: true, topicId: true, status: true, reviewNote: true, createdAt: true, currentVersion: true, versions: { select: { version: true, stem: true } } },
      }),
      this.prisma.question.count({ where }),
      this.prisma.lesson.findMany({
        where,
        orderBy: { updatedAt: "desc" },
        take,
        select: { id: true, topicId: true, status: true, reviewNote: true, updatedAt: true, title: true },
      }),
      this.prisma.lesson.count({ where }),
    ]);
    const rows: StudioRow[] = [
      ...qs.map((q) => ({
        id: q.id,
        kind: "question" as const,
        title: q.versions.find((v) => v.version === q.currentVersion)?.stem ?? "",
        topicId: q.topicId,
        status: q.status,
        reviewNote: q.reviewNote,
        updatedAt: q.createdAt,
      })),
      ...ls.map((l) => ({
        id: l.id,
        kind: "lesson" as const,
        title: l.title,
        topicId: l.topicId,
        status: l.status,
        reviewNote: l.reviewNote,
        updatedAt: l.updatedAt,
      })),
    ].sort((a, b) => b.updatedAt.getTime() - a.updatedAt.getTime());
    return { items: rows.slice(offset, offset + limit), total: qt + lt };
  }

  async owner(kind: ReviewKind, id: string) {
    const r =
      kind === "lesson"
        ? await this.prisma.lesson.findUnique({ where: { id }, select: { createdBy: true, status: true } })
        : await this.prisma.question.findUnique({ where: { id }, select: { createdBy: true, status: true } });
    return r;
  }

  async createQuestion(input: QuestionDraftInput, authorId: string | null, at: Date = new Date()) {
    return this.prisma.$transaction(async (tx) => {
      const source = await tx.source.create({ data: sourceData(input, at) });
      const q = await tx.question.create({
        data: {
          topicId: input.topicId,
          language: input.language,
          difficulty: input.difficulty,
          status: "draft",
          createdBy: authorId,
          pyqExamCode: input.pyq?.examCode ?? null,
          pyqPaperCode: input.pyq?.paperCode ?? null,
          pyqYear: input.pyq?.year ?? null,
          pyqNumber: input.pyq?.number ?? null,
          versions: {
            create: {
              version: 1,
              stem: input.stem.trim(),
              imageUrl: input.imageUrl || null,
              imageAlt: input.imageUrl ? input.imageAlt?.trim() || null : null,
              options: optionsJson(input),
              correctOptionIds: input.correctOptionIds,
              explanationMarkdown: input.explanationMarkdown.trim(),
              sourceId: source.id,
              status: "draft",
            },
          },
        },
        select: { id: true },
      });
      return q.id;
    });
  }

  async updateQuestion(id: string, input: QuestionDraftInput) {
    return this.prisma.$transaction(async (tx) => {
      const q = await tx.question.findUnique({ where: { id }, select: { currentVersion: true, status: true } });
      if (!q || q.status !== "draft") return false;
      const v = await tx.questionVersion.findUnique({ where: { questionId_version: { questionId: id, version: q.currentVersion } } });
      if (!v) return false;
      const source = await tx.source.create({ data: sourceData(input, new Date()) });
      await tx.question.update({
        where: { id },
        data: {
          topicId: input.topicId,
          language: input.language,
          difficulty: input.difficulty,
          pyqExamCode: input.pyq?.examCode ?? null,
          pyqPaperCode: input.pyq?.paperCode ?? null,
          pyqYear: input.pyq?.year ?? null,
          pyqNumber: input.pyq?.number ?? null,
        },
      });
      await tx.questionVersion.update({
        where: { id: v.id },
        data: {
          stem: input.stem.trim(),
          imageUrl: input.imageUrl || null,
          imageAlt: input.imageUrl ? input.imageAlt?.trim() || null : null,
          options: optionsJson(input),
          correctOptionIds: input.correctOptionIds,
          explanationMarkdown: input.explanationMarkdown.trim(),
          sourceId: source.id,
        },
      });
      return true;
    });
  }

  async createLesson(input: LessonDraftInput, readingMinutes: number, authorId: string | null) {
    const last = await this.prisma.lesson.findFirst({ where: { topicId: input.topicId }, orderBy: { version: "desc" }, select: { version: true } });
    const l = await this.prisma.lesson.create({
      data: {
        topicId: input.topicId,
        version: (last?.version ?? 0) + 1,
        title: input.title.trim(),
        bodyMarkdown: input.bodyMarkdown.trim(),
        readingMinutes,
        sourceCitation: input.sourceCitation.trim(),
        sourceUrl: input.sourceUrl || null,
        status: "draft",
        createdBy: authorId,
      },
      select: { id: true },
    });
    return l.id;
  }

  async updateLesson(id: string, input: LessonDraftInput, readingMinutes: number) {
    const r = await this.prisma.lesson.updateMany({
      where: { id, status: "draft" },
      data: {
        title: input.title.trim(),
        bodyMarkdown: input.bodyMarkdown.trim(),
        readingMinutes,
        sourceCitation: input.sourceCitation.trim(),
        sourceUrl: input.sourceUrl || null,
      },
    });
    return r.count > 0;
  }

  async submit(kind: ReviewKind, id: string) {
    const r =
      kind === "lesson"
        ? await this.prisma.lesson.updateMany({ where: { id, status: "draft" }, data: { status: "in_review" } })
        : await this.prisma.question.updateMany({ where: { id, status: "draft" }, data: { status: "in_review" } });
    return r.count > 0;
  }

  async publish(kind: ReviewKind, id: string, at: Date) {
    return this.prisma.$transaction(async (tx) => {
      const live = { status: "published", publishedAt: at, reviewedBy: null };
      if (kind === "lesson") {
        const r = await tx.lesson.updateMany({ where: { id, status: "draft" }, data: { ...live, reviewNote: null } });
        if (r.count === 0) return false;
        const { topicId } = await tx.lesson.findUniqueOrThrow({ where: { id }, select: { topicId: true } });
        // A topic has one live lesson: the one it replaces is kept, not shown.
        await tx.lesson.updateMany({ where: { topicId, status: "published", id: { not: id } }, data: { status: "superseded" } });
        return true;
      }
      const r = await tx.question.updateMany({ where: { id, status: "draft" }, data: { status: "published", reviewNote: null } });
      if (r.count === 0) return false;
      const q = await tx.question.findUniqueOrThrow({ where: { id }, select: { currentVersion: true } });
      await tx.questionVersion.updateMany({ where: { questionId: id, version: q.currentVersion }, data: live });
      return true;
    });
  }
}
