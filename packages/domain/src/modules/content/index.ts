/**
 * Public API of the `content` module. Lessons, questions, versions, sources, explanations, corrections, reports.
 * Export use cases and types only. Never export repositories or Prisma models.
 * Design: aidlc/construction/units/U-content/.
 */
import type { PrismaClient } from "@heymey/db";
import { createSyllabusModule, type SyllabusApi } from "../syllabus/index.js";
import { getLesson, type LessonRepository } from "./application/get-lesson.js";
import type { LessonDto } from "./domain/lesson.js";
import { PrismaLessonRepository } from "./infrastructure/prisma-lesson-repository.js";
import type { QuestionReader, QuestionWithKey } from "./domain/question.js";
import { PrismaQuestionReader } from "./infrastructure/prisma-question-reader.js";
import { questionBank, type QuestionBank } from "./application/question-bank.js";
import { PrismaQuestionCandidates } from "./infrastructure/prisma-question-candidates.js";
import { practiceContent, type PracticeContentApi } from "./application/practice-content.js";
import { PrismaPracticeContentStore } from "./infrastructure/prisma-practice-content-store.js";

export const ContentModule = { name: "content" } as const;

export type { LessonRepository, TextbookRefSource } from "./application/get-lesson.js";
export type { LessonDto, LessonRecord } from "./domain/lesson.js";
export { latestPublished } from "./domain/lesson.js";

export interface ContentApi {
  lesson(topicId: string): Promise<LessonDto>;
  /** For the Study Map's `hasLesson` flags. */
  topicsWithPublishedLesson(topicIds: string[]): Promise<Set<string>>;
}

export function createContentModule(
  deps: ({ prisma: PrismaClient } | { repository: LessonRepository }) & { syllabus: Pick<SyllabusApi, "textbookRefs"> },
): ContentApi {
  const repo = "repository" in deps ? deps.repository : new PrismaLessonRepository(deps.prisma);
  return {
    lesson: (topicId) => getLesson(repo, deps.syllabus, topicId),
    topicsWithPublishedLesson: (ids) => repo.topicsWithPublished(ids),
  };
}

// ---- BOLT-0011 (exam-hall): read-only question access for timed tests. Additive; BOLT-0010 owns the full question flow.
export type { QuestionDto, QuestionKeyDto, QuestionReader, QuestionSourceDto, QuestionWithKey } from "./domain/question.js";

/** Latest published version of each question, with its server-only key (for grading on the server, §34.1). */
export function createQuestionReader(deps: { prisma: PrismaClient }): QuestionReader {
  return new PrismaQuestionReader(deps.prisma);
}

// ---- BOLT-0009 (mastery): server-picked check questions + server grading. Additive.
export type { QuestionBank } from "./application/question-bank.js";
export type { GradedAnswerDto } from "./domain/question.js";
export { isCorrect, shuffle } from "./domain/question.js";

/** Question picking (CSPRNG injected: node:crypto randomInt in apps) and grading for mastery checks. */
export function createQuestionBank(deps: { prisma: PrismaClient; randomInt: (maxExclusive: number) => number }): QuestionBank {
  return questionBank(new PrismaQuestionReader(deps.prisma), new PrismaQuestionCandidates(deps.prisma), deps.randomInt);
}

// ---- BOLT-0010 (practice): practice questions, PYQ Vault, reports, packs. Additive.
export type {
  ContentPackDto,
  PackRow,
  PracticeContentApi,
  PracticeContentStore,
  PyqFilter,
  QuestionReportAckDto,
  QuestionReportInput,
} from "./application/practice-content.js";
export { practiceContent };
export { gradeWithKey } from "./domain/question.js";

/** Questions for practice/PYQ (CSPRNG injected), reports and packs over content-owned tables (§10.6, §19.4, §39). */
export function createPracticeContent(deps: {
  prisma: PrismaClient;
  syllabus: Pick<SyllabusApi, "topicsForExam" | "topic">;
  randomInt: (maxExclusive: number) => number;
}): PracticeContentApi {
  const automation: automationApp.AutomationDeps = {
    store: new PrismaAutomationStore(deps.prisma, async () => null), // take-down only: nothing is published from here
    settings: { int: async (_k, f) => f, text: async (_k, f) => f },
    audit: { record: async () => {} },
    now: () => new Date(),
  };
  return practiceContent({
    store: new PrismaPracticeContentStore(deps.prisma), syllabus: deps.syllabus, randomInt: deps.randomInt,
    onReported: (questionId) => automationApp.onQuestionReported(automation, questionId),
  });
}

