import { describe, expect, it } from "vitest";
import { decide, forLearners, ingest, publishAsQuestion, refusal, type IngestQuestion, type PaperQuestionsDeps } from "../../src/modules/content/application/paper-questions.js";

const q: IngestQuestion = {
  examCode: "tnpsc-group-4", year: 2025, questionNo: 3, stem: "Which river is the longest in Tamil Nadu?",
  options: [{ id: "A", text: "Cauvery" }, { id: "B", text: "Vaigai" }],
  correctOptionId: "A", answerKeySource: "https://www.tnpsc.gov.in/key.pdf",
  sourceUrl: "https://www.tnpsc.gov.in/paper.pdf", sourceTitle: "Group 4 2025", retrievedAt: "2026-12-01T00:00:00.000Z",
  imageUrls: ["https://res.cloudinary.com/x/image/upload/a.webp"],
};

function fake(setting = 0) {
  const rows: Record<string, unknown>[] = [];
  const key = (o: { sourceUrl_questionNo: { sourceUrl: string; questionNo: number } }) => `${o.sourceUrl_questionNo.sourceUrl}#${o.sourceUrl_questionNo.questionNo}`;
  const audits: string[] = [];
  const prisma = {
    paperQuestionDraft: {
      findUnique: async ({ where }: { where: { id?: string; sourceUrl_questionNo?: { sourceUrl: string; questionNo: number } } }) =>
        rows.find((r) => (where.id ? r.id === where.id : `${r.sourceUrl}#${r.questionNo}` === key(where as never))) ?? null,
      create: async ({ data }: { data: Record<string, unknown> }) => { const r = { id: `id${rows.length}`, status: "pending", reviewNote: null, ...data }; rows.push(r); return r; },
      update: async ({ where, data }: { where: { id?: string; sourceUrl_questionNo?: never }; data: Record<string, unknown> }) => {
        const r = rows.find((x) => (where.id ? x.id === where.id : `${x.sourceUrl}#${x.questionNo}` === key(where as never)))!;
        Object.assign(r, data); return r;
      },
      findMany: async ({ where }: { where: { status: string; examCode: string } }) => rows.filter((r) => r.status === where.status && r.examCode === where.examCode),
    },
  };
  const d: PaperQuestionsDeps = {
    prisma: prisma as never,
    settings: { int: async () => setting, text: async (_k, f) => f },
    audit: { record: async (e) => { audits.push(e.action); } },
  };
  return { d, rows, audits };
}
const actor = { userId: "u1", role: "REVIEWER" };

describe("paper questions", () => {
  it("refuses unofficial sources, off-site pictures and answers that are not options", () => {
    expect(refusal(q)).toBeNull();
    expect(refusal({ ...q, sourceUrl: "https://coaching.example.com/p.pdf" })).toMatch(/official/);
    expect(refusal({ ...q, imageUrls: ["https://example.com/a.webp"] })).toMatch(/Cloudinary/);
    expect(refusal({ ...q, correctOptionId: "D" })).toMatch(/not one of/);
    expect(refusal({ ...q, answerKeySource: null })).toMatch(/key address/);
  });

  it("stores drafts as pending and never overwrites a decided one", async () => {
    const { d, rows } = fake();
    expect(await ingest(d, [q])).toMatchObject({ created: 1 });
    expect(await ingest(d, [q])).toMatchObject({ created: 0, unchanged: 1 });
    await decide(d, actor, "id0", { decision: "approve" });
    expect(await ingest(d, [{ ...q, stem: "A changed question stem here" }])).toMatchObject({ unchanged: 1 });
    expect(rows[0]!.stem).toBe(q.stem);
  });

  it("will not approve a question with no answer, and not decide twice", async () => {
    const { d } = fake();
    await ingest(d, [{ ...q, correctOptionId: null, answerKeySource: null }]);
    await expect(decide(d, actor, "id0", { decision: "approve" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await decide(d, actor, "id0", { decision: "reject", note: "unreadable" });
    await expect(decide(d, actor, "id0", { decision: "approve" })).rejects.toMatchObject({ code: "PAPER_QUESTION_DECIDED" });
  });

  it("shows pictures to learners only when papers.publish_figures is on", async () => {
    for (const [setting, expected] of [[0, 0], [1, 1]] as const) {
      const { d } = fake(setting);
      await ingest(d, [q]);
      await decide(d, actor, "id0", { decision: "approve" });
      const out = await forLearners(d, { examCode: "tnpsc-group-4", limit: 10 });
      expect(out.items).toHaveLength(1);
      expect(out.items[0]!.imageUrls).toHaveLength(expected);
    }
  });

  it("puts a question with a picture into practice only with its picture", async () => {
    const run = async (setting: number, imageUrls: string[]) => {
      const { d } = fake(setting);
      const made: { versions: { create: { imageUrl?: string; imageAlt?: string } } }[] = [];
      Object.assign(d.prisma, {
        source: { create: async () => ({ id: "s1" }) },
        question: { create: async ({ data }: { data: (typeof made)[number] }) => { made.push(data); return { id: "q1" }; } },
      });
      d.pipeline = { topicOf: async () => "t1" } as never;
      const id = await publishAsQuestion(d, { ...q, id: "d1", kind: "single_choice", questionId: null, retrievedAt: new Date(), imageUrls } as never, null);
      return { id, version: made[0]?.versions.create };
    };
    const url = q.imageUrls[0]!;
    expect(await run(0, [url])).toEqual({ id: null, version: undefined });
    expect(await run(1, [url, url])).toEqual({ id: null, version: undefined });
    expect(await run(1, [url])).toMatchObject({ id: "q1", version: { imageUrl: url, imageAlt: "Picture printed with question 3 in the official paper" } });
    expect((await run(0, [])).version).not.toHaveProperty("imageUrl");
  });

  it("shows learners nothing that is still pending", async () => {
    const { d } = fake();
    await ingest(d, [q]);
    expect((await forLearners(d, { examCode: "tnpsc-group-4", limit: 10 })).items).toEqual([]);
  });
});
