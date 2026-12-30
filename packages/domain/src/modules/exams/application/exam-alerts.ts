import { createHash } from "node:crypto";
import type { ApproveExamChangeBody, SiteChangeWebhookBody, z } from "@heymey/contracts";
import type { Prisma } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { Clock } from "../../../shared/clock.js";
import type { EventPublisher } from "../../../shared/ports.js";
import {
  assertPending,
  toExamAlertDto,
  toExamChangeDto,
  type ExamAlertDto,
  type ExamAlertKind,
  type ExamAlertRecord,
  type ExamChangeDto,
  type ExamChangeRecord,
  type ExamChangeStatus,
} from "../domain/exam-alerts.js";

/**
 * SEC-P2-M1: runs INSIDE the approve/reject transaction (the composition root writes the Desk audit row here).
 * If it throws, the review is rolled back: nothing approved, no alert, no events/pushes.
 */
export type ReviewTxHook = (tx: Prisma.TransactionClient, outcome: { alertId: string | null }) => Promise<void>;

/** Port: ExamWatchChange + ExamAlert storage (exams owns both tables). */
export interface ExamAlertsRepository {
  /** Insert-if-absent on (watchUuid, changeId). */
  insertChange(input: { watchUuid: string; changeId: string; watchUrl: string; title: string | null; diffSummary: string | null; at: Date }): Promise<"created" | "duplicate">;
  listChanges(status: ExamChangeStatus, cursor: string | undefined, limit: number): Promise<ExamChangeRecord[]>;
  findChange(id: string): Promise<ExamChangeRecord | null>;
  /** The change stored under (watchUuid, changeId). */
  findChangeByKey?(watchUuid: string, changeId: string): Promise<{ id: string; status: string } | null>;
  /** Published exam id by code, or null. */
  examIdByCode(code: string): Promise<string | null>;
  /**
   * ONE transaction: guard status=pending, create the ExamAlert, mark approved, optionally set a stage date on the
   * exam's open attempt cycle. Returns null when the change was no longer pending.
   */
  approve(input: {
    changeId: string;
    reviewerId: string;
    at: Date;
    alert: { examId: string; examCode: string; kind: ExamAlertKind; title: string; summary: string; officialUrl: string };
    stageDate?: { stageCode: string; date: string };
  }, inTx?: ReviewTxHook): Promise<{ change: ExamChangeRecord; alert: ExamAlertRecord; cycleId: string | null } | null>;
  reject(input: { changeId: string; reviewerId: string; at: Date; note: string }, inTx?: ReviewTxHook): Promise<ExamChangeRecord | null>;
  alertsForUser(userId: string, cursor: string | undefined, limit: number): Promise<ExamAlertRecord[]>;
  followersOf(examCode: string): Promise<string[]>;
  /** Alerts published at or after `since`, oldest first (fan-out job). */
  alertsSince(since: Date, limit: number): Promise<{ id: string; examCode: string }[]>;
}

export interface ExamAlertsDeps {
  repo: ExamAlertsRepository;
  clock: Clock;
  events: EventPublisher;
  /** Constant-time shared-secret check. Never logs the value. */
  verifySecret: (provided: string | undefined) => boolean;
  /**
   * D-2026-12-02-02: notices read from an official page with an exam and dates are published as alerts without a
   * click when `enabled()` (setting exam_alerts.auto_publish) is true. `log` records the alert in the Automation log.
   */
  auto?: { enabled(): Promise<boolean>; log(alertId: string, examCode: string, title: string): Promise<void> } | undefined;
}

/** The reviewer recorded on alerts the automation publishes (no person; Desk shows it as "Automation"). */
export const AUTOMATION_ACTOR_ID = "00000000-0000-7000-8000-00000000a070";

export interface Page<T> {
  items: T[];
  nextCursor: string | null;
}

