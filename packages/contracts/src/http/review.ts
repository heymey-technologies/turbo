import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Review Desk (BOLT-0126). */
export const ReviewKind = z.enum(["question", "lesson"]).openapi("ReviewKind");
export const ReviewDecision = z.enum(["verify", "needs_changes", "reject"]).openapi("ReviewDecision");
export const ReportStatus = z.enum(["received", "triaged", "fixed", "rejected"]).openapi("ReportStatus");

export const ReviewSummary = z
  .object({
    questionsWaiting: z.int(),
    lessonsWaiting: z.int(),
    verifiedThisWeek: z.int(),
    rejectedTotal: z.int(),
    reportsOpen: z.int(),
  })
  .openapi("ReviewSummary");

export const ReviewQueueQuery = z.object({
  kind: ReviewKind.optional(),
  status: z.enum(["draft", "in_review"]).optional(),
  q: z.string().max(100).optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(20),
});

export const ReviewQueueItem = z
  .object({
    id: z.uuid(),
    kind: ReviewKind,
    preview: z.string(),
    topicId: z.uuid(),
    topicLabel: z.string().nullable(),
    sourceKind: z.string().nullable(),
    status: z.string(),
    createdAt: z.iso.datetime(),
  })
  .openapi("ReviewQueueItem");

export const ReviewQueuePage = z
  .object({ items: z.array(ReviewQueueItem), total: z.int() })
  .openapi("ReviewQueuePage");

export const QuestionForReview = z
  .object({
    id: z.uuid(),
    topicId: z.uuid(),
    topicLabel: z.string().nullable(),
    status: z.string(),
    difficulty: z.int(),
    language: z.string(),
    pyq: z.object({
      examCode: z.string().nullable(),
      paperCode: z.string().nullable(),
      year: z.int().nullable(),
      number: z.int().nullable(),
    }),
    version: z.int(),
    stem: z.string(),
    imageUrl: z.string().nullable(),
    imageAlt: z.string().nullable(),
    options: z.array(z.object({ id: z.string(), text: z.string(), imageUrl: z.string().nullable(), imageAlt: z.string().nullable() })),
    correctOptionIds: z.array(z.string()),
    explanationMarkdown: z.string(),
    source: z
      .object({ citation: z.string(), url: z.string().nullable(), kind: z.string(), answerKeySource: z.string().nullable() })
      .nullable(),
    createdAt: z.iso.datetime(),
  })
  .openapi("QuestionForReview");

export const LessonForReview = z
  .object({
    id: z.uuid(),
    topicId: z.uuid(),
    topicLabel: z.string().nullable(),
    status: z.string(),
    version: z.int(),
    title: z.string(),
    bodyMarkdown: z.string(),
    readingMinutes: z.int(),
    sourceCitation: z.string(),
    sourceUrl: z.string().nullable(),
    createdAt: z.iso.datetime(),
  })
  .openapi("LessonForReview");

export const ReviewDecisionBody = z
  .object({ kind: ReviewKind, id: z.uuid(), decision: ReviewDecision, note: z.string().max(1000).nullish() })
  .strict()
  .openapi("ReviewDecisionBody");

export const ReviewDecisionResult = z
  .object({ id: z.uuid(), kind: ReviewKind, status: z.string() })
  .openapi("ReviewDecisionResult");

export const ReviewReportQuery = z.object({
  status: ReportStatus.optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(20),
});

export const ReviewReport = z
  .object({
    id: z.uuid(),
    questionId: z.uuid(),
    questionVersion: z.int(),
    reason: z.string(),
    note: z.string().nullable(),
    status: z.string(),
    createdAt: z.iso.datetime(),
    stem: z.string().nullable(),
  })
  .openapi("ReviewReport");

export const ReviewReportPage = z
  .object({ items: z.array(ReviewReport), total: z.int() })
  .openapi("ReviewReportPage");

export const ReportStatusBody = z
  .object({ status: ReportStatus })
  .strict()
  .openapi("ReportStatusBody");

export const ReportStatusResult = z
  .object({ id: z.uuid(), status: ReportStatus })
  .openapi("ReportStatusResult");
