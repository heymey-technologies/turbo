/**
 * Ops Desk (BOLT-0130): Exam Alerts written by Ops, published only after a second person approves (the author never
 * approves their own), the list of sent alerts, and the Ops home counts with the official pages the watcher follows.
 * Every alert must link to an official page. Publishing emits exams.notification_published for the fan-out.
 */
import type { AuditApi } from "../../audit/index.js";
import type { Clock } from "../../../shared/clock.js";
import { DomainError, type Actor, type EventPublisher } from "../../../shared/index.js";

export const ALERT_KINDS = ["notification", "date_change", "admit_card", "result", "answer_key", "other"] as const;
export type AlertKind = (typeof ALERT_KINDS)[number];

/** Official domains an alert may link to (CLAUDE.md §6). */
export const OFFICIAL_HOSTS = ["tnpsc.gov.in", "www.tnpsc.gov.in", "tn.gov.in", "www.tn.gov.in", "tngazette.tn.gov.in", "pib.gov.in"];

export interface DraftRow {
  id: string;
  examCode: string;
  kind: string;
  title: string;
  summary: string;
  officialUrl: string;
  status: string;
  createdBy: string;
  createdAt: Date;
  decidedBy: string | null;
  decidedAt: Date | null;
  alertId: string | null;
}

export interface SentAlertRow {
  id: string;
  examCode: string;
  kind: string;
  title: string;
  summary: string;
  officialUrl: string;
  publishedAt: Date;
  fromWatcher: boolean;
}

export interface OpsDeskStore {
  examIdByCode(code: string): Promise<string | null>;
  createDraft(d: Omit<DraftRow, "id" | "status" | "decidedBy" | "decidedAt" | "alertId">): Promise<DraftRow>;
  draft(id: string): Promise<DraftRow | null>;
  drafts(status: string, limit: number): Promise<DraftRow[]>;
  /** One transaction: guard status=waiting, create the ExamAlert, mark the draft published. Null if not waiting. */
  publishDraft(id: string, examId: string, approverId: string, at: Date): Promise<{ alertId: string } | null>;
  discardDraft(id: string, by: string, at: Date): Promise<boolean>;
  sent(limit: number, before: Date | null): Promise<SentAlertRow[]>;
  counts(weekStart: Date): Promise<{ pendingChanges: number; draftsWaiting: number; sentThisWeek: number }>;
  sources(): Promise<{ url: string; lastChangeAt: Date; changes: number; pending: number }[]>;
}

export interface OpsDeskDeps {
  store: OpsDeskStore;
  audit: AuditApi;
  clock: Clock;
  events: EventPublisher;
}

export function isOfficialUrl(url: string): boolean {
  try {
    const u = new URL(url);
    return u.protocol === "https:" && OFFICIAL_HOSTS.includes(u.hostname.toLowerCase());
  } catch {
    return false;
  }
}

export async function createDraft(
  d: OpsDeskDeps,
  actor: Actor,
  input: { examCode: string; kind: AlertKind; title: string; summary: string; officialUrl: string },
) {
  const title = input.title.trim();
  const summary = input.summary.trim();
  if (title.length < 5 || summary.length < 10) throw new DomainError("VALIDATION_FAILED", { field: "title/summary" });
  if (!isOfficialUrl(input.officialUrl)) throw new DomainError("ALERT_SOURCE_NOT_OFFICIAL");
  if (!(await d.store.examIdByCode(input.examCode))) throw new DomainError("EXAM_NOT_FOUND");
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  const draft = await d.store.createDraft({ ...input, title, summary, createdBy: actor.userId, createdAt: d.clock.now() });
  await d.audit.record({ actor, action: "exam_alert.draft", target: `exam_alert_draft:${draft.id}` });
  return draft;
}

export function listDrafts(d: OpsDeskDeps, status: string) {
  return d.store.drafts(status, 50);
}

/** The second person publishes. The author cannot. */
export async function approveDraft(d: OpsDeskDeps, actor: Actor, id: string) {
  const draft = await d.store.draft(id);
  if (!draft) throw new DomainError("NOT_FOUND");
  if (draft.status !== "waiting") throw new DomainError("EXAM_CHANGE_ALREADY_REVIEWED");
  if (!actor.userId || draft.createdBy === actor.userId) throw new DomainError("SAME_PERSON_APPROVAL");
  const examId = await d.store.examIdByCode(draft.examCode);
  if (!examId) throw new DomainError("EXAM_NOT_FOUND");
  const at = d.clock.now();
  const res = await d.store.publishDraft(id, examId, actor.userId, at);
  if (!res) throw new DomainError("EXAM_CHANGE_ALREADY_REVIEWED");
  await d.audit.record({ actor, action: "exam_alert.publish", target: `exam_alert:${res.alertId}`, after: { draftId: id } });
  await d.events.publish({ type: "exams.notification_published", occurredAt: at, payload: { alertId: res.alertId, examCode: draft.examCode } });
  return { id, status: "published", alertId: res.alertId };
}

export async function discardDraft(d: OpsDeskDeps, actor: Actor, id: string) {
  if (!actor.userId || !(await d.store.discardDraft(id, actor.userId, d.clock.now()))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: "exam_alert.discard", target: `exam_alert_draft:${id}` });
  return { id, status: "discarded" };
}

export function sentAlerts(d: OpsDeskDeps, before: Date | null) {
  return d.store.sent(50, before);
}

export async function opsSummary(d: OpsDeskDeps) {
  const weekStart = new Date(d.clock.now().getTime() - 7 * 24 * 3600 * 1000);
  const [counts, sources] = await Promise.all([d.store.counts(weekStart), d.store.sources()]);
  return { ...counts, sources };
}
