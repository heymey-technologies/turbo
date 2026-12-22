import { describe, expect, it } from "vitest";
import { createHash } from "node:crypto";
import {
  addPaper, assign, coverage, MAX_UPLOAD_BYTES,
  type AddPaperRow, type CoverageRow, type PipelineDeps, type PipelineStore, type SourceRow, type UnplacedRow,
} from "../../src/modules/content/application/paper-pipeline.js";
import { decide, forLearners, ingest, refusal, type IngestQuestion, type PaperQuestionsDeps } from "../../src/modules/content/application/paper-questions.js";

const actor = { userId: "00000000-0000-4000-8000-000000000001", role: "OPS" };
const src = (o: Partial<SourceRow> = {}): SourceRow => ({
  id: "upsc", body: "UPSC", hosts: ["upsc.gov.in"], enabled: true, crawlEveryHours: 24, lastCrawlAt: new Date("2026-12-01T00:00:00Z"), nextCrawlAt: null,
  lastStatus: "skipped_by_robots", lastError: null, robotsStatus: {}, candidates: 0, files: 0, drafts: 0, ...o,
});
const cov = (examCode: string, n: number): CoverageRow => ({ examCode, found: n, papersFound: n, keysFound: 0, downloaded: n, parsed: n, drafted: n * 10, approved: n, live: 0 });

function store(unplacedRows: UnplacedRow[] = []) {
  const added: { p: AddPaperRow; upload: boolean }[] = [];
  const assigned: [string, string][] = [];
  const s: PipelineStore = {
    enabledHosts: async () => [], sources: async () => [src(), src({ id: "tnpsc", hosts: ["tnpsc.gov.in"] })], setSourceEnabled: async () => true,
    enqueueCrawl: async () => true, reviewFor: async () => new Map(), rankedDrafts: async () => ({ ids: [], total: 0 }), confirmTopic: async () => true,
    topicOf: async (id) => (id === "with-topic" ? "t1" : null),
    coverage: async () => [cov("upsc-cse", 1), cov("tnpsc-group-4", 5)],
    coverageSources: async () => [{ examCode: "tnpsc-group-4", sourceId: "tnpsc" }, { examCode: "upsc-cse", sourceId: "upsc" }, { examCode: "upsc-cse", sourceId: "gone" }],
    unplaced: async () => ({ items: unplacedRows, total: unplacedRows.length }),
    assign: async (url, exam) => { assigned.push([url, exam]); return { assigned: true, queued: true }; },
    addPaper: async (p, upload) => { added.push({ p, upload: upload !== null }); return true; },
  };
  return { s, added, assigned };
}
const audits: string[] = [];
const deps = (s: PipelineStore): PipelineDeps => ({ store: s, audit: { record: async (e) => { audits.push(e.action); } }, now: () => new Date() });
const sha = (b: Buffer) => createHash("sha256").update(b).digest("hex");

describe("coverage", () => {
  it("sorts exams by papers found, adds their known sources and totals", async () => {
    const r = await coverage(deps(store().s));
    expect(r.items.map((i) => i.examCode)).toEqual(["tnpsc-group-4", "upsc-cse"]);
    expect(r.items[1]!.sources).toEqual([{ id: "upsc", enabled: true, lastCrawlAt: "2026-12-01T00:00:00.000Z", lastStatus: "skipped_by_robots" }]);
    expect(r.totals).toMatchObject({ found: 6, drafted: 60, approved: 6, live: 0 });
  });
});

describe("assigning unplaced papers", () => {
  const rows: UnplacedRow[] = [
    { url: "https://www.trb.tn.gov.in/a.pdf", sourceId: "trb-tn", title: "PG Assistant", linkText: "", examCode: "trb-tn-other", kind: "answer_key", year: 2024, suggestedExam: "trb-pg", suggestedConfidence: 0.85 },
    { url: "https://www.trb.tn.gov.in/b.pdf", sourceId: "trb-tn", title: "Notice", linkText: "", examCode: "trb-tn-other", kind: "answer_key", year: 2024, suggestedExam: null, suggestedConfidence: null },
  ];
  it("accepts suggestions in bulk and skips rows with no exam", async () => {
    const { s, assigned } = store(rows);
    const r = await assign(deps(s), actor, { urls: [rows[0]!.url, rows[1]!.url, "https://x.gov.in/c.pdf"] });
    expect(assigned).toEqual([[rows[0]!.url, "trb-pg"]]);
    expect(r).toMatchObject({ assigned: 1, queued: 1 });
    expect(r.skipped).toHaveLength(2);
    expect(audits).toContain("paper.assigned");
  });
  it("puts every chosen paper on one exam, but never back on an unplaced code", async () => {
    const { s, assigned } = store(rows);
    await assign(deps(s), actor, { urls: rows.map((r) => r.url), examCode: "trb-bt" });
    expect(assigned.map((a) => a[1])).toEqual(["trb-bt", "trb-bt"]);
    const r = await assign(deps(store(rows).s), actor, { urls: [rows[0]!.url], examCode: "tnpsc-other" });
    expect(r.assigned).toBe(0);
  });
});