// ---- BOLT-0112 (stall): published questions of a named content set (Source.setName), with keys for server grading.
export interface QuestionSetReader {
  publishedIdsInSet(setName: string): Promise<string[]>;
  withKeys(questionIds: readonly string[]): Promise<QuestionWithKey[]>;
}

export function createQuestionSetReader(deps: { prisma: PrismaClient }): QuestionSetReader {
  const reader = new PrismaQuestionReader(deps.prisma);
  return {
    async publishedIdsInSet(setName) {
      const source = await deps.prisma.source.findUnique({ where: { setName }, select: { id: true } });
      if (!source) return [];
      const rows = await deps.prisma.questionVersion.findMany({
        where: { sourceId: source.id, status: "published", question: { status: "published" } },
        select: { questionId: true },
        distinct: ["questionId"],
      });
      return rows.map((r) => r.questionId);
    },
    withKeys: (ids) => reader.withKeys(ids),
  };
}

// ---- R25 (mock builder): every published objective question on the topics tagged for one exam, with topic codes.
export interface PoolQuestionDto {
  id: string;
  topicId: string;
  topicCode: string;
  difficulty: number;
}

export interface QuestionPoolReader {
  publishedForExam(examCode: string): Promise<PoolQuestionDto[]>;
}

export function createQuestionPool(deps: { prisma: PrismaClient; syllabus?: Pick<SyllabusApi, "topicsForExam"> }): QuestionPoolReader {
  const syllabus = deps.syllabus ?? createSyllabusModule({ prisma: deps.prisma });
  return {
    async publishedForExam(examCode) {
      const topics = new Map((await syllabus.topicsForExam(examCode)).map((t) => [t.id, t.code]));
      if (!topics.size) return [];
      const rows = await deps.prisma.question.findMany({
        where: { topicId: { in: [...topics.keys()] }, status: "published", kind: { in: ["single_choice", "multi_choice"] }, versions: { some: { status: "published" } } },
        select: { id: true, topicId: true, difficulty: true },
        orderBy: { id: "asc" },
      });
      return rows.map((r) => ({ id: r.id, topicId: r.topicId, topicCode: topics.get(r.topicId) ?? "", difficulty: r.difficulty }));
    },
  };
}

// ---- BOLT-0126 (Review Desk): reviewers verify, send back or reject questions and lessons; triage aspirant reports.
import * as review from "./application/review.js";
import { PrismaReviewStore } from "./infrastructure/prisma-review-store.js";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/index.js";
export type { ReportRow, ReviewDecision, ReviewKind, ReportStatus, ReviewQueueFilter, ReviewStore, ReviewSummary, QuestionForReview, LessonForReview, ReviewQueueRow } from "./application/review.js";

export interface ReviewApi {
  summary(): Promise<review.ReviewSummary>;
  queue(filter: review.ReviewQueueFilter): ReturnType<typeof review.reviewQueue>;
  question(id: string): ReturnType<typeof review.questionForReview>;
  lesson(id: string): ReturnType<typeof review.lessonForReview>;
  decide(actor: Actor, input: { kind: review.ReviewKind; id: string; decision: review.ReviewDecision; note?: string | null }): ReturnType<typeof review.decide>;
  reports(status: review.ReportStatus | null, offset: number, limit: number): ReturnType<typeof review.listReports>;
  setReportStatus(actor: Actor, id: string, status: review.ReportStatus): ReturnType<typeof review.setReportStatus>;
}

export function createReviewDesk(
  deps: ({ prisma: PrismaClient } | { store: review.ReviewStore }) & {
    audit: AuditApi;
    syllabus: Pick<SyllabusApi, "topic">;
    now?: () => Date;
  },
): ReviewApi {
  const d: review.ReviewDeps = {
    store: "store" in deps ? deps.store : new PrismaReviewStore(deps.prisma),
    audit: deps.audit,
    topics: deps.syllabus,
    now: deps.now ?? (() => new Date()),
  };
  return {
    summary: () => review.reviewSummary(d),
    queue: (f) => review.reviewQueue(d, f),
    question: (id) => review.questionForReview(d, id),
    lesson: (id) => review.lessonForReview(d, id),
    decide: (actor, input) => review.decide(d, actor, input),
    reports: (s, o, l) => review.listReports(d, s, o, l),
    setReportStatus: (actor, id, s) => review.setReportStatus(d, actor, id, s),
  };
}

