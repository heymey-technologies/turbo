import type {
  ExpoChallenge,
  ExpoChallengeResult,
  ExpoChecklist,
  MyStickerCode,
  ShareExpoResultBody,
  StallStats,
  StickerCodeLookup,
  StickerCodeRedeemed,
  SubmitExpoChallengeBody,
  z,
} from "@heymey/contracts";
import type { Prisma } from "@heymey/db";
import { DomainError, type Clock } from "../../../shared/index.js";
import { shuffle, type QuestionWithKey } from "../../content/index.js";
import { textProblem } from "../../feed/index.js";
import {
  EXPO_CONFIG,
  challengeStep,
  expoSetFor,
  composeShareText,
  gradeExpo,
  isCleanPass,
  passMarkFor,
  newStickerCode,
  normalizeStickerCode,
  LEGACY_CHALLENGE,
  secondsPerQuestionOf,
  type ChallengeConfig,
  type ExpoAttempt,
  type StickerReason,
} from "../domain/expo.js";

/** Ports of the stall use cases (BOLT-0112, checklist D-2026-11-30-10). Adapter: infrastructure/prisma-expo-repository.ts. */

export interface ExpoChallengeRecord {
  id: string;
  userId: string;
  questionIds: string[];
  createdAt: Date;
  expiresAt: Date;
  submittedAt: Date | null;
  /** The seasonal challenge this attempt belongs to; null on the legacy path. */
  challengeId?: string | null;
}

export type RedeemOutcome = { kind: "ok"; redeemedAt: Date } | { kind: "not_found" } | { kind: "already" };

/** Runs inside the redeem transaction (the audit row). If it throws, the code stays unredeemed. */
export type RedeemTxHook = (tx: Prisma.TransactionClient) => Promise<void>;

export interface ExpoRepository {
  createChallenge(c: Omit<ExpoChallengeRecord, "id" | "submittedAt">): Promise<string>;
  getChallenge(id: string): Promise<ExpoChallengeRecord | null>;
  /** Conditional: false when already submitted (single submit, race-safe). */
  markSubmitted(id: string, at: Date, score: number, leftApp: number, screenCaptures: number): Promise<boolean>;
  /** The user's submitted attempts. */
  /** The user's submitted attempts, of one challenge when `challengeId` is given. */
  attemptsOf(userId: string, challengeId?: string | null): Promise<ExpoAttempt[]>;
  stickerCodeOf(userId: string, challengeId?: string | null): Promise<{ code: string; redeemedAt: Date | null } | null>;
  /** Who holds a code (Desk lookup). */
  codeOwner(code: string): Promise<{ userId: string; code: string; redeemedAt: Date | null } | null>;
  insertStickerCode(userId: string, code: string, reason: StickerReason, at: Date, challengeId?: string | null): Promise<"ok" | "user_has_code" | "code_taken">;
  /** Marks the code used and runs `inTx` (the audit row) in the same transaction. */
  redeem(code: string, by: string, at: Date, inTx?: RedeemTxHook): Promise<RedeemOutcome>;
  /** Raw counts for the Desk stall page. `submitted` carries each attempt with its user. */
  stallCounts(challengeId?: string | null): Promise<{
    started: number;
    submitted: (ExpoAttempt & { userId: string })[];
    issued: number;
    redeemed: number;
    recent: { code: string; redeemedAt: Date }[];
  }>;
}

export interface ExpoQuestions {
  publishedIdsInSet(setName: string): Promise<string[]>;
  withKeys(questionIds: readonly string[]): Promise<QuestionWithKey[]>;
}

/** The feed module's public API, as the stall needs it (wired in apps/api). */
export interface ExpoPosts {
  latestPostsSince(
    pairs: readonly { userId: string; since: Date }[],
    rule: { kinds: readonly (typeof EXPO_CONFIG.postKinds)[number][]; minChars: number },
  ): Promise<Map<string, { id: string; body: string; createdAt: Date }>>;
  /** Creates a milestone post written by the server. Throws the feed's errors (e.g. FEED_RESTRICTED). */
  shareComposed(userId: string, body: string): Promise<{ id: string } | undefined>;
}

