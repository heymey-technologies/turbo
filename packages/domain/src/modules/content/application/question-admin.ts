/**
 * Question catalogue and bulk actions for Desk (release 2.2). Reviewers and Ops find questions with filters, then verify,
 * reject or move many at once. A bulk run works in chunks of at most 200: the caller sends the same filter again with the
 * `nextAfterId` it got back until `done`. Every chunk is idempotent (an item already in the target state is skipped) and
 * audited with the ids it touched. Nothing here skips the rules of a single decision: a question without a cited source or
 * a marked answer is never verified.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export type BulkQuestionAction = "verify" | "reject" | "retrack";

export interface QuestionFilter {
  examCode?: string | undefined;
  subjectCode?: string | undefined;
  topicId?: string | undefined;
  status?: string | undefined;
  difficulty?: number | undefined;
  language?: string | undefined;
  sourceKind?: string | undefined;
  year?: number | undefined;
  hasImage?: "yes" | "no" | undefined;
  q?: string | undefined;
}

/** The filter as the store understands it: tracks and subjects are already turned into topic ids. */
export interface StoreFilter extends Omit<QuestionFilter, "examCode" | "subjectCode"> {
  topicIds?: string[];
  createdBy?: string;
  /** Leaves out live questions a person has already verified. */
  notVerified?: boolean;
}

export interface AdminRow {
  id: string;
  topicId: string;
  stem: string;
  status: string;
  difficulty: number;
  language: string;
  sourceKind: string | null;
  sourceCitation: string | null;
  year: number | null;
  hasImage: boolean;
  reviewNote: string | null;
  createdAt: Date;
}

export interface BulkCandidate {
  id: string;
  status: string;
  topicId: string;
  hasSource: boolean;
  hasKey: boolean;
  /** A person has already verified the current version. */
  verified: boolean;
}

export interface QuestionAdminStore {
  page(f: StoreFilter, offset: number, limit: number): Promise<{ items: AdminRow[]; total: number }>;
  /** Questions per status for the filter, ignoring its own status. */
  statusCounts(f: StoreFilter): Promise<Record<string, number>>;
  /** Ids in id order after `afterId` whose status is one of `statuses`. */
  idsAfter(f: StoreFilter, statuses: readonly string[], afterId: string | null, limit: number): Promise<string[]>;
  count(f: StoreFilter, statuses: readonly string[]): Promise<number>;
  candidates(ids: string[]): Promise<BulkCandidate[]>;
  /** Applies the action to the ids that are still in an allowed state; returns how many changed. */
  apply(a: {
    action: BulkQuestionAction;
    ids: string[];
    statuses: readonly string[];
    by: string | null;
    at: Date;
    note: string | null;
    targetTopicId: string | null;
  }): Promise<number>;
}

export interface QuestionAdminDeps {
  store: QuestionAdminStore;
  audit: AuditApi;
  syllabus: {
    topicsForExam(examCode: string): Promise<{ id: string; subject: { code: string } }[]>;
    topic(topicId: string): Promise<{ name: string; subject: { name: string }; examCodes: string[] } | null>;
  };
  now: () => Date;
}

/** Statuses each action can start from. Anything else is skipped with a reason. */
export const BULK_FROM: Record<BulkQuestionAction, readonly string[]> = {
  // "published" too: content goes live first and a person marks it checked afterwards (D-2026-12-30-02).
  verify: ["draft", "in_review", "published"],
  reject: ["draft", "in_review", "published"],
  retrack: ["draft", "in_review", "published"],
};

const ALL_STATUSES = ["draft", "in_review", "published", "retired"] as const;

export interface BulkInput {
  action: BulkQuestionAction;
  ids?: string[] | undefined;
  filter?: QuestionFilter | undefined;
  afterId?: string | null | undefined;
  limit: number;
  note?: string | null | undefined;
  targetTopicId?: string | null | undefined;
  dryRun: boolean;
}

export interface BulkOutcome {
  action: string;
  dryRun: boolean;
  matched: number;
  changed: number;
  skipped: { reason: string; count: number }[];
  nextAfterId: string | null;
  done: boolean;
}

async function toStoreFilter(d: QuestionAdminDeps, f: QuestionFilter, ownerOnly: string | null): Promise<StoreFilter | null> {
  const { examCode, subjectCode, ...rest } = f;
  const out: StoreFilter = { ...rest };
  if (ownerOnly) out.createdBy = ownerOnly;
  if (examCode) {
    const topics = await d.syllabus.topicsForExam(examCode);
    const ids = topics.filter((t) => !subjectCode || t.subject.code === subjectCode).map((t) => t.id);
    const narrowed = f.topicId ? ids.filter((id) => id === f.topicId) : ids;
    if (!narrowed.length) return null; // nothing can match: an exam with no topics
    out.topicIds = narrowed;
    delete out.topicId;
  }
  return out;
}