// ---- BOLT-0127 (Studio): creators write drafts and send them for review. Never publishes.
import * as studio from "./application/studio.js";
import { PrismaStudioStore } from "./infrastructure/prisma-studio-store.js";
export type { LessonDraftInput, QuestionDraftInput, StudioCounts, StudioRow, StudioStore } from "./application/studio.js";
export { lessonProblems, questionProblems, readingMinutes } from "./application/studio.js";

export interface StudioApi {
  counts(actor: Actor): Promise<studio.StudioCounts>;
  list(actor: Actor, status: string | null, offset: number, limit: number): Promise<{ items: studio.StudioRow[]; total: number }>;
  question(actor: Actor, id: string): ReturnType<typeof review.questionForReview>;
  lesson(actor: Actor, id: string): ReturnType<typeof review.lessonForReview>;
  saveQuestion(actor: Actor, input: studio.QuestionDraftInput, id?: string, submit?: boolean): ReturnType<typeof studio.saveQuestion>;
  saveLesson(actor: Actor, input: studio.LessonDraftInput, id?: string, submit?: boolean): ReturnType<typeof studio.saveLesson>;
  submit(actor: Actor, kind: review.ReviewKind, id: string): ReturnType<typeof studio.submitForReview>;
  importQuestions(actor: Actor, rows: studio.QuestionDraftInput[]): ReturnType<typeof studio.importQuestions>;
  topics(examCode: string): Promise<{ id: string; name: string; subject: string; subjectCode: string }[]>;
}

export function createStudio(
  deps: ({ prisma: PrismaClient } | { store: studio.StudioStore; reviewStore: review.ReviewStore }) & {
    audit: AuditApi;
    syllabus: Pick<SyllabusApi, "topic" | "topicsForExam">;
    now?: () => Date;
  },
): StudioApi {
  const now = deps.now ?? (() => new Date());
  const d: studio.StudioDeps = {
    store: "store" in deps ? deps.store : new PrismaStudioStore(deps.prisma),
    audit: deps.audit,
    topics: deps.syllabus,
    now,
  };
  const r: review.ReviewDeps = {
    store: "store" in deps ? deps.reviewStore : new PrismaReviewStore(deps.prisma),
    audit: deps.audit,
    topics: deps.syllabus,
    now,
  };
  return {
    counts: (a) => studio.studioCounts(d, a),
    list: (a, s, o, l) => studio.studioList(d, a, s, o, l),
    question: async (a, id) => {
      await studio.assertCanRead(d, a, "question", id);
      return review.questionForReview(r, id);
    },
    lesson: async (a, id) => {
      await studio.assertCanRead(d, a, "lesson", id);
      return review.lessonForReview(r, id);
    },
    saveQuestion: (a, i, id, s) => studio.saveQuestion(d, a, i, id, s),
    saveLesson: (a, i, id, s) => studio.saveLesson(d, a, i, id, s),
    submit: (a, k, id) => studio.submitForReview(d, a, k, id),
    importQuestions: (a, rows) => studio.importQuestions(d, a, rows),
    topics: async (examCode) =>
      (await deps.syllabus.topicsForExam(examCode)).map((t) => ({ id: t.id, name: t.name, subject: t.subject.name, subjectCode: t.subject.code })),
  };
}

// ---- BOLT-0136 (past papers): official TNPSC papers stored on Cloudinary; hidden until Ops publishes.
import * as papers from "./application/past-papers.js";
import { PrismaPaperStore } from "./infrastructure/prisma-paper-store.js";
export type { PaperInput, PaperKind, PaperRow, PaperStore } from "./application/past-papers.js";
export { isCloudinaryUrl, isOfficialPaperUrl, OFFICIAL_PAPER_HOSTS, PAPER_KINDS } from "./application/past-papers.js";

export type { PaperFilter } from "./application/past-papers.js";
export { paperNotReady } from "./application/past-papers.js";

