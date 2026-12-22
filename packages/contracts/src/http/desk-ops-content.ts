import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/**
 * Ops: Content coverage (R30). One row per exam showing how much of its syllabus has lessons, questions and papers, sorted by
 * the largest gap, and one-click bulk publishing by exam. Every bulk action is chunked, audited, idempotent and written to the
 * Automation log so it can be undone there.
 */

export const ContentCoverageRow = z
  .object({
    examCode: z.string(),
    name: z.string(),
    /** Topics on the exam's Study Map (not retired). */
    topics: z.int(),
    /** Official-syllabus topics held back (retired) until a reviewer publishes them. */
    topicsHeld: z.int(),
    topicsWithLessons: z.int(),
    lessonsInReview: z.int(),
    /** Topics that have at least three published questions. */
    topicsWithQuestions: z.int(),
    questionsInReview: z.int(),
    questionsPublished: z.int(),
    /** Official paper drafts waiting for a decision, and how many of them passed every automatic check. */
    papersPending: z.int(),
    papersAutoChecked: z.int(),
    papersApproved: z.int(),
    /** Published previous-year questions (the PYQ Vault). */
    pyqPublished: z.int(),
    /** 0 to 100: how far the exam is from lessons and questions on every topic. 100 means nothing is ready. */
    gapPercent: z.int(),
  })
  .openapi("ContentCoverageRow");

export const ContentCoverage = z
  .object({
    items: z.array(ContentCoverageRow),
    generatedAt: z.string(),
  })
  .openapi("ContentCoverage");

export const ContentBulkKind = z.enum(["topics", "lessons", "questions"]).openapi("ContentBulkKind");

export const ContentPublishBody = z
  .object({
    kind: ContentBulkKind,
    examCode: z.string().min(2).max(64),
    /** Items per call; the app calls again until `remaining` is 0. */
    limit: z.int().min(1).max(500).default(200),
    /** Count what would change and change nothing. */
    dryRun: z.boolean().default(false),
    /** The person confirms they checked the content against its official source. Required unless dryRun. */
    confirmReviewed: z.boolean().default(false),
  })
  .strict()
  .openapi("ContentPublishBody");

export const ContentPublishResult = z
  .object({
    kind: ContentBulkKind,
    examCode: z.string(),
    dryRun: z.boolean(),
    /** Items still waiting for this exam before this call. */
    matched: z.int(),
    changed: z.int(),
    /** Items still waiting after this call. */
    remaining: z.int(),
    /** Automation log entry that holds the changed ids (undo it there); null for a dry run or when nothing changed. */
    logId: z.int().nullable(),
    /** Shown to the person; for questions it says the learner label stays. */
    note: z.string(),
  })
  .openapi("ContentPublishResult");
