/**
 * Previous year question papers (BOLT-0136). The papers service fetches official PDFs from tnpsc.gov.in only, stores
 * them on Cloudinary, and sends their details here. New papers start hidden; Ops publishes each one after checking
 * it (and after the lawyer confirms reproduction, CLAUDE.md section 6). Aspirants see published papers only.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export const PAPER_KINDS = ["question_paper", "answer_key", "final_key"] as const;
export type PaperKind = (typeof PAPER_KINDS)[number];

/**
 * Fallback allowlist of exam bodies' own sites: every host of the PaperSource rows seeded enabled in sql 36 (sources seeded
 * off are left out). The live list is the PaperSource table (see paper-hosts.ts); this one is used only when the table is empty.
 */
/** The Internet Archive: the papers service reads copies of official files there (UPSC refuses crawlers), but the
 *  source of every file and question stays the official address, so these hosts are never official themselves. */
export const ARCHIVE_HOSTS: readonly string[] = ["web.archive.org", "www.web.archive.org"];

export const OFFICIAL_PAPER_HOSTS: readonly string[] = [
  "tgpsc.gov.in", "www.tgpsc.gov.in", "websitenew.tgpsc.gov.in", "www.websitenew.tgpsc.gov.in", "bpsc.bihar.gov.in", "www.bpsc.bihar.gov.in",
  "cdn.icmai.in", "www.cdn.icmai.in",
  "afcat.cdac.in", "cdnbbsr.s3waas.gov.in", "www.cdnbbsr.s3waas.gov.in", "boslive.icai.org", "www.boslive.icai.org",
  "resource.cdn.icai.org", "www.resource.cdn.icai.org", "icsis3-console.icsi.edu:9002", "icsis3-console.icsi.edu", "www.icsis3-console.icsi.edu:9002", "aiimsexams.ac.in", "apply.tnpscexams.in", "bank.sbi", "bpsc.bih.nic.in", "cbse.gov.in",
  "cbseacademic.nic.in", "consortiumofnlus.ac.in", "csirnet.nta.ac.in", "ctet.nic.in", "cuet.nta.nic.in",
  "dge.tn.gov.in", "gate2026.iitg.ac.in", "gpsc.gujarat.gov.in", "hpsc.gov.in", "ibps.in", "icai.org", "icmai.in",
  "icsi.edu", "iimcat.ac.in", "indianrailways.gov.in", "jeeadv.ac.in", "jeemain.nta.nic.in", "jpsc.gov.in",
  "keralapsc.gov.in", "kpsc.kar.nic.in", "mhc.tn.gov.in", "mppsc.mp.gov.in", "mpsc.gov.in", "natboard.edu.in",
  "neet.nta.nic.in", "opportunities.rbi.org.in", "opsc.gov.in", "ppsc.gov.in", "psc.ap.gov.in",
  "rpsc.rajasthan.gov.in", "rrbcdg.gov.in", "rrbchennai.gov.in", "sbi.co.in", "ssc.gov.in", "tnpsc.gov.in",
  "trb.tn.gov.in", "tspsc.gov.in", "ugcnet.nta.ac.in", "uppsc.up.nic.in", "upsc.gov.in", "wbpsc.gov.in",
  "www.afcat.cdac.in", "www.aiimsexams.ac.in", "www.bank.sbi", "www.bpsc.bih.nic.in", "www.cbse.gov.in",
  "www.cbseacademic.nic.in", "www.consortiumofnlus.ac.in", "www.csirnet.nta.ac.in", "www.ctet.nic.in",
  "www.cuet.nta.nic.in", "www.dge.tn.gov.in", "www.gate2026.iitg.ac.in", "www.gpsc.gujarat.gov.in",
  "www.hpsc.gov.in", "www.ibps.in", "www.icai.org", "www.icmai.in", "www.icsi.edu", "www.iimcat.ac.in",
  "www.indianrailways.gov.in", "www.jeeadv.ac.in", "www.jeemain.nta.nic.in", "www.jpsc.gov.in",
  "www.keralapsc.gov.in", "www.kpsc.kar.nic.in", "www.mhc.tn.gov.in", "www.mppsc.mp.gov.in", "www.mpsc.gov.in",
  "www.natboard.edu.in", "www.neet.nta.nic.in", "www.opportunities.rbi.org.in", "www.opsc.gov.in", "www.ppsc.gov.in",
  "www.psc.ap.gov.in", "www.rpsc.rajasthan.gov.in", "www.rrbcdg.gov.in", "www.rrbchennai.gov.in", "www.sbi.co.in",
  "www.ssc.gov.in", "www.tnpsc.gov.in", "www.trb.tn.gov.in", "www.tspsc.gov.in", "www.ugcnet.nta.ac.in",
  "www.uppsc.up.nic.in", "www.upsc.gov.in", "www.wbpsc.gov.in",
  // Official CDNs of exam-body sites seeded in sql 36 (S3WaaS for NIC-hosted sites, ICAI and ICSI file servers).
  "cdnbbsr.s3waas.gov.in", "www.cdnbbsr.s3waas.gov.in", "boslive.icai.org", "www.boslive.icai.org", "resource.cdn.icai.org",
  "www.resource.cdn.icai.org", "icsis3-console.icsi.edu:9002", "www.icsis3-console.icsi.edu:9002",
];

