import { describe, expect, it } from "vitest";
import {
  confirmTopic, listSources, paperStages, runSourceNow, setSourceEnabled,
  type PipelineDeps, type PipelineStore, type SourceRow,
} from "../../src/modules/content/application/paper-pipeline.js";
import { ingest, list, type IngestQuestion, type PaperQuestionsDeps } from "../../src/modules/content/application/paper-questions.js";

const actor = { userId: "u1", role: "OPS" };
const src = (o: Partial<SourceRow> = {}): SourceRow => ({
  id: "tnpsc", body: "TNPSC", hosts: ["tnpsc.gov.in"], enabled: true, crawlEveryHours: 24, lastCrawlAt: null, nextCrawlAt: null,
  lastStatus: "ok", lastError: null, robotsStatus: { "tnpsc.gov.in": "allowed" }, candidates: 4, files: 3, drafts: 120, ...o,
});

function store(sources: SourceRow[] = [src()]) {
  const jobs = new Set<string>();
  const topics: Record<string, string | null> = {};
  const s: PipelineStore = {
    enabledHosts: async () => sources.filter((x) => x.enabled).flatMap((x) => x.hosts),
    sources: async () => sources,
    setSourceEnabled: async (id, enabled) => { const x = sources.find((r) => r.id === id); if (!x) return false; x.enabled = enabled; return true; },
    enqueueCrawl: async (_id, key) => (jobs.has(key) ? false : (jobs.add(key), true)),
    reviewFor: async (ids) => new Map(ids.filter((i) => i === "d1").map((i) => [i, {
      confidence: 0.42, needsReview: true, ocr: true, flags: ["low_ocr"], duplicateOfId: "d0", duplicateScore: 0.97,
      topic: { id: "t1", name: "Polity", confidence: 0.8, method: "keyword" }, altScript: "ta", altStem: "வினா", altOptions: { A: "x" },
      file: { id: "f1", status: "parsed", hasTextLayer: false, parseConfidence: 0.5, questionCount: 10, expectedCount: 100, flags: ["five_option_questions_skipped:2"] },
    }])),
    rankedDrafts: async () => ({ ids: ["d1"], total: 1 }),
    confirmTopic: async (id, topicId) => { topics[id] = topicId; return id === "d1"; },
    topicOf: async () => null, coverage: async () => [], coverageSources: async () => [],
    unplaced: async () => ({ items: [], total: 0 }), assign: async () => ({ assigned: false, queued: false }), addPaper: async () => false,
  };
  return { s, jobs, topics };
}
const audits: string[] = [];
const deps = (s: PipelineStore): PipelineDeps => ({ store: s, audit: { record: async (e) => { audits.push(`${e.action}:${e.target}`); } }, now: () => new Date("2026-12-01T10:05:30Z") });

