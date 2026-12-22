/**
 * Desk's view of the papers pipeline (r22 follow-up): sources (enable, disable, run now) and the review facts the
 * Python service stores for each draft question (confidence, duplicate, topic, other-language text, stages).
 * The pipeline tables are written by services/papers; this module only reads them, except for the source switch,
 * the run-now job and a reviewer confirming a topic.
 */
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import type { HostSource } from "./paper-hosts.js";

export interface SourceRow {
  id: string;
  body: string;
  hosts: string[];
  enabled: boolean;
  crawlEveryHours: number;
  lastCrawlAt: Date | null;
  nextCrawlAt: Date | null;
  lastStatus: string | null;
  lastError: string | null;
  /** host -> allowed | no_robots_file | refused_403 | unreachable */
  robotsStatus: Record<string, string>;
  candidates: number;
  files: number;
  drafts: number;
}

export type ReviewState = "manual" | "auto_checked";

export interface DraftReviewRow {
  confidence: number;
  needsReview: boolean;
  /** auto_checked: every automatic check passed (sql 022). Still pending until a person approves. */
  reviewState?: ReviewState;
  /** The automatic checks this draft failed, for the reviewer. */
  autoCheckReasons?: string[];
  ocr: boolean;
  flags: string[];
  duplicateOfId: string | null;
  duplicateScore: number | null;
  topic: { id: string; name: string; confidence: number | null; method: string | null } | null;
  altScript: string;
  altStem: string;
  altOptions: Record<string, string>;
  file: { id: string; status: string; hasTextLayer: boolean | null; parseConfidence: number | null; questionCount: number; expectedCount: number; flags: string[] } | null;
}

export type ReviewSort = "default" | "confidence_asc" | "confidence_desc";
export interface RankFilter {
  status: string;
  examCode?: string | undefined;
  sort: ReviewSort;
  maxConfidence?: number | undefined;
  duplicatesOnly?: boolean | undefined;
  reviewState?: ReviewState | undefined;
}

export interface PipelineStore extends HostSource {
  sources(): Promise<SourceRow[]>;
  setSourceEnabled(id: string, enabled: boolean): Promise<boolean>;
  /** Adds a crawl job unless one with this key exists. Returns whether it was added. */
  enqueueCrawl(sourceId: string, dedupeKey: string): Promise<boolean>;
  reviewFor(draftIds: string[]): Promise<Map<string, DraftReviewRow>>;
  /** Of these drafts, the ones published automatically and not yet verified by staff (sql 022). */
  autoUnverified?(draftIds: string[]): Promise<Set<string>>;
  /** Pending drafts that passed every automatic check (sql 022). */
  autoCheckedPending?(): Promise<number>;
  /** Draft ids ordered by the review facts, one page. */
  rankedDrafts(f: RankFilter, offset: number, limit: number): Promise<{ ids: string[]; total: number }>;
  /** Marks the suggested (or a chosen) topic as confirmed by a reviewer; null clears it. False when the draft has no review row. */
  confirmTopic(draftId: string, topicId: string | null): Promise<boolean>;
  /** The topic of a draft (suggested or confirmed), or null. */
  topicOf(draftId: string): Promise<string | null>;
  coverage(): Promise<CoverageRow[]>;
  coverageSources(): Promise<{ examCode: string; sourceId: string }[]>;
  unplaced(sourceId: string | undefined, offset: number, limit: number): Promise<{ items: UnplacedRow[]; total: number }>;
  /** Sets the exam of unplaced candidates, files and pending drafts; queues a download for new ones. */
  assign(url: string, examCode: string, actorId: string | null): Promise<{ assigned: boolean; queued: boolean }>;
  /** Adds (or updates) a hand-added candidate and queues its download; with bytes, stores the upload first. */
  addPaper(p: AddPaperRow, upload: { sha256: string; data: Buffer } | null, actorId: string | null): Promise<boolean>;
}

