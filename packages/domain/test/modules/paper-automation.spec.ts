import { describe, expect, it } from "vitest";
import {
  autoPublish, bulkUnpublish, bulkVerify, listAutomation, onQuestionReported, undoAutomation,
  type AutomationDeps, type AutomationStore, type LogRow,
} from "../../src/modules/content/application/paper-automation.js";

type Draft = { id: string; examCode: string; year: number | null; status: string; correctOptionId: string | null; answerKeySource: string | null; questionId: string | null; auto: boolean; verified: boolean; down: boolean; topic: string | null };

function world(setting = 1) {
  const drafts: Draft[] = [
    { id: "d1", examCode: "tnpsc-group-4", year: 2024, status: "pending", correctOptionId: "A", answerKeySource: "https://www.tnpsc.gov.in/k.pdf", questionId: null, auto: false, verified: false, down: false, topic: "t1" },
    { id: "d2", examCode: "tnpsc-group-4", year: 2024, status: "pending", correctOptionId: null, answerKeySource: null, questionId: null, auto: false, verified: false, down: false, topic: "t1" },
    { id: "d3", examCode: "upsc-cse", year: 2023, status: "pending", correctOptionId: "B", answerKeySource: "https://upsc.gov.in/k.pdf", questionId: null, auto: false, verified: false, down: false, topic: null },
  ];
  const log: LogRow[] = [];
  const papers = [{ id: "pp1", title: "GS Paper II QP CSM 25", status: "hidden" as "hidden" | "published" }];
  const reports: Record<string, Set<string>> = {};
  const audits: string[] = [];
  const store: AutomationStore = {
    publishableAutoChecked: async (limit) => drafts.filter((x) => x.status === "pending" && x.correctOptionId && x.answerKeySource && !x.down).slice(0, limit).map((x) => x.id),
    publish: async (id, at) => { const x = drafts.find((r) => r.id === id)!; x.status = "approved"; x.auto = true; x.questionId = x.topic ? `q-${id}` : null; void at; return { examCode: x.examCode, questionId: x.questionId }; },
    autoDraftOfQuestion: async (qid) => { const x = drafts.find((r) => r.questionId === qid && r.auto); return x ? { draftId: x.id, verified: x.verified, takenDown: x.down } : null; },
    reporters: async (qid) => reports[qid]?.size ?? 0,
    takeDown: async (id) => { const x = drafts.find((r) => r.id === id)!; if (x.status !== "approved") return null; x.status = "pending"; x.down = true; return { examCode: x.examCode, questionId: x.questionId }; },
    republish: async (id) => { const x = drafts.find((r) => r.id === id)!; x.status = "approved"; x.down = false; return true; },
    matching: async (f) => drafts.filter((x) => x.auto && x.status === "approved" && (!f.examCode || x.examCode === f.examCode) && (!f.year || x.year === f.year) && (!f.onlyUnverified || !x.verified)).map((x) => x.id),
    verify: async (ids) => { for (const id of ids) drafts.find((r) => r.id === id)!.verified = true; return ids.length; },
    log: async (e) => { log.push({ id: log.length + 1, ...e, createdAt: new Date("2026-12-02T21:30:00Z"), undoneAt: null }); },
    listLog: async (f) => { const items = log.filter((r) => (!f.kind || r.kind === f.kind) && (f.undone === undefined || (r.undoneAt !== null) === f.undone)); return { items: items.slice(f.offset, f.offset + f.limit), total: items.length }; },
    logRows: async (ids) => log.filter((r) => ids.includes(r.id)),
    markUndone: async (id, _by, at) => { log.find((r) => r.id === id)!.undoneAt = at; },
    clearTopic: async (id) => { drafts.find((r) => r.id === id)!.topic = null; return true; },
    undoAlert: async () => true,
    publishablePapers: async () => papers.filter((p) => p.status === "hidden").map((p) => ({ id: p.id, examCode: "upsc-cse", title: p.title })),
    setPaperStatus: async (id, status) => { const p = papers.find((x) => x.id === id)!; if (p.status === status) return false; p.status = status; return true; },
  };
  const d: AutomationDeps = {
    store,
    settings: { int: async (k, f) => (k === "papers.auto_publish" ? setting : f), text: async (_k, f) => f },
    audit: { record: async (e) => { audits.push(e.action); } },
    now: () => new Date("2026-12-02T21:30:00Z"),
  };
  return { d, drafts, log, reports, audits, papers };
}
const actor = { userId: "u1", role: "OPS" };

describe("automatic publishing of auto-checked official questions", () => {
  it("does nothing while the setting is off", async () => {
    const { d, drafts } = world(0);
    expect(await autoPublish(d, { limit: 50 })).toEqual({ enabled: false, published: 0 });
    expect(drafts.every((x) => x.status === "pending")).toBe(true);
  });

  it("publishes only drafts with an official key answer, and the ready official papers, and logs each", async () => {
    const { d, drafts, log, papers } = world();
    expect(await autoPublish(d, { limit: 50 })).toEqual({ enabled: true, published: 2 });
    expect(drafts.map((x) => x.status)).toEqual(["approved", "pending", "approved"]);
    expect(papers[0]!.status).toBe("published");
    expect(log.map((r) => [r.kind, r.ref])).toEqual([["question_published", "d1"], ["question_published", "d3"], ["paper_published", "pp1"]]);
  });

  it("two different learners reporting an unverified auto-published question take it down", async () => {
    const { d, drafts, reports, log } = world();
    await autoPublish(d, { limit: 50 });
    reports["q-d1"] = new Set(["a"]);
    expect(await onQuestionReported(d, "q-d1")).toBe(false);
    reports["q-d1"].add("b");
    expect(await onQuestionReported(d, "q-d1")).toBe(true);
    expect(drafts[0]!.status).toBe("pending");
    expect(log.at(-1)).toMatchObject({ kind: "question_taken_down", ref: "d1" });
    expect(await onQuestionReported(d, "q-unknown")).toBe(false);
  });

  it("a verified question is not taken down by reports", async () => {
    const { d, drafts, reports } = world();
    await autoPublish(d, { limit: 50 });
    await bulkVerify(d, actor, { examCode: "tnpsc-group-4" });
    reports["q-d1"] = new Set(["a", "b", "c"]);
    expect(await onQuestionReported(d, "q-d1")).toBe(false);
    expect(drafts[0]!.status).toBe("approved");
  });

  it("bulk verify and unpublish filter by exam and year, and are audited", async () => {
    const { d, drafts, audits } = world();
    await autoPublish(d, { limit: 50 });
    expect(await bulkVerify(d, actor, { examCode: "upsc-cse", year: 2023 })).toEqual({ count: 1 });
    expect(await bulkUnpublish(d, actor, { examCode: "tnpsc-group-4" })).toEqual({ count: 1 });
    expect(drafts[0]!.status).toBe("pending");
    expect(audits).toEqual(["paper_question.bulk_verified", "paper_question.bulk_unpublished"]);
  });

  it("the automation log lists actions and undo reverses them once", async () => {
    const { d, drafts } = world();
    await autoPublish(d, { limit: 50 });
    const page = await listAutomation(d, { limit: 10, offset: 0 });
    expect(page.total).toBe(3);
    const out = await undoAutomation(d, actor, [1, 1, 99]);
    expect(out).toEqual({ undone: 1, skipped: 1 });
    expect(drafts[0]!.status).toBe("pending");
    expect(await undoAutomation(d, actor, [1])).toEqual({ undone: 0, skipped: 1 });
  });
});
