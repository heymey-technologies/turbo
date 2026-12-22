import { describe, expect, it } from "vitest";
import { mainsPart, paperSet, type PaperQuestionsDeps } from "../../src/modules/content/application/paper-questions.js";

const U = "https://upsc.gov.in/sites/default/files/";
const C = "https://res.cloudinary.com/x/raw/upload/";
const rows = [
  { id: "p1", examCode: "upsc-cse", year: 2025, kind: "question_paper", language: "en", status: "published", title: "UPSC GENERAL STUDIES PAPER II QP CSM 25", fileUrl: `${C}a.pdf`, sourceUrl: `${U}GENERAL-STUDIES-PAPER-II-QP-CSM-25-010925.pdf` },
  { id: "p2", examCode: "upsc-cse", year: 2025, kind: "question_paper", language: "en", status: "published", title: "UPSC Essay QP CSM 25", fileUrl: `${C}b.pdf`, sourceUrl: `${U}ESSAY-QP-CSM-25.pdf` },
  { id: "p3", examCode: "upsc-cse", year: 2025, kind: "question_paper", language: "en", status: "published", title: "UPSC Anthropology Paper I QP CSM 25", fileUrl: `${C}c.pdf`, sourceUrl: `${U}ANTHROPOLOGY-PAPER-I-QP-CSM-25.pdf` },
  { id: "p4", examCode: "upsc-cse", year: 2025, kind: "question_paper", language: "en", status: "published", title: "UPSC CSP 25 GS Paper I", fileUrl: `${C}d.pdf`, sourceUrl: `${U}QP-CSP-25-GS-Paper-I.pdf` },
  { id: "p5", examCode: "upsc-cse", year: 2024, kind: "question_paper", language: "en", status: "published", title: "UPSC Essay QP CSM 24", fileUrl: `${C}e.pdf`, sourceUrl: `${U}ESSAY-QP-CSM-24.pdf` },
  { id: "p6", examCode: "upsc-cse", year: 2025, kind: "question_paper", language: "en", status: "hidden", title: "UPSC GS Paper III QP CSM 25", fileUrl: `${C}f.pdf`, sourceUrl: `${U}GS-PAPER-III-QP-CSM-25.pdf` },
];
const d = {
  prisma: {
    pastPaper: {
      findMany: async ({ where }: { where: { examCode: string; status: string; kind: string } }) =>
        rows.filter((r) => r.examCode === where.examCode && r.status === where.status && r.kind === where.kind),
    },
  },
  settings: { int: async (_k: string, f: number) => f, text: async (_k: string, f: string) => f },
  audit: { record: async () => {} },
} as unknown as PaperQuestionsDeps;

describe("descriptive paper sets (UPSC Mains)", () => {
  it("names the sub-papers", () => {
    expect(mainsPart("ESSAY-QP-CSM-25")).toEqual({ code: "essay", order: 0, label: "Essay" });
    expect(mainsPart("GENERAL STUDIES PAPER II QP CSM 25")).toMatchObject({ code: "gs2", label: "General Studies II" });
    expect(mainsPart("GS-PAPER-IV")).toMatchObject({ code: "gs4" });
    expect(mainsPart("Anthropology Paper I")).toMatchObject({ code: "optional", label: "Optional: Anthropology Paper I" });
    expect(mainsPart("Compulsory English")).toMatchObject({ code: "qualifying" });
  });

  it("lists every published mains sub-paper of a year in order, read-only, with the years available", async () => {
    const out = await paperSet(d, { examCode: "upsc-cse", stage: "mains", year: 2025 });
    expect(out.year).toBe(2025);
    expect(out.years).toEqual([2025, 2024]);
    expect(out.mock).toBe(false);
    expect(out.papers.map((p) => p.part)).toEqual(["essay", "gs2", "optional"]); // prelims and hidden files left out
    expect(out.papers[0]).toMatchObject({ id: "p2", fileUrl: `${C}b.pdf`, sourceUrl: `${U}ESSAY-QP-CSM-25.pdf` });
  });

  it("defaults to the latest year and is empty when nothing is published", async () => {
    expect((await paperSet(d, { examCode: "upsc-cse", stage: "mains" })).year).toBe(2025);
    expect(await paperSet(d, { examCode: "tnpsc-group-4", stage: "mains" })).toEqual({ examCode: "tnpsc-group-4", stage: "mains", year: null, years: [], mock: false, papers: [] });
  });
});

describe("learner label on auto-published questions", () => {
  it("marks only unverified auto-published items", async () => {
    const { forLearners, AUTO_LABEL } = await import("../../src/modules/content/application/paper-questions.js");
    const drafts = [
      { id: "a", examCode: "tnpsc-group-4", year: 2024, questionNo: 1, stem: "s", options: [], correctOptionId: "A", imageUrls: [], sourceUrl: "u", sourceTitle: "t", status: "approved" },
      { id: "b", examCode: "tnpsc-group-4", year: 2024, questionNo: 2, stem: "s", options: [], correctOptionId: "B", imageUrls: [], sourceUrl: "u", sourceTitle: "t", status: "approved" },
    ];
    const dd = {
      ...d,
      prisma: { paperQuestionDraft: { findMany: async () => drafts } },
      pipeline: { autoUnverified: async () => new Set(["b"]) },
    } as unknown as PaperQuestionsDeps;
    const out = await forLearners(dd, { examCode: "tnpsc-group-4", limit: 10 });
    expect(out.items.map((i) => [i.id, i.autoChecked, i.label])).toEqual([["a", false, null], ["b", true, AUTO_LABEL]]);
  });
});