export interface CoverageRow {
  examCode: string; found: number; papersFound: number; keysFound: number; downloaded: number; parsed: number; drafted: number; approved: number; live: number;
}
export interface UnplacedRow {
  url: string; sourceId: string; title: string; linkText: string; examCode: string; kind: string; year: number | null;
  suggestedExam: string | null; suggestedConfidence: number | null;
}
export interface AddPaperRow {
  sourceId: string; url: string; examCode: string; kind: string; year: number | null; title: string; language: string | null;
}

export const UNPLACED_EXAMS = ["tnpsc-other", "trb-tn-other"] as const;
/** Vercel's request body limit is 4.5 MB; uploads above 4 MB are refused before they get there. */
export const MAX_UPLOAD_BYTES = 4 * 1024 * 1024;

export interface PipelineDeps {
  store: PipelineStore;
  audit: Pick<AuditApi, "record">;
  now: () => Date;
}

type Stage = "done" | "pending" | "skipped" | "failed";

/** Crawl -> OCR -> parse, read from the stored file's state. The file exists, so the crawl is done. */
export function paperStages(f: { status: string; hasTextLayer: boolean | null }): { crawl: Stage; ocr: Stage; parse: Stage } {
  const ocr: Stage =
    f.hasTextLayer === true ? "skipped" : f.status === "needs_ocr_tool" ? "failed" : f.status === "downloaded" || f.status === "ocr" ? "pending" : "done";
  const parse: Stage = f.status === "parsed" || f.status === "mapped" ? "done" : f.status === "failed" ? "failed" : "pending";
  return { crawl: "done", ocr, parse };
}

export async function listSources(d: PipelineDeps) {
  return { items: await d.store.sources() };
}

export async function setSourceEnabled(d: PipelineDeps, actor: Actor, id: string, enabled: boolean) {
  if (!(await d.store.setSourceEnabled(id, enabled))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: enabled ? "paper_source.enabled" : "paper_source.disabled", target: `paper_source:${id}` });
  return { id, enabled };
}

/** Queues one crawl now. The key holds the minute, so a double tap queues one job. */
export async function runSourceNow(d: PipelineDeps, actor: Actor, id: string) {
  const source = (await d.store.sources()).find((s) => s.id === id);
  if (!source) throw new DomainError("NOT_FOUND");
  if (!source.enabled) throw new DomainError("PAPER_SOURCE_DISABLED");
  const queued = await d.store.enqueueCrawl(id, `crawl:${id}:manual:${d.now().toISOString().slice(0, 16)}`);
  await d.audit.record({ actor, action: "paper_source.run_now", target: `paper_source:${id}`, after: { queued } });
  return { queued };
}

export async function confirmTopic(d: PipelineDeps, actor: Actor, draftId: string, topicId: string | null) {
  if (!(await d.store.confirmTopic(draftId, topicId))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: "paper_question.topic_confirmed", target: `paper_question:${draftId}`, after: { topicId } });
  return { id: draftId, topicId };
}

/** The review block Desk shows beside a question. */
export function reviewDto(r: DraftReviewRow) {
  return {
    confidence: r.confidence,
    needsReview: r.needsReview,
    reviewState: r.reviewState ?? "manual",
    autoCheckReasons: r.autoCheckReasons ?? [],
    ocr: r.ocr,
    flags: r.flags,
    duplicate: r.duplicateOfId ? { ofId: r.duplicateOfId, score: r.duplicateScore } : null,
    topic: r.topic ? { ...r.topic, confirmed: r.topic.method === "reviewer" } : null,
    other: r.altStem || Object.keys(r.altOptions).length > 0 ? { script: r.altScript, stem: r.altStem, options: r.altOptions } : null,
    paper: r.file ? { ...r.file, stages: paperStages(r.file) } : null,
  };
}

const COVERAGE_KEYS = ["found", "papersFound", "keysFound", "downloaded", "parsed", "drafted", "approved", "live"] as const;