export interface ExpoDeps {
  repo: ExpoRepository;
  questions: ExpoQuestions;
  lamps: { hasLitLamp(userId: string): Promise<boolean> };
  posts: ExpoPosts;
  /** exams + users: the main exam's name for the share text; the display name for Desk. */
  profile: {
    mainExamName(userId: string): Promise<string | null>;
    /** The main exam code: picks the exam's own challenge set when Desk has filled it. */
    mainExamCode?(userId: string): Promise<string | null>;
    displayName(userId: string): Promise<string>;
  };
  /** Seasonal challenges set in Desk. Absent: the legacy single challenge. */
  challenges?: {
    /** The challenge learners can take now (live and inside its dates), or null. */
    active(now: Date): Promise<ChallengeConfig | null>;
    byId(id: string): Promise<ChallengeConfig | null>;
  };
  clock: Clock;
  randomInt: (maxExclusive: number) => number;
}

export type ExpoChallengeDto = z.infer<typeof ExpoChallenge>;
export type ExpoChallengeResultDto = z.infer<typeof ExpoChallengeResult>;
export type SubmitExpoChallengeInput = z.infer<typeof SubmitExpoChallengeBody>;
export type MyStickerCodeDto = z.infer<typeof MyStickerCode>;
export type StickerCodeRedeemedDto = z.infer<typeof StickerCodeRedeemed>;
export type StallStatsDto = z.infer<typeof StallStats>;
export type ExpoChecklistDto = z.infer<typeof ExpoChecklist>;
export type ShareExpoResultInput = z.infer<typeof ShareExpoResultBody>;
export type StickerCodeLookupDto = z.infer<typeof StickerCodeLookup>;

const POST_RULE = { kinds: EXPO_CONFIG.postKinds, minChars: EXPO_CONFIG.postMinChars };

/** The challenge a learner can take now. With no challenge table wired in, the legacy one. */
async function currentConfig(d: ExpoDeps): Promise<ChallengeConfig | null> {
  return d.challenges ? d.challenges.active(d.clock.now()) : LEGACY_CHALLENGE;
}

/** The challenge a recorded attempt belongs to (its own settings, even after the season ended). */
async function configOfAttempt(d: ExpoDeps, challengeId: string | null | undefined): Promise<ChallengeConfig> {
  if (!challengeId || !d.challenges) return LEGACY_CHALLENGE;
  return (await d.challenges.byId(challengeId)) ?? LEGACY_CHALLENGE;
}

/** Counts for one challenge: started, submitted, passed, codes. Passing uses that challenge's own pass mark. */
export async function challengeCounts(d: ExpoDeps, challengeId: string, cfg: ChallengeConfig) {
  const c = await d.repo.stallCounts(challengeId);
  return {
    started: c.started,
    submitted: c.submitted.length,
    passed: c.submitted.filter((s) => s.total > 0 && s.score >= passMarkFor(s.total, cfg.passShare)).length,
    codesIssued: c.issued,
    codesRedeemed: c.redeemed,
  };
}

