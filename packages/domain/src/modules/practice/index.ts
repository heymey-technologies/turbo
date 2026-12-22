/**
 * Public API of the `practice` module. Practice sessions, free daily limit, mistake loop.
 * Export use cases and types only. Never export repositories or Prisma models.
 * Design: aidlc/construction/units/U-practice/. Blueprint §10.6, §11, §13, §19.4, §19.6 Q60, §37, §39.
 */
import type { PrismaClient } from "@heymey/db";
import type { Clock, EventPublisher } from "../../shared/index.js";
import type { EntitlementReader } from "../billing/index.js";
import type { PracticeContentApi } from "../content/index.js";
import type { PracticeDeps, PracticeLimitsPort, PracticeRepository } from "./application/ports.js";
import {
  acceptOfflineAnswer,
  answer,
  getTrend,
  getUsage,
  listDrills,
  listMistakes,
  pyqFacets,
  searchPyqs,
  startSession,
  type ConceptDrillListDto,
  type MistakePageDto,
  type PracticeAnswerInput,
  type PracticeAnswerResultDto,
  type PracticeSessionDto,
  type PracticeSyncAction,
  type PracticeSyncResultDto,
  type PyqFacetsDto,
  type PyqPageDto,
  type PyqQueryInput,
  type StartPracticeInput,
} from "./application/practice-service.js";
import type { PracticeUsageDto } from "./domain/limit.js";
import type { PracticeTrendDto } from "./domain/trend.js";
export { mondayOf, trendStart, weeklyTrend, TREND_WEEKS, type AnswerDay, type PracticeTrendDto, type TrendWeek } from "./domain/trend.js";
import { PrismaPracticeRepository } from "./infrastructure/prisma-practice-repository.js";
import { PrismaExpoRepository } from "./infrastructure/prisma-expo-repository.js";
import type { ChallengeConfig } from "./domain/expo.js";
import {
  checklist,
  challengeCounts,
  lookupStickerCode,
  myStickerCode,
  redeemStickerCode,
  shareResult,
  stallStats,
  startChallenge,
  submitChallenge,
  type ExpoChallengeDto,
  type ExpoChallengeResultDto,
  type ExpoChecklistDto,
  type ExpoDeps,
  type ExpoPosts,
  type ShareExpoResultInput,
  type StickerCodeLookupDto,
  type ExpoQuestions,
  type ExpoRepository,
  type MyStickerCodeDto,
  type RedeemTxHook,
  type StickerCodeRedeemedDto,
  type StallStatsDto,
  type SubmitExpoChallengeInput,
} from "./application/expo-service.js";

export const PracticeModule = { name: "practice" } as const;

export { PRACTICE_CONFIG } from "./domain/config.js";
export { dailyLimitFor, decideCount, isCountedMode, judgedAnswerTime, nextIstMidnight, usageOf } from "./domain/limit.js";
export type { CountDecision, PracticeModeValue, PracticeUsageDto } from "./domain/limit.js";
export { addWrong, drillDue, drillReason, isWeak, type Tally } from "./domain/mistakes.js";
export { decodeCursor, encodeCursor, lockQuestion, unlockedYears } from "./domain/pyq.js";
export type {
  AnswerPlan,
  AnswerTxState,
  CommitOutcome,
  DrillRecord,
  MistakeRow,
  NewAnswer,
  NewSession,
  PracticeRepository,
  SessionRecord,
  StoredAnswer,
} from "./application/ports.js";
export type {
  ConceptDrillListDto,
  MistakePageDto,
  PracticeAnswerInput,
  PracticeAnswerResultDto,
  PracticeSessionDto,
  PracticeSyncAction,
  PracticeSyncResultDto,
  PyqFacetsDto,
  PyqPageDto,
  PyqQueryInput,
  StartPracticeInput,
} from "./application/practice-service.js";

export type { PracticeLimitsPort } from "./application/ports.js";

export interface PracticeApi {
  startSession(userId: string, body: StartPracticeInput): Promise<PracticeSessionDto>;
  answer(userId: string, sessionId: string, body: PracticeAnswerInput): Promise<PracticeAnswerResultDto>;
  /** One offline `practice_answer` from the sync dispatcher (§39). */
  syncAnswer(userId: string, action: PracticeSyncAction): Promise<PracticeSyncResultDto>;
  usage(userId: string): Promise<PracticeUsageDto>;
  /** Last 8 IST weeks of answers and accuracy (study stats). */
  trend(userId: string): Promise<PracticeTrendDto>;
  mistakes(userId: string, q: { cursor?: string | undefined; limit: number }): Promise<MistakePageDto>;
  drills(userId: string): Promise<ConceptDrillListDto>;
  searchPyqs(userId: string, q: PyqQueryInput): Promise<PyqPageDto>;
  pyqFacets(userId: string, examCode: string): Promise<PyqFacetsDto>;
}

const noEvents: EventPublisher = { publish: async () => undefined };

