/**
 * Public API of the `exams` module. Exams, notifications, eligibility rules, vacancies, cutoffs.
 * Export use cases and types only. Never export repositories or Prisma models.
 * Design: aidlc/construction/units/U-exams/.
 */
import type { PrismaClient } from "@heymey/db";
import type { Clock } from "../../shared/clock.js";
import { ttlCache } from "../../shared/ttl-cache.js";
import { checkEligibility } from "./application/check-eligibility.js";
import { getExam, listExams, publishedExamCodes } from "./application/exam-catalog.js";
import { getMyExams, setMyExams, type UserExamsDto } from "./application/my-exams.js";
import { planTargets, type PlanTargetDto } from "./application/plan-targets.js";
import type { ExamsRepository } from "./application/ports.js";
import type { Answers, EligibilityResultDto } from "./domain/eligibility.js";
import type { ExamDetailDto, ExamRecord, ExamSummaryDto } from "./domain/exam.js";
import type { UserExamsInput } from "./domain/my-exams.js";
import { PrismaExamsRepository } from "./infrastructure/prisma-exams-repository.js";

export const ExamsModule = { name: "exams" } as const;

export type { ExamsRepository } from "./application/ports.js";
export type { ExamRecord, ExamDetailDto, ExamSummaryDto } from "./domain/exam.js";
export type { Answers, EligibilityResultDto, EligibilityRuleRecord, ExamWithRule } from "./domain/eligibility.js";
export type { ExamChoice, UserExamsInput } from "./domain/my-exams.js";
export type { UserExamsDto } from "./application/my-exams.js";
export { nextStageDate, pickCycle, type CycleRecord, type PlanTargetDto } from "./application/plan-targets.js";
export {
  checkEligibility as evaluateEligibility,
  completedYears,
  ELIGIBILITY_DISCLAIMER,
  formatDate,
} from "./domain/eligibility.js";
export { validateExamChoice, MAX_OTHER_EXAMS } from "./domain/my-exams.js";

export interface ExamsApi {
  list(): Promise<ExamSummaryDto[]>;
  get(code: string): Promise<ExamDetailDto>;
  /** Pure computation over today's IST date; throws UNDER_18. Nothing stored. */
  checkEligibility(answers: Answers & { examCodes?: string[] | undefined }): Promise<EligibilityResultDto>;
  publishedCodes(): Promise<Set<string>>;
  getMyExams(userId: string): Promise<UserExamsDto>;
  /** `minor`: an approved under-18 account, which may follow only exams with audience=minor. */
  setMyExams(userId: string, input: UserExamsInput, opts?: { minor?: boolean; trackCap?: number }): Promise<UserExamsDto>;
  /** BOLT-0012 (R2): my exams with attempt cycle + next stage date, for plan. */
  planTargets(userId: string): Promise<PlanTargetDto[]>;
}

export function createExamsModule(
  deps: ({ prisma: PrismaClient } | { repository: ExamsRepository }) & { clock: Clock; /** Keep the published catalogue in this process that long. */ catalogueCacheMs?: number },
): ExamsApi {
  const store = "repository" in deps ? deps.repository : new PrismaExamsRepository(deps.prisma);
  const repo = deps.catalogueCacheMs ? withCachedCatalogue(store, deps.clock, deps.catalogueCacheMs) : store;
  return {
    list: () => listExams(repo),
    get: (code) => getExam(repo, code),
    checkEligibility: (answers) => checkEligibility(repo, deps.clock, answers),
    publishedCodes: () => publishedExamCodes(repo),
    getMyExams: (userId) => getMyExams(repo, userId),
    setMyExams: (userId, input, opts) => setMyExams(repo, userId, input, opts),
    planTargets: (userId) => planTargets(repo, deps.clock, userId),
  };
}

/** The exam list is read on most screens. Eligibility rules and a learner's own choices are always read fresh. */
function withCachedCatalogue(store: ExamsRepository, clock: Clock, ttlMs: number): ExamsRepository {
  const published = ttlCache<ExamRecord[]>({ clock, ttlMs });
  const cached = Object.create(store) as ExamsRepository;
  cached.listPublished = () => published("all", () => store.listPublished());
  return cached;
}

// ---------------------------------------------------------------- Exam Alerts (BOLT-0014, §19.1 Q7, §17.5, §20.2)
export { createExamAlertsModule, type ExamAlertsApi } from "./application/exam-alerts-module.js";
export type { ExamAlertsRepository, Page, ReviewTxHook } from "./application/exam-alerts.js";
export {
  EXAM_CHANGE_REVIEW_ROLES,
  applyStageDate,
  assertPending,
  canReviewExamChanges,
  toExamAlertDto,
  toExamChangeDto,
  type ExamAlertDto,
  type ExamAlertRecord,
  type ExamChangeDto,
  type ExamChangeRecord,
  type ExamChangeStatus,
} from "./domain/exam-alerts.js";