/** Desk stall dashboard (role checked by the caller). */
export async function stallStats(d: ExpoDeps): Promise<StallStatsDto> {
  const cfg = (await currentConfig(d)) ?? LEGACY_CHALLENGE;
  const c = await d.repo.stallCounts(cfg.id);
  const byUser = new Map<string, ExpoAttempt[]>();
  for (const a of c.submitted) byUser.set(a.userId, [...(byUser.get(a.userId) ?? []), a]);
  const passers = [...byUser].flatMap(([userId, attempts]) => {
    const step = challengeStep(attempts, cfg);
    return step ? [{ userId, since: step.since }] : [];
  });
  const posted = await d.posts.latestPostsSince(passers, POST_RULE);
  return {
    challengesStarted: c.started,
    challengesSubmitted: c.submitted.length,
    challengesPassed: c.submitted.filter((s) => s.total > 0 && s.score >= passMarkFor(s.total, cfg.passShare)).length,
    codesIssued: c.issued,
    checklistChallengeDone: passers.length,
    checklistPostDone: passers.filter((p) => posted.has(p.userId)).length,
    codesRedeemed: c.redeemed,
    recentRedemptions: c.recent.slice(0, 20).map((r) => ({ code: r.code, redeemedAt: r.redeemedAt.toISOString() })),
    // Filled by the API from the economy module (practice does not own XP).
    leaderboard: [],
  };
}

/** Picture fields only when set: absent keys, never nulls (the contract fields are optional). */
function pictureOf(x: { imageUrl?: string | undefined; imageAlt?: string | undefined }) {
  return { ...(x.imageUrl ? { imageUrl: x.imageUrl } : {}), ...(x.imageUrl && x.imageAlt ? { imageAlt: x.imageAlt } : {}) };
}

export async function startChallenge(d: ExpoDeps, userId: string): Promise<ExpoChallengeDto> {
  // The learner's own exam first (release 2.1), when its set can fill a whole challenge; otherwise the general set.
  const cfg = await currentConfig(d);
  if (!cfg) throw new DomainError("EXPO_CHALLENGE_UNAVAILABLE");
  const examCode = cfg.perExamSets ? ((await d.profile.mainExamCode?.(userId)) ?? null) : null;
  const examSet = expoSetFor(examCode);
  const examIds = examSet ? await d.questions.publishedIdsInSet(examSet) : [];
  const useExam = examIds.length >= cfg.questionCount;
  const ids = useExam ? examIds : await d.questions.publishedIdsInSet(cfg.setName);
  const picked = shuffle(ids, d.randomInt).slice(0, cfg.questionCount);
  const byId = new Map((await d.questions.withKeys(picked)).map((q) => [q.question.id, q.question]));
  const questions = picked.flatMap((id) => {
    const q = byId.get(id);
    return q
      ? [{ id: q.id, stem: q.stem, ...pictureOf(q), options: q.options.map((o) => ({ id: o.id, text: o.text, ...pictureOf(o) })) }]
      : [];
  });
  if (!questions.length) throw new DomainError("EXPO_CHALLENGE_UNAVAILABLE");
  const now = d.clock.now();
  const challengeId = await d.repo.createChallenge({
    userId,
    questionIds: questions.map((q) => q.id),
    createdAt: now,
    expiresAt: new Date(now.getTime() + Math.max(EXPO_CONFIG.ttlMs, cfg.timeLimitSeconds * 2000)),
    challengeId: cfg.id,
  });
  return {
    challengeId,
    questions,
    secondsPerQuestion: cfg.id ? secondsPerQuestionOf(cfg.timeLimitSeconds, questions.length) : cfg.secondsPerQuestion,
    ...(useExam && examCode ? { examCode } : {}),
    title: cfg.name,
    ...(cfg.venueTag ? { venueTag: cfg.venueTag } : {}),
    blockScreenshots: cfg.blockScreenshots,
    maxLeaves: cfg.maxLeaves,
    timeLimitSeconds: cfg.timeLimitSeconds,
  };
}

