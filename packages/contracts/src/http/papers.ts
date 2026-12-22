import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Previous year papers (BOLT-0136). */
export const PAPERS_SECRET_HEADER = "x-heymey-papers-secret";

export const PastPaper = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    title: z.string(),
    year: z.int().nullable(),
    kind: z.string(),
    language: z.string().nullable(),
    sourceUrl: z.string(),
    fileUrl: z.string(),
    bytes: z.int(),
    status: z.string(),
    fetchedAt: z.iso.datetime(),
    /** Who checked the file before it went live (Desk only; null on learner lists). */
    reviewedAt: z.iso.datetime().nullish(),
  })
  .openapi("PastPaper");

export const PapersQuery = z.object({
  examCode: z.string().max(64).optional(),
  year: z.coerce.number().int().min(1990).max(2100).optional(),
});

export const PaperList = z.object({ items: z.array(PastPaper) }).openapi("PaperList");

export const DeskPapersQuery = z.object({
  status: z.enum(["hidden", "published"]).optional(),
  examCode: z.string().max(64).optional(),
  year: z.coerce.number().int().min(1990).max(2100).optional(),
  kind: z.enum(["question_paper", "answer_key", "final_key"]).optional(),
  q: z.string().max(100).optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(25),
});

export const DeskPaperList = z
  .object({
    items: z.array(PastPaper),
    /** Papers matching the filters, before paging. */
    total: z.int(),
    counts: z.object({ published: z.int(), hidden: z.int() }),
    /** Every track and year that has papers, so the filters never offer an empty choice. */
    facets: z.object({
      examCodes: z.array(z.object({ code: z.string(), count: z.int() })),
      years: z.array(z.int()),
    }),
  })
  .openapi("DeskPaperList");

export const PaperStatusBody = z.object({ status: z.enum(["hidden", "published"]) }).strict().openapi("PaperStatusBody");
export const PaperStatusResult = z.object({ id: z.uuid(), status: z.string() }).openapi("PaperStatusResult");

export const PaperIngestItem = z
  .object({
    examCode: z.string().min(1).max(64),
    title: z.string().min(1).max(300),
    year: z.int().min(1990).max(2100).nullable(),
    kind: z.enum(["question_paper", "answer_key", "final_key"]),
    language: z.enum(["en", "ta", "both"]).nullable(),
    sourceUrl: z.url().max(1000),
    sourcePage: z.url().max(1000),
    fileUrl: z.url().max(1000),
    bytes: z.int().min(1).max(200_000_000),
    sha256: z.string().regex(/^[a-f0-9]{64}$/),
  })
  .strict()
  .openapi("PaperIngestItem");

export const PaperIngestBody = z.object({ items: z.array(PaperIngestItem).min(1).max(200) }).strict().openapi("PaperIngestBody");

export const PaperIngestResult = z
  .object({ created: z.int(), updated: z.int(), unchanged: z.int(), refused: z.array(z.string()) })
  .openapi("PaperIngestResult");

export const KnownPapers = z.object({ urls: z.array(z.string()) }).openapi("KnownPapers");

export const PapersRunResult = z
  .object({ started: z.boolean(), message: z.string() })
  .openapi("PapersRunResult");

export const PapersRekeyResult = z
  .object({ queued: z.record(z.string(), z.number().int()), message: z.string() })
  .openapi("PapersRekeyResult");

export const PapersServiceStatus = z
  .object({ configured: z.boolean(), reachable: z.boolean(), service: z.unknown().nullable() })
  .openapi("PapersServiceStatus");

// ---------------------------------------------------------------- questions read from official papers (r21 bolt D)