export interface PapersApi {
  published(examCode: string | null, year: number | null): Promise<papers.PaperRow[]>;
  all(status: string | null): ReturnType<typeof papers.allPapers>;
  /** Desk: every track with filters and paging. */
  deskList(f: papers.PaperFilter, offset: number, limit: number): ReturnType<typeof papers.deskPapers>;
  /** Desk: one chunk of a bulk publish or unpublish. */
  bulk(actor: Actor, input: papers.PaperBulkInput): ReturnType<typeof papers.bulkPapers>;
  ingest(rows: papers.PaperInput[]): ReturnType<typeof papers.ingest>;
  setStatus(actor: Actor, id: string, status: "hidden" | "published"): Promise<{ id: string; status: string }>;
}

export function createPapers(deps: ({ prisma: PrismaClient } | { store: papers.PaperStore }) & { audit: AuditApi; now?: () => Date; hosts?: HostLoader }): PapersApi {
  const d: papers.PapersDeps = {
    ...(deps.hosts ? { hosts: deps.hosts } : {}),
    store: "store" in deps ? deps.store : new PrismaPaperStore(deps.prisma),
    audit: deps.audit,
    now: deps.now ?? (() => new Date()),
  };
  return {
    published: (e, y) => papers.publishedPapers(d, e, y),
    all: (s) => papers.allPapers(d, s),
    deskList: (f, o, l) => papers.deskPapers(d, f, o, l),
    bulk: (a, input) => papers.bulkPapers(d, a, input),
    ingest: (rows) => papers.ingest(d, rows),
    setStatus: (a, id, s) => papers.setPaperStatus(d, a, id, s),
  };
}

// ---- r21 bolt D: questions read from official papers (drafts, Desk review, learner list).
import * as paperQuestions from "./application/paper-questions.js";
import type { SettingsPort } from "../../shared/settings.js";
export type { IngestQuestion, PaperOption, PaperPart, PaperQuestionKind, PaperQuestionStatus } from "./application/paper-questions.js";

export type { AddPaperRow, CoverageRow, DraftReviewRow, PipelineStore, ReviewSort, SourceRow, UnplacedRow } from "./application/paper-pipeline.js";
export type { HostLoader, HostSource } from "./application/paper-hosts.js";
export { officialHostLoader } from "./application/paper-hosts.js";

export interface PaperQuestionsApi {
  ingest(items: paperQuestions.IngestQuestion[]): ReturnType<typeof paperQuestions.ingest>;
  list(q: Parameters<typeof paperQuestions.list>[1]): ReturnType<typeof paperQuestions.list>;
  patch(actor: Actor, id: string, b: Parameters<typeof paperQuestions.patch>[3]): ReturnType<typeof paperQuestions.patch>;
  decide(actor: Actor, id: string, b: Parameters<typeof paperQuestions.decide>[3]): ReturnType<typeof paperQuestions.decide>;
  approveAutoChecked(actor: Actor, b: Parameters<typeof paperQuestions.approveAutoChecked>[2]): ReturnType<typeof paperQuestions.approveAutoChecked>;
  /** R30 Ops: per-exam content coverage, sorted by the largest gap. */
  contentCoverage(): ReturnType<typeof contentOps.coverage>;
  /** R30 Ops: publish one chunk of held topics, lessons or questions for one exam (undo from the Automation log). */
  contentPublish(actor: Actor, roles: readonly string[], b: Parameters<typeof contentOps.publishByExam>[3]): ReturnType<typeof contentOps.publishByExam>;
  /** D-2026-12-02-02: publish auto-checked drafts when papers.auto_publish is 1 (papers service, daily). */
  autoPublish(q: { limit: number }): ReturnType<typeof automationApp.autoPublish>;
  bulkVerify(actor: Actor, f: automationApp.BulkFilter): ReturnType<typeof automationApp.bulkVerify>;
  bulkUnpublish(actor: Actor, f: automationApp.BulkFilter): ReturnType<typeof automationApp.bulkUnpublish>;
  automationLog(q: Parameters<typeof automationApp.listAutomation>[1]): ReturnType<typeof automationApp.listAutomation>;
  undoAutomation(actor: Actor, ids: number[]): ReturnType<typeof automationApp.undoAutomation>;
  /** UPSC Mains and other descriptive papers: every sub-paper of one exam year, read-only (no mock). */
  paperSet(q: Parameters<typeof paperQuestions.paperSet>[1]): ReturnType<typeof paperQuestions.paperSet>;
  forLearners(q: Parameters<typeof paperQuestions.forLearners>[1]): ReturnType<typeof paperQuestions.forLearners>;
}