function page<T extends { id: string }, D>(rows: T[], limit: number, map: (r: T) => D): Page<D> {
  const items = rows.slice(0, limit);
  return { items: items.map(map), nextCursor: rows.length > limit ? (items[items.length - 1]?.id ?? null) : null };
}

/** Invariants 4-6: secret first (nothing stored on 401), replay -> 409, never sends anything. */
export async function receiveSiteChange(d: ExamAlertsDeps, secret: string | undefined, parse: () => z.infer<typeof SiteChangeWebhookBody>) {
  if (!d.verifySecret(secret)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
  const body = parse();
  const res = await d.repo.insertChange({
    watchUuid: body.watchUuid,
    changeId: body.changeId,
    watchUrl: body.watchUrl,
    title: body.title ?? null,
    diffSummary: body.diffSummary ?? null,
    at: d.clock.now(),
  });
  if (res === "duplicate") throw new DomainError("WEBHOOK_REPLAYED");
  return { received: true };
}

export async function listChanges(d: ExamAlertsDeps, q: { status: ExamChangeStatus; cursor?: string | undefined; limit: number }): Promise<Page<ExamChangeDto>> {
  return page(await d.repo.listChanges(q.status, q.cursor, q.limit + 1), q.limit, toExamChangeDto);
}

/** Invariants 7, 8: single use; exactly one alert; events after commit. Role check + audit are in the API. */
export async function approveChange(d: ExamAlertsDeps, reviewerId: string, changeId: string, body: z.infer<typeof ApproveExamChangeBody>, inTx?: ReviewTxHook): Promise<ExamChangeDto> {
  const change = await d.repo.findChange(changeId);
  if (!change) throw new DomainError("NOT_FOUND");
  assertPending(change);
  const examId = await d.repo.examIdByCode(body.examCode);
  if (!examId) throw new DomainError("EXAM_NOT_FOUND");
  const at = d.clock.now();
  const res = await d.repo.approve({
    changeId,
    reviewerId,
    at,
    alert: { examId, examCode: body.examCode, kind: body.kind, title: body.title, summary: body.summary, officialUrl: body.officialUrl },
    ...(body.newStageDate ? { stageDate: body.newStageDate } : {}),
  }, inTx);
  if (!res) throw new DomainError("EXAM_CHANGE_ALREADY_REVIEWED");
  await d.events.publish({ type: "exams.notification_published", occurredAt: at, payload: { alertId: res.alert.id, examCode: body.examCode } });
  if (body.newStageDate && res.cycleId) {
    await d.events.publish({
      type: "exams.date_changed",
      occurredAt: at,
      payload: { examCode: body.examCode, cycleId: res.cycleId, stageCode: body.newStageDate.stageCode, date: body.newStageDate.date },
    });
  }
  return toExamChangeDto(res.change);
}

/** Invariant 10: reject never publishes. */
export async function rejectChange(d: ExamAlertsDeps, reviewerId: string, changeId: string, reason: string, inTx?: ReviewTxHook): Promise<ExamChangeDto> {
  const change = await d.repo.findChange(changeId);
  if (!change) throw new DomainError("NOT_FOUND");
  assertPending(change);
  const res = await d.repo.reject({ changeId, reviewerId, at: d.clock.now(), note: reason }, inTx);
  if (!res) throw new DomainError("EXAM_CHANGE_ALREADY_REVIEWED");
  return toExamChangeDto(res);
}

export async function myExamAlerts(d: ExamAlertsDeps, userId: string, q: { cursor?: string | undefined; limit: number }): Promise<Page<ExamAlertDto>> {
  return page(await d.repo.alertsForUser(userId, q.cursor, q.limit + 1), q.limit, toExamAlertDto);
}

/** Official exam-body hosts a notice may come from (same list as services/papers SOURCES). */
export const NOTICE_HOSTS = [
  "tnpsc.gov.in", "www.tnpsc.gov.in", "apply.tnpscexams.in", "ssc.gov.in", "www.ssc.gov.in", "ibps.in", "www.ibps.in",
  "ctet.nic.in", "ugcnet.nta.ac.in", "cuet.nta.nic.in", "icai.org", "www.icai.org",
  "trb.tn.gov.in", "www.trb.tn.gov.in",
];

/** Fixed watch id so every notice from the papers service shares one source in the Desk queue. */
export const PAPERS_NOTICE_WATCH = "0199f5a0-0c1e-7000-8000-0000000000a1";

const hostOk = (url: string): boolean => {
  try {
    return NOTICE_HOSTS.includes(new URL(url).hostname.toLowerCase());
  } catch {
    return false;
  }
};

export interface NoticeInput {
  kind: "notification" | "exam_date" | "syllabus";
  examCode: string | null;
  title: string;
  sourcePage: string;
  pdfUrl: string | null;
  dates: string[];
}

/**
 * The papers service found official notices. Each becomes a PENDING Exam change for Desk to approve or reject, the same
 * queue as the page watcher. Nothing is shown to learners until a person approves (CLAUDE.md section 6). The secret is checked by the caller.
 */
export async function ingestNotices(d: ExamAlertsDeps, items: NoticeInput[]) {
  let created = 0;
  let duplicates = 0;
  let published = 0;
  const refused: string[] = [];
  const auto = d.auto && (await d.auto.enabled()) ? d.auto : null;
  for (const n of items) {
    const link = n.pdfUrl ?? n.sourcePage;
    if (!hostOk(n.sourcePage) || (n.pdfUrl !== null && !hostOk(n.pdfUrl))) {
      refused.push(link);
      continue;
    }
    const summary = [
      `Found by the papers service on the official site. Type: ${n.kind}.`,
      n.examCode ? `Exam guessed: ${n.examCode}.` : "Exam not recognised: pick it when you approve.",
      n.dates.length ? `Dates in the listing: ${n.dates.join(", ")}. Check them against the PDF.` : "No dates in the listing.",
      n.pdfUrl ? `Official PDF: ${n.pdfUrl}` : `Listed on: ${n.sourcePage}`,
    ].join("\n");
    const key = createHash("sha256").update(`${n.kind}|${link}|${n.title}`).digest("hex").slice(0, 40);
    const res = await d.repo.insertChange({
      watchUuid: PAPERS_NOTICE_WATCH,
      changeId: key,
      watchUrl: link,
      title: n.title.slice(0, 300),
      diffSummary: summary,
      at: d.clock.now(),
    });
    if (res === "duplicate") duplicates++;
    else created++;
    if (res === "created" && auto && n.examCode && n.dates.length > 0 && n.kind !== "syllabus") {
      const alertId = await autoPublishNotice(d, key, n, link);
      if (alertId) {
        published++;
        await auto.log(alertId, n.examCode, n.title);
      }
    }
  }
  return d.auto ? { created, duplicates, refused, published } : { created, duplicates, refused };
}

/** Publish one official notice as an alert, with its dates and official link. Null when the exam or change is unknown. */
async function autoPublishNotice(d: ExamAlertsDeps, key: string, n: NoticeInput, link: string): Promise<string | null> {
  const change = await d.repo.findChangeByKey?.(PAPERS_NOTICE_WATCH, key);
  if (!change || change.status !== "pending" || !n.examCode) return null;
  const examId = await d.repo.examIdByCode(n.examCode);
  if (!examId) return null;
  const at = d.clock.now();
  const summary = `Dates on the official page: ${n.dates.join(", ")}. Read the official notice before you act on them.`;
  const res = await d.repo.approve({
    changeId: change.id,
    reviewerId: AUTOMATION_ACTOR_ID,
    at,
    alert: { examId, examCode: n.examCode, kind: n.kind === "exam_date" ? "date_change" : "notification", title: n.title.slice(0, 200), summary, officialUrl: link },
  });
  if (!res) return null;
  await d.events.publish({ type: "exams.notification_published", occurredAt: at, payload: { alertId: res.alert.id, examCode: n.examCode } });
  return res.alert.id;
}
