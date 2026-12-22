/**
 * Public API of the `exam-hall` module. OMR/CBT mocks, State Mock Sunday, scoring, reports.
 * Export use cases and types only. Never export repositories or Prisma models.
 * Design: aidlc/construction/units/U-exam-hall/. Built in BOLT-0011.
 */
import type { PrismaClient } from "@heymey/db";
import type { Clock } from "../../shared/clock.js";
import type { EventPublisher } from "../../shared/ports.js";
import { codeDefaults, type SettingsPort } from "../../shared/settings.js";
import { createQuestionReader } from "../content/index.js";
import { createExamCatalogueModule } from "../exams/index.js";
import { getAttempt, saveAnswers, startAttempt, type AnswerInput } from "./application/attempts.js";
import { listMocks, mockBrief, stateMockInfo } from "./application/mocks.js";
import type {
  Entitlements,
  ExamHallDeps,
  ExamHallRepository,
  MockAnswersSavedDto,
  MockAttemptListItemDto,
  MockAttemptStateDto,
  MockBriefDto,
  MockListDto,
  MockReportDto,
  PaperSource,
  QuestionSource,
  StateMockInfoDto,
  StatewideRankDto,
} from "./application/ports.js";
import { expireOverdueAttempts, publishDueRanks, statewideRank } from "./application/ranks.js";
import { getReport, history, submitAttempt } from "./application/results.js";
import type { AttemptMode } from "./domain/types.js";
import { examsPaperSource } from "./infrastructure/exams-paper-source.js";
import { PrismaExamHallRepository } from "./infrastructure/prisma-exam-hall-repository.js";
import { buildMocks, mockCoverage, type BuildResult, type ExamMockCoverage, type MockBuilderStore } from "./application/build-mocks.js";
import { PrismaMockBuilderStore } from "./infrastructure/prisma-mock-builder-store.js";

export const ExamHallModule = { name: "exam-hall" } as const;

export { EXAM_HALL_CONFIG } from "./domain/config.js";
export type { AnswerInput } from "./application/attempts.js";
export type { Entitlements, ExamHallRepository, PaperSource, QuestionSource } from "./application/ports.js";
export type { BuildResult, ExamMockCoverage, MockBuilderStore, PatternedExam } from "./application/build-mocks.js";
export { AUTO_MOCK_PREFIX, composeMocks, type ComposerInput, type ComposerPlan, type MockDraft, type PoolQuestion } from "./domain/mock-composer.js";

export interface ExamHallApi {
  listMocks(userId: string, examCode: string): Promise<MockListDto>;
  /** Rules and timing before Start: no questions, no attempt row. */
  brief(userId: string, mockId: string): Promise<MockBriefDto>;
  /** `mode` is optional: the paper decides. */
  start(userId: string, mockId: string, mode?: AttemptMode): Promise<MockAttemptStateDto>;
  get(userId: string, attemptId: string): Promise<MockAttemptStateDto>;
  saveAnswers(userId: string, attemptId: string, answers: AnswerInput[]): Promise<MockAnswersSavedDto>;
  submit(userId: string, attemptId: string): Promise<MockReportDto>;
  report(userId: string, attemptId: string): Promise<MockReportDto>;
  history(userId: string, cursor: string | null, limit: number): Promise<{ items: MockAttemptListItemDto[]; nextCursor: string | null }>;
  stateMockSunday(examCode: string): Promise<StateMockInfoDto>;
  statewideRank(userId: string, mockId: string): Promise<StatewideRankDto>;
  /** Worker `exam-hall.expire`. */
  expireOverdue(): Promise<{ expired: number }>;
  /** Worker `exam-hall.publish-ranks`. */
  publishRanks(): Promise<{ mocks: number; rows: number }>;
  /** R25: build or top up auto mocks from published questions (job `build-mocks`, Desk "Build mocks now"). */
  buildMocks(opts: { budgetMs: number; examCode?: string }): Promise<BuildResult>;
  /** R25 Desk: per exam, the pattern against the reviewed question pool, and the mocks that exist. */
  mockCoverage(): Promise<{ items: ExamMockCoverage[]; targets: { full: number; sectional: number; freeFull: number; mix: { easy: number; medium: number; hard: number }; mixValid: boolean } }>;
}

/** Everyone free: for tests and tools. The API passes billing's isPro. */
export const FREE_FOR_EVERYONE: Entitlements = { isPro: async () => false };

export type ExamHallModuleDeps = (
  | { prisma: PrismaClient }
  | { repository: ExamHallRepository; papers: PaperSource; questions: QuestionSource; builder?: MockBuilderStore }
) & { clock: Clock; entitlements?: Entitlements; settings?: SettingsPort; events?: EventPublisher };

export function createExamHallModule(deps: ExamHallModuleDeps): ExamHallApi {
  const d: ExamHallDeps =
    "prisma" in deps
      ? {
          repo: new PrismaExamHallRepository(deps.prisma),
          papers: examsPaperSource(createExamCatalogueModule({ prisma: deps.prisma })),
          questions: createQuestionReader({ prisma: deps.prisma }),
          entitlements: deps.entitlements ?? FREE_FOR_EVERYONE,
          clock: deps.clock,
          settings: deps.settings ?? codeDefaults,
          ...(deps.events ? { events: deps.events } : {}),
        }
      : {
          repo: deps.repository,
          papers: deps.papers,
          questions: deps.questions,
          entitlements: deps.entitlements ?? FREE_FOR_EVERYONE,
          clock: deps.clock,
          settings: deps.settings ?? codeDefaults,
          ...(deps.events ? { events: deps.events } : {}),
        };
  const builderStore: MockBuilderStore | null = "prisma" in deps ? new PrismaMockBuilderStore(deps.prisma) : (deps.builder ?? null);
  const builder = () => {
    if (!builderStore) throw new Error("exam-hall: no mock builder store configured");
    return { store: builderStore, settings: d.settings, now: () => d.clock.now().getTime() };
  };
  return {
    listMocks: (u, e) => listMocks(d, u, e),
    brief: (u, m) => mockBrief(d, u, m),
    start: (u, m, mode) => startAttempt(d, u, m, mode),
    get: (u, a) => getAttempt(d, u, a),
    saveAnswers: (u, a, x) => saveAnswers(d, u, a, x),
    submit: (u, a) => submitAttempt(d, u, a),
    report: (u, a) => getReport(d, u, a),
    history: (u, c, l) => history(d, u, c, l),
    stateMockSunday: (e) => stateMockInfo(d, e),
    statewideRank: (u, m) => statewideRank(d, u, m),
    expireOverdue: () => expireOverdueAttempts(d),
    publishRanks: () => publishDueRanks(d),
    buildMocks: (opts) => buildMocks(builder(), opts),
    mockCoverage: () => mockCoverage(builder()),
  };
}
export * from "./infrastructure/growth-reads.js";

export { istMonthStart, istWeekStart } from "./domain/rules.js";