const CloudinaryPicture = z
  .url()
  .max(1000)
  .refine((u) => /^https:\/\/res\.cloudinary\.com\//.test(u), "pictures must be on Cloudinary");
/** Banking and some other papers print five options, A to E. */
const OptionLetter = z.enum(["A", "B", "C", "D", "E"]);
const PaperOption = z.object({ id: OptionLetter, text: z.string().max(1000) });

/** One sub-part of a descriptive question: "(a)" or "(b.ii)", its text and the marks printed beside it. */
export const PaperQuestionPart = z
  .object({ label: z.string().min(1).max(10), text: z.string().max(4000), marks: z.number().min(0).max(100).nullable() })
  .openapi("PaperQuestionPart");

export const PaperQuestionKind = z.enum(["single_choice", "descriptive"]).openapi("PaperQuestionKind");

export const PaperQuestionIngestItem = z
  .object({
    examCode: z.string().min(1).max(64),
    year: z.int().min(1990).max(2100).nullable(),
    questionNo: z.int().min(1).max(1000),
    /** descriptive (CA, CS): no options; marks, parts and the official suggested answer instead. */
    kind: PaperQuestionKind.default("single_choice"),
    stem: z.string().min(8).max(8000),
    options: z.array(PaperOption).max(5),
    marks: z.number().min(0).max(100).nullable().optional(),
    parts: z.array(PaperQuestionPart).max(20).optional(),
    suggestedAnswer: z.string().max(20000).nullable().optional(),
    suggestedAnswerSource: z.url().max(1000).nullable().optional(),
    correctOptionId: OptionLetter.nullable(),
    answerKeySource: z.url().max(1000).nullable(),
    sourceUrl: z.url().max(1000),
    sourceTitle: z.string().min(1).max(300),
    retrievedAt: z.iso.datetime(),
    imageUrls: z.array(CloudinaryPicture).max(4),
  })
  .strict()
  .refine((q) => (q.kind === "descriptive" ? q.options.length === 0 : q.options.length >= 2), {
    message: "objective questions need 2 to 5 options; descriptive questions have none",
  })
  .openapi("PaperQuestionIngestItem");

export const PaperQuestionIngestBody = z
  .object({ items: z.array(PaperQuestionIngestItem).min(1).max(100) })
  .strict()
  .openapi("PaperQuestionIngestBody");

export const PaperQuestionIngestResult = z
  .object({ created: z.int(), updated: z.int(), unchanged: z.int(), refused: z.array(z.string()) })
  .openapi("PaperQuestionIngestResult");

export const PaperQuestionStatus = z.enum(["pending", "approved", "rejected"]).openapi("PaperQuestionStatus");

const Stage = z.enum(["done", "pending", "skipped", "failed"]);

export const PaperReviewState = z.enum(["manual", "auto_checked"]).openapi("PaperReviewState");

/** What the papers pipeline knows about a draft: how sure the reader was, duplicates, topic, other-language text, and the paper's progress. */
export const DeskPaperReview = z
  .object({
    confidence: z.number().min(0).max(1),
    needsReview: z.boolean(),
    /** auto_checked: passed every automatic check and can be approved with the batch; still pending until a person does. */
    reviewState: PaperReviewState,
    /** The automatic checks this draft failed (empty when auto-checked). */
    autoCheckReasons: z.array(z.string()),
    ocr: z.boolean(),
    flags: z.array(z.string()),
    duplicate: z.object({ ofId: z.string(), score: z.number().nullable() }).nullable(),
    topic: z.object({ id: z.string(), name: z.string(), confidence: z.number().nullable(), method: z.string().nullable(), confirmed: z.boolean() }).nullable(),
    other: z.object({ script: z.string(), stem: z.string(), options: z.record(z.string(), z.string()) }).nullable(),
    paper: z
      .object({
        id: z.string(),
        status: z.string(),
        hasTextLayer: z.boolean().nullable(),
        parseConfidence: z.number().nullable(),
        questionCount: z.int(),
        expectedCount: z.int(),
        flags: z.array(z.string()),
        stages: z.object({ crawl: Stage, ocr: Stage, parse: Stage }),
      })
      .nullable(),
  })
  .openapi("DeskPaperReview");

/** A question read from an official paper, as Desk sees it. */
export const DeskPaperQuestion = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    year: z.int().nullable(),
    questionNo: z.int(),
    stem: z.string(),
    options: z.array(PaperOption),
    correctOptionId: z.string().nullable(),
    answerKeySource: z.string().nullable(),
    sourceUrl: z.string(),
    sourceTitle: z.string(),
    retrievedAt: z.string(),
    imageUrls: z.array(z.string()),
    status: PaperQuestionStatus,
    reviewNote: z.string().nullable(),
    kind: PaperQuestionKind,
    marks: z.number().nullable(),
    parts: z.array(PaperQuestionPart),
    suggestedAnswer: z.string().nullable(),
    suggestedAnswerSource: z.string().nullable(),
    /** The learner question this draft became when approved with a topic; null until then. */
    questionId: z.string().nullable(),
    /** Present on list pages; null when the pipeline has no facts for this draft. */
    review: DeskPaperReview.nullable().optional(),
  })
  .openapi("DeskPaperQuestion");

