import { describe, expect, it } from "vitest";
import type { PipelineStore, RankFilter } from "../../src/modules/content/application/paper-pipeline.js";
import { approveAutoChecked, ingest, type IngestQuestion, type PaperQuestionsDeps } from "../../src/modules/content/application/paper-questions.js";

const base: IngestQuestion = {
  examCode: "tnpsc-group-4", year: 2025, questionNo: 1, stem: "Which river is the longest in Tamil Nadu?",
  options: [{ id: "A", text: "Cauvery" }, { id: "B", text: "Vaigai" }, { id: "C", text: "Palar" }, { id: "D", text: "Tamirabarani" }],
  correctOptionId: "A", answerKeySource: "https://www.tnpsc.gov.in/key.pdf",
  sourceUrl: "https://www.tnpsc.gov.in/paper.pdf", sourceTitle: "Group 4 2025", retrievedAt: "2026-12-01T00:00:00.000Z", imageUrls: [],
};

function fake(autoIds: string[]) {
  const rows: Record<string, unknown>[] = [];
  const audits: { action: string; target: string; after?: unknown }[] = [];
  const filters: RankFilter[] = [];
  const prisma = {
    paperQuestionDraft: {
      findUnique: async ({ where }: { where: { id?: string; sourceUrl_questionNo?: { sourceUrl: string; questionNo: number } } }) =>
        rows.find((r) => (where.id ? r.id === where.id : r.sourceUrl === where.sourceUrl_questionNo!.sourceUrl && r.questionNo === where.sourceUrl_questionNo!.questionNo)) ?? null,
      create: async ({ data }: { data: Record<string, unknown> }) => { const r = { id: `id${rows.length}`, status: "pending", reviewNote: null, ...data }; rows.push(r); return r; },
      update: async ({ where, data }: { where: { id: string }; data: Record<string, unknown> }) => { const r = rows.find((x) => x.id === where.id)!; Object.assign(r, data); return r; },
    },
  };
  const pipeline = {
    rankedDrafts: async (f: RankFilter, offset: number, limit: number) => {
      filters.push(f);
      const ids = autoIds.filter((id) => rows.find((r) => r.id === id)?.status === "pending");
      return { ids: ids.slice(offset, offset + limit), total: ids.length };
    },
    topicOf: async () => null,
  } as unknown as PipelineStore;
  const d: PaperQuestionsDeps = {
    prisma: prisma as never, pipeline,
    settings: { int: async () => 0, text: async (_k, f) => f },
    audit: { record: async (e) => { audits.push(e); } },
  };
  return { d, rows, audits, filters };
}
const actor = { userId: "u1", role: "REVIEWER" };

describe("approve all auto-checked", () => {
  it("approves only pending auto-checked drafts, one audit per question plus one for the batch", async () => {
    const { d, rows, audits, filters } = fake(["id0", "id1"]);
    await ingest(d, [base, { ...base, questionNo: 2 }, { ...base, questionNo: 3 }]);
    const out = await approveAutoChecked(d, actor, { examCode: "tnpsc-group-4", limit: 100 });
    expect(out).toEqual({ approved: 2, failed: [], remaining: 0 });
    expect(rows.map((r) => r.status)).toEqual(["approved", "approved", "pending"]);
    expect(filters[0]).toMatchObject({ status: "pending", reviewState: "auto_checked", examCode: "tnpsc-group-4" });
    expect(audits.filter((a) => a.action === "paper_question.approve")).toHaveLength(2);
    expect(audits.at(-1)).toMatchObject({ action: "paper_question.batch_approved", target: "paper_questions:auto_checked", after: { approved: 2 } });
    expect(rows[0]!.reviewedBy).toBe("u1");
  });

  it("reports a draft that cannot be approved instead of stopping, and honours the limit", async () => {
    const { d, rows } = fake(["id0", "id1", "id2"]);
    await ingest(d, [{ ...base, correctOptionId: null, answerKeySource: null }, { ...base, questionNo: 2 }, { ...base, questionNo: 3 }]);
    const out = await approveAutoChecked(d, actor, { limit: 2 });
    expect(out.approved).toBe(1);
    expect(out.failed).toEqual([{ id: "id0", reason: "VALIDATION_FAILED" }]);
    expect(out.remaining).toBe(2); // id0 still pending (needs a person) and id2 beyond the limit
    expect(rows[2]!.status).toBe("pending");
  });

  it("does nothing without pipeline facts", async () => {
    const { d } = fake([]);
    expect(await approveAutoChecked({ ...d, pipeline: undefined }, actor, { limit: 10 })).toEqual({ approved: 0, failed: [], remaining: 0 });
  });
});