import { createHash, randomUUID } from "node:crypto";
import * as contentOps from "./application/content-ops.js";
import { PrismaContentOpsStore } from "./infrastructure/prisma-content-ops-store.js";
import * as automationApp from "./application/paper-automation.js";
import { PrismaAutomationStore } from "./infrastructure/prisma-automation-store.js";
import * as pipeline from "./application/paper-pipeline.js";
import { officialHostLoader, type HostLoader } from "./application/paper-hosts.js";
import { PrismaPaperPipelineStore } from "./infrastructure/prisma-paper-pipeline-store.js";

/** Allowlist of official hosts, read from the enabled PaperSource rows (cached five minutes; static list when empty). */
export function createPaperHostLoader(deps: { prisma: PrismaClient; nowMs?: () => number }): HostLoader {
  return officialHostLoader(new PrismaPaperPipelineStore(deps.prisma), deps.nowMs ?? (() => new Date().getTime()));
}

export interface PaperPipelineApi {
  sources(): ReturnType<typeof pipeline.listSources>;
  setEnabled(actor: Actor, id: string, enabled: boolean): ReturnType<typeof pipeline.setSourceEnabled>;
  runNow(actor: Actor, id: string): ReturnType<typeof pipeline.runSourceNow>;
  confirmTopic(actor: Actor, draftId: string, topicId: string | null): ReturnType<typeof pipeline.confirmTopic>;
  coverage(): ReturnType<typeof pipeline.coverage>;
  unplaced(q: Parameters<typeof pipeline.unplaced>[1]): ReturnType<typeof pipeline.unplaced>;
  assign(actor: Actor, b: Parameters<typeof pipeline.assign>[2]): ReturnType<typeof pipeline.assign>;
  addPaper(actor: Actor, b: Parameters<typeof pipeline.addPaper>[2]): ReturnType<typeof pipeline.addPaper>;
}

export function createPaperPipeline(deps: ({ prisma: PrismaClient } | { store: pipeline.PipelineStore }) & { audit: AuditApi; now?: () => Date }): PaperPipelineApi {
  const d: pipeline.PipelineDeps = { store: "store" in deps ? deps.store : new PrismaPaperPipelineStore(deps.prisma), audit: deps.audit, now: deps.now ?? (() => new Date()) };
  return {
    sources: () => pipeline.listSources(d),
    setEnabled: (a, id, e) => pipeline.setSourceEnabled(d, a, id, e),
    runNow: (a, id) => pipeline.runSourceNow(d, a, id),
    confirmTopic: (a, id, t) => pipeline.confirmTopic(d, a, id, t),
    coverage: () => pipeline.coverage(d),
    unplaced: (q) => pipeline.unplaced(d, q),
    assign: (a, b) => pipeline.assign(d, a, b),
    addPaper: (a, b) => pipeline.addPaper(d, a, b, (buf) => createHash("sha256").update(buf).digest("hex")),
  };
}

export function createPaperQuestions(deps: { prisma: PrismaClient; audit: AuditApi; settings: SettingsPort; hosts?: HostLoader }): PaperQuestionsApi {
  const d: paperQuestions.PaperQuestionsDeps = { ...deps, pipeline: new PrismaPaperPipelineStore(deps.prisma) };
  const opsStore = new PrismaContentOpsStore(deps.prisma);
  const ops: contentOps.ContentOpsDeps = { store: opsStore, audit: deps.audit, now: () => new Date(), newId: () => randomUUID() };
  const auto: automationApp.AutomationDeps = {
    store: new PrismaAutomationStore(deps.prisma, (row) => paperQuestions.publishAsQuestion(d, row, null)),
    settings: deps.settings, audit: deps.audit, now: () => new Date(), ops: opsStore,
  };
  return {
    ingest: (items) => paperQuestions.ingest(d, items),
    list: (q) => paperQuestions.list(d, q),
    patch: (a, id, b) => paperQuestions.patch(d, a, id, b),
    decide: (a, id, b) => paperQuestions.decide(d, a, id, b),
    approveAutoChecked: async (a, b) => {
      const r = await paperQuestions.approveAutoCheckedBatch(d, a, b);
      if (r.ids.length > 0) {
        // One Automation log entry per batch, holding the approved ids, so Desk can undo the whole batch (R30).
        await opsStore.log({
          kind: "bulk_papers_approved", ref: randomUUID(), examCode: b.examCode ?? null,
          summary: `Staff approved ${r.ids.length} auto-checked paper questions in one batch.`, payload: { ids: r.ids },
        });
      }
      return { approved: r.approved, failed: r.failed, remaining: r.remaining };
    },
    contentCoverage: () => contentOps.coverage(ops),
    contentPublish: (a, roles, b) => contentOps.publishByExam(ops, a, roles, b),
    autoPublish: (q) => automationApp.autoPublish(auto, q),
    bulkVerify: (a, f) => automationApp.bulkVerify(auto, a, f),
    bulkUnpublish: (a, f) => automationApp.bulkUnpublish(auto, a, f),
    automationLog: (q) => automationApp.listAutomation(auto, q),
    undoAutomation: (a, ids) => automationApp.undoAutomation(auto, a, ids),
    paperSet: (q) => paperQuestions.paperSet(d, q),
    forLearners: (q) => paperQuestions.forLearners(d, q),
  };
}