export function createPracticeModule(
  deps: ({ prisma: PrismaClient } | { repository: PracticeRepository }) & {
    clock: Clock;
    content: PracticeContentApi;
    billing: EntitlementReader;
    events?: EventPublisher;
    limits?: PracticeLimitsPort;
  },
): PracticeApi {
  const d: PracticeDeps = {
    repo: "repository" in deps ? deps.repository : new PrismaPracticeRepository(deps.prisma),
    content: deps.content,
    billing: deps.billing,
    clock: deps.clock,
    events: deps.events ?? noEvents,
    ...(deps.limits ? { limits: deps.limits } : {}),
  };
  return {
    startSession: (userId, body) => startSession(d, userId, body),
    answer: (userId, sessionId, body) => answer(d, userId, sessionId, body),
    syncAnswer: (userId, action) => acceptOfflineAnswer(d, userId, action),
    usage: (userId) => getUsage(d, userId),
    trend: (userId) => getTrend(d, userId),
    mistakes: (userId, q) => listMistakes(d, userId, q),
    drills: (userId) => listDrills(d, userId),
    searchPyqs: (userId, q) => searchPyqs(d, userId, q),
    pyqFacets: (userId, examCode) => pyqFacets(d, userId, examCode),
  };
}

// ---------------------------------------------------------------- stall: expo challenge + sticker codes (BOLT-0112)
export {
  EXPO_CONFIG,
  STICKER_ALPHABET,
  canRedeemStickerCodes,
  challengeStep,
  composeShareText,
  gradeExpo,
  isCleanPass,
  newStickerCode,
  normalizeStickerCode,
} from "./domain/expo.js";
export type { ChallengeConfig, ExpoAttempt, StickerReason } from "./domain/expo.js";
export { LEGACY_CHALLENGE } from "./domain/expo.js";
export type {
  ExpoChallengeDto,
  ExpoChallengeRecord,
  ExpoChallengeResultDto,
  ExpoChecklistDto,
  ExpoPosts,
  ShareExpoResultInput,
  StickerCodeLookupDto,
  ExpoQuestions,
  ExpoRepository,
  MyStickerCodeDto,
  RedeemOutcome,
  RedeemTxHook,
  StickerCodeRedeemedDto,
  StallStatsDto,
  SubmitExpoChallengeInput,
} from "./application/expo-service.js";

export interface ExpoApi {
  startChallenge(userId: string): Promise<ExpoChallengeDto>;
  submit(userId: string, challengeId: string, body: SubmitExpoChallengeInput): Promise<ExpoChallengeResultDto>;
  myStickerCode(userId: string): Promise<MyStickerCodeDto>;
  /** Stall checklist (D-2026-11-30-10); issues the code once both steps are done. */
  checklist(userId: string): Promise<ExpoChecklistDto>;
  /** Posts the server-written result to the user's feed, then returns the checklist. */
  shareResult(userId: string, input: ShareExpoResultInput): Promise<ExpoChecklistDto>;
  /** Staff only (same roles as redeem): a code's checklist and post, display name only. */
  lookup(code: string): Promise<StickerCodeLookupDto>;
  /** Staff only (role checked by the caller with `canRedeemStickerCodes`). `inTx` writes the audit row. */
  redeem(staffUserId: string, code: string, inTx?: RedeemTxHook): Promise<StickerCodeRedeemedDto>;
  /** Staff only (same roles as redeem). */
  stallStats(): Promise<StallStatsDto>;
  /** Desk: attempts, passes and codes of one challenge, using that challenge's own pass mark. */
  challengeCounts(challengeId: string, cfg: ChallengeConfig): ReturnType<typeof challengeCounts>;
}

export function createExpoModule(
  deps: ({ prisma: PrismaClient } | { repository: ExpoRepository }) & {
    clock: Clock;
    randomInt: (maxExclusive: number) => number;
    /** content: published questions of a named set, with keys (server-side grading). */
    questions: ExpoQuestions;
    /** mastery: has the user lit (or gilded) any lamp. */
    lamps: { hasLitLamp(userId: string): Promise<boolean> };
    /** feed: qualifying posts and the server-written share post (checklist step 2). */
    posts: ExpoPosts;
    /** exams + users: main exam name (share text) and display name (Desk lookup). */
    profile: ExpoDeps["profile"];
    /** liveops: the seasonal challenges set in Desk. Absent: the legacy single challenge. */
    challenges?: ExpoDeps["challenges"];
  },
): ExpoApi {
  const d: ExpoDeps = {
    repo: "repository" in deps ? deps.repository : new PrismaExpoRepository(deps.prisma),
    questions: deps.questions,
    lamps: deps.lamps,
    posts: deps.posts,
    profile: deps.profile,
    ...(deps.challenges ? { challenges: deps.challenges } : {}),
    clock: deps.clock,
    randomInt: deps.randomInt,
  };
  return {
    startChallenge: (userId) => startChallenge(d, userId),
    submit: (userId, id, body) => submitChallenge(d, userId, id, body),
    myStickerCode: (userId) => myStickerCode(d, userId),
    checklist: (userId) => checklist(d, userId),
    shareResult: (userId, input) => shareResult(d, userId, input),
    lookup: (code) => lookupStickerCode(d, code),
    redeem: (staff, code, inTx) => redeemStickerCode(d, staff, code, inTx),
    stallStats: () => stallStats(d),
    challengeCounts: (id, cfg) => challengeCounts(d, id, cfg),
  };
}
export * from "./infrastructure/growth-reads.js";