export const DeskPaperQuestionQuery = z
  .object({
    status: PaperQuestionStatus.default("pending"),
    examCode: z.string().max(64).optional(),
    limit: z.coerce.number().int().min(1).max(100).default(30),
    cursor: z.string().max(200).optional(),
    /** Sort by how sure the reader was. When set, `cursor` is an offset. */
    sort: z.enum(["default", "confidence_asc", "confidence_desc"]).default("default"),
    maxConfidence: z.coerce.number().min(0).max(1).optional(),
    duplicatesOnly: z.enum(["true", "false"]).transform((v) => v === "true").optional(),
    /** Only drafts in this review state (sql 022). */
    reviewState: PaperReviewState.optional(),
  })
  .openapi("DeskPaperQuestionQuery");

export const DeskPaperQuestionList = z
  .object({
    items: z.array(DeskPaperQuestion),
    nextCursor: z.string().nullable(),
    /** autoChecked: pending drafts that passed every automatic check. */
    counts: z.object({ pending: z.int(), approved: z.int(), rejected: z.int(), autoChecked: z.int() }),
  })
  .openapi("DeskPaperQuestionList");

/** "Approve all auto-checked": a reviewer's one click approves up to `limit` auto-checked drafts, each audited. */
export const DeskPaperAutoApproveBody = z
  .object({ examCode: z.string().max(64).optional(), limit: z.int().min(1).max(200).default(100) })
  .strict()
  .openapi("DeskPaperAutoApproveBody");

export const DeskPaperAutoApproveResult = z
  .object({
    approved: z.int(),
    failed: z.array(z.object({ id: z.string(), reason: z.string() })),
    /** Auto-checked drafts still pending after this batch (more than `limit`, or ones that could not be approved). */
    remaining: z.int(),
  })
  .openapi("DeskPaperAutoApproveResult");

export const DeskPaperQuestionPatch = z
  .object({
    stem: z.string().min(8).max(4000).optional(),
    options: z.array(PaperOption).min(2).max(5).optional(),
    correctOptionId: OptionLetter.nullable().optional(),
    /** Pictures the reviewer keeps (Cloudinary only). */
    imageUrls: z.array(CloudinaryPicture).max(4).optional(),
  })
  .strict()
  .openapi("DeskPaperQuestionPatch");

export const DeskPaperQuestionDecision = z
  .object({ decision: z.enum(["approve", "reject"]), note: z.string().max(500).optional() })
  .strict()
  .openapi("DeskPaperQuestionDecision");

/** What a learner sees of an approved question: no review fields; pictures only when figures are switched on. */
export const PaperQuestion = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    year: z.int().nullable(),
    questionNo: z.int(),
    stem: z.string(),
    options: z.array(PaperOption),
    correctOptionId: z.string().nullable(),
    imageUrls: z.array(z.string()),
    sourceUrl: z.string(),
    sourceTitle: z.string(),
    kind: PaperQuestionKind,
    marks: z.number().nullable(),
    parts: z.array(PaperQuestionPart),
    suggestedAnswer: z.string().nullable(),
    suggestedAnswerSource: z.string().nullable(),
    /** Published automatically and not yet checked by staff (D-2026-12-02-02). Show label with "Report a mistake". */
    autoChecked: z.boolean(),
    /** "Auto-checked from the official paper" when autoChecked, otherwise null. */
    label: z.string().nullable(),
  })
  .openapi("PaperQuestion");

export const PaperQuestionList = z.object({ items: z.array(PaperQuestion) }).openapi("PaperQuestionList");

export const PaperQuestionsQuery = z
  .object({
    examCode: z.string().max(64),
    year: z.coerce.number().int().min(1990).max(2100).optional(),
    kind: PaperQuestionKind.optional(),
    limit: z.coerce.number().int().min(1).max(200).default(100),
  })
  .openapi("PaperQuestionsQuery");
/** One official notice found on an exam body's website (r21 bolt C). It becomes a pending item in Desk Exam changes. */
export const PaperNoticeItem = z
  .object({
    kind: z.enum(["notification", "exam_date", "syllabus"]),
    /** The exam the service believes this is about, or null. Desk confirms it before anything is published. */
    examCode: z.string().min(1).max(64).nullable(),
    title: z.string().min(1).max(300),
    /** The official page the notice was listed on. */
    sourcePage: z.url().max(1000),
    /** The official PDF, when the notice links one. */
    pdfUrl: z.url().max(1000).nullable(),
    /** Dates (YYYY-MM-DD) read from the listing row, oldest first. Desk checks them against the PDF. */
    dates: z.array(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)).max(10),
  })
  .strict()
  .openapi("PaperNoticeItem");

