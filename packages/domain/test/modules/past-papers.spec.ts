import { describe, expect, it } from "vitest";
import { createPapers, isOfficialPaperUrl, type PaperFilter, type PaperInput, type PaperRow, type PaperStore } from "../../src/modules/content/index.js";

const good: PaperInput = {
  examCode: "tnpsc-group-4",
  title: "Group 4 Services 2024 General Studies",
  year: 2024,
  kind: "question_paper",
  language: "both",
  sourceUrl: "https://www.tnpsc.gov.in/Document/qpapers/2024_group4.pdf",
  sourcePage: "https://www.tnpsc.gov.in/English/previous-questions.html",
  fileUrl: "https://res.cloudinary.com/dekitmlm7/raw/upload/v1/heymey/papers/abc.pdf",
  bytes: 1234,
  sha256: "a".repeat(64),
};

const actor = { userId: "00000000-0000-7000-8000-000000000001", role: "OPS" };

function setup() {
  const rows = new Map<string, PaperRow>();
  const audit: { action: string; after?: unknown }[] = [];
  let n = 0;
  const match = (r: PaperRow, f: PaperFilter) =>
    (!f.status || r.status === f.status) &&
    (!f.examCode || r.examCode === f.examCode) &&
    (!f.year || r.year === f.year) &&
    (!f.kind || r.kind === f.kind) &&
    (!f.q || r.title.toLowerCase().includes(f.q.toLowerCase()));
  const store: PaperStore = {
    list: async (f) => [...rows.values()].filter((r) => (!f.status || r.status === f.status) && (!f.examCode || r.examCode === f.examCode)),
    upsert: async (p, at) => {
      const old = [...rows.values()].find((r) => r.sourceUrl === p.sourceUrl);
      if (!old) {
        rows.set(`p${++n}`, { ...p, id: `p${n}`, status: "hidden", reviewedAt: null, fetchedAt: at });
        return "created";
      }
      if (old.sha256 === p.sha256) return "unchanged";
      Object.assign(old, { fileUrl: p.fileUrl, sha256: p.sha256 });
      return "updated";
    },
    setStatus: async (id, s, _by, at) => {
      const r = rows.get(id);
      if (!r) return false;
      r.status = s;
      if (s === "published") r.reviewedAt = at ?? null;
      return true;
    },
    counts: async () => ({
      published: [...rows.values()].filter((r) => r.status === "published").length,
      hidden: [...rows.values()].filter((r) => r.status === "hidden").length,
    }),
    page: async (f, offset, limit) => {
      const all = [...rows.values()].filter((r) => match(r, f));
      return { items: all.slice(offset, offset + limit), total: all.length };
    },
    facets: async () => ({
      examCodes: [...new Set([...rows.values()].map((r) => r.examCode))].map((code) => ({ code, count: [...rows.values()].filter((r) => r.examCode === code).length })),
      years: [...new Set([...rows.values()].flatMap((r) => (r.year === null ? [] : [r.year])))],
    }),
    idsAfter: async (f, after, limit) =>
      [...rows.values()]
        .filter((r) => match(r, f) && (!after || r.id > after))
        .map((r) => r.id)
        .sort()
        .slice(0, limit),
    count: async (f) => [...rows.values()].filter((r) => match(r, f)).length,
    byIds: async (ids) => ids.flatMap((id) => (rows.has(id) ? [rows.get(id) as PaperRow] : [])),
    setStatuses: async (ids, s, _by, at) => {
      let changed = 0;
      for (const id of ids) {
        const r = rows.get(id);
        if (r && r.status !== s) {
          r.status = s;
          if (s === "published") r.reviewedAt = at;
          changed++;
        }
      }
      return changed;
    },
  };
  const papers = createPapers({ store, audit: { record: async (e) => void audit.push(e), recordIn: async () => {} }, now: () => new Date("2026-12-02T00:00:00Z") });
  return { papers, rows, audit };
}