export interface PaperRow {
  id: string;
  examCode: string;
  title: string;
  year: number | null;
  kind: string;
  language: string | null;
  sourceUrl: string;
  sourcePage: string;
  fileUrl: string;
  bytes: number;
  sha256: string;
  status: string;
  reviewedAt: Date | null;
  fetchedAt: Date;
}

export interface PaperFilter {
  status?: "hidden" | "published" | undefined;
  examCode?: string | undefined;
  year?: number | undefined;
  kind?: string | undefined;
  q?: string | undefined;
}

export interface PaperInput {
  examCode: string;
  title: string;
  year: number | null;
  kind: PaperKind;
  language: string | null;
  sourceUrl: string;
  sourcePage: string;
  fileUrl: string;
  bytes: number;
  sha256: string;
}

export interface PaperStore {
  list(filter: { status: string | null; examCode: string | null; year: number | null }, limit: number): Promise<PaperRow[]>;
  /** Insert, or update the file if the official PDF changed. Returns whether it was new. Status is never changed here. */
  upsert(p: PaperInput, at: Date): Promise<"created" | "updated" | "unchanged">;
  setStatus(id: string, status: "hidden" | "published", by?: string | null, at?: Date): Promise<boolean>;
  counts(): Promise<{ published: number; hidden: number }>;
  /** Desk page: filtered, newest year first, with the total before paging. */
  page(f: PaperFilter, offset: number, limit: number): Promise<{ items: PaperRow[]; total: number }>;
  /** Every track (with its paper count) and every year that has papers. */
  facets(): Promise<{ examCodes: { code: string; count: number }[]; years: number[] }>;
  idsAfter(f: PaperFilter, afterId: string | null, limit: number): Promise<string[]>;
  count(f: PaperFilter): Promise<number>;
  byIds(ids: string[]): Promise<PaperRow[]>;
  /** Moves papers to the status. Publishing also records who checked them. Returns how many changed. */
  setStatuses(ids: string[], status: "hidden" | "published", by: string | null, at: Date): Promise<number>;
}

export interface PapersDeps {
  store: PaperStore;
  audit: AuditApi;
  now: () => Date;
  /** Allowlist of official hosts; defaults to the static list. */
  hosts?: () => Promise<readonly string[]>;
}

function hostOf(url: string) {
  try {
    const u = new URL(url);
    return u.protocol === "https:" || u.protocol === "http:" ? u.hostname.toLowerCase() : "";
  } catch {
    return "";
  }
}

export function isOfficialPaperUrl(url: string, hosts: readonly string[] = OFFICIAL_PAPER_HOSTS) {
  const h = hostOf(url);
  return !ARCHIVE_HOSTS.includes(h) && hosts.includes(h);
}

export function isCloudinaryUrl(url: string) {
  const h = hostOf(url);
  return url.startsWith("https://") && (h === "res.cloudinary.com" || h.endsWith(".cloudinary.com"));
}

/** Aspirants: published papers of one exam, newest year first. No exam, no papers: never every exam's (CLAUDE.md 10a.1). */
export async function publishedPapers(d: PapersDeps, examCode: string | null, year: number | null) {
  if (!examCode) return [];
  return d.store.list({ status: "published", examCode, year }, 500);
}

/** Desk: every paper with its status. */
export async function allPapers(d: PapersDeps, status: string | null) {
  const [items, counts] = await Promise.all([d.store.list({ status, examCode: null, year: null }, 1000), d.store.counts()]);
  return { items, counts };
}