async function labelOf(d: QuestionAdminDeps, cache: Map<string, string | null>, topicId: string) {
  if (cache.has(topicId)) return cache.get(topicId) ?? null;
  const t = await d.syllabus.topic(topicId);
  const label = t ? `${t.examCodes[0] ?? "Exam"} · ${t.subject.name} · ${t.name}` : null;
  cache.set(topicId, label);
  return label;
}

/** The catalogue page. `ownerOnly` limits a content editor to their own questions. */
export async function listQuestions(d: QuestionAdminDeps, f: QuestionFilter, offset: number, limit: number, ownerOnly: string | null) {
  const sf = await toStoreFilter(d, f, ownerOnly);
  if (!sf) return { items: [], total: 0, counts: {} as Record<string, number> };
  const { status: _status, ...withoutStatus } = sf;
  const [page, counts] = await Promise.all([d.store.page(sf, offset, limit), d.store.statusCounts(withoutStatus)]);
  const cache = new Map<string, string | null>();
  const items = [];
  for (const r of page.items) items.push({ ...r, topicLabel: await labelOf(d, cache, r.topicId) });
  return { items, total: page.total, counts };
}


const NOT_FROM: Record<BulkQuestionAction, string> = {
  verify: "Already verified or rejected",
  reject: "Already rejected",
  retrack: "Already rejected",
};

/**
 * One chunk of a bulk run. `ownerOnly` is set for content editors, who may never act on others' questions.
 * Returns what changed and what was skipped and why, so the dialog can say it in numbers.
 */
export async function bulkQuestions(d: QuestionAdminDeps, actor: Actor, input: BulkInput, ownerOnly: string | null): Promise<BulkOutcome> {
  const from = BULK_FROM[input.action];
  const note = input.note?.trim() ?? "";
  if (input.action === "reject" && note.length < 3 && !input.dryRun) throw new DomainError("REVIEW_NOTE_REQUIRED");
  if (input.action === "retrack" && !input.dryRun) {
    if (!input.targetTopicId) throw new DomainError("VALIDATION_FAILED", { field: "targetTopicId" });
    if (!(await d.syllabus.topic(input.targetTopicId))) throw new DomainError("TOPIC_NOT_FOUND");
  }

  let ids: string[];
  let nextAfterId: string | null = null;
  let done = true;
  const skipped = new Map<string, number>();
  const skip = (reason: string, n = 1) => skipped.set(reason, (skipped.get(reason) ?? 0) + n);

  if (input.ids) {
    ids = [...new Set(input.ids)];
  } else {
    const sf = await toStoreFilter(d, input.filter ?? {}, ownerOnly);
    if (!sf) return { action: input.action, dryRun: input.dryRun, matched: 0, changed: 0, skipped: [], nextAfterId: null, done: true };
    if (input.action === "verify") sf.notVerified = true;
    if (input.dryRun) {
      const [eligible, all] = await Promise.all([d.store.count(sf, from), d.store.count({ ...sf, notVerified: false }, ALL_STATUSES)]);
      if (all > eligible) skip(NOT_FROM[input.action], all - eligible);
      return { action: input.action, dryRun: true, matched: eligible, changed: 0, skipped: [...skipped].map(([reason, count]) => ({ reason, count })), nextAfterId: null, done: true };
    }
    ids = await d.store.idsAfter(sf, from, input.afterId ?? null, input.limit);
    done = ids.length < input.limit;
    nextAfterId = done ? null : (ids.at(-1) ?? null);
  }

  const rows = new Map((await d.store.candidates(ids)).map((c) => [c.id, c]));
  const ready: string[] = [];
  for (const id of ids) {
    const c = rows.get(id);
    if (!c) {
      skip("Not found");
      continue;
    }
    if (input.action === "verify" && c.status === "published" && c.verified) {
      skip("Already verified");
      continue;
    }
    if (!from.includes(c.status)) {
      skip(c.status === "retired" ? "Already rejected" : NOT_FROM[input.action]);
      continue;
    }
    if (input.action === "verify" && !c.hasSource) {
      skip("No source cited");
      continue;
    }
    if (input.action === "verify" && !c.hasKey) {
      skip("No marked answer");
      continue;
    }
    if (input.action === "retrack" && c.topicId === input.targetTopicId) {
      skip("Already in that topic");
      continue;
    }
    ready.push(id);
  }

  let changed = 0;
  if (!input.dryRun && ready.length) {
    changed = await d.store.apply({
      action: input.action,
      ids: ready,
      statuses: from,
      by: actor.userId,
      at: d.now(),
      note: note || null,
      targetTopicId: input.targetTopicId ?? null,
    });
    if (changed < ready.length) skip("Changed by someone else meanwhile", ready.length - changed);
    await d.audit.record({
      actor,
      action: `content.bulk_${input.action}`,
      target: "question:bulk",
      after: { changed, ids: ready.slice(0, 200), note: note || undefined, targetTopicId: input.targetTopicId ?? undefined },
    });
  }
  return {
    action: input.action,
    dryRun: input.dryRun,
    matched: input.dryRun ? ready.length : ids.length,
    changed,
    skipped: [...skipped].map(([reason, count]) => ({ reason, count })),
    nextAfterId,
    done,
  };
}

