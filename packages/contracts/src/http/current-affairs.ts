import { z } from "../zod.js";
import { ExamCode } from "./exams.js";

/** Current affairs cards: written by staff from an official page, published by a reviewer. */
export const CurrentAffairsCategory = z
  .enum(["national", "states", "world", "economy", "schemes", "science", "environment", "sports", "awards"])
  .openapi("CurrentAffairsCategory");

export const CurrentAffairsStatus = z.enum(["draft", "published", "withdrawn"]).openapi("CurrentAffairsStatus");

/** Newest event first: the event date and id of the last card on the page before. */
const cursor = z.string().regex(/^\d{4}-\d{2}-\d{2}_[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/).optional();
const limit = z.coerce.number().int().min(1).max(50).default(20);

/** What a learner receives. Kept small: nothing about staff, status or exams. */
export const CurrentAffairsCard = z
  .object({
    id: z.uuid(),
    title: z.string(),
    summary: z.string(),
    category: CurrentAffairsCategory,
    eventDate: z.iso.date(),
    sourceName: z.string(),
    sourceUrl: z.url(),
  })
  .openapi("CurrentAffairsCard");

export const CurrentAffairsPage = z
  .object({ items: z.array(CurrentAffairsCard), nextCursor: z.string().nullable() })
  .openapi("CurrentAffairsPage");

export const CurrentAffairsQuery = z.object({ category: CurrentAffairsCategory.optional(), cursor, limit });

export const DeskCurrentAffairsCard = CurrentAffairsCard.extend({
  /** Empty = every exam. */
  examCodes: z.array(ExamCode),
  status: CurrentAffairsStatus,
  publishedAt: z.iso.datetime().nullable(),
  updatedAt: z.iso.datetime(),
}).openapi("DeskCurrentAffairsCard");

export const DeskCurrentAffairsPage = z
  .object({
    /** False until the database has the table (infra/supabase/sql/run_2026_12_30/01_current_affairs.sql). */
    ready: z.boolean(),
    items: z.array(DeskCurrentAffairsCard),
    nextCursor: z.string().nullable(),
  })
  .openapi("DeskCurrentAffairsPage");

export const DeskCurrentAffairsQuery = z.object({ status: CurrentAffairsStatus.optional(), cursor, limit });

export const SaveCurrentAffairsBody = z
  .object({
    title: z.string().trim().min(5).max(140),
    /** Our own words, never text copied from the source. */
    summary: z.string().trim().min(20).max(600),
    category: CurrentAffairsCategory,
    eventDate: z.iso.date(),
    sourceName: z.string().trim().min(2).max(80),
    sourceUrl: z.url().max(500),
    examCodes: z.array(ExamCode).max(20).default([]),
  })
  .openapi("SaveCurrentAffairsBody");

/** `updatedAt` of the version the reviewer read, so a card changed after that is never published unread. */
export const PublishCurrentAffairsBody = z.object({ updatedAt: z.iso.datetime() }).openapi("PublishCurrentAffairsBody");
