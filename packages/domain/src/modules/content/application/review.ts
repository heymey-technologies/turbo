/**
 * Review Desk (BOLT-0126): reviewers check questions and lessons against their sources before anything reaches
 * aspirants (CLAUDE.md §6). Only a reviewer's "verify" publishes; "needs changes" sends the item back to draft with a
 * note; "reject" retires it. Every decision is audited. Reports from aspirants ("Report a mistake") are triaged here.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export type ReviewKind = "question" | "lesson";
export type ReviewDecision = "verify" | "needs_changes" | "reject";
export type ReportStatus = "received" | "triaged" | "fixed" | "rejected";

/** Statuses a reviewer can act on. */
export const REVIEWABLE = ["draft", "in_review"] as const;

export interface ReviewSummary {
  questionsWaiting: number;
  lessonsWaiting: number;
  verifiedThisWeek: number;
  rejectedTotal: number;
  reportsOpen: number;
}

export interface ReviewQueueFilter {
  kind?: ReviewKind;
  status?: (typeof REVIEWABLE)[number];
  q?: string;
  offset: number;
  limit: number;
}

export interface ReviewQueueRow {
  id: string;
  kind: ReviewKind;
  preview: string;
  topicId: string;
  sourceKind: string | null;
  status: string;
  createdAt: Date;
}

export interface QuestionForReview {
  id: string;
  topicId: string;
  status: string;
  difficulty: number;
  language: string;
  pyq: { examCode: string | null; paperCode: string | null; year: number | null; number: number | null };
  version: number;
  stem: string;
  imageUrl: string | null;
  imageAlt: string | null;
  options: { id: string; text: string; imageUrl: string | null; imageAlt: string | null }[];
  correctOptionIds: string[];
  explanationMarkdown: string;
  source: { citation: string; url: string | null; kind: string; answerKeySource: string | null } | null;
  createdAt: Date;
}

export interface LessonForReview {
  id: string;
  topicId: string;
  status: string;
  version: number;
  title: string;
  bodyMarkdown: string;
  readingMinutes: number;
  sourceCitation: string;
  sourceUrl: string | null;
  createdAt: Date;
}

export interface ReportRow {
  id: string;
  questionId: string;
  questionVersion: number;
  reason: string;
  note: string | null;
  status: string;
  createdAt: Date;
  stem: string | null;
}

export interface ReviewStore {
  summary(since: Date): Promise<ReviewSummary>;
  queue(filter: ReviewQueueFilter): Promise<{ items: ReviewQueueRow[]; total: number }>;
  question(id: string): Promise<QuestionForReview | null>;
  lesson(id: string): Promise<LessonForReview | null>;
  /** Applies the decision if the item is still reviewable. False if it was already decided. */
  decide(kind: ReviewKind, id: string, decision: ReviewDecision, reviewerId: string | null, at: Date, note: string | null): Promise<boolean>;
  reports(status: ReportStatus | null, offset: number, limit: number): Promise<{ items: ReportRow[]; total: number }>;
  setReportStatus(id: string, status: ReportStatus): Promise<boolean>;
}

export interface TopicLabel {
  topic(topicId: string): Promise<{ name: string; subject: { name: string }; examCodes: string[] } | null>;
}

export interface ReviewDeps {
  store: ReviewStore;
  audit: AuditApi;
  topics: TopicLabel;
  now: () => Date;
}

/** "Group 4 · History" style label for a topic, or null. */
async function labelOf(topics: TopicLabel, cache: Map<string, string | null>, topicId: string) {
  if (cache.has(topicId)) return cache.get(topicId) ?? null;
  const t = await topics.topic(topicId);
  const label = t ? `${examName(t.examCodes[0])} · ${t.subject.name}` : null;
  cache.set(topicId, label);
  return label;
}

export function examName(code: string | undefined): string {
  switch (code) {
    case "tnpsc-group-4":
      return "Group 4";
    case "tnpsc-group-2":
      return "Group 2";
    case "tnpsc-group-2a":
      return "Group 2A";
    case "tnpsc-group-1":
      return "Group 1";
    default:
      return code ?? "Exam";
  }
}

export function reviewSummary(d: ReviewDeps) {
  const since = new Date(d.now().getTime() - 7 * 24 * 3600 * 1000);
  return d.store.summary(since);
}

export async function reviewQueue(d: ReviewDeps, filter: ReviewQueueFilter) {
  const page = await d.store.queue(filter);
  const cache = new Map<string, string | null>();
  const items = [];
  for (const r of page.items) items.push({ ...r, topicLabel: await labelOf(d.topics, cache, r.topicId) });
  return { items, total: page.total };
}

export async function questionForReview(d: ReviewDeps, id: string) {
  const q = await d.store.question(id);
  if (!q) throw new DomainError("QUESTION_NOT_FOUND");
  return { ...q, topicLabel: await labelOf(d.topics, new Map(), q.topicId) };
}

export async function lessonForReview(d: ReviewDeps, id: string) {
  const l = await d.store.lesson(id);
  if (!l) throw new DomainError("LESSON_NOT_FOUND");
  return { ...l, topicLabel: await labelOf(d.topics, new Map(), l.topicId) };
}

/**
 * A reviewer's decision. "needs_changes" and "reject" need a note so the creator knows why. A question can only be
 * verified when it has a source and a marked answer (nothing unsourced reaches users).
 */
export async function decide(
  d: ReviewDeps,
  actor: Actor,
  input: { kind: ReviewKind; id: string; decision: ReviewDecision; note?: string | null },
) {
  const note = input.note?.trim() ?? "";
  if (input.decision !== "verify" && note.length < 3) throw new DomainError("REVIEW_NOTE_REQUIRED");
  if (input.kind === "question") {
    const q = await d.store.question(input.id);
    if (!q) throw new DomainError("QUESTION_NOT_FOUND");
    if (input.decision === "verify" && (!q.source || q.correctOptionIds.length === 0)) {
      throw new DomainError("REVIEW_SOURCE_MISSING");
    }
  } else {
    const l = await d.store.lesson(input.id);
    if (!l) throw new DomainError("LESSON_NOT_FOUND");
    if (input.decision === "verify" && !l.sourceCitation.trim()) throw new DomainError("REVIEW_SOURCE_MISSING");
  }
  const changed = await d.store.decide(input.kind, input.id, input.decision, actor.userId, d.now(), note || null);
  if (!changed) throw new DomainError("ALREADY_REVIEWED");
  await d.audit.record({
    actor,
    action: `review.${input.decision}`,
    target: `${input.kind}:${input.id}`,
    after: note ? { note } : undefined,
  });
  return { id: input.id, kind: input.kind, status: statusAfter(input.kind, input.decision) };
}

export function statusAfter(kind: ReviewKind, decision: ReviewDecision): string {
  if (decision === "verify") return "published";
  if (decision === "needs_changes") return "draft";
  return kind === "question" ? "retired" : "superseded";
}

export function listReports(d: ReviewDeps, status: ReportStatus | null, offset: number, limit: number) {
  return d.store.reports(status, offset, limit);
}

export async function setReportStatus(d: ReviewDeps, actor: Actor, id: string, status: ReportStatus) {
  const ok = await d.store.setReportStatus(id, status);
  if (!ok) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: "review.report_status", target: `question_report:${id}`, after: { status } });
  return { id, status };
}
