/**
 * Studio (BOLT-0127): creators write questions and lessons as drafts and submit them. Every item must cite a source and pass
 * the checks below. With the setting content.auto_publish on (the default, D-2026-12-30-02) a submitted item goes live at once,
 * with no reviewer recorded, so learners see a question as not yet verified until a person checks it. With the setting at 0 it
 * waits for a reviewer. A creator edits only their own drafts; an Admin can edit any draft.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";
import type { ReviewKind } from "./review.js";
import { isCloudinaryUrl } from "./past-papers.js";

export const SOURCE_KINDS = ["pyq", "textbook", "official", "original"] as const;
export type SourceKind = (typeof SOURCE_KINDS)[number];

export interface QuestionDraftInput {
  topicId: string;
  stem: string;
  /** Cloudinary picture for the question, with alt text. */
  imageUrl?: string | null;
  imageAlt?: string | null;
  options: { id: string; text: string; imageUrl?: string | null; imageAlt?: string | null }[];
  correctOptionIds: string[];
  explanationMarkdown: string;
  difficulty: number;
  language: "en" | "ta";
  source: { citation: string; url?: string | null; kind: SourceKind; answerKeySource?: string | null };
  pyq?: { examCode?: string | null; paperCode?: string | null; year?: number | null; number?: number | null } | null;
}

export interface LessonDraftInput {
  topicId: string;
  title: string;
  bodyMarkdown: string;
  sourceCitation: string;
  sourceUrl?: string | null;
}

export interface StudioRow {
  id: string;
  kind: ReviewKind;
  title: string;
  topicId: string;
  status: string;
  reviewNote: string | null;
  updatedAt: Date;
}

export interface StudioCounts {
  drafts: number;
  inReview: number;
  needsChanges: number;
  verified: number;
}

export interface StudioStore {
  counts(authorId: string | null): Promise<StudioCounts>;
  list(authorId: string | null, status: string | null, offset: number, limit: number): Promise<{ items: StudioRow[]; total: number }>;
  owner(kind: ReviewKind, id: string): Promise<{ createdBy: string | null; status: string } | null>;
  createQuestion(input: QuestionDraftInput, authorId: string | null, at: Date): Promise<string>;
  updateQuestion(id: string, input: QuestionDraftInput): Promise<boolean>;
  createLesson(input: LessonDraftInput, readingMinutes: number, authorId: string | null, at: Date): Promise<string>;
  updateLesson(id: string, input: LessonDraftInput, readingMinutes: number): Promise<boolean>;
  submit(kind: ReviewKind, id: string): Promise<boolean>;
  /** Draft straight to live, no reviewer recorded. A lesson replaces the topic's live one. False when it was not a draft. */
  publish(kind: ReviewKind, id: string, at: Date): Promise<boolean>;
}

export interface StudioDeps {
  store: StudioStore;
  topics: { topic(topicId: string): Promise<unknown | null> };
  audit: AuditApi;
  now: () => Date;
  /** Setting content.auto_publish. Left out = items wait for a reviewer. */
  autoPublish?: (() => Promise<boolean>) | undefined;
}

export const CONTENT_AUTO_PUBLISH_SETTING = "content.auto_publish";

const isAdmin = (actor: Actor) => actor.role === "ADMIN";

