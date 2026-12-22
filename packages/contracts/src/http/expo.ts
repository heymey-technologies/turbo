import { z } from "../zod.js";
import { ExamCode } from "./exams.js";
import { MediaUrl } from "./questions.js";

/** Stall (CLAUDE.md section 8): the 10-question expo challenge and the one-per-user sticker code. BOLT-0112. */

export const ExpoChallenge = z
  .object({
    challengeId: z.uuid(),
    /** Never carries the correct answers; grading happens on submit. */
    questions: z.array(
      z.object({
        id: z.uuid(),
        stem: z.string(),
        /** Figure or diagram for the question (release 2.1). */
        imageUrl: MediaUrl.optional(),
        imageAlt: z.string().max(300).optional(),
        options: z.array(
          z.object({ id: z.string(), text: z.string(), imageUrl: MediaUrl.optional(), imageAlt: z.string().max(300).optional() }),
        ),
      }),
    ),
    secondsPerQuestion: z.number().int().positive(),
    /** The exam the questions were drawn for (the learner's main exam when it has its own set); absent = general set. */
    examCode: ExamCode.optional(),
    /** The running challenge's own settings, set by management in Desk (r22). The app shows these, never fixed wording. */
    title: z.string().max(80).optional(),
    venueTag: z.string().max(40).optional(),
    blockScreenshots: z.boolean().optional(),
    maxLeaves: z.number().int().min(0).max(10).optional(),
    timeLimitSeconds: z.number().int().positive().optional(),
  })
  .openapi("ExpoChallenge");

export const SubmitExpoChallengeBody = z
  .object({
    answers: z
      .array(
        z.object({
          questionId: z.uuid(),
          /** null = no answer in time. */
          optionId: z.string().min(1).max(16).nullable(),
          ms: z.number().int().min(0).max(600_000),
        }),
      )
      .max(50),
    /** Times the app went to the background during the challenge (switching apps, e.g. to search). */
    leftApp: z.number().int().min(0).max(100).optional(),
    /** Screenshots or screen recordings the phone reported during the challenge (Android 14+ callback, web print). */
    screenCaptures: z.number().int().min(0).max(100).optional(),
  })
  .openapi("SubmitExpoChallengeBody");

/** Sticker codes look like HM-7KQX: 4 characters from an alphabet without 0, O, 1 or I. */
export const StickerCode = z.string().regex(/^HM-[2-9A-HJ-NP-Z]{4}$/).openapi("StickerCodeValue");

export const ExpoChallengeResult = z
  .object({
    score: z.number().int().min(0),
    total: z.number().int().min(0),
    results: z.array(
      z.object({ questionId: z.uuid(), correct: z.boolean(), correctOptionId: z.string(), explanation: z.string() }),
    ),
    stickerCode: StickerCode.nullable(),
    /** Why no sticker code came with this result; null when one did. `needs_post`: passed, now post about it (D-2026-11-30-10). */
    stickerWithheld: z.enum(["low_score", "left_app", "screen_capture", "needs_post"]).nullable(),
    /** Right answers needed for a sticker. */
    passMark: z.number().int().min(0),
  })
  .openapi("ExpoChallengeResult");

export const MyStickerCode = z.object({ code: StickerCode.nullable(), redeemed: z.boolean() }).openapi("MyStickerCode");

export const RedeemStickerCodeBody = z
  /** Case and spaces are forgiven: " hm-7kqx " is read as HM-7KQX. */
  .object({ code: z.string().min(1).max(32) })
  .openapi("RedeemStickerCodeBody");

export const StickerCodeRedeemed = z
  /** `redeemed` is always true on success (a boolean rather than a literal, so the Dart client generates cleanly). */
  .object({ redeemed: z.boolean(), redeemedAt: z.iso.datetime() })
  .openapi("StickerCodeRedeemed");

/** Desk stall dashboard (BOLT-0122): live counts for the expo. Only real rows, never padded. */
export const StallStats = z
  .object({
    challengesStarted: z.number().int().min(0),
    challengesSubmitted: z.number().int().min(0),
    /** Submitted attempts that reached the pass mark. */
    challengesPassed: z.number().int().min(0),
    codesIssued: z.number().int().min(0),
    /** People who passed the challenge cleanly (checklist step 1, D-2026-11-30-10). */
    checklistChallengeDone: z.number().int().min(0),
    /** Of those, people who then posted about it (checklist step 2). */
    checklistPostDone: z.number().int().min(0),
    codesRedeemed: z.number().int().min(0),
    recentRedemptions: z.array(z.object({ code: StickerCode, redeemedAt: z.iso.datetime() })).max(20),
    /** This week's board: real users who opted in, by display name only. */
    leaderboard: z.array(z.object({ rank: z.number().int().min(1), displayName: z.string(), xp: z.number().int().min(0) })).max(50),
  })
  .openapi("StallStats");

