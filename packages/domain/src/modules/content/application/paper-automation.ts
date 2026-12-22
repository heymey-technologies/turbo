/**
 * Automatic publishing of official-paper questions (D-2026-12-02-02), behind the setting papers.auto_publish
 * (0 = off, the default until the founder switches it on).
 *
 * - An auto-checked draft (official key answer, clean text, see services/papers/app/autocheck.py) is published without
 *   a click. A draft with no official answer is never published: answers are never invented.
 * - Learners see it labelled "Auto-checked from the official paper" until staff verify it in bulk.
 * - Two different learners reporting an unverified auto-published question take it down at once; it goes back to the
 *   manual queue.
 * - Every automatic action is written to the Automation log, and each one can be undone from Desk.
 */
import type { Actor } from "../../../shared/ports.js";
import type { SettingsPort } from "../../../shared/settings.js";
import type { ContentOpsStore } from "./content-ops.js";

export type AutomationKind =
  | "question_published" | "question_taken_down" | "alert_published" | "topic_tagged" | "paper_published"
  | "bulk_topics_published" | "bulk_lessons_published" | "bulk_questions_published" | "bulk_papers_approved";

export interface LogRow {
  id: number;
  kind: AutomationKind;
  ref: string;
  examCode: string | null;
  summary: string;
  payload: Record<string, unknown>;
  createdAt: Date;
  undoneAt: Date | null;
}

export interface BulkFilter {
  examCode?: string | undefined;
  year?: number | undefined;
  sourceUrl?: string | undefined;
}

export interface AutomationStore {
  /** Pending drafts marked auto_checked that carry an official key answer and were never taken down. */
  publishableAutoChecked(limit: number): Promise<string[]>;
  /** Approve the draft as the automation (no reviewer), publish its learner question when it has a topic, mark it auto-published. */
  publish(draftId: string, at: Date): Promise<{ examCode: string; questionId: string | null } | null>;
  autoDraftOfQuestion(questionId: string): Promise<{ draftId: string; verified: boolean; takenDown: boolean } | null>;
  /** Distinct learners with an open report on the question. */
  reporters(questionId: string): Promise<number>;
  /** Back to pending and the manual queue; its learner question is hidden. Null when it was not published. */
  takeDown(draftId: string, reason: string, at: Date): Promise<{ examCode: string; questionId: string | null } | null>;
  /** Undo of a take-down. */
  republish(draftId: string, at: Date): Promise<boolean>;
  /** Auto-published drafts that are live now. */
  matching(f: BulkFilter & { onlyUnverified: boolean }, limit: number): Promise<string[]>;
  verify(draftIds: string[], by: string | null, at: Date): Promise<number>;
  log(e: Omit<LogRow, "id" | "createdAt" | "undoneAt">): Promise<void>;
  listLog(f: { kind?: AutomationKind | undefined; undone?: boolean | undefined; limit: number; offset: number }): Promise<{ items: LogRow[]; total: number }>;
  logRows(ids: number[]): Promise<LogRow[]>;
  markUndone(id: number, by: string | null, at: Date): Promise<void>;
  clearTopic(draftId: string): Promise<boolean>;
  /** Hidden official question-paper files that pass the readiness check (official source, stored copy, year, title). */
  publishablePapers(limit: number): Promise<{ id: string; examCode: string; title: string }[]>;
  /** hidden -> published (or back). False when it was already in that state. */
  setPaperStatus(paperId: string, status: "hidden" | "published"): Promise<boolean>;
  /** Hide an alert the automation published and put its exam change back to pending. */
  undoAlert(ref: string): Promise<boolean>;
}

export interface AutomationDeps {
  store: AutomationStore;
  settings: SettingsPort;
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
  now: () => Date;
  /** R30: undo of Desk bulk publishing (topics, lessons, questions). */
  ops?: Pick<ContentOpsStore, "revert">;
}

export const AUTO_PUBLISH_SETTING = "papers.auto_publish";
export const TAKEDOWN_REPORTS = 2;
const MAX_BULK = 2000;

export async function autoPublish(d: AutomationDeps, q: { limit: number }) {
  if ((await d.settings.int(AUTO_PUBLISH_SETTING, 0)) !== 1) return { enabled: false, published: 0 };
  let published = 0;
  for (const id of await d.store.publishableAutoChecked(q.limit)) {
    const at = d.now();
    const res = await d.store.publish(id, at);
    if (!res) continue;
    published += 1;
    await d.store.log({
      kind: "question_published", ref: id, examCode: res.examCode,
      summary: `Published an auto-checked question from an official ${res.examCode} paper.`, payload: { questionId: res.questionId },
    });
  }
  // The official PDFs themselves (Question papers list, and the read-only Mains paper sets) go live the same way.
  for (const p of await d.store.publishablePapers(q.limit)) {
    if (!(await d.store.setPaperStatus(p.id, "published"))) continue;
    await d.store.log({ kind: "paper_published", ref: p.id, examCode: p.examCode, summary: `Published the official paper "${p.title}".`.slice(0, 300), payload: {} });
  }
  return { enabled: true, published };
}

