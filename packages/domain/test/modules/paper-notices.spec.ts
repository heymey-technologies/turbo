import { describe, expect, it } from "vitest";
import { AUTOMATION_ACTOR_ID, ingestNotices, type ExamAlertsDeps, type NoticeInput } from "../../src/modules/exams/application/exam-alerts.js";

function deps() {
  const rows = new Map<string, { watchUrl: string; title: string | null; diffSummary: string | null }>();
  const d = {
    clock: { now: () => new Date("2026-12-01T00:00:00Z") },
    repo: {
      insertChange: async (i: { watchUuid: string; changeId: string; watchUrl: string; title: string | null; diffSummary: string | null }) => {
        const k = `${i.watchUuid}|${i.changeId}`;
        if (rows.has(k)) return "duplicate" as const;
        rows.set(k, i);
        return "created" as const;
      },
    },
  } as unknown as ExamAlertsDeps;
  return { d, rows };
}

const notice = { kind: "notification" as const, examCode: "ssc-cgl", title: "Notice of CGL 2026", sourcePage: "https://ssc.gov.in/notices", pdfUrl: "https://ssc.gov.in/a.pdf", dates: ["2026-12-30"] };

describe("ingestNotices", () => {
  it("queues official notices as pending changes, once", async () => {
    const { d, rows } = deps();
    expect(await ingestNotices(d, [notice])).toEqual({ created: 1, duplicates: 0, refused: [] });
    expect(await ingestNotices(d, [notice])).toEqual({ created: 0, duplicates: 1, refused: [] });
    const row = [...rows.values()][0]!;
    expect(row.watchUrl).toBe("https://ssc.gov.in/a.pdf");
    expect(row.diffSummary).toContain("2026-12-30");
  });
  it("refuses a host that is not an official exam body", async () => {
    const { d, rows } = deps();
    const bad = { ...notice, pdfUrl: "https://coaching.example.com/a.pdf" };
    expect((await ingestNotices(d, [bad])).refused).toEqual(["https://coaching.example.com/a.pdf"]);
    expect(rows.size).toBe(0);
  });
  it("accepts the Tamil Nadu Teachers Recruitment Board (TN TET, TRB)", async () => {
    const { d } = deps();
    const trb = { ...notice, examCode: "tn-tet", sourcePage: "https://www.trb.tn.gov.in/", pdfUrl: "https://trb.tn.gov.in/admin/pdf/a.pdf" };
    expect(await ingestNotices(d, [trb])).toEqual({ created: 1, duplicates: 0, refused: [] });
  });
  it("says when the exam is not recognised", async () => {
    const { d, rows } = deps();
    await ingestNotices(d, [{ ...notice, examCode: null, dates: [] }]);
    expect([...rows.values()][0]!.diffSummary).toContain("pick it when you approve");
  });
});

describe("automatic Exam Alerts (D-2026-12-02-02)", () => {
  function autoDeps(enabled: boolean) {
    const { d, rows } = deps();
    const approved: { changeId: string; reviewerId: string; examCode: string; officialUrl: string; summary: string }[] = [];
    const logged: string[] = [];
    const repo = d.repo as unknown as Record<string, unknown>;
    repo.findChangeByKey = async (_w: string, key: string) => ({ id: `c-${key.slice(0, 6)}`, status: "pending" });
    repo.findChange = async (id: string) => ({ id, status: "pending" });
    repo.examIdByCode = async (code: string) => (code === "tnpsc-group-4" || code === "ssc-cgl" ? `e-${code}` : null);
    repo.approve = async (i: { changeId: string; reviewerId: string; alert: { examCode: string; officialUrl: string; summary: string } }) => {
      approved.push({ changeId: i.changeId, reviewerId: i.reviewerId, examCode: i.alert.examCode, officialUrl: i.alert.officialUrl, summary: i.alert.summary });
      return { change: { id: i.changeId, status: "approved" }, alert: { id: "alert-1" }, cycleId: null };
    };
    (d as unknown as Record<string, unknown>).events = { publish: async () => {} };
    (d as unknown as Record<string, unknown>).auto = { enabled: async () => enabled, log: async (ref: string) => { logged.push(ref); } };
    return { d, rows, approved, logged };
  }

  it("publishes a notice with an exam and dates from the official page, keeping the source link", async () => {
    const { d, approved, logged } = autoDeps(true);
    expect(await ingestNotices(d, [notice])).toMatchObject({ created: 1, published: 1 });
    expect(approved[0]).toMatchObject({ examCode: "ssc-cgl", officialUrl: "https://ssc.gov.in/a.pdf", reviewerId: AUTOMATION_ACTOR_ID });
    expect(approved[0]!.summary).toContain("2026-12-30");
    expect(logged).toEqual(["alert-1"]);
  });

  it("leaves it pending when off, with no dates, no exam, an unknown exam or a syllabus link", async () => {
    for (const [enabled, n] of [
      [false, notice], [true, { ...notice, dates: [] }], [true, { ...notice, examCode: null }],
      [true, { ...notice, examCode: "nope" }], [true, { ...notice, kind: "syllabus" as const }],
    ] as [boolean, NoticeInput][]) {
      const { d, approved } = autoDeps(enabled);
      expect((await ingestNotices(d, [n])).published ?? 0).toBe(0);
      expect(approved).toEqual([]);
    }
  });
});
