import { describe, expect, it } from "vitest";
import { DomainError } from "../../src/shared/index.js";
import {
  coverage, gapPercent, mayPublish, publishByExam,
  type BulkKind, type ContentOpsDeps, type ContentOpsStore, type RawCoverage,
} from "../../src/modules/content/application/content-ops.js";
import { undoAutomation, type AutomationDeps, type AutomationStore, type LogRow } from "../../src/modules/content/application/paper-automation.js";

const base = (over: Partial<RawCoverage>): RawCoverage => ({
  examCode: "x", name: "X", topics: 0, topicsHeld: 0, topicsWithLessons: 0, lessonsInReview: 0, topicsWithQuestions: 0,
  questionsInReview: 0, questionsPublished: 0, papersPending: 0, papersAutoChecked: 0, papersApproved: 0, pyqPublished: 0, ...over,
});

function world() {
  const waiting: Record<BulkKind, string[]> = { topics: ["t1", "t2", "t3"], lessons: ["l1"], questions: ["q1", "q2"] };
  const live: Record<BulkKind, string[]> = { topics: [], lessons: [], questions: [] };
  const logs: { id: number; kind: string; payload: Record<string, unknown> }[] = [];
  const audits: string[] = [];
  const store: ContentOpsStore = {
    coverage: async () => [
      base({ examCode: "ca-final", name: "CA Final", topics: 10, topicsWithLessons: 10, topicsWithQuestions: 10 }),
      base({ examCode: "upsc-cse", name: "UPSC Civil Services", topics: 0, papersPending: 40 }),
      base({ examCode: "ctet", name: "CTET", topics: 10, topicsWithLessons: 5, topicsWithQuestions: 0, lessonsInReview: 3 }),
      base({ examCode: "tn-tet", name: "TN TET", topics: 10, topicsWithLessons: 5, topicsWithQuestions: 0, lessonsInReview: 9 }),
    ],
    examName: async (c) => (c === "ctet" ? "CTET" : null),
    waiting: async (kind, _exam, limit) => ({ ids: waiting[kind].slice(0, limit), total: waiting[kind].length }),
    publish: async (kind, ids) => {
      const moved = ids.filter((i) => waiting[kind].includes(i));
      waiting[kind] = waiting[kind].filter((i) => !moved.includes(i));
      live[kind].push(...moved);
      return moved;
    },
    revert: async (kind, ids) => {
      const back = ids.filter((i) => live[kind].includes(i));
      live[kind] = live[kind].filter((i) => !back.includes(i));
      waiting[kind].push(...back);
      return back.length;
    },
    log: async (e) => { logs.push({ id: logs.length + 1, kind: e.kind, payload: e.payload }); return logs.length; },
  };
  const d: ContentOpsDeps = { store, audit: { record: async (e) => { audits.push(e.action); } }, now: () => new Date("2026-12-04T10:00:00Z"), newId: () => "11111111-2222-3333-4444-555555555555" };
  return { d, waiting, live, logs, audits, store };
}
const actor = { userId: "u1", role: "ADMIN" };
const body = (over: Record<string, unknown> = {}) => ({ kind: "topics" as BulkKind, examCode: "ctet", limit: 2, dryRun: false, confirmReviewed: true, ...over });

describe("content coverage", () => {
  it("scores the gap and sorts the largest first, then the most waiting work", async () => {
    expect(gapPercent(base({ topics: 0 }))).toBe(100);
    expect(gapPercent(base({ topics: 10, topicsWithLessons: 10, topicsWithQuestions: 10 }))).toBe(0);
    expect(gapPercent(base({ topics: 10, topicsWithLessons: 5, topicsWithQuestions: 0 }))).toBe(75);
    const { d } = world();
    const rows = (await coverage(d)).items.map((r) => r.examCode);
    expect(rows).toEqual(["upsc-cse", "tn-tet", "ctet", "ca-final"]); // tn-tet has more lessons waiting than ctet at the same gap
  });
});

