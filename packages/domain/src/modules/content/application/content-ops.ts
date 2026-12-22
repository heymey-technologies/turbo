/**
 * Ops: Content coverage and bulk publishing by exam (R30).
 *
 * Coverage answers "which exam is furthest from being usable": topics, lessons, questions, official paper drafts. Bulk publishing
 * moves waiting content live in chunks:
 *  - topics: official-syllabus topics held for review (retired, code `rNN-...`) come back on the Study Map. OPS or ADMIN.
 *  - lessons, questions: items waiting in review go live WITHOUT a line-by-line fact check. ADMIN only (the founder decision of
 *    scripts 029 to 032, now available per exam). `reviewedBy` stays empty, so a question keeps its learner label
 *    "Practice set, not official" and every item can be reported through "Report a mistake".
 * Each chunk is server-validated, audited, idempotent (only items still waiting change) and logged in the Automation log with
 * the changed ids, so it can be undone there.
 */
import type { Actor } from "../../../shared/ports.js";
import { DomainError } from "../../../shared/index.js";

export type BulkKind = "topics" | "lessons" | "questions";

export interface RawCoverage {
  examCode: string;
  name: string;
  topics: number;
  topicsHeld: number;
  topicsWithLessons: number;
  lessonsInReview: number;
  topicsWithQuestions: number;
  questionsInReview: number;
  questionsPublished: number;
  papersPending: number;
  papersAutoChecked: number;
  papersApproved: number;
  pyqPublished: number;
}

export interface CoverageRow extends RawCoverage {
  gapPercent: number;
}

export interface ContentOpsStore {
  coverage(): Promise<RawCoverage[]>;
  examName(examCode: string): Promise<string | null>;
  /** Ids still waiting for this exam, at most `limit`, and the total waiting. */
  waiting(kind: BulkKind, examCode: string, limit: number): Promise<{ ids: string[]; total: number }>;
  /** Move the ids live. Only ids still waiting change; returns the ids that changed. Marks them with `marker` where the table has a note. */
  publish(kind: BulkKind, ids: string[], marker: string, at: Date): Promise<string[]>;
  /** Put the ids back to where they were before publishing. Returns how many changed. */
  revert(kind: BulkKind, ids: string[]): Promise<number>;
  log(e: { kind: string; ref: string; examCode: string | null; summary: string; payload: Record<string, unknown> }): Promise<number>;
}

export interface ContentOpsDeps {
  store: ContentOpsStore;
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
  now: () => Date;
  newId: () => string;
}

/** How far an exam is from having a lesson and three questions on every topic. No topics at all counts as 100. */
export function gapPercent(r: Pick<RawCoverage, "topics" | "topicsWithLessons" | "topicsWithQuestions">): number {
  if (r.topics <= 0) return 100;
  const lessons = Math.min(1, r.topicsWithLessons / r.topics);
  const questions = Math.min(1, r.topicsWithQuestions / r.topics);
  return Math.round(100 * (1 - (lessons + questions) / 2));
}

export async function coverage(d: ContentOpsDeps) {
  const rows = (await d.store.coverage()).map((r): CoverageRow => ({ ...r, gapPercent: gapPercent(r) }));
  // Largest gap first; ties go to the exam with more waiting work, then by name so the order is stable.
  rows.sort((a, b) => b.gapPercent - a.gapPercent || (b.papersPending + b.lessonsInReview + b.questionsInReview) - (a.papersPending + a.lessonsInReview + a.questionsInReview) || a.name.localeCompare(b.name));
  return { items: rows, generatedAt: d.now().toISOString() };
}

const KIND_ROLES: Record<BulkKind, readonly string[]> = { topics: ["OPS", "ADMIN"], lessons: ["ADMIN"], questions: ["ADMIN"] };
const LOG_KIND: Record<BulkKind, string> = { topics: "bulk_topics_published", lessons: "bulk_lessons_published", questions: "bulk_questions_published" };
const NOUN: Record<BulkKind, string> = { topics: "syllabus topics", lessons: "lessons", questions: "practice questions" };

export function mayPublish(kind: BulkKind, roles: readonly string[]): boolean {
  return KIND_ROLES[kind].some((r) => roles.includes(r));
}

export async function publishByExam(
  d: ContentOpsDeps,
  actor: Actor,
  roles: readonly string[],
  b: { kind: BulkKind; examCode: string; limit: number; dryRun: boolean; confirmReviewed: boolean },
) {
  if (!mayPublish(b.kind, roles)) throw new DomainError("FORBIDDEN");
  const examName = await d.store.examName(b.examCode);
  if (!examName) throw new DomainError("EXAM_NOT_FOUND");
  const { ids, total } = await d.store.waiting(b.kind, b.examCode, b.limit);
  const note = noteFor(b.kind, examName);
  if (b.dryRun) return { kind: b.kind, examCode: b.examCode, dryRun: true, matched: total, changed: 0, remaining: total, logId: null as number | null, note };
  if (!b.confirmReviewed) throw new DomainError("VALIDATION_FAILED", { reason: "confirm that you checked this content against its official source before publishing it" });
  if (ids.length === 0) return { kind: b.kind, examCode: b.examCode, dryRun: false, matched: total, changed: 0, remaining: total, logId: null as number | null, note };
  const at = d.now();
  const batchId = d.newId();
  const changed = await d.store.publish(b.kind, ids, `bulk-desk-${batchId.slice(0, 8)}`, at);
  let logId: number | null = null;
  if (changed.length > 0) {
    logId = await d.store.log({
      kind: LOG_KIND[b.kind], ref: batchId, examCode: b.examCode,
      summary: `Published ${changed.length} ${NOUN[b.kind]} for ${examName} from Desk.`.slice(0, 300),
      payload: { kind: b.kind, ids: changed },
    });
  }
  await d.audit.record({ actor, action: `content.bulk_published.${b.kind}`, target: `exam:${b.examCode}`, after: { count: changed.length, batchId, logId } });
  return { kind: b.kind, examCode: b.examCode, dryRun: false, matched: total, changed: changed.length, remaining: Math.max(0, total - changed.length), logId, note };
}

function noteFor(kind: BulkKind, examName: string): string {
  if (kind === "topics") return `Official-syllabus topics for ${examName} appear on the Study Map. They were read from the exam body's own syllabus; check each paper against its source link.`;
  if (kind === "lessons") return `Lessons for ${examName} go live without a line-by-line fact check. Learners can report a mistake on any lesson.`;
  return `Questions for ${examName} go live with the label "Practice set, not official" until a reviewer verifies each one.`;
}