describe("papers pipeline in Desk", () => {
  it("derives crawl, OCR and parse stages from the file state", () => {
    expect(paperStages({ status: "downloaded", hasTextLayer: false })).toEqual({ crawl: "done", ocr: "pending", parse: "pending" });
    expect(paperStages({ status: "parsed", hasTextLayer: true })).toEqual({ crawl: "done", ocr: "skipped", parse: "done" });
    expect(paperStages({ status: "needs_ocr_tool", hasTextLayer: false })).toEqual({ crawl: "done", ocr: "failed", parse: "pending" });
    expect(paperStages({ status: "failed", hasTextLayer: true })).toEqual({ crawl: "done", ocr: "skipped", parse: "failed" });
    expect(paperStages({ status: "mapped", hasTextLayer: false })).toEqual({ crawl: "done", ocr: "done", parse: "done" });
  });

  it("lists sources with their counts", async () => {
    expect(await listSources(deps(store().s))).toMatchObject({ items: [{ id: "tnpsc", candidates: 4, files: 3, drafts: 120 }] });
  });

  it("enables and disables a source with an audit record, and refuses an unknown one", async () => {
    const { s } = store();
    await setSourceEnabled(deps(s), actor, "tnpsc", false);
    expect(audits).toContain("paper_source.disabled:paper_source:tnpsc");
    await expect(setSourceEnabled(deps(s), actor, "nope", true)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("run now queues one crawl per minute, is audited, and refuses a disabled source", async () => {
    const { s, jobs } = store([src(), src({ id: "off", enabled: false })]);
    expect(await runSourceNow(deps(s), actor, "tnpsc")).toEqual({ queued: true });
    expect(await runSourceNow(deps(s), actor, "tnpsc")).toEqual({ queued: false });
    expect([...jobs]).toEqual(["crawl:tnpsc:manual:2026-12-01T10:05"]);
    expect(audits).toContain("paper_source.run_now:paper_source:tnpsc");
    await expect(runSourceNow(deps(s), actor, "off")).rejects.toMatchObject({ code: "PAPER_SOURCE_DISABLED" });
    await expect(runSourceNow(deps(s), actor, "zzz")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("accepts a suggested topic, audited, and 404s when the draft has none", async () => {
    const { s, topics } = store();
    await confirmTopic(deps(s), actor, "d1", "t1");
    expect(topics["d1"]).toBe("t1");
    await expect(confirmTopic(deps(s), actor, "d9", "t1")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("paper question list with review facts", () => {
  const q: IngestQuestion = {
    examCode: "ibps-po", year: 2024, questionNo: 1, stem: "Which of the following is a reasoning question?",
    options: ["A", "B", "C", "D", "E"].map((id) => ({ id: id as "A", text: `option ${id}` })), correctOptionId: "E",
    answerKeySource: "https://www.ibps.in/key.pdf", sourceUrl: "https://www.ibps.in/paper.pdf", sourceTitle: "IBPS PO", retrievedAt: "2026-12-01T00:00:00.000Z", imageUrls: [],
  };
  function qdeps() {
    const rows: Record<string, unknown>[] = [];
    const prisma = {
      paperQuestionDraft: {
        findUnique: async () => null,
        create: async ({ data }: { data: Record<string, unknown> }) => { rows.push({ id: `d${rows.length}`, status: "pending", reviewNote: null, retrievedAt: new Date(), ...data }); return rows.at(-1); },
        findMany: async ({ where }: { where: { id?: { in: string[] } } }) => (where.id ? rows.filter((r) => where.id!.in.includes(r.id as string)) : rows),
        groupBy: async () => [{ status: "pending", _count: { _all: rows.length } }],
      },
    };
    const d: PaperQuestionsDeps = { prisma: prisma as never, settings: { int: async () => 0, text: async (_k, f) => f }, audit: { record: async () => {} } };
    return { d, rows };
  }

  it("accepts a five-option question end to end, answer E included", async () => {
    const { d, rows } = qdeps();
    expect(await ingest(d, [q])).toMatchObject({ created: 1, refused: [] });
    expect((rows[0]!.options as unknown[]).length).toBe(5);
  });

  it("attaches confidence, duplicate, topic, other-language text and pipeline stages", async () => {
    const { d, rows } = qdeps();
    rows.push({ id: "d1", examCode: "x", year: 2024, questionNo: 1, stem: "s".repeat(10), options: [], correctOptionId: null, answerKeySource: null, sourceUrl: "u", sourceTitle: "t", retrievedAt: new Date(), imageUrls: [], status: "pending", reviewNote: null });
    const r = await list({ ...d, pipeline: store().s }, { status: "pending", limit: 30, sort: "confidence_asc" });
    expect(r.items[0]!.review).toMatchObject({
      confidence: 0.42, duplicate: { ofId: "d0", score: 0.97 }, topic: { id: "t1", name: "Polity" },
      other: { script: "ta", stem: "வினா" }, paper: { stages: { crawl: "done", ocr: "done", parse: "done" }, flags: ["five_option_questions_skipped:2"] },
    });
    expect(r.nextCursor).toBeNull();
  });
});