/** Plain reasons, one per problem, so the editor and bulk import can show them inline. */
export function questionProblems(q: QuestionDraftInput): string[] {
  const p: string[] = [];
  if (q.stem.trim().length < 10) p.push("Write the question (at least 10 characters).");
  const texts = q.options.map((o) => o.text.trim());
  if (q.options.length < 2 || q.options.length > 6) p.push("Give between 2 and 6 options.");
  if (q.options.some((o) => o.text.trim().length === 0 && !o.imageUrl)) p.push("Every option needs text or a picture.");
  const written = texts.filter((t) => t.length > 0).map((t) => t.toLowerCase());
  if (new Set(written).size !== written.length) p.push("Options must be different from each other.");
  const ids = new Set(q.options.map((o) => o.id));
  if (ids.size !== q.options.length) p.push("Option ids must be unique.");
  if (q.correctOptionIds.length !== 1) p.push("Mark exactly one correct option.");
  else if (!ids.has(q.correctOptionIds[0] ?? "")) p.push("The correct option must be one of the options.");
  if (q.explanationMarkdown.trim().length < 10) p.push("Write an explanation (at least 10 characters).");
  if (!Number.isInteger(q.difficulty) || q.difficulty < 1 || q.difficulty > 5) p.push("Difficulty must be 1 to 5.");
  if (q.source.citation.trim().length < 3) p.push("Cite the source (title of the paper, textbook or page).");
  if (q.source.url && !/^https:\/\//.test(q.source.url)) p.push("The source link must start with https://.");
  if (q.source.kind === "pyq" && (!q.pyq?.examCode || !q.pyq?.year)) p.push("A past-paper question needs the exam and year.");
  if (q.source.kind === "pyq" && !q.pyq?.number) p.push("A past-paper question needs its question number.");
  if (q.source.kind === "pyq" && !q.source.answerKeySource?.trim()) p.push("A past-paper question needs the official answer key it was checked against.");
  if (q.source.answerKeySource && !q.source.answerKeySource.trim().startsWith("https://")) p.push("The answer key link must start with https://.");
  if ((q.source.kind === "pyq" || q.source.kind === "official") && !q.source.url?.trim()) p.push("Add the link to the official page or paper.");
  if (q.imageUrl && !isCloudinaryUrl(q.imageUrl)) p.push("The question picture must be uploaded through Desk.");
  if (q.imageUrl && !q.imageAlt?.trim()) p.push("Describe the question picture for screen readers.");
  for (const o of q.options) {
    if (o.imageUrl && !isCloudinaryUrl(o.imageUrl)) p.push(`Option ${o.id.toUpperCase()} picture must be uploaded through Desk.`);
    if (o.imageUrl && !o.imageAlt?.trim()) p.push(`Describe the picture on option ${o.id.toUpperCase()}.`);
  }
  return p;
}

export function lessonProblems(l: LessonDraftInput): string[] {
  const p: string[] = [];
  if (l.title.trim().length < 3) p.push("Give the lesson a title.");
  if (l.bodyMarkdown.trim().length < 50) p.push("Write the lesson (at least 50 characters).");
  if (l.sourceCitation.trim().length < 3) p.push("Cite the source the lesson was written from.");
  if (l.sourceUrl && !/^https:\/\//.test(l.sourceUrl)) p.push("The source link must start with https://.");
  return p;
}

/** About 180 words a minute, at least one minute. */
export function readingMinutes(body: string): number {
  const words = body.trim().split(/\s+/).filter(Boolean).length;
  return Math.max(1, Math.round(words / 180));
}

function invalid(problems: string[]) {
  if (problems.length) throw new DomainError("STUDIO_INVALID", { problems });
}

async function checkTopic(d: StudioDeps, topicId: string) {
  if (!(await d.topics.topic(topicId))) throw new DomainError("TOPIC_NOT_FOUND");
}

/** The item exists, is a draft, and the actor may edit it. */
async function editable(d: StudioDeps, actor: Actor, kind: ReviewKind, id: string) {
  const o = await d.store.owner(kind, id);
  if (!o) throw new DomainError(kind === "lesson" ? "LESSON_NOT_FOUND" : "QUESTION_NOT_FOUND");
  if (!isAdmin(actor) && o.createdBy !== actor.userId) throw new DomainError("FORBIDDEN");
  if (o.status !== "draft") throw new DomainError("STUDIO_NOT_DRAFT");
}

export function studioCounts(d: StudioDeps, actor: Actor) {
  return d.store.counts(isAdmin(actor) ? null : actor.userId);
}

export function studioList(d: StudioDeps, actor: Actor, status: string | null, offset: number, limit: number) {
  return d.store.list(isAdmin(actor) ? null : actor.userId, status, offset, limit);
}

/** Read access for the editor: own items, or any for Admin. */
export async function assertCanRead(d: StudioDeps, actor: Actor, kind: ReviewKind, id: string) {
  const o = await d.store.owner(kind, id);
  if (!o) throw new DomainError(kind === "lesson" ? "LESSON_NOT_FOUND" : "QUESTION_NOT_FOUND");
  if (!isAdmin(actor) && o.createdBy !== actor.userId) throw new DomainError("FORBIDDEN");
}

export async function saveQuestion(d: StudioDeps, actor: Actor, input: QuestionDraftInput, id?: string, submit = false) {
  invalid(questionProblems(input));
  await checkTopic(d, input.topicId);
  let qid = id;
  if (qid) {
    await editable(d, actor, "question", qid);
    await d.store.updateQuestion(qid, input);
  } else {
    qid = await d.store.createQuestion(input, actor.userId, d.now());
  }
  await d.audit.record({ actor, action: id ? "studio.question_edit" : "studio.question_create", target: `question:${qid}` });
  if (submit) return submitForReview(d, actor, "question", qid);
  return { id: qid, kind: "question" as const, status: "draft" };
}

export async function saveLesson(d: StudioDeps, actor: Actor, input: LessonDraftInput, id?: string, submit = false) {
  invalid(lessonProblems(input));
  await checkTopic(d, input.topicId);
  const minutes = readingMinutes(input.bodyMarkdown);
  let lid = id;
  if (lid) {
    await editable(d, actor, "lesson", lid);
    await d.store.updateLesson(lid, input, minutes);
  } else {
    lid = await d.store.createLesson(input, minutes, actor.userId, d.now());
  }
  await d.audit.record({ actor, action: id ? "studio.lesson_edit" : "studio.lesson_create", target: `lesson:${lid}` });
  if (submit) return submitForReview(d, actor, "lesson", lid);
  return { id: lid, kind: "lesson" as const, status: "draft" };
}

export async function submitForReview(d: StudioDeps, actor: Actor, kind: ReviewKind, id: string) {
  await editable(d, actor, kind, id);
  if (await d.autoPublish?.()) {
    if (!(await d.store.publish(kind, id, d.now()))) throw new DomainError("STUDIO_NOT_DRAFT");
    await d.audit.record({ actor, action: "studio.publish", target: `${kind}:${id}` });
    return { id, kind, status: "published" };
  }
  if (!(await d.store.submit(kind, id))) throw new DomainError("STUDIO_NOT_DRAFT");
  await d.audit.record({ actor, action: "studio.submit", target: `${kind}:${id}` });
  return { id, kind, status: "in_review" };
}

/** Bulk import: valid rows become drafts, or go live at once with content.auto_publish on; invalid rows are reported by row number (1-based) and skipped. */
export async function importQuestions(d: StudioDeps, actor: Actor, rows: QuestionDraftInput[]) {
  const live = (await d.autoPublish?.()) ?? false;
  const errors: { row: number; problems: string[] }[] = [];
  const ids: string[] = [];
  for (const [i, row] of rows.entries()) {
    const problems = questionProblems(row);
    if (!problems.length && !(await d.topics.topic(row.topicId))) problems.push("Unknown topic.");
    if (problems.length) {
      errors.push({ row: i + 1, problems });
      continue;
    }
    const id = await d.store.createQuestion(row, actor.userId, d.now());
    if (live) await d.store.publish("question", id, d.now());
    ids.push(id);
  }
  await d.audit.record({ actor, action: "studio.import", target: "question:bulk", after: { created: ids.length, skipped: errors.length, published: live } });
  return { created: ids.length, ids, errors };
}