// ---------------------------------------------------------------- Exam structure catalogue (BOLT-0011, ADR-0012, ADR-0013)
export { createExamCatalogueModule, type ExamCatalogueApi } from "./application/catalogue-module.js";
// R25 mock builder: the official pattern each published exam's mocks are built for.
export type { MockPatternDto, MockPatternReader } from "./infrastructure/prisma-mock-patterns.js";
import { PrismaMockPatternReader, type MockPatternReader as PatternReader } from "./infrastructure/prisma-mock-patterns.js";
export function createMockPatternReader(deps: { prisma: PrismaClient }): PatternReader {
  return new PrismaMockPatternReader(deps.prisma);
}
export type { CatalogueRepository } from "./application/catalogue.js";
export {
  currentCycle,
  marks,
  toStructure,
  totalMarks,
  type CatalogueExam,
  type CatalogueScheme,
  type CatalogueSection,
  type ExamStructureDto,
  type PaperForMockDto,
} from "./domain/structure.js";

// ---- BOLT-0130 (Ops Desk): alert drafts with a second approver, sent alerts, Ops home counts.
import * as ops from "./application/ops-desk.js";
import { PrismaOpsDeskStore } from "./infrastructure/prisma-ops-desk-store.js";
import type { AuditApi } from "../audit/index.js";
import type { Actor, EventPublisher } from "../../shared/index.js";
export type { AlertKind, DraftRow, OpsDeskStore, SentAlertRow } from "./application/ops-desk.js";
export { ALERT_KINDS, isOfficialUrl, OFFICIAL_HOSTS } from "./application/ops-desk.js";

export interface OpsDeskApi {
  createDraft(actor: Actor, input: { examCode: string; kind: ops.AlertKind; title: string; summary: string; officialUrl: string }): Promise<ops.DraftRow>;
  drafts(status: string): Promise<ops.DraftRow[]>;
  approve(actor: Actor, id: string): Promise<{ id: string; status: string; alertId: string }>;
  discard(actor: Actor, id: string): Promise<{ id: string; status: string }>;
  sent(before: Date | null): Promise<ops.SentAlertRow[]>;
  summary(): ReturnType<typeof ops.opsSummary>;
}

export function createOpsDesk(
  deps: ({ prisma: PrismaClient } | { store: ops.OpsDeskStore }) & { audit: AuditApi; clock: Clock; events: EventPublisher },
): OpsDeskApi {
  const d: ops.OpsDeskDeps = {
    store: "store" in deps ? deps.store : new PrismaOpsDeskStore(deps.prisma),
    audit: deps.audit,
    clock: deps.clock,
    events: deps.events,
  };
  return {
    createDraft: (a, i) => ops.createDraft(d, a, i),
    drafts: (s) => ops.listDrafts(d, s),
    approve: (a, id) => ops.approveDraft(d, a, id),
    discard: (a, id) => ops.discardDraft(d, a, id),
    sent: (b) => ops.sentAlerts(d, b),
    summary: () => ops.opsSummary(d),
  };
}

// ---- Plan v2 Phase 3: Desk Tracks (review the exam catalogue).
import * as tracksDesk from "./application/tracks-desk.js";
import { PrismaTracksDeskStore } from "./infrastructure/prisma-tracks-desk-store.js";
export type { TrackPatch, TrackRow } from "./application/tracks-desk.js";

export interface TracksDeskApi {
  list(): ReturnType<typeof tracksDesk.listTracks>;
  update(actor: Actor, code: string, patch: tracksDesk.TrackPatch): ReturnType<typeof tracksDesk.updateTrack>;
}

export function createTracksDesk(deps: { prisma: PrismaClient; audit: tracksDesk.TracksDeskDeps["audit"]; now?: () => Date }): TracksDeskApi {
  const d: tracksDesk.TracksDeskDeps = { store: new PrismaTracksDeskStore(deps.prisma), audit: deps.audit, now: deps.now ?? (() => new Date()) };
  return { list: () => tracksDesk.listTracks(d), update: (a, c, p) => tracksDesk.updateTrack(d, a, c, p) };
}

// ---- Current affairs cards: written by staff from official pages, published by a reviewer.
import { currentAffairs, type CurrentAffairsApi, type CurrentAffairsStore } from "./application/current-affairs.js";
import { PrismaCurrentAffairsStore } from "./infrastructure/prisma-current-affairs-store.js";
export type { CardRow, CurrentAffairsApi, CurrentAffairsStore } from "./application/current-affairs.js";
export { canPublishCurrentAffairs, canWriteCurrentAffairs, isOfficialSource } from "./application/current-affairs.js";

export function createCurrentAffairs(
  deps: ({ prisma: PrismaClient } | { store: CurrentAffairsStore }) & { audit: Pick<AuditApi, "recordIn">; clock: Clock; /** Keep each learner page in this process that long. */ cacheMs: number },
): CurrentAffairsApi {
  return currentAffairs({ store: "store" in deps ? deps.store : new PrismaCurrentAffairsStore(deps.prisma), audit: deps.audit, clock: deps.clock, cacheMs: deps.cacheMs });
}
