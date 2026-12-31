import { describe, expect, it } from "vitest";
import {
  createQuestionAdmin,
  type AdminRow,
  type BulkCandidate,
  type QuestionAdminStore,
  type StoreFilter,
} from "../../src/modules/content/index.js";
import { questionProblems } from "../../src/modules/content/index.js";

const reviewer = { userId: "00000000-0000-7000-8000-000000000001", role: "REVIEWER" };
const T1 = "00000000-0000-7000-8000-0000000000a1";
const T2 = "00000000-0000-7000-8000-0000000000a2";

interface Mem extends BulkCandidate {
  stem: string;
  createdBy: string | null;
}

function setup(rows: Mem[]) {
  const audit: { action: string; after?: unknown }[] = [];
  const match = (r: Mem, f: StoreFilter, statuses?: readonly string[]) =>
    (!f.topicIds || f.topicIds.includes(r.topicId)) &&
    (!f.topicId || f.topicId === r.topicId) &&
    (!f.status || f.status === r.status) &&
    (!statuses || statuses.includes(r.status)) &&
    (!f.createdBy || f.createdBy === r.createdBy) &&
    (!f.notVerified || r.status !== "published" || !r.verified) &&
    (!f.q || r.stem.includes(f.q));
  const store: QuestionAdminStore = {
    page: async (f, offset, limit) => {
      const all = rows.filter((r) => match(r, f));
      return {
        items: all.slice(offset, offset + limit).map<AdminRow>((r) => ({
          id: r.id, topicId: r.topicId, stem: r.stem, status: r.status, difficulty: 3, language: "en", sourceKind: "textbook",
          sourceCitation: "Book", year: null, hasImage: false, reviewNote: null, createdAt: new Date("2026-12-01T00:00:00Z"),
        })),
        total: all.length,
      };
    },
    statusCounts: async (f) => {
      const out: Record<string, number> = {};
      for (const r of rows.filter((x) => match(x, f))) out[r.status] = (out[r.status] ?? 0) + 1;
      return out;
    },
    idsAfter: async (f, statuses, after, limit) =>
      rows.filter((r) => match(r, f, statuses) && (!after || r.id > after)).map((r) => r.id).sort().slice(0, limit),
    count: async (f, statuses) => rows.filter((r) => match(r, f, statuses)).length,
    candidates: async (ids) => rows.filter((r) => ids.includes(r.id)),
    apply: async (a) => {
      let n = 0;
      for (const r of rows) {
        if (!a.ids.includes(r.id) || !a.statuses.includes(r.status)) continue;
        if (a.action === "retrack") r.topicId = a.targetTopicId as string;
        else if (a.action === "verify") Object.assign(r, { status: "published", verified: true });
        else r.status = "retired";
        n++;
      }
      return n;
    },
  };
  const api = createQuestionAdmin({
    store,
    audit: { record: async (e) => void audit.push(e), recordIn: async () => {} },
    syllabus: {
      topicsForExam: async (code) => (code === "ssc-cgl" ? [{ id: T1, subject: { code: "gs" } }] : []),
      topic: async (id) => (id === T1 || id === T2 ? { name: "Topic", subject: { name: "GS" }, examCodes: ["ssc-cgl"] } : null),
    },
    now: () => new Date("2026-12-02T00:00:00Z"),
  });
  return { api, rows, audit };
}

const q = (n: number, over: Partial<Mem> = {}): Mem => ({
  id: `00000000-0000-7000-8000-${String(n).padStart(12, "0")}`,
  status: "in_review",
  topicId: T1,
  hasSource: true,
  hasKey: true,
  verified: false,
  stem: `Question ${n}`,
  createdBy: null,
  ...over,
});