describe("Past papers (BOLT-0136)", () => {
  it("accepts only tnpsc.gov.in sources stored on Cloudinary", async () => {
    const { papers: p } = setup();
    expect(isOfficialPaperUrl("https://www.tnpsc.gov.in/x.pdf")).toBe(true);
    expect(isOfficialPaperUrl("https://drive.google.com/file/d/1")).toBe(false);
    const r = await p.ingest([
      good,
      { ...good, sourceUrl: "https://www.tnpscjob.com/q.pdf" },
      { ...good, sourceUrl: "https://www.tnpsc.gov.in/b.pdf", fileUrl: "https://drive.google.com/x" },
    ]);
    expect(r).toMatchObject({ created: 1, refused: ["https://www.tnpscjob.com/q.pdf", "https://www.tnpsc.gov.in/b.pdf"] });
  });

  it("new papers start hidden; repeats are unchanged; a changed file is updated", async () => {
    const { papers: p } = setup();
    await p.ingest([good]);
    expect(await p.published(null, null)).toEqual([]);
    expect((await p.ingest([good])).unchanged).toBe(1);
    expect((await p.ingest([{ ...good, sha256: "b".repeat(64) }])).updated).toBe(1);
    await p.setStatus(actor, "p1", "published");
    expect((await p.published("tnpsc-group-4", null)).map((x) => x.title)).toEqual([good.title]);
    // No exam chosen: an empty list, never every exam's papers.
    expect(await p.published(null, null)).toEqual([]);
    expect(await p.published("ssc-cgl", null)).toEqual([]);
    await expect(p.setStatus(actor, "nope", "published")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("Desk papers across tracks and bulk publish (r22)", () => {
  const many = (): PaperInput[] => [
    good,
    { ...good, examCode: "ssc-cgl", title: "SSC CGL 2023 Tier 1", year: 2023, sourceUrl: "https://ssc.gov.in/q/2023.pdf", sourcePage: "https://ssc.gov.in/papers" },
    { ...good, examCode: "ibps-po", title: "IBPS PO 2022 prelims", year: 2022, sourceUrl: "https://ibps.in/q/2022.pdf", sourcePage: "https://ibps.in/papers" },
    { ...good, title: "Undated key", year: null, kind: "answer_key", sourceUrl: "https://www.tnpsc.gov.in/k.pdf" },
  ];

  it("lists papers of every track with filters, totals and the choices that exist", async () => {
    const { papers } = setup();
    await papers.ingest(many());
    const all = await papers.deskList({}, 0, 2);
    expect(all.total).toBe(4);
    expect(all.items).toHaveLength(2);
    expect(all.facets.examCodes.map((c) => c.code).sort()).toEqual(["ibps-po", "ssc-cgl", "tnpsc-group-4"]);
    expect(all.facets.years.sort()).toEqual([2022, 2023, 2024]);
    const ssc = await papers.deskList({ examCode: "ssc-cgl", year: 2023 }, 0, 25);
    expect(ssc.items.map((p) => p.title)).toEqual(["SSC CGL 2023 Tier 1"]);
  });

  it("a dry run counts and changes nothing; publishing needs the confirmation", async () => {
    const { papers, rows } = setup();
    await papers.ingest(many());
    const dry = await papers.bulk(actor, { action: "publish", filter: {}, limit: 100, confirmReviewed: false, dryRun: true });
    expect(dry).toMatchObject({ dryRun: true, matched: 3, changed: 0, done: true });
    expect([...rows.values()].every((r) => r.status === "hidden")).toBe(true);
    await expect(papers.bulk(actor, { action: "publish", filter: {}, limit: 100, confirmReviewed: false, dryRun: false })).rejects.toMatchObject({
      code: "PAPER_REVIEW_NOT_CONFIRMED",
    });
  });

  it("publishes only ready papers, records the reviewer, audits, and skips the rest with a reason", async () => {
    const { papers, rows, audit } = setup();
    await papers.ingest(many());
    const r = await papers.bulk(actor, { action: "publish", ids: [...rows.keys()], limit: 100, confirmReviewed: true, dryRun: false });
    expect(r.changed).toBe(3);
    expect(r.skipped).toEqual([{ reason: "Year is not known", count: 1 }]);
    expect([...rows.values()].filter((p) => p.status === "published" && p.reviewedAt)).toHaveLength(3);
    expect(audit.at(-1)).toMatchObject({ action: "papers.bulk_publish" });
    const again = await papers.bulk(actor, { action: "publish", ids: [...rows.keys()], limit: 100, confirmReviewed: true, dryRun: false });
    expect(again.changed).toBe(0);
    expect(again.skipped.find((s) => s.reason === "Already published")?.count).toBe(3);
  });

  it("works through a filter in chunks until done", async () => {
    const { papers, rows } = setup();
    await papers.ingest(many());
    let after: string | null = null;
    let total = 0;
    let rounds = 0;
    for (;;) {
      const r: Awaited<ReturnType<typeof papers.bulk>> = await papers.bulk(actor, { action: "publish", filter: {}, afterId: after, limit: 2, confirmReviewed: true, dryRun: false });
      total += r.changed;
      rounds++;
      if (r.done) break;
      after = r.nextAfterId;
    }
    expect(total).toBe(3);
    expect(rounds).toBeGreaterThan(1);
    expect([...rows.values()].filter((p) => p.status === "published")).toHaveLength(3);
  });

  it("refuses to publish one undated paper and unpublishes a chosen set", async () => {
    const { papers, rows } = setup();
    await papers.ingest(many());
    const undated = [...rows.values()].find((r) => r.year === null)?.id ?? "";
    await expect(papers.setStatus(actor, undated, "published")).rejects.toMatchObject({ code: "PAPER_NOT_READY" });
    await papers.bulk(actor, { action: "publish", ids: [...rows.keys()], limit: 100, confirmReviewed: true, dryRun: false });
    const back = await papers.bulk(actor, { action: "unpublish", filter: { examCode: "tnpsc-group-4" }, limit: 100, confirmReviewed: false, dryRun: false });
    expect(back.changed).toBe(1);
    expect(await papers.published("tnpsc-group-4", null)).toEqual([]);
    expect((await papers.published("ssc-cgl", null)).map((p) => p.examCode)).toEqual(["ssc-cgl"]);
    expect((await papers.published("ibps-po", null)).map((p) => p.examCode)).toEqual(["ibps-po"]);
  });
});