export async function submitChallenge(
  d: ExpoDeps,
  userId: string,
  challengeId: string,
  body: SubmitExpoChallengeInput,
): Promise<ExpoChallengeResultDto> {
  const c = await d.repo.getChallenge(challengeId);
  if (!c || c.userId !== userId) throw new DomainError("EXPO_CHALLENGE_NOT_FOUND");
  if (c.submittedAt) throw new DomainError("EXPO_CHALLENGE_ALREADY_SUBMITTED");
  const now = d.clock.now();
  if (now.getTime() > c.expiresAt.getTime()) throw new DomainError("EXPO_CHALLENGE_EXPIRED");

  const cfg = await configOfAttempt(d, c.challengeId);
  const keys = new Map((await d.questions.withKeys(c.questionIds)).map((q) => [q.key.questionId, q.key]));
  const graded = gradeExpo(c.questionIds, keys, body.answers);
  const leftApp = body.leftApp ?? 0;
  const screenCaptures = body.screenCaptures ?? 0;
  if (!(await d.repo.markSubmitted(c.id, now, graded.score, leftApp, screenCaptures))) throw new DomainError("EXPO_CHALLENGE_ALREADY_SUBMITTED");
  // Stall rules: a clean pass (2026-11-29) is step 1; the code also needs a feed post after it (D-2026-11-30-10).
  // One code per person, ever.
  const passMark = passMarkFor(graded.total, cfg.passShare);
  if (cfg.blockScreenshots && screenCaptures > 0) return { ...graded, stickerCode: null, stickerWithheld: "screen_capture", passMark };
  if (leftApp > cfg.maxLeaves) return { ...graded, stickerCode: null, stickerWithheld: "left_app", passMark };
  if (!isCleanPass({ score: graded.score, total: graded.total, leftApp }, cfg)) {
    return { ...graded, stickerCode: null, stickerWithheld: "low_score", passMark };
  }
  const list = await checklist(d, userId, cfg);
  return list.stickerCode
    ? { ...graded, stickerCode: list.stickerCode, stickerWithheld: null, passMark }
    : { ...graded, stickerCode: null, stickerWithheld: "needs_post", passMark };
}

/**
 * The stall checklist (D-2026-11-30-10). Step 1: a clean pass. Step 2: a qualifying feed post made after the first clean
 * pass. The sticker code is issued here, on the server, once both are done; an existing code is always kept.
 */
export async function checklist(d: ExpoDeps, userId: string, given?: ChallengeConfig): Promise<ExpoChecklistDto> {
  const cfg = given ?? (await currentConfig(d)) ?? LEGACY_CHALLENGE;
  const step = challengeStep(await d.repo.attemptsOf(userId, cfg.id), cfg);
  const post = step ? ((await d.posts.latestPostsSince([{ userId, since: step.since }], POST_RULE)).get(userId) ?? null) : null;
  const existing = await d.repo.stickerCodeOf(userId, cfg.id);
  const code = existing?.code ?? (step && post ? await ensureStickerCode(d, userId, "expo_challenge", cfg) : null);
  const passMark = passMarkFor(cfg.questionCount, cfg.passShare);
  return {
    steps: [
      {
        key: "challenge",
        done: !!step,
        detail: step
          ? `Passed with ${step.best.score}/${step.best.total}.`
          : `Get ${passMark} of ${cfg.questionCount} right${cfg.maxLeaves === 0 ? " without leaving the app" : cfg.maxLeaves === 1 ? " without leaving the app more than once" : ` without leaving the app more than ${cfg.maxLeaves} times`}.`,
      },
      {
        key: "post",
        done: !!post,
        detail: post
          ? "Posted on your feed."
          : step
            ? `Share your result, or post about your study (${EXPO_CONFIG.postMinChars} characters or more).`
            : "Unlocks after you pass the challenge.",
      },
    ],
    challenge: step ? { score: step.best.score, total: step.best.total, passMark: passMarkFor(step.best.total, cfg.passShare) } : null,
    post: post ? { id: post.id, body: post.body, createdAt: post.createdAt.toISOString() } : null,
    shareText: step ? composeShareText(step.best.score, step.best.total, await d.profile.mainExamName(userId), null, cfg.name) : null,
    stickerCode: code,
    redeemed: existing?.redeemedAt != null,
  };
}