// ---- Release 2.1: Expo Challenge question bank, edited in Desk (CLAUDE.md 10a item 5).
import * as expoBank from "./application/expo-bank.js";
import { PrismaExpoBank } from "./infrastructure/prisma-expo-bank.js";
export { canEditExpoBank, expoQuestionProblem, EXPO_BANK_ROLES } from "./application/expo-bank.js";
export type { ExpoBankStore, ExpoQuestionDto, ExpoQuestionInputDto, ExpoQuestionListDto } from "./application/expo-bank.js";

export interface ExpoBankApi {
  list(setName?: string): Promise<expoBank.ExpoQuestionListDto>;
  /** Active question counts per set, without loading the questions. */
  sets(): Promise<{ setName: string; active: number }[]>;
  save(input: expoBank.ExpoQuestionInputDto, reviewerId: string, at: Date): Promise<expoBank.ExpoQuestionDto>;
}

export function createExpoBank(deps: { prisma: PrismaClient } | { store: expoBank.ExpoBankStore }): ExpoBankApi {
  const store = "store" in deps ? deps.store : new PrismaExpoBank(deps.prisma);
  return {
    list: (setName) => expoBank.listExpoBank(store, setName),
    sets: () => store.setCounts(),
    save: (input, reviewerId, at) => expoBank.saveExpoQuestion(store, input, reviewerId, at),
  };
}

// ---- Release 2.2: question catalogue and bulk actions for Desk.
import * as qadmin from "./application/question-admin.js";
import { PrismaQuestionAdminStore } from "./infrastructure/prisma-question-admin.js";
export type { AdminRow, BulkCandidate, BulkInput, BulkOutcome, BulkQuestionAction, QuestionAdminStore, QuestionFilter, StoreFilter } from "./application/question-admin.js";
export { BULK_FROM } from "./application/question-admin.js";

export interface QuestionAdminApi {
  list(f: qadmin.QuestionFilter, offset: number, limit: number, ownerOnly: string | null): ReturnType<typeof qadmin.listQuestions>;
  bulk(actor: Actor, input: qadmin.BulkInput, ownerOnly: string | null): ReturnType<typeof qadmin.bulkQuestions>;
}

export function createQuestionAdmin(
  deps: ({ prisma: PrismaClient } | { store: qadmin.QuestionAdminStore }) & {
    audit: AuditApi;
    syllabus: qadmin.QuestionAdminDeps["syllabus"];
    now?: () => Date;
  },
): QuestionAdminApi {
  const d: qadmin.QuestionAdminDeps = {
    store: "store" in deps ? deps.store : new PrismaQuestionAdminStore(deps.prisma),
    audit: deps.audit,
    syllabus: deps.syllabus,
    now: deps.now ?? (() => new Date()),
  };
  return {
    list: (f, o, l, owner) => qadmin.listQuestions(d, f, o, l, owner),
    bulk: (a, input, owner) => qadmin.bulkQuestions(d, a, input, owner),
  };
}

export type { AutomationKind, BulkFilter, LogRow } from "./application/paper-automation.js";
export type { ReviewState } from "./application/paper-pipeline.js";

export type { BulkKind, CoverageRow as ContentCoverageRow } from "./application/content-ops.js";
