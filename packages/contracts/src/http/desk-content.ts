import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Desk content tools (release 2.2): question catalogue with bulk actions, image signing, notices, tours, change trail. */

// ---------------------------------------------------------------- question catalogue and bulk actions

export const DeskQuestionStatus = z.enum(["draft", "in_review", "published", "retired"]).openapi("DeskQuestionStatus");

export const DeskQuestionFilter = z.object({
  examCode: z.string().max(64).optional(),
  subjectCode: z.string().max(64).optional(),
  topicId: z.uuid().optional(),
  status: DeskQuestionStatus.optional(),
  difficulty: z.coerce.number().int().min(1).max(5).optional(),
  language: z.enum(["en", "ta"]).optional(),
  sourceKind: z.enum(["pyq", "textbook", "official", "original"]).optional(),
  year: z.coerce.number().int().min(1950).max(2100).optional(),
  hasImage: z.enum(["yes", "no"]).optional(),
  q: z.string().max(100).optional(),
});

export const DeskQuestionListQuery = DeskQuestionFilter.extend({
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(25),
});

export const DeskQuestionRow = z
  .object({
    id: z.uuid(),
    topicId: z.uuid(),
    topicLabel: z.string().nullable(),
    stem: z.string(),
    status: z.string(),
    difficulty: z.int(),
    language: z.string(),
    sourceKind: z.string().nullable(),
    sourceCitation: z.string().nullable(),
    year: z.int().nullable(),
    hasImage: z.boolean(),
    reviewNote: z.string().nullable(),
    createdAt: z.iso.datetime(),
  })
  .openapi("DeskQuestionRow");

export const DeskQuestionPage = z
  .object({ items: z.array(DeskQuestionRow), total: z.int(), counts: z.record(z.string(), z.int()) })
  .openapi("DeskQuestionPage");

export const BulkAction = z.enum(["verify", "reject", "retrack"]).openapi("BulkQuestionAction");

export const DeskQuestionBulkBody = z
  .object({
    action: BulkAction,
    /** A chosen page (up to 200), or leave out and send filter to act on everything that matches. */
    ids: z.array(z.uuid()).min(1).max(200).optional(),
    filter: DeskQuestionFilter.optional(),
    /** Last id handled by the previous chunk of a filter run; the server continues after it. */
    afterId: z.uuid().nullish(),
    limit: z.int().min(1).max(200).default(100),
    note: z.string().max(1000).nullish(),
    /** For retrack: the topic the questions move to. */
    targetTopicId: z.uuid().nullish(),
    /** Count what would change and change nothing. */
    dryRun: z.boolean().default(false),
  })
  .strict()
  .refine((b) => !!b.ids || !!b.filter, "send ids or a filter")
  .openapi("DeskQuestionBulkBody");

export const BulkResult = z
  .object({
    action: z.string(),
    dryRun: z.boolean(),
    /** Items that match the selection in total (dry run) or were looked at in this chunk. */
    matched: z.int(),
    changed: z.int(),
    skipped: z.array(z.object({ reason: z.string(), count: z.int() })),
    nextAfterId: z.uuid().nullable(),
    done: z.boolean(),
  })
  .openapi("BulkResult");

// ---------------------------------------------------------------- Cloudinary signing

export const MediaSignBody = z
  .object({ purpose: z.enum(["question", "option"]) })
  .strict()
  .openapi("MediaSignBody");

export const MediaSignature = z
  .object({
    uploadUrl: z.string(),
    cloudName: z.string(),
    apiKey: z.string(),
    timestamp: z.int(),
    signature: z.string(),
    folder: z.string(),
    transformation: z.string(),
    format: z.string(),
    allowedFormats: z.string(),
    maxBytes: z.int(),
  })
  .openapi("MediaSignature");

// ---------------------------------------------------------------- Desk notices

export const DeskNoticeType = z.enum(["support", "moderation", "review", "ops", "content", "system"]);

