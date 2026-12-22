import type { PrismaClient } from "@heymey/db";
import { parseOptions, sourceOf, stemMedia, type QuestionReader, type QuestionWithKey } from "../domain/question.js";

const LANGS = new Set(["en", "ta", "hi"]);


function whyWrong(json: unknown): Record<string, string> {
  if (!json || typeof json !== "object" || Array.isArray(json)) return {};
  return Object.fromEntries(Object.entries(json as Record<string, unknown>).filter((e): e is [string, string] => typeof e[1] === "string"));
}

/** Read-only adapter over `Question` + `QuestionVersion` + `Source` (owned by content). */
export class PrismaQuestionReader implements QuestionReader {
  constructor(private readonly prisma: PrismaClient) {}

  async withKeys(questionIds: readonly string[], opts?: { includeInReview?: boolean }): Promise<QuestionWithKey[]> {
    const statuses = opts?.includeInReview ? ["published", "in_review"] : ["published"];
    if (!questionIds.length) return [];
    const rows = await this.prisma.question.findMany({
      where: { id: { in: [...questionIds] }, status: { in: statuses } },
      include: { versions: { where: { status: { in: statuses } }, orderBy: { version: "desc" }, take: 3 } },
    });
    const pickV = (r: (typeof rows)[number]) => r.versions.find((x) => x.status === "published") ?? r.versions[0];
    const sourceIds = rows.flatMap((r) => {
      const sid = pickV(r)?.sourceId;
      return sid ? [sid] : [];
    });
    const sources = new Map(
      (sourceIds.length ? await this.prisma.source.findMany({ where: { id: { in: sourceIds } } }) : []).map((s) => [s.id, s]),
    );
    return rows.flatMap((q) => {
      const v = q.versions.find((x) => x.status === "published") ?? q.versions[0];
      if (!v) return [];
      const src = v.sourceId ? (sources.get(v.sourceId) ?? null) : null;
      const source = sourceOf(src, { examCode: q.pyqExamCode, paperCode: q.pyqPaperCode, year: q.pyqYear, number: q.pyqNumber }, v.status === "published" ? v.reviewedBy : null);
      return [
        {
          question: {
            id: q.id,
            version: v.version,
            topicId: q.topicId,
            kind: q.kind,
            language: (LANGS.has(q.language) ? q.language : "en") as "en" | "ta" | "hi",
            stem: v.stem,
            ...stemMedia(v),
            options: parseOptions(v.options),
            difficulty: Math.min(5, Math.max(1, q.difficulty)),
            source,
            affectedNote: v.affectedNote,
          },
          key: {
            questionId: q.id,
            topicId: q.topicId,
            correctOptionIds: v.correctOptionIds,
            explanationMarkdown: v.explanationMarkdown,
            whyWrong: whyWrong(v.whyWrong),
            source,
          },
        },
      ];
    });
  }
}