/** From the papers service: only official sources and Cloudinary files are accepted. */
export async function ingest(d: PapersDeps, rows: PaperInput[]) {
  const result = { created: 0, updated: 0, unchanged: 0, refused: [] as string[] };
  const hosts = await (d.hosts?.() ?? OFFICIAL_PAPER_HOSTS);
  for (const r of rows) {
    if (!isOfficialPaperUrl(r.sourceUrl, hosts) || !isOfficialPaperUrl(r.sourcePage, hosts) || !isCloudinaryUrl(r.fileUrl)) {
      result.refused.push(r.sourceUrl);
      continue;
    }
    if (!/^[a-f0-9]{64}$/.test(r.sha256) || r.bytes <= 0 || !r.title.trim()) {
      result.refused.push(r.sourceUrl);
      continue;
    }
    result[await d.store.upsert({ ...r, title: r.title.trim().slice(0, 200) }, d.now())]++;
  }
  return result;
}

/**
 * Why a paper must not go live yet, or null. A paper is ready when it comes from an official site, its file is stored
 * on Cloudinary, and it has a title and a year (learners filter by year, so an undated paper cannot be placed).
 */
export function paperNotReady(p: Pick<PaperRow, "sourceUrl" | "fileUrl" | "year" | "title">, hosts: readonly string[] = OFFICIAL_PAPER_HOSTS): string | null {
  if (!isOfficialPaperUrl(p.sourceUrl, hosts)) return "Not from an official site";
  if (!isCloudinaryUrl(p.fileUrl)) return "File is not stored yet";
  if (!p.title.trim()) return "No title";
  if (p.year === null) return "Year is not known";
  return null;
}

export async function setPaperStatus(d: PapersDeps, actor: Actor, id: string, status: "hidden" | "published") {
  if (status === "published") {
    const [row] = await d.store.byIds([id]);
    if (!row) throw new DomainError("NOT_FOUND");
    const why = paperNotReady(row, await (d.hosts?.() ?? OFFICIAL_PAPER_HOSTS));
    if (why) throw new DomainError("PAPER_NOT_READY", { reason: why });
  }
  if (!(await d.store.setStatus(id, status, actor.userId, d.now()))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: status === "published" ? "papers.publish" : "papers.hide", target: `past_paper:${id}` });
  return { id, status };
}

/** Desk list: filters and paging over every track, plus the counts and the filter choices that really exist. */
export async function deskPapers(d: PapersDeps, f: PaperFilter, offset: number, limit: number) {
  const [page, counts, facets] = await Promise.all([d.store.page(f, offset, limit), d.store.counts(), d.store.facets()]);
  return { items: page.items, total: page.total, counts, facets };
}

export interface PaperBulkInput {
  action: "publish" | "unpublish";
  ids?: string[] | undefined;
  filter?: PaperFilter | undefined;
  afterId?: string | null | undefined;
  limit: number;
  confirmReviewed: boolean;
  dryRun: boolean;
}

/**
 * One chunk of a bulk publish or unpublish. Publishing needs the person to confirm they checked the files, and skips any
 * paper that is not ready (with the reason counted). Papers already in the target state are skipped, so a repeat is safe.
 */
export async function bulkPapers(d: PapersDeps, actor: Actor, input: PaperBulkInput) {
  const publish = input.action === "publish";
  if (publish && !input.confirmReviewed && !input.dryRun) throw new DomainError("PAPER_REVIEW_NOT_CONFIRMED");
  const target = publish ? "published" : "hidden";
  const skipped = new Map<string, number>();
  const skip = (reason: string, n = 1) => skipped.set(reason, (skipped.get(reason) ?? 0) + n);
  let ids: string[];
  let nextAfterId: string | null = null;
  let done = true;
  if (input.ids) {
    ids = [...new Set(input.ids)];
  } else {
    const f = { ...(input.filter ?? {}), status: publish ? ("hidden" as const) : ("published" as const) };
    ids = await d.store.idsAfter(f, input.afterId ?? null, input.limit);
    done = ids.length < input.limit;
    nextAfterId = done ? null : (ids.at(-1) ?? null);
  }
  const hosts = await (d.hosts?.() ?? OFFICIAL_PAPER_HOSTS);
  const rows = new Map((await d.store.byIds(ids)).map((r) => [r.id, r]));
  const ready: string[] = [];
  for (const id of ids) {
    const r = rows.get(id);
    if (!r) skip("Not found");
    else if (r.status === target) skip(publish ? "Already published" : "Already hidden");
    else {
      const why = publish ? paperNotReady(r, hosts) : null;
      if (why) skip(why);
      else ready.push(id);
    }
  }
  let changed = 0;
  if (!input.dryRun && ready.length) {
    changed = await d.store.setStatuses(ready, target, actor.userId, d.now());
    await d.audit.record({
      actor,
      action: publish ? "papers.bulk_publish" : "papers.bulk_hide",
      target: "past_paper:bulk",
      after: { changed, ids: ready.slice(0, 200) },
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
