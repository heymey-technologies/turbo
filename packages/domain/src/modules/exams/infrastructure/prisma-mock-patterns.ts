import type { PrismaClient } from "@heymey/db";

/** R25 mock builder: one published exam and the official pattern mocks are built for (null = none yet). */
export interface MockPatternDto {
  examCode: string;
  examName: string;
  pattern: {
    paperId: string;
    paperName: string;
    schemeVersion: number;
    answerMode: "objective_omr" | "objective_cbt" | "descriptive";
    /** Time for the whole paper and its official question count, from the published marking scheme. */
    durationMinutes: number;
    totalQuestions: number;
    sections: { code: string; name: string; questionCount: number; topicPrefixes: string[]; minutes: number | null }[];
    /** The paper coded "practice" (025): not an official pattern. */
    practice: boolean;
  } | null;
}

export interface MockPatternReader {
  /** Published exams in catalogue order. The pattern is the first objective paper (stage, then paper order) whose
   * latest PUBLISHED scheme has sections; a descriptive paper is returned only when the exam has nothing else. */
  patterns(): Promise<MockPatternDto[]>;
}

/** Read-only over tables owned by `exams` (Exam, ExamStage, Paper, MarkingScheme, PaperSection). */
export class PrismaMockPatternReader implements MockPatternReader {
  constructor(private readonly prisma: PrismaClient) {}

  async patterns(): Promise<MockPatternDto[]> {
    const exams = await this.prisma.exam.findMany({
      where: { status: "published" },
      orderBy: [{ sortOrder: "asc" }, { code: "asc" }],
      select: {
        code: true,
        name: true,
        examStages: {
          orderBy: { order: "asc" },
          select: {
            papers: {
              orderBy: { order: "asc" },
              select: {
                id: true,
                code: true,
                name: true,
                answerMode: true,
                schemes: {
                  where: { status: "published" },
                  orderBy: { version: "desc" },
                  take: 1,
                  select: {
                    version: true,
                    durationMinutes: true,
                    totalQuestions: true,
                    sections: { orderBy: { order: "asc" }, select: { code: true, name: true, questionCount: true, topicPrefixes: true, sectionMinutes: true } },
                  },
                },
              },
            },
          },
        },
      },
    });
    return exams.map((e) => {
      const papers = e.examStages.flatMap((s) => s.papers).filter((p) => p.schemes[0] && p.schemes[0].sections.length > 0);
      // An official paper always wins over the practice one, whatever the stage order.
      const official = papers.filter((p) => p.code !== "practice");
      const paper = official.find((p) => p.answerMode !== "descriptive") ?? official[0] ?? papers[0];
      const scheme = paper?.schemes[0];
      return {
        examCode: e.code,
        examName: e.name,
        pattern: paper && scheme
          ? {
            paperId: paper.id,
            paperName: paper.name,
            schemeVersion: scheme.version,
            answerMode: paper.answerMode,
            durationMinutes: scheme.durationMinutes,
            totalQuestions: scheme.totalQuestions,
            sections: scheme.sections.map((x) => ({ code: x.code, name: x.name, questionCount: x.questionCount, topicPrefixes: x.topicPrefixes, minutes: x.sectionMinutes })),
            practice: paper.code === "practice",
          }
          : null,
      };
    });
  }
}
