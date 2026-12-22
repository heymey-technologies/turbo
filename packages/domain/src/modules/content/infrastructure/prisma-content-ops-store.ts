import type { PrismaClient } from "@heymey/db";
import type { BulkKind, ContentOpsStore, RawCoverage } from "../application/content-ops.js";

type Counts = { examCode: string; n: bigint }[];
const num = (rows: Counts): Map<string, number> => new Map(rows.map((r) => [r.examCode, Number(r.n)]));

/**
 * Raw SQL over Topic, TopicExamTag, Lesson, Question, PaperQuestionDraft and AutomationLog (sql 022). Read-mostly: the only writes
 * are the guarded status moves of `publish` and `revert`, each limited to the ids it is given and to rows still in the expected
 * state, so running a chunk twice changes nothing the second time.
 */
export class PrismaContentOpsStore implements ContentOpsStore {
  constructor(private readonly prisma: PrismaClient) {}

  async coverage(): Promise<RawCoverage[]> {
    const p = this.prisma;
    const [exams, topics, held, withLessons, lessonsReview, withQuestions, qReview, qPublished, papers, pyq] = await Promise.all([
      p.$queryRaw<{ code: string; name: string }[]>`SELECT "code", "name" FROM "Exam" ORDER BY "code"`,
      p.$queryRaw<Counts>`SELECT x."examCode", count(*) AS n FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" WHERE t."retiredAt" IS NULL GROUP BY 1`,
      p.$queryRaw<Counts>`SELECT x."examCode", count(*) AS n FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" WHERE t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-' GROUP BY 1`,
      p.$queryRaw<Counts>`SELECT x."examCode", count(DISTINCT t."id") AS n FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" JOIN "Lesson" l ON l."topicId" = t."id" AND l."status" = 'published' WHERE t."retiredAt" IS NULL GROUP BY 1`,
      p.$queryRaw<Counts>`SELECT x."examCode", count(*) AS n FROM "TopicExamTag" x JOIN "Lesson" l ON l."topicId" = x."topicId" AND l."status" = 'in_review' GROUP BY 1`,
      p.$queryRaw<Counts>`
        SELECT x."examCode", count(*) AS n FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" AND t."retiredAt" IS NULL
        WHERE (SELECT count(*) FROM "Question" q WHERE q."topicId" = t."id" AND q."status" = 'published') >= 3 GROUP BY 1`,
      p.$queryRaw<Counts>`SELECT x."examCode", count(*) AS n FROM "TopicExamTag" x JOIN "Question" q ON q."topicId" = x."topicId" AND q."status" = 'in_review' GROUP BY 1`,
      p.$queryRaw<Counts>`SELECT x."examCode", count(*) AS n FROM "TopicExamTag" x JOIN "Question" q ON q."topicId" = x."topicId" AND q."status" = 'published' GROUP BY 1`,
      p.$queryRaw<{ examCode: string; pending: bigint; auto: bigint; approved: bigint }[]>`
        SELECT d."examCode",
               count(*) FILTER (WHERE d."status" = 'pending') AS pending,
               count(*) FILTER (WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked') AS auto,
               count(*) FILTER (WHERE d."status" = 'approved') AS approved
        FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id" GROUP BY 1`,
      p.$queryRaw<Counts>`SELECT "pyqExamCode" AS "examCode", count(*) AS n FROM "Question" WHERE "pyqExamCode" IS NOT NULL AND "pyqYear" IS NOT NULL AND "status" = 'published' GROUP BY 1`,
    ]);
    const m = { topics: num(topics), held: num(held), withLessons: num(withLessons), lessonsReview: num(lessonsReview), withQuestions: num(withQuestions), qReview: num(qReview), qPublished: num(qPublished), pyq: num(pyq) };
    const paperRows = new Map(papers.map((r) => [r.examCode, r]));
    return exams.map((e) => ({
      examCode: e.code,
      name: e.name,
      topics: m.topics.get(e.code) ?? 0,
      topicsHeld: m.held.get(e.code) ?? 0,
      topicsWithLessons: m.withLessons.get(e.code) ?? 0,
      lessonsInReview: m.lessonsReview.get(e.code) ?? 0,
      topicsWithQuestions: m.withQuestions.get(e.code) ?? 0,
      questionsInReview: m.qReview.get(e.code) ?? 0,
      questionsPublished: m.qPublished.get(e.code) ?? 0,
      papersPending: Number(paperRows.get(e.code)?.pending ?? 0),
      papersAutoChecked: Number(paperRows.get(e.code)?.auto ?? 0),
      papersApproved: Number(paperRows.get(e.code)?.approved ?? 0),
      pyqPublished: m.pyq.get(e.code) ?? 0,
    }));
  }

  async examName(examCode: string): Promise<string | null> {
    const rows = await this.prisma.$queryRaw<{ name: string }[]>`SELECT "name" FROM "Exam" WHERE "code" = ${examCode} LIMIT 1`;
    return rows[0]?.name ?? null;
  }