describe("adding a paper by hand", () => {
  const base = { sourceId: "upsc", url: "https://upsc.gov.in/sites/default/files/QP-CSP-24-GS1.pdf", examCode: "upsc-cse", kind: "question_paper", year: 2024, title: "CSE Prelims 2024 GS I", language: "en" };
  it("queues a browser-agent fetch of an official address", async () => {
    const { s, added } = store();
    expect(await addPaper(deps(s), actor, base, sha)).toMatchObject({ queued: true, via: "fetch" });
    expect(added[0]).toMatchObject({ upload: false, p: { url: base.url } });
  });
  it("stores an uploaded PDF and refuses non-PDFs, big files, other hosts and unknown sources", async () => {
    const { s, added } = store();
    const pdf = Buffer.from("%PDF-1.7 test").toString("base64");
    expect(await addPaper(deps(s), actor, { ...base, pdfBase64: pdf }, sha)).toMatchObject({ via: "upload" });
    expect(added[0]!.upload).toBe(true);
    await expect(addPaper(deps(s), actor, { ...base, pdfBase64: Buffer.from("<html>").toString("base64") }, sha)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    const big = Buffer.concat([Buffer.from("%PDF"), Buffer.alloc(MAX_UPLOAD_BYTES)]).toString("base64");
    await expect(addPaper(deps(s), actor, { ...base, pdfBase64: big }, sha)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(addPaper(deps(s), actor, { ...base, url: "https://coaching.example.com/p.pdf" }, sha)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(addPaper(deps(s), actor, { ...base, url: "http://upsc.gov.in/p.pdf" }, sha)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(addPaper(deps(s), actor, { ...base, sourceId: "nope" }, sha)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("descriptive questions", () => {
  const dq: IngestQuestion = {
    examCode: "ca-final", year: 2026, questionNo: 1, kind: "descriptive", stem: "(a) Compute the depreciation. (5 marks)", options: [],
    correctOptionId: null, answerKeySource: null, marks: 5, parts: [{ label: "a", text: "Compute the depreciation.", marks: 5 }],
    suggestedAnswer: "(a) 50,000", suggestedAnswerSource: "https://resource.cdn.icai.org/sa.pdf",
    sourceUrl: "https://resource.cdn.icai.org/qp.pdf", sourceTitle: "CA Final May 2026 Paper 1", retrievedAt: "2026-12-01T00:00:00.000Z", imageUrls: [],
  };
  const hosts = ["resource.cdn.icai.org"];
  it("accepts a descriptive item and refuses options or an unofficial answer file", () => {
    expect(refusal(dq, hosts)).toBeNull();
    expect(refusal({ ...dq, options: [{ id: "A", text: "x" }] }, hosts)).toMatch(/no options/);
    expect(refusal({ ...dq, suggestedAnswerSource: "https://coaching.example.com/sa.pdf" }, hosts)).toMatch(/official file/);
    expect(refusal({ ...dq, suggestedAnswerSource: null }, hosts)).toMatch(/official file/);
  });

  function fake(topicId: string | null) {
    const rows: Record<string, unknown>[] = [];
    const created: Record<string, unknown>[] = [];
    const prisma = {
      paperQuestionDraft: {
        findUnique: async ({ where }: { where: { id?: string } }) => rows.find((r) => r.id === where.id) ?? null,
        create: async ({ data }: { data: Record<string, unknown> }) => { const r = { id: `id${rows.length}`, status: "pending", reviewNote: null, questionId: null, ...data }; rows.push(r); return r; },
        update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => { const r = rows.find((x) => x.id === where.id)!; Object.assign(r, data); return r; },
        findMany: async ({ where }: { where: { kind?: string } }) => rows.filter((r) => r.status === "approved" && (!where.kind || r.kind === where.kind)),
      },
      source: { create: async () => ({ id: "s1" }) },
      question: { create: async ({ data }: { data: Record<string, unknown> }) => { created.push(data); return { id: "q1" }; } },
    };
    const pipeline = { topicOf: async () => topicId } as unknown as PipelineStore;
    const d: PaperQuestionsDeps = { prisma: prisma as never, settings: { int: async () => 0, text: async (_k, f) => f }, audit: { record: async () => {} }, pipeline, hosts: async () => hosts };
    return { d, rows, created };
  }

  it("needs the suggested answer to approve, then publishes it as a descriptive PYQ question", async () => {
    const { d, rows, created } = fake("t1");
    await ingest(d, [{ ...dq, suggestedAnswer: null, suggestedAnswerSource: null }]);
    await expect(decide(d, actor, "id0", { decision: "approve" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    rows[0]!.suggestedAnswer = "(a) 50,000";
    rows[0]!.suggestedAnswerSource = "https://resource.cdn.icai.org/sa.pdf";
    const r = await decide(d, actor, "id0", { decision: "approve" });
    expect(r).toMatchObject({ status: "approved", kind: "descriptive", questionId: "q1", marks: 5 });
    expect(created[0]).toMatchObject({ topicId: "t1", kind: "descriptive", status: "published", pyqExamCode: "ca-final", pyqYear: 2026, pyqNumber: 1 });
    const learner = await forLearners(d, { examCode: "ca-final", kind: "descriptive", limit: 10 });
    expect(learner.items[0]).toMatchObject({ kind: "descriptive", suggestedAnswer: "(a) 50,000", parts: [{ label: "a" }] });
  });

  it("approves without publishing when the draft has no topic yet", async () => {
    const { d, created } = fake(null);
    await ingest(d, [dq]);
    expect(await decide(d, actor, "id0", { decision: "approve" })).toMatchObject({ status: "approved", questionId: null });
    expect(created).toHaveLength(0);
  });
});