export const PaperNoticeIngestBody = z.object({ items: z.array(PaperNoticeItem).min(1).max(200) }).strict().openapi("PaperNoticeIngestBody");

export const PaperNoticeIngestResult = z
  .object({
    created: z.int(), duplicates: z.int(), refused: z.array(z.string()),
    /** Alerts published automatically (exam_alerts.auto_publish on, exam and dates read from the official page). */
    published: z.int().optional(),
  })
  .openapi("PaperNoticeIngestResult");

// ---------------------------------------------------------------- automation (D-2026-12-02-02)

export const PaperAutoPublishBody = z.object({ limit: z.int().min(1).max(500).default(200) }).strict().openapi("PaperAutoPublishBody");
export const PaperAutoPublishResult = z.object({ enabled: z.boolean(), published: z.int() }).openapi("PaperAutoPublishResult");

/** Which auto-published questions a bulk action takes: by exam, year or one official paper (all optional). */
export const DeskPaperBulkFilter = z
  .object({ examCode: z.string().max(64).optional(), year: z.int().min(1990).max(2100).optional(), sourceUrl: z.string().max(1000).optional() })
  .strict()
  .openapi("DeskPaperBulkFilter");
export const DeskPaperBulkResult = z.object({ count: z.int() }).openapi("DeskPaperBulkResult");

export const AutomationKind = z
  .enum([
    "question_published", "question_taken_down", "alert_published", "topic_tagged", "paper_published",
    "bulk_topics_published", "bulk_lessons_published", "bulk_questions_published", "bulk_papers_approved",
  ])
  .openapi("AutomationKind");
export const DeskAutomationQuery = z
  .object({
    kind: AutomationKind.optional(),
    undone: z.enum(["true", "false"]).transform((v) => v === "true").optional(),
    limit: z.coerce.number().int().min(1).max(200).default(50),
    offset: z.coerce.number().int().min(0).default(0),
  })
  .openapi("DeskAutomationQuery");
export const DeskAutomationEntry = z
  .object({
    id: z.int(), kind: AutomationKind, ref: z.string(), examCode: z.string().nullable(), summary: z.string(),
    payload: z.record(z.string(), z.unknown()), createdAt: z.string(), undoneAt: z.string().nullable(),
  })
  .openapi("DeskAutomationEntry");
export const DeskAutomationList = z.object({ items: z.array(DeskAutomationEntry), total: z.int() }).openapi("DeskAutomationList");
export const DeskAutomationUndoBody = z.object({ ids: z.array(z.int().min(1)).min(1).max(200) }).strict().openapi("DeskAutomationUndoBody");
export const DeskAutomationUndoResult = z.object({ undone: z.int(), skipped: z.int() }).openapi("DeskAutomationUndoResult");

// ---------------------------------------------------------------- descriptive paper sets (UPSC Mains)

/** Descriptive exams are not taken as timed mocks on a phone: the app shows the official question papers, read-only. */
export const PaperSetQuery = z
  .object({ examCode: z.string().max(64), stage: z.enum(["mains"]).default("mains"), year: z.coerce.number().int().min(1990).max(2100).optional() })
  .openapi("PaperSetQuery");
export const PaperSetPaper = z
  .object({
    id: z.string(),
    /** essay | gs1 | gs2 | gs3 | gs4 | qualifying | optional */
    part: z.string(),
    title: z.string(),
    /** The stored copy of the official PDF (Cloudinary). */
    fileUrl: z.string(),
    /** The official address the paper was published at. */
    sourceUrl: z.string(),
    language: z.string().nullable(),
  })
  .openapi("PaperSetPaper");
export const PaperSet = z
  .object({
    examCode: z.string(),
    stage: z.enum(["mains"]),
    /** The year shown; null when nothing is published yet. */
    year: z.int().nullable(),
    /** Every year with at least one published sub-paper, newest first. */
    years: z.array(z.int()),
    /** Always false: no mock for descriptive papers. */
    mock: z.boolean().describe("Always false: descriptive papers are read-only, never a phone mock."),
    papers: z.array(PaperSetPaper),
  })
  .openapi("PaperSet");

// ---------------------------------------------------------------- Desk: sources and topic confirmation (r22 follow-up)