describe("question catalogue and bulk actions (r22)", () => {
  it("lists by track through its topics and reports status counts", async () => {
    const { api } = setup([q(1), q(2, { status: "published" }), q(3, { topicId: T2 })]);
    const page = await api.list({ examCode: "ssc-cgl" }, 0, 25, null);
    expect(page.total).toBe(2);
    expect(page.counts).toEqual({ in_review: 1, published: 1 });
    expect(page.items[0]?.topicLabel).toBe("ssc-cgl · GS · Topic");
    expect((await api.list({ examCode: "unknown-exam" }, 0, 25, null)).items).toEqual([]);
  });

  it("a content editor only ever sees and acts on their own questions", async () => {
    const mine = "00000000-0000-7000-8000-0000000000ee";
    const { api, rows } = setup([q(1, { createdBy: mine }), q(2, { createdBy: "someone-else" })]);
    expect((await api.list({}, 0, 25, mine)).total).toBe(1);
    const r = await api.bulk(reviewer, { action: "reject", filter: {}, limit: 100, note: "Not needed", dryRun: false }, mine);
    expect(r.changed).toBe(1);
    expect(rows.find((x) => x.createdBy === "someone-else")?.status).toBe("in_review");
  });

  it("verify skips items without a source or answer, says why, and audits what changed", async () => {
    const { api, rows, audit } = setup([q(1), q(2, { hasSource: false }), q(3, { hasKey: false }), q(4, { status: "published", verified: true })]);
    const r = await api.bulk(reviewer, { action: "verify", ids: rows.map((x) => x.id), limit: 100, dryRun: false }, null);
    expect(r.changed).toBe(1);
    expect(r.skipped).toEqual(
      expect.arrayContaining([
        { reason: "No source cited", count: 1 },
        { reason: "No marked answer", count: 1 },
        { reason: "Already verified", count: 1 },
      ]),
    );
    expect(audit.at(-1)).toMatchObject({ action: "content.bulk_verify", after: { changed: 1 } });
  });

  it("a dry run on a filter counts what would change and changes nothing", async () => {
    const { api, rows } = setup([q(1), q(2), q(3, { status: "draft" }), q(4, { status: "published", verified: true })]);
    const r = await api.bulk(reviewer, { action: "verify", filter: {}, limit: 100, dryRun: true }, null);
    expect(r).toMatchObject({ dryRun: true, matched: 3, changed: 0 });
    expect(r.skipped).toEqual([{ reason: "Already verified or rejected", count: 1 }]);
    expect(rows.filter((x) => x.status === "published")).toHaveLength(1);
  });

  it("marks a live question nobody has checked as verified, once (D-2026-12-30-02)", async () => {
    const { api, rows } = setup([q(1, { status: "published" })]);
    const run = () => api.bulk(reviewer, { action: "verify", filter: {}, limit: 100, dryRun: false }, null);
    expect((await run()).changed).toBe(1);
    expect(rows[0]).toMatchObject({ status: "published", verified: true });
    expect((await run()).changed).toBe(0);
  });

  it("walks a filter in chunks and is safe to repeat", async () => {
    const { api, rows } = setup([q(1), q(2), q(3), q(4), q(5)]);
    let after: string | null = null;
    let changed = 0;
    for (let i = 0; i < 10; i++) {
      const r: Awaited<ReturnType<typeof api.bulk>> = await api.bulk(reviewer, { action: "verify", filter: {}, afterId: after, limit: 2, dryRun: false }, null);
      changed += r.changed;
      if (r.done) break;
      after = r.nextAfterId;
    }
    expect(changed).toBe(5);
    const again = await api.bulk(reviewer, { action: "verify", filter: {}, limit: 100, dryRun: false }, null);
    expect(again).toMatchObject({ matched: 0, changed: 0, done: true });
    expect(rows.every((x) => x.status === "published")).toBe(true);
  });

  it("reject needs a note; retrack needs a real topic and skips items already there", async () => {
    const { api, rows } = setup([q(1), q(2, { topicId: T2 })]);
    await expect(api.bulk(reviewer, { action: "reject", ids: [rows[0]?.id ?? ""], limit: 100, dryRun: false }, null)).rejects.toMatchObject({ code: "REVIEW_NOTE_REQUIRED" });
    await expect(api.bulk(reviewer, { action: "retrack", ids: [rows[0]?.id ?? ""], limit: 100, dryRun: false }, null)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(
      api.bulk(reviewer, { action: "retrack", ids: [rows[0]?.id ?? ""], targetTopicId: "00000000-0000-7000-8000-00000000ffff", limit: 100, dryRun: false }, null),
    ).rejects.toMatchObject({ code: "TOPIC_NOT_FOUND" });
    const r = await api.bulk(reviewer, { action: "retrack", ids: rows.map((x) => x.id), targetTopicId: T2, limit: 100, dryRun: false }, null);
    expect(r.changed).toBe(1);
    expect(r.skipped).toEqual([{ reason: "Already in that topic", count: 1 }]);
  });
});

describe("question draft rules for source facts and pictures (r22)", () => {
  const base = {
    topicId: T1,
    stem: "Which year was the Battle of Adyar fought?",
    options: [
      { id: "a", text: "1744" },
      { id: "b", text: "1746" },
    ],
    correctOptionIds: ["b"],
    explanationMarkdown: "It was fought in 1746.",
    difficulty: 3,
    language: "en" as const,
  };

  it("a past-paper question needs year, number, answer key and a link", () => {
    const p = questionProblems({ ...base, source: { citation: "TNPSC 2019", kind: "pyq" }, pyq: { examCode: "tnpsc-group-4", year: 2019 } });
    expect(p).toEqual(
      expect.arrayContaining([
        "A past-paper question needs its question number.",
        "A past-paper question needs the official answer key it was checked against.",
        "Add the link to the official page or paper.",
      ]),
    );
    expect(
      questionProblems({
        ...base,
        source: { citation: "TNPSC 2019", kind: "pyq", url: "https://www.tnpsc.gov.in/q.pdf", answerKeySource: "https://www.tnpsc.gov.in/k.pdf" },
        pyq: { examCode: "tnpsc-group-4", year: 2019, number: 12 },
      }),
    ).toEqual([]);
  });

  it("pictures must be on Cloudinary and carry alt text; an option may be a picture alone", () => {
    const src = { citation: "Own", kind: "original" as const };
    expect(questionProblems({ ...base, imageUrl: "https://evil.example/x.png", imageAlt: "A map", source: src })).toContain(
      "The question picture must be uploaded through Desk.",
    );
    expect(questionProblems({ ...base, imageUrl: "https://res.cloudinary.com/x/image/upload/a.webp", source: src })).toContain(
      "Describe the question picture for screen readers.",
    );
    const imageOnly = { ...base, options: [{ id: "a", text: "", imageUrl: "https://res.cloudinary.com/x/image/upload/a.webp", imageAlt: "Triangle" }, { id: "b", text: "Circle" }], source: src };
    expect(questionProblems(imageOnly)).toEqual([]);
  });
});