/** Called after every learner report. True when the report took the question down. */
export async function onQuestionReported(d: AutomationDeps, questionId: string): Promise<boolean> {
  const draft = await d.store.autoDraftOfQuestion(questionId);
  if (!draft || draft.verified || draft.takenDown) return false;
  if ((await d.store.reporters(questionId)) < TAKEDOWN_REPORTS) return false;
  const res = await d.store.takeDown(draft.draftId, "learner_reports", d.now());
  if (!res) return false;
  await d.store.log({
    kind: "question_taken_down", ref: draft.draftId, examCode: res.examCode,
    summary: `Taken down after ${TAKEDOWN_REPORTS} learner reports; back in the manual queue.`, payload: { questionId },
  });
  return true;
}

export async function bulkVerify(d: AutomationDeps, actor: Actor, f: BulkFilter) {
  const ids = await d.store.matching({ ...f, onlyUnverified: true }, MAX_BULK);
  const count = await d.store.verify(ids, actor.userId, d.now());
  await d.audit.record({ actor, action: "paper_question.bulk_verified", target: "paper_questions:auto", after: { ...f, count } });
  return { count };
}

export async function bulkUnpublish(d: AutomationDeps, actor: Actor, f: BulkFilter) {
  const ids = await d.store.matching({ ...f, onlyUnverified: false }, MAX_BULK);
  let count = 0;
  for (const id of ids) if (await d.store.takeDown(id, "staff_unpublished", d.now())) count += 1;
  await d.audit.record({ actor, action: "paper_question.bulk_unpublished", target: "paper_questions:auto", after: { ...f, count } });
  return { count };
}

export async function listAutomation(d: AutomationDeps, q: { kind?: AutomationKind | undefined; undone?: boolean | undefined; limit: number; offset: number }) {
  const page = await d.store.listLog(q);
  return {
    items: page.items.map((r) => ({ ...r, createdAt: r.createdAt.toISOString(), undoneAt: r.undoneAt ? r.undoneAt.toISOString() : null })),
    total: page.total,
  };
}

function idsOf(payload: Record<string, unknown>): string[] {
  return Array.isArray(payload.ids) ? payload.ids.filter((x): x is string => typeof x === "string") : [];
}

async function revertBulk(d: AutomationDeps, kind: "topics" | "lessons" | "questions", payload: Record<string, unknown>): Promise<boolean> {
  if (!d.ops) return false;
  return (await d.ops.revert(kind, idsOf(payload))) > 0;
}

/** Undo of a bulk approval: each approved draft goes back to pending (its learner question is hidden). Drafts already moved are skipped. */
async function takeDownAll(d: AutomationDeps, ids: string[], at: Date): Promise<number> {
  let n = 0;
  for (const id of ids) if (await d.store.takeDown(id, "bulk_approval_undone", at)) n += 1;
  return n;
}

/** Undo each listed action once. An action already undone, or unknown, is skipped. */
export async function undoAutomation(d: AutomationDeps, actor: Actor, ids: number[]) {
  const rows = await d.store.logRows([...new Set(ids)]);
  let undone = 0;
  for (const r of rows) {
    if (r.undoneAt) continue;
    const at = d.now();
    const ok =
      r.kind === "bulk_topics_published" ? await revertBulk(d, "topics", r.payload)
      : r.kind === "bulk_lessons_published" ? await revertBulk(d, "lessons", r.payload)
      : r.kind === "bulk_questions_published" ? await revertBulk(d, "questions", r.payload)
      : r.kind === "bulk_papers_approved" ? (await takeDownAll(d, idsOf(r.payload), at)) > 0
      : r.kind === "question_published" ? (await d.store.takeDown(r.ref, "automation_undone", at)) !== null
      : r.kind === "question_taken_down" ? await d.store.republish(r.ref, at)
      : r.kind === "topic_tagged" ? await d.store.clearTopic(r.ref)
      : r.kind === "paper_published" ? await d.store.setPaperStatus(r.ref, "hidden")
      : await d.store.undoAlert(r.ref);
    if (!ok) continue;
    await d.store.markUndone(r.id, actor.userId, at);
    undone += 1;
  }
  const skipped = new Set(ids).size - undone;
  await d.audit.record({ actor, action: "automation.undone", target: "automation_log", after: { ids, undone } });
  return { undone, skipped };
}