/** Per-exam coverage with the sources feeding each exam (for per-source "Run now"), plus totals. */
export async function coverage(d: PipelineDeps) {
  const [rows, links, sources] = await Promise.all([d.store.coverage(), d.store.coverageSources(), d.store.sources()]);
  const byId = new Map(sources.map((s) => [s.id, s]));
  const totals = Object.fromEntries(COVERAGE_KEYS.map((k) => [k, rows.reduce((n, r) => n + r[k], 0)])) as Record<(typeof COVERAGE_KEYS)[number], number>;
  const items = [...rows]
    .sort((a, b) => b.found - a.found || a.examCode.localeCompare(b.examCode))
    .map((r) => ({
      ...r,
      sources: links
        .filter((l) => l.examCode === r.examCode)
        .map((l) => byId.get(l.sourceId))
        .filter((s): s is SourceRow => s !== undefined)
        .map((s) => ({ id: s.id, enabled: s.enabled, lastCrawlAt: s.lastCrawlAt ? s.lastCrawlAt.toISOString() : null, lastStatus: s.lastStatus })),
    }));
  return { items, totals };
}

export async function unplaced(d: PipelineDeps, q: { sourceId?: string | undefined; offset: number; limit: number }) {
  return d.store.unplaced(q.sourceId, q.offset, q.limit);
}

/** Bulk: each paper gets the chosen exam, or its own suggestion when no exam is given. Rows without either are skipped. */
export async function assign(d: PipelineDeps, actor: Actor, b: { urls: string[]; examCode?: string | undefined }) {
  const all = await d.store.unplaced(undefined, 0, 100_000);
  const byUrl = new Map(all.items.map((r) => [r.url, r]));
  let assigned = 0;
  let queued = 0;
  const skipped: string[] = [];
  for (const url of b.urls) {
    const row = byUrl.get(url);
    const exam = b.examCode ?? row?.suggestedExam ?? null;
    if (!row) { skipped.push(`${url}: not an unplaced paper`); continue; }
    if (!exam || (UNPLACED_EXAMS as readonly string[]).includes(exam)) { skipped.push(`${url}: no exam chosen or suggested`); continue; }
    const r = await d.store.assign(url, exam, actor.userId);
    if (r.assigned) assigned++;
    if (r.queued) queued++;
  }
  await d.audit.record({ actor, action: "paper.assigned", target: `papers:${b.examCode ?? "suggested"}`, after: { assigned, queued, skipped: skipped.length } });
  return { assigned, skipped, queued };
}

/** Ops adds one official paper. The address must be on one of the source's hosts (official sites only). */
export async function addPaper(d: PipelineDeps, actor: Actor, b: AddPaperRow & { pdfBase64?: string | undefined }, sha256: (b: Buffer) => string) {
  const source = (await d.store.sources()).find((s) => s.id === b.sourceId);
  if (!source) throw new DomainError("NOT_FOUND");
  let host = "";
  try { host = new URL(b.url).hostname.toLowerCase(); } catch { /* checked below */ }
  if (!b.url.startsWith("https://") || !source.hosts.includes(host)) {
    throw new DomainError("VALIDATION_FAILED", { reason: `the address must be https on an official host of ${source.id}: ${source.hosts.join(", ")}` });
  }
  let upload: { sha256: string; data: Buffer } | null = null;
  if (b.pdfBase64) {
    const data = Buffer.from(b.pdfBase64, "base64");
    if (data.length > MAX_UPLOAD_BYTES) throw new DomainError("VALIDATION_FAILED", { reason: "the PDF is larger than 4 MB; paste its address instead" });
    if (data.subarray(0, 4).toString("latin1") !== "%PDF") throw new DomainError("VALIDATION_FAILED", { reason: "the file is not a PDF" });
    upload = { sha256: sha256(data), data };
  }
  const { pdfBase64: _drop, ...row } = b;
  const queued = await d.store.addPaper(row, upload, actor.userId);
  await d.audit.record({ actor, action: "paper.added", target: `paper_source:${b.sourceId}`, after: { url: b.url, examCode: b.examCode, kind: b.kind, upload: upload !== null, queued } });
  return {
    queued,
    via: upload ? ("upload" as const) : ("fetch" as const),
    message: queued
      ? "Queued. The papers service picks it up on its next run and it appears in Papers as hidden."
      : "Already queued. It appears in Papers when the download finishes.",
  };
}