/** Posts the server-written result (plus the user's optional line) to the feed, then returns the checklist. */
export async function shareResult(d: ExpoDeps, userId: string, input: ShareExpoResultInput): Promise<ExpoChecklistDto> {
  const line = input.line?.trim() ?? "";
  if (line) {
    const problem = textProblem(line, EXPO_CONFIG.shareLineMax);
    if (problem) throw new DomainError("VALIDATION_FAILED", { field: "line", reason: problem });
  }
  const before = await checklist(d, userId);
  if (!before.challenge) throw new DomainError("EXPO_CHALLENGE_NOT_PASSED");
  // A second tap, or a step already done by the user's own post, does not post again.
  if (before.post) return before;
  const cfg = (await currentConfig(d)) ?? LEGACY_CHALLENGE;
  const text = composeShareText(before.challenge.score, before.challenge.total, await d.profile.mainExamName(userId), line, cfg.name);
  await d.posts.shareComposed(userId, text);
  return checklist(d, userId);
}

/** Desk: what staff see before redeeming. Display name only, never the user id or contact details. */
export async function lookupStickerCode(d: ExpoDeps, rawCode: string): Promise<StickerCodeLookupDto> {
  const code = normalizeStickerCode(rawCode);
  const owner = code ? await d.repo.codeOwner(code) : null;
  if (!owner) throw new DomainError("STICKER_CODE_NOT_FOUND");
  const cfg = (await currentConfig(d)) ?? LEGACY_CHALLENGE;
  const step = challengeStep(await d.repo.attemptsOf(owner.userId, cfg.id), cfg);
  const post = step ? ((await d.posts.latestPostsSince([{ userId: owner.userId, since: step.since }], POST_RULE)).get(owner.userId) ?? null) : null;
  return {
    code: owner.code,
    redeemed: owner.redeemedAt !== null,
    redeemedAt: owner.redeemedAt?.toISOString() ?? null,
    challengeDone: !!step,
    challengeScore: step ? { score: step.best.score, total: step.best.total } : null,
    postDone: !!post,
    post: post
      ? { displayName: await d.profile.displayName(owner.userId), body: post.body, createdAt: post.createdAt.toISOString() }
      : null,
  };
}

export async function myStickerCode(d: ExpoDeps, userId: string): Promise<MyStickerCodeDto> {
  const cfg = (await currentConfig(d)) ?? LEGACY_CHALLENGE;
  const existing = await d.repo.stickerCodeOf(userId, cfg.id);
  // Codes come only from the finished checklist (D-2026-11-30-10); GET /v1/expo/checklist issues them.
  if (existing) return { code: existing.code, redeemed: existing.redeemedAt !== null };
  return { code: null, redeemed: false };
}

export async function redeemStickerCode(
  d: ExpoDeps,
  staffUserId: string,
  rawCode: string,
  inTx?: RedeemTxHook,
): Promise<StickerCodeRedeemedDto> {
  const code = normalizeStickerCode(rawCode);
  if (!code) throw new DomainError("STICKER_CODE_NOT_FOUND");
  const r = await d.repo.redeem(code, staffUserId, d.clock.now(), inTx);
  if (r.kind === "not_found") throw new DomainError("STICKER_CODE_NOT_FOUND");
  if (r.kind === "already") throw new DomainError("STICKER_CODE_ALREADY_REDEEMED");
  return { redeemed: true, redeemedAt: r.redeemedAt.toISOString() };
}

/** One code per user; a code collision draws again. */
async function ensureStickerCode(d: ExpoDeps, userId: string, reason: StickerReason, cfg: ChallengeConfig): Promise<string> {
  for (let i = 0; i < EXPO_CONFIG.codeAttempts; i++) {
    const existing = await d.repo.stickerCodeOf(userId, cfg.id);
    if (existing) return existing.code;
    const code = newStickerCode(d.randomInt, cfg.codePrefix);
    const r = await d.repo.insertStickerCode(userId, code, reason, d.clock.now(), cfg.id);
    if (r === "ok") return code;
  }
  throw new Error("sticker code space exhausted");
}