  async waiting(kind: BulkKind, examCode: string, limit: number): Promise<{ ids: string[]; total: number }> {
    const p = this.prisma;
    if (kind === "topics") {
      const [ids, total] = await Promise.all([
        p.$queryRaw<{ id: string }[]>`
          SELECT t."id"::text AS id FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id"
          WHERE x."examCode" = ${examCode} AND t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-' ORDER BY t."code" LIMIT ${limit}`,
        p.$queryRaw<{ n: bigint }[]>`
          SELECT count(*) AS n FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id"
          WHERE x."examCode" = ${examCode} AND t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-'`,
      ]);
      return { ids: ids.map((r) => r.id), total: Number(total[0]?.n ?? 0) };
    }
    if (kind === "lessons") {
      const [ids, total] = await Promise.all([
        p.$queryRaw<{ id: string }[]>`
          SELECT l."id"::text AS id FROM "Lesson" l WHERE l."status" = 'in_review'
            AND l."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = ${examCode}) ORDER BY l."id" LIMIT ${limit}`,
        p.$queryRaw<{ n: bigint }[]>`
          SELECT count(*) AS n FROM "Lesson" l WHERE l."status" = 'in_review'
            AND l."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = ${examCode})`,
      ]);
      return { ids: ids.map((r) => r.id), total: Number(total[0]?.n ?? 0) };
    }
    const [ids, total] = await Promise.all([
      p.$queryRaw<{ id: string }[]>`
        SELECT q."id"::text AS id FROM "Question" q WHERE q."status" = 'in_review'
          AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = ${examCode}) ORDER BY q."id" LIMIT ${limit}`,
      p.$queryRaw<{ n: bigint }[]>`
        SELECT count(*) AS n FROM "Question" q WHERE q."status" = 'in_review'
          AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = ${examCode})`,
    ]);
    return { ids: ids.map((r) => r.id), total: Number(total[0]?.n ?? 0) };
  }

  async publish(kind: BulkKind, ids: string[], marker: string, at: Date): Promise<string[]> {
    if (ids.length === 0) return [];
    const p = this.prisma;
    if (kind === "topics") {
      const rows = await p.$queryRaw<{ id: string }[]>`
        UPDATE "Topic" SET "retiredAt" = NULL WHERE "id" = ANY(${ids}::uuid[]) AND "retiredAt" IS NOT NULL AND "code" ~ '^r[0-9]+-' RETURNING "id"::text AS id`;
      return rows.map((r) => r.id);
    }
    if (kind === "lessons") {
      const rows = await p.$queryRaw<{ id: string }[]>`
        UPDATE "Lesson" SET "status" = 'published', "publishedAt" = ${at}, "updatedAt" = ${at}, "reviewNote" = ${marker}
        WHERE "id" = ANY(${ids}::uuid[]) AND "status" = 'in_review' RETURNING "id"::text AS id`;
      return rows.map((r) => r.id);
    }
    const moved = await p.$queryRaw<{ id: string }[]>`
      UPDATE "Question" SET "status" = 'published', "reviewNote" = ${marker}
      WHERE "id" = ANY(${ids}::uuid[]) AND "status" = 'in_review' RETURNING "id"::text AS id`;
    const movedIds = moved.map((r) => r.id);
    if (movedIds.length > 0) {
      await p.$executeRaw`
        UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = ${at}
        FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."id" = ANY(${movedIds}::uuid[])`;
    }
    return movedIds;
  }

  async revert(kind: BulkKind, ids: string[]): Promise<number> {
    if (ids.length === 0) return 0;
    const p = this.prisma;
    if (kind === "topics") {
      return p.$executeRaw`UPDATE "Topic" SET "retiredAt" = now() WHERE "id" = ANY(${ids}::uuid[]) AND "retiredAt" IS NULL AND "code" ~ '^r[0-9]+-'`;
    }
    if (kind === "lessons") {
      return p.$executeRaw`
        UPDATE "Lesson" SET "status" = 'in_review', "publishedAt" = NULL, "updatedAt" = now()
        WHERE "id" = ANY(${ids}::uuid[]) AND "status" = 'published' AND "reviewNote" LIKE 'bulk-desk-%'`;
    }
    await p.$executeRaw`
      UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL
      FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."id" = ANY(${ids}::uuid[])
        AND q."status" = 'published' AND q."reviewNote" LIKE 'bulk-desk-%'`;
    return p.$executeRaw`
      UPDATE "Question" SET "status" = 'in_review'
      WHERE "id" = ANY(${ids}::uuid[]) AND "status" = 'published' AND "reviewNote" LIKE 'bulk-desk-%'`;
  }

  async log(e: { kind: string; ref: string; examCode: string | null; summary: string; payload: Record<string, unknown> }): Promise<number> {
    const rows = await this.prisma.$queryRaw<{ id: bigint }[]>`
      INSERT INTO "AutomationLog" ("kind", "ref", "examCode", "summary", "payload")
      VALUES (${e.kind}, ${e.ref}, ${e.examCode}, ${e.summary}, ${JSON.stringify(e.payload)}::jsonb) RETURNING "id"`;
    return Number(rows[0]?.id ?? 0);
  }
}
