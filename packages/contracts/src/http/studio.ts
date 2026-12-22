import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";
import { ReviewKind } from "./review.js";

/** A picture hosted on Cloudinary (uploaded through POST /v1/desk/media/sign). Alt text is required with it. */
export const CloudinaryImageUrl = z
  .string()
  .max(1000)
  .refine((u) => u.startsWith("https://res.cloudinary.com/"), "pictures must be on Cloudinary");

extendZodWithOpenApi(z);

/** Studio (BOLT-0127): drafts only. Publishing happens only through Review. */
export const StudioSourceKind = z.enum(["pyq", "textbook", "official", "original"]).openapi("StudioSourceKind");

export const QuestionDraft = z
  .object({
    topicId: z.uuid(),
    stem: z.string().min(1).max(2000),
    /** Figure or diagram for the question; imageAlt describes it for screen readers and offline. */
    imageUrl: CloudinaryImageUrl.nullish(),
    imageAlt: z.string().max(300).nullish(),
    options: z
      .array(
        z.object({
          id: z.string().min(1).max(8),
          text: z.string().max(500),
          imageUrl: CloudinaryImageUrl.nullish(),
          imageAlt: z.string().max(300).nullish(),
        }),
      )
      .min(2)
      .max(6),
    correctOptionIds: z.array(z.string().min(1).max(8)).min(1).max(6),
    explanationMarkdown: z.string().max(5000),
    difficulty: z.int().min(1).max(5),
    language: z.enum(["en", "ta"]),
    source: z.object({
      citation: z.string().max(500),
      url: z.string().max(1000).nullish(),
      kind: StudioSourceKind,
      /** Where the official answer key was read (past-paper questions). */
      answerKeySource: z.string().max(1000).nullish(),
    }),
    pyq: z
      .object({
        examCode: z.string().max(64).nullish(),
        paperCode: z.string().max(64).nullish(),
        year: z.int().min(1950).max(2100).nullish(),
        number: z.int().min(1).max(1000).nullish(),
      })
      .nullish(),
  })
  .strict()
  .openapi("QuestionDraft");

export const LessonDraft = z
  .object({
    topicId: z.uuid(),
    title: z.string().max(200),
    bodyMarkdown: z.string().max(50000),
    sourceCitation: z.string().max(500),
    sourceUrl: z.string().max(1000).nullish(),
  })
  .strict()
  .openapi("LessonDraft");

export const SaveQuestionBody = z
  .object({ id: z.uuid().nullish(), draft: QuestionDraft, submit: z.boolean().default(false) })
  .strict()
  .openapi("SaveQuestionBody");

export const SaveLessonBody = z
  .object({ id: z.uuid().nullish(), draft: LessonDraft, submit: z.boolean().default(false) })
  .strict()
  .openapi("SaveLessonBody");

export const StudioSaved = z
  .object({ id: z.uuid(), kind: ReviewKind, status: z.string() })
  .openapi("StudioSaved");

export const StudioSubmitBody = z.object({ kind: ReviewKind, id: z.uuid() }).strict().openapi("StudioSubmitBody");

export const StudioCounts = z
  .object({ drafts: z.int(), inReview: z.int(), needsChanges: z.int(), verified: z.int() })
  .openapi("StudioCounts");

export const StudioListQuery = z.object({
  status: z.enum(["draft", "in_review", "published", "retired", "superseded"]).optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(20),
});

export const StudioItem = z
  .object({
    id: z.uuid(),
    kind: ReviewKind,
    title: z.string(),
    topicId: z.uuid(),
    status: z.string(),
    reviewNote: z.string().nullable(),
    updatedAt: z.iso.datetime(),
  })
  .openapi("StudioItem");

export const StudioPage = z.object({ items: z.array(StudioItem), total: z.int() }).openapi("StudioPage");

export const StudioTopicsQuery = z.object({ examCode: z.string().min(1).max(64) });

export const StudioTopics = z
  .object({ topics: z.array(z.object({ id: z.uuid(), name: z.string(), subject: z.string(), subjectCode: z.string() })) })
  .openapi("StudioTopics");

export const StudioImportBody = z
  .object({ questions: z.array(QuestionDraft).min(1).max(200) })
  .strict()
  .openapi("StudioImportBody");

export const StudioImportResult = z
  .object({
    created: z.int(),
    ids: z.array(z.uuid()),
    errors: z.array(z.object({ row: z.int(), problems: z.array(z.string()) })),
  })
  .openapi("StudioImportResult");