export const DeskNoticeQuery = z.object({
  state: z.enum(["all", "unread", "read"]).default("all"),
  type: DeskNoticeType.optional(),
  from: z.iso.datetime().optional(),
  to: z.iso.datetime().optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(25),
});

export const DeskNotice = z
  .object({
    id: z.uuid(),
    type: z.string(),
    title: z.string(),
    body: z.string(),
    /** Desk section the notice opens (a DeskSection name such as "support"). */
    section: z.string(),
    count: z.int(),
    read: z.boolean(),
    createdAt: z.iso.datetime(),
    updatedAt: z.iso.datetime(),
  })
  .openapi("DeskNotice");

export const DeskNoticePage = z
  .object({ items: z.array(DeskNotice), total: z.int(), unread: z.int() })
  .openapi("DeskNoticePage");

export const DeskUnread = z.object({ unread: z.int() }).openapi("DeskUnread");

export const DeskNoticeReadBody = z
  .object({ ids: z.array(z.uuid()).min(1).max(100).optional(), all: z.boolean().optional() })
  .strict()
  .refine((b) => !!b.ids || b.all === true, "send ids or all")
  .openapi("DeskNoticeReadBody");

export const DeskNoticeRead = z.object({ updated: z.int(), unread: z.int() }).openapi("DeskNoticeRead");

// ---------------------------------------------------------------- guided tours

export const DeskToursSeen = z.object({ seen: z.array(z.string()) }).openapi("DeskToursSeen");

export const DeskTourSeenBody = z
  .object({ tour: z.string().regex(/^[a-z0-9_.-]{2,60}$/) })
  .strict()
  .openapi("DeskTourSeenBody");

// ---------------------------------------------------------------- change trail of a flag, switch or setting

export const DeskChangesQuery = z.object({
  kind: z.enum(["flag", "switch", "setting"]),
  key: z.string().min(3).max(64),
  limit: z.coerce.number().int().min(1).max(50).default(10),
});

export const DeskChanges = z
  .object({
    items: z.array(
      z.object({
        at: z.iso.datetime(),
        by: z.string().nullable(),
        action: z.string(),
        before: z.unknown().nullable(),
        after: z.unknown().nullable(),
      }),
    ),
  })
  .openapi("DeskChanges");

// ---------------------------------------------------------------- Desk feed bulk

export const DeskFeedBulkBody = z
  .object({
    action: z.enum(["hide", "restore"]),
    ids: z.array(z.uuid()).min(1).max(100),
    /** One of the community guidelines; required to hide. */
    reasonShown: z.string().max(300).nullish(),
    internalNote: z.string().max(2000).nullish(),
  })
  .strict()
  .openapi("DeskFeedBulkBody");

export const DeskFeedBulkResult = z
  .object({
    action: z.string(),
    changed: z.int(),
    skipped: z.array(z.object({ reason: z.string(), count: z.int() })),
  })
  .openapi("DeskFeedBulkResult");

// ---------------------------------------------------------------- bulk papers

export const DeskPaperFilter = z.object({
  status: z.enum(["hidden", "published"]).optional(),
  examCode: z.string().max(64).optional(),
  year: z.coerce.number().int().min(1990).max(2100).optional(),
  kind: z.enum(["question_paper", "answer_key", "final_key"]).optional(),
  q: z.string().max(100).optional(),
});

export const DeskPaperBulkBody = z
  .object({
    action: z.enum(["publish", "unpublish"]),
    ids: z.array(z.uuid()).min(1).max(200).optional(),
    filter: DeskPaperFilter.optional(),
    afterId: z.uuid().nullish(),
    limit: z.int().min(1).max(200).default(100),
    /** The person confirms they opened and checked the files. Required to publish. */
    confirmReviewed: z.boolean().default(false),
    dryRun: z.boolean().default(false),
  })
  .strict()
  .refine((b) => !!b.ids || !!b.filter, "send ids or a filter")
  .openapi("DeskPaperBulkBody");