/**
 * Stall checklist (D-2026-11-30-10): pass the challenge, then post about it on the feed. The sticker code is issued
 * on the server only when both steps are done.
 */
export const ExpoChecklistStep = z
  .object({ key: z.enum(["challenge", "post"]), done: z.boolean(), detail: z.string() })
  .openapi("ExpoChecklistStep");

export const ExpoChecklist = z
  .object({
    steps: z.array(ExpoChecklistStep),
    /** Best clean pass, when there is one. */
    challenge: z
      .object({ score: z.number().int().min(0), total: z.number().int().min(0), passMark: z.number().int().min(0) })
      .nullable(),
    /** The post that counts for step 2. */
    post: z.object({ id: z.uuid(), body: z.string(), createdAt: z.iso.datetime() }).nullable(),
    /** What "Share my result" posts, written by the server from the real score; null until the challenge is passed. */
    shareText: z.string().nullable(),
    /** Null until both steps are done. */
    stickerCode: StickerCode.nullable(),
    redeemed: z.boolean(),
  })
  .openapi("ExpoChecklist");

export const ShareExpoResultBody = z
  /** Optional own line under the server-written text. Same text rules as feed posts. */
  .object({ line: z.string().max(200).optional() })
  .strict()
  .openapi("ShareExpoResultBody");

/** Desk lookup before redeeming: both checklist items and the post, by display name only. */
export const StickerCodeLookup = z
  .object({
    code: StickerCode,
    redeemed: z.boolean(),
    redeemedAt: z.iso.datetime().nullable(),
    challengeDone: z.boolean(),
    challengeScore: z.object({ score: z.number().int().min(0), total: z.number().int().min(0) }).nullable(),
    postDone: z.boolean(),
    post: z.object({ displayName: z.string(), body: z.string(), createdAt: z.iso.datetime() }).nullable(),
  })
  .openapi("StickerCodeLookup");

/** Desk: Expo Challenge question bank (release 2.1). Content lives in the database; the app never ships it. */
export const ExpoSetName = z.string().regex(/^expo-challenge-[a-z0-9-]{1,40}$/).openapi("ExpoSetName");

export const ExpoQuestionOption = z
  .object({
    id: z.string().regex(/^[A-F]$/),
    text: z.string().trim().max(500),
    imageUrl: MediaUrl.optional(),
    imageAlt: z.string().trim().max(300).optional(),
  })
  .openapi("ExpoQuestionOption");

export const ExpoQuestionInput = z
  .object({
    /** Absent = new question. */
    id: z.uuid().optional(),
    /** `expo-challenge-1` is the general set; `expo-challenge-<examCode>` is drawn for learners of that exam. */
    setName: ExpoSetName,
    stem: z.string().trim().min(5).max(1000),
    imageUrl: MediaUrl.optional(),
    imageAlt: z.string().trim().max(300).optional(),
    options: z.array(ExpoQuestionOption).min(2).max(6),
    correctOptionId: z.string().regex(/^[A-F]$/),
    explanation: z.string().trim().min(1).max(1000),
    /** Inactive questions are never drawn. */
    active: z.boolean(),
  })
  .strict()
  .openapi("ExpoQuestionInput");

export const ExpoQuestion = z
  .object({
    id: z.uuid(),
    setName: ExpoSetName,
    stem: z.string(),
    imageUrl: MediaUrl.optional(),
    imageAlt: z.string().optional(),
    options: z.array(ExpoQuestionOption),
    correctOptionId: z.string(),
    explanation: z.string(),
    active: z.boolean(),
    updatedAt: z.iso.datetime(),
  })
  .openapi("ExpoQuestion");

export const ExpoQuestionList = z
  .object({
    items: z.array(ExpoQuestion),
    /** Every set that exists, with its active question count. A set needs 10 active questions to be drawn. */
    sets: z.array(z.object({ setName: ExpoSetName, active: z.number().int().min(0) }).openapi("ExpoSetCount")),
  })
  .openapi("ExpoQuestionList");

export const ExpoQuestionQuery = z.object({ setName: ExpoSetName.optional() });