describe("bulk publishing by exam", () => {
  it("only OPS or ADMIN may publish topics, and only ADMIN lessons or questions", () => {
    expect(mayPublish("topics", ["OPS"])).toBe(true);
    expect(mayPublish("lessons", ["OPS"])).toBe(false);
    expect(mayPublish("questions", ["REVIEWER", "OPS"])).toBe(false);
    expect(mayPublish("questions", ["ADMIN"])).toBe(true);
  });

  it("refuses an OPS member for lessons and an unknown exam, before touching anything", async () => {
    const { d, live } = world();
    await expect(publishByExam(d, actor, ["OPS"], body({ kind: "lessons" }))).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(publishByExam(d, actor, ["ADMIN"], body({ examCode: "nope" }))).rejects.toMatchObject({ code: "EXAM_NOT_FOUND" });
    expect(live.lessons).toEqual([]);
  });

  it("a dry run counts and changes nothing; a real run needs the confirmation", async () => {
    const { d, live, logs } = world();
    const dry = await publishByExam(d, actor, ["ADMIN"], body({ dryRun: true, confirmReviewed: false }));
    expect(dry).toMatchObject({ dryRun: true, matched: 3, changed: 0, remaining: 3, logId: null });
    await expect(publishByExam(d, actor, ["ADMIN"], body({ confirmReviewed: false }))).rejects.toBeInstanceOf(DomainError);
    expect(live.topics).toEqual([]);
    expect(logs).toEqual([]);
  });

  it("publishes in chunks, logs the ids of each chunk and audits; running the last chunk again changes nothing", async () => {
    const { d, live, logs, audits } = world();
    const first = await publishByExam(d, actor, ["ADMIN"], body());
    expect(first).toMatchObject({ changed: 2, remaining: 1, logId: 1 });
    const second = await publishByExam(d, actor, ["ADMIN"], body());
    expect(second).toMatchObject({ changed: 1, remaining: 0, logId: 2 });
    const third = await publishByExam(d, actor, ["ADMIN"], body());
    expect(third).toMatchObject({ changed: 0, remaining: 0, logId: null });
    expect(live.topics).toEqual(["t1", "t2", "t3"]);
    expect(logs.map((l) => [l.kind, l.payload.ids])).toEqual([["bulk_topics_published", ["t1", "t2"]], ["bulk_topics_published", ["t3"]]]);
    expect(audits).toEqual(["content.bulk_published.topics", "content.bulk_published.topics"]);
  });

  it("questions keep the learner label wording in the note", async () => {
    const { d } = world();
    const r = await publishByExam(d, actor, ["ADMIN"], body({ kind: "questions" }));
    expect(r.note).toContain("Practice set, not official");
  });
});

describe("undo from the Automation log", () => {
  it("puts exactly the logged ids back, once", async () => {
    const { d: ops, live, waiting, logs, store } = world();
    await publishByExam(ops, actor, ["ADMIN"], body({ kind: "lessons", limit: 5 }));
    expect(live.lessons).toEqual(["l1"]);
    const rows: LogRow[] = logs.map((l) => ({ id: l.id, kind: l.kind as LogRow["kind"], ref: "b", examCode: "ctet", summary: "s", payload: l.payload, createdAt: new Date(), undoneAt: null }));
    const marked: number[] = [];
    const autoStore = {
      logRows: async (ids: number[]) => rows.filter((r) => ids.includes(r.id)),
      markUndone: async (id: number) => { marked.push(id); rows.find((r) => r.id === id)!.undoneAt = new Date(); },
    } as unknown as AutomationStore;
    const d: AutomationDeps = {
      store: autoStore, settings: { int: async (_k, f) => f, text: async (_k, f) => f },
      audit: { record: async () => undefined }, now: () => new Date(), ops: store,
    };
    expect(await undoAutomation(d, actor, [1])).toEqual({ undone: 1, skipped: 0 });
    expect(live.lessons).toEqual([]);
    expect(waiting.lessons).toEqual(["l1"]);
    expect(await undoAutomation(d, actor, [1])).toEqual({ undone: 0, skipped: 1 }); // each entry at most once
    expect(marked).toEqual([1]);
  });
});
