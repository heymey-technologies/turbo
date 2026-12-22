import type { PrismaClient } from "@heymey/db";
import { createQuestionPool, type QuestionPoolReader } from "../../content/index.js";
import { createMockPatternReader, type MockPatternReader } from "../../exams/index.js";
import type { MockBuilderStore, PatternedExam } from "../application/build-mocks.js";
import { AUTO_MOCK_PREFIX, type ExistingAutoMock, type MockDraft, type PoolQuestion } from "../domain/mock-composer.js";

function sectionsOf(v: unknown): ExistingAutoMock["sections"] {
  if (!Array.isArray(v)) return [];
  return v.flatMap((s) => {
    const row = s as { sectionCode?: unknown; questionIds?: unknown };
    if (typeof row.sectionCode !== "string" || !Array.isArray(row.questionIds)) return [];
    return [{ sectionCode: row.sectionCode, questionIds: row.questionIds.filter((x): x is string => typeof x === "string") }];
  });
}

/**
 * Prisma adapter for the mock builder. Writes only Mock rows whose code starts with "auto-" (exam-hall owns Mock);
 * patterns come from the `exams` public API and the question pool from the `content` public API.
 */
export class PrismaMockBuilderStore implements MockBuilderStore {
  private readonly patternsReader: MockPatternReader;
  private readonly poolReader: QuestionPoolReader;

  constructor(private readonly prisma: PrismaClient) {
    this.patternsReader = createMockPatternReader({ prisma });
    this.poolReader = createQuestionPool({ prisma });
  }

  async exams(): Promise<{ examCode: string; examName: string; pattern: PatternedExam | null }[]> {
    return (await this.patternsReader.patterns()).map((e) => ({
      examCode: e.examCode,
      examName: e.examName,
      pattern: e.pattern ? { examCode: e.examCode, examName: e.examName, ...e.pattern } : null,
    }));
  }

  pool(examCode: string): Promise<PoolQuestion[]> {
    return this.poolReader.publishedForExam(examCode);
  }

  async autoMocks(examCode: string): Promise<ExistingAutoMock[]> {
    const rows = await this.prisma.mock.findMany({
      where: { examCode, code: { startsWith: AUTO_MOCK_PREFIX }, kind: { in: ["full", "sectional"] } },
      select: { id: true, code: true, kind: true, free: true, status: true, sections: true, paperId: true },
      orderBy: { code: "asc" },
    });
    return rows.map((r) => ({ id: r.id, code: r.code, kind: r.kind as "full" | "sectional", free: r.free, status: r.status, paperId: r.paperId, sections: sectionsOf(r.sections) }));
  }

  async createMocks(exam: PatternedExam, drafts: readonly MockDraft[]): Promise<number> {
    if (!drafts.length) return 0;
    const r = await this.prisma.mock.createMany({
      data: drafts.map((d) => ({
        code: d.code,
        examCode: exam.examCode,
        paperId: exam.paperId,
        schemeVersion: exam.schemeVersion,
        title: d.title,
        kind: d.kind,
        sections: d.sections,
        free: d.free,
        status: "published",
      })),
      skipDuplicates: true,
    });
    return r.count;
  }

  async archiveMocks(ids: readonly string[]): Promise<number> {
    if (!ids.length) return 0;
    const r = await this.prisma.mock.updateMany({
      where: { id: { in: [...ids] }, code: { startsWith: AUTO_MOCK_PREFIX }, status: "published" },
      data: { status: "archived" },
    });
    return r.count;
  }
}