export const DeskPaperSource = z
  .object({
    id: z.string(),
    body: z.string(),
    hosts: z.array(z.string()),
    enabled: z.boolean(),
    crawlEveryHours: z.int(),
    lastCrawlAt: z.string().nullable(),
    nextCrawlAt: z.string().nullable(),
    lastStatus: z.string().nullable(),
    lastError: z.string().nullable(),
    /** host -> allowed | no_robots_file | refused_403 | unreachable */
    robotsStatus: z.record(z.string(), z.string()),
    candidates: z.int(),
    files: z.int(),
    drafts: z.int(),
  })
  .openapi("DeskPaperSource");

export const DeskPaperSourceList = z.object({ items: z.array(DeskPaperSource) }).openapi("DeskPaperSourceList");

export const DeskPaperSourceEnableBody = z.object({ enabled: z.boolean() }).strict().openapi("DeskPaperSourceEnableBody");
export const DeskPaperSourceEnableResult = z.object({ id: z.string(), enabled: z.boolean() }).openapi("DeskPaperSourceEnableResult");
export const DeskPaperSourceRunResult = z.object({ queued: z.boolean() }).openapi("DeskPaperSourceRunResult");

/** Accept the suggested topic (omit topicId), pick another one, or clear it (null). */
export const DeskPaperTopicBody = z.object({ topicId: z.uuid().nullable() }).strict().openapi("DeskPaperTopicBody");
export const DeskPaperTopicResult = z.object({ id: z.string(), topicId: z.string().nullable() }).openapi("DeskPaperTopicResult");

// ---------------------------------------------------------------- r23 papers 3: coverage, assignment, papers added by hand

/** One exam's progress through the pipeline (view PaperCoverage) and the sources that feed it. */
export const DeskPaperCoverageRow = z
  .object({
    examCode: z.string(),
    found: z.int(),
    papersFound: z.int(),
    keysFound: z.int(),
    downloaded: z.int(),
    parsed: z.int(),
    drafted: z.int(),
    approved: z.int(),
    live: z.int(),
    sources: z.array(z.object({ id: z.string(), enabled: z.boolean(), lastCrawlAt: z.string().nullable(), lastStatus: z.string().nullable() })),
  })
  .openapi("DeskPaperCoverageRow");

export const DeskPaperCoverage = z
  .object({ items: z.array(DeskPaperCoverageRow), totals: DeskPaperCoverageRow.omit({ examCode: true, sources: true }) })
  .openapi("DeskPaperCoverage");

/** A paper the crawler could not place (tnpsc-other, trb-tn-other), with the exam the service suggests. */
export const DeskUnplacedPaper = z
  .object({
    url: z.string(),
    sourceId: z.string(),
    title: z.string(),
    linkText: z.string(),
    examCode: z.string(),
    kind: z.string(),
    year: z.int().nullable(),
    suggestedExam: z.string().nullable(),
    suggestedConfidence: z.number().nullable(),
  })
  .openapi("DeskUnplacedPaper");

export const DeskUnplacedQuery = z.object({
  sourceId: z.string().max(64).optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});

export const DeskUnplacedList = z.object({ items: z.array(DeskUnplacedPaper), total: z.int() }).openapi("DeskUnplacedList");

const ExamCode = z.string().regex(/^[a-z0-9][a-z0-9-]{1,63}$/);

/** Put chosen papers on an exam, or accept the suggestion for each (examCode omitted). Up to 200 per call. */
export const DeskPaperAssignBody = z
  .object({ urls: z.array(z.url().max(1000)).min(1).max(200), examCode: ExamCode.optional() })
  .strict()
  .openapi("DeskPaperAssignBody");

export const DeskPaperAssignResult = z
  .object({ assigned: z.int(), skipped: z.array(z.string()), queued: z.int() })
  .openapi("DeskPaperAssignResult");

/** Ops adds one official paper by hand: its address on the exam body's site, and optionally the PDF itself
 * (base64, up to 4 MB) when the site refuses automated downloads. The same pipeline then runs. */
export const DeskPaperAddBody = z
  .object({
    sourceId: z.string().min(1).max(64),
    url: z.url().max(1000),
    examCode: ExamCode,
    kind: z.enum(["question_paper", "answer_key", "final_key", "suggested_answer"]),
    year: z.int().min(1990).max(2100).nullable(),
    title: z.string().min(3).max(300),
    language: z.enum(["en", "ta", "hi", "both"]).nullable().default(null),
    pdfBase64: z.string().max(5_600_000).optional(),
  })
  .strict()
  .openapi("DeskPaperAddBody");

export const DeskPaperAddResult = z
  .object({ queued: z.boolean(), via: z.enum(["fetch", "upload"]), message: z.string() })
  .openapi("DeskPaperAddResult");

