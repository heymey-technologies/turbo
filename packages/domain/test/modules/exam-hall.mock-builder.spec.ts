// R25 mock builder: pure composer rules and the build/coverage use cases over a fake store.
import { describe, expect, it } from "vitest";
import {
  autoMockCode,
  composeMocks,
  fitsSection,
  pickSection,
  stableHash,
  type ComposerSection,
  type ExistingAutoMock,
  type PoolQuestion,
} from "../../src/modules/exam-hall/domain/mock-composer.js";
import { buildMocks, mockCoverage, type MockBuilderStore, type PatternedExam } from "../../src/modules/exam-hall/application/build-mocks.js";
import { createExamHallModule } from "../../src/modules/exam-hall/index.js";
import type { SettingsPort } from "../../src/shared/settings.js";
import { FakeClock } from "@heymey/testing";

const q = (prefix: string, n: number, opts: { topics?: number; difficulty?: (i: number) => number } = {}): PoolQuestion[] =>
  Array.from({ length: n }, (_, i) => ({
    id: `${prefix}-q${String(i).padStart(3, "0")}`,
    topicId: `${prefix}-t${i % (opts.topics ?? 4)}`,
    topicCode: `${prefix}.topic-${i % (opts.topics ?? 4)}`,
    difficulty: opts.difficulty ? opts.difficulty(i) : (i % 5) + 1,
  }));

const SECTIONS: ComposerSection[] = [
  { code: "reasoning", name: "Reasoning", questionCount: 5, topicPrefixes: ["reasoning."] },
  { code: "quant", name: "Quantitative aptitude", questionCount: 5, topicPrefixes: ["quant."] },
];
const TARGETS = { full: 3, sectional: 2, freeFull: 2 };
const base = { examCode: "ssc-cgl", examName: "SSC CGL", sections: SECTIONS, existing: [] as ExistingAutoMock[], targets: TARGETS };

describe("mock composer (pure)", () => {
  it("stable hash is deterministic and spreads values", () => {
    expect(stableHash("a")).toBe(stableHash("a"));
    expect(stableHash("a")).not.toBe(stableHash("b"));
  });

  it("a section fits only questions under its prefixes; an empty prefix never fits", () => {
    expect(fitsSection({ topicPrefixes: ["reasoning."] }, { topicCode: "reasoning.analogies" })).toBe(true);
    expect(fitsSection({ topicPrefixes: ["reasoning."] }, { topicCode: "quant.ratio" })).toBe(false);
    expect(fitsSection({ topicPrefixes: [""] }, { topicCode: "quant.ratio" })).toBe(false);
    expect(fitsSection({ topicPrefixes: [] }, { topicCode: "quant.ratio" })).toBe(false);
  });

  it("codes name the exam, kind, section and number", () => {
    expect(autoMockCode("ssc-cgl", "full", 3)).toBe("auto-ssc-cgl-full-3");
    expect(autoMockCode("ssc-cgl", "sectional", 1, "quant")).toBe("auto-ssc-cgl-sec-quant-1");
  });

  it("full mocks when every section fills: no repeats inside a mock, first two free, then Pro", () => {
    const pool = [...q("reasoning", 40), ...q("quant", 40)];
    const plan = composeMocks({ ...base, pool });
    expect(plan.fullPossible).toBe(true);
    const full = plan.create.filter((m) => m.kind === "full");
    expect(full.map((m) => m.code)).toEqual(["auto-ssc-cgl-full-1", "auto-ssc-cgl-full-2", "auto-ssc-cgl-full-3"]);
    expect(full.map((m) => m.free)).toEqual([true, true, false]);
    expect(full[0]?.title).toBe("SSC CGL: full mock 1");
    for (const m of full) {
      const ids = m.sections.flatMap((s) => s.questionIds);
      expect(new Set(ids).size).toBe(10);
      expect(m.sections.map((s) => s.sectionCode)).toEqual(["reasoning", "quant"]);
      expect(m.sections[0]?.questionIds.every((id) => id.startsWith("reasoning"))).toBe(true);
    }
    const sectional = plan.create.filter((m) => m.kind === "sectional");
    expect(sectional.map((m) => m.code)).toEqual([
      "auto-ssc-cgl-sec-reasoning-1", "auto-ssc-cgl-sec-reasoning-2", "auto-ssc-cgl-sec-quant-1", "auto-ssc-cgl-sec-quant-2",
    ]);
    expect(sectional.every((m) => m.free && m.sections.length === 1)).toBe(true);
    expect(sectional[0]?.title).toBe("SSC CGL: Reasoning test 1");
    // Pool difficulty is (i % 5) + 1: 16 easy, 8 medium, 16 hard of 40. Five picks at 30% hard want 2 (1.5 rounds up).
    expect(plan.coverage).toEqual([
      { code: "reasoning", name: "Reasoning", needed: 5, available: 40, easy: 16, medium: 8, hard: 16, hardWanted: 2, hardShort: 0 },
      { code: "quant", name: "Quantitative aptitude", needed: 5, available: 40, easy: 16, medium: 8, hard: 16, hardWanted: 2, hardShort: 0 },
    ]);
  });

  it("is deterministic: the same inputs give the same mocks", () => {
    const pool = [...q("reasoning", 30), ...q("quant", 30)];
    expect(composeMocks({ ...base, pool })).toEqual(composeMocks({ ...base, pool: [...pool].reverse() }));
  });

  it("spreads mocks over the pool: with 40 questions per section, three mocks share nothing", () => {
    const pool = [...q("reasoning", 40), ...q("quant", 40)];
    const full = composeMocks({ ...base, pool }).create.filter((m) => m.kind === "full");
    const all = full.flatMap((m) => m.sections.flatMap((s) => s.questionIds));
    expect(new Set(all).size).toBe(all.length);
  });

  it("a section the pool cannot fill: no full mock, sectional tests only for the sections that fill", () => {
    const pool = [...q("reasoning", 12), ...q("quant", 3)];
    const plan = composeMocks({ ...base, pool });
    expect(plan.fullPossible).toBe(false);
    expect(plan.create.every((m) => m.kind === "sectional" && m.sections[0]?.sectionCode === "reasoning")).toBe(true);
    expect(plan.create).toHaveLength(2);
    expect(plan.coverage[1]).toMatchObject({ available: 3, needed: 5 });
  });

  it("an empty pool builds nothing", () => {
    expect(composeMocks({ ...base, pool: [] }).create).toEqual([]);
    expect(composeMocks({ ...base, sections: [], pool: q("reasoning", 20) })).toMatchObject({ create: [], fullPossible: false });
  });

  it("overlapping section pools: the scarcer section is filled first and a mock never repeats a question", () => {
    // General science questions also count as general awareness.
    const sections: ComposerSection[] = [
      { code: "ga", name: "General awareness", questionCount: 4, topicPrefixes: ["gs."] },
      { code: "sci", name: "General science", questionCount: 4, topicPrefixes: ["gs.science"] },
    ];
    const pool: PoolQuestion[] = [
      ...Array.from({ length: 4 }, (_, i) => ({ id: `sci-${i}`, topicId: "t-sci", topicCode: "gs.science-basics", difficulty: 3 })),
      ...Array.from({ length: 4 }, (_, i) => ({ id: `ga-${i}`, topicId: "t-ga", topicCode: "gs.history", difficulty: 3 })),
    ];
    const plan = composeMocks({ examCode: "rrb-group-d", examName: "RRB Group D", sections, pool, existing: [], targets: { full: 1, sectional: 0, freeFull: 1 } });
    expect(plan.fullPossible).toBe(true);
    const [m] = plan.create;
    expect(m?.sections.find((s) => s.sectionCode === "sci")?.questionIds.sort()).toEqual(["sci-0", "sci-1", "sci-2", "sci-3"]);
    expect(m?.sections.find((s) => s.sectionCode === "ga")?.questionIds.sort()).toEqual(["ga-0", "ga-1", "ga-2", "ga-3"]);
  });

  it("tops up to targets, keeps numbering, keeps free count, never touches mocks of other kinds", () => {
    const pool = [...q("reasoning", 40), ...q("quant", 40)];
    const first = composeMocks({ ...base, pool, targets: { full: 1, sectional: 0, freeFull: 2 } }).create;
    const existing: ExistingAutoMock[] = first.map((m, i) => ({ id: `id-${i}`, code: m.code, kind: m.kind, free: m.free, status: "published", sections: m.sections }));
    existing.push({ id: "old", code: "auto-ssc-cgl-full-7", kind: "full", free: false, status: "archived", sections: [] });
    const plan = composeMocks({ ...base, pool, existing, targets: { full: 3, sectional: 0, freeFull: 2 } });
    expect(plan.create.map((m) => [m.code, m.free])).toEqual([
      ["auto-ssc-cgl-full-8", true],
      ["auto-ssc-cgl-full-9", false],
    ]);
    expect(plan.archive).toEqual([]);
    // Already at target: nothing to do.
    const done = composeMocks({ ...base, pool, existing: [...existing, ...plan.create.map((m, i) => ({ id: `n-${i}`, code: m.code, kind: m.kind, free: m.free, status: "published", sections: m.sections }))], targets: { full: 3, sectional: 0, freeFull: 2 } });
    expect(done.create).toEqual([]);
  });

  it("archives a live mock whose question was unpublished, then builds a replacement", () => {
    const pool = [...q("reasoning", 40), ...q("quant", 40)];
    const [m] = composeMocks({ ...base, pool, targets: { full: 1, sectional: 0, freeFull: 1 } }).create;
    const gone = m!.sections[0]!.questionIds[0]!;
    const existing: ExistingAutoMock[] = [{ id: "m1", code: m!.code, kind: "full", free: true, status: "published", sections: m!.sections }];
    const plan = composeMocks({ ...base, pool: pool.filter((x) => x.id !== gone), existing, targets: { full: 1, sectional: 0, freeFull: 1 } });
    expect(plan.archive).toEqual(["m1"]);
    expect(plan.create).toHaveLength(1);
    expect(plan.create[0]).toMatchObject({ code: "auto-ssc-cgl-full-2", free: true });
    expect(plan.create[0]?.sections.flatMap((s) => s.questionIds)).not.toContain(gone);
  });

  it("pickSection: difficulty mix and topic rotation; not enough questions -> null", () => {
    const pool = q("quant", 100, { topics: 4, difficulty: (i) => (i % 5) + 1 });
    const ids = pickSection(pool, 10, new Set(), new Map(), "seed")!;
    const picked = pool.filter((x) => ids.includes(x.id));
    expect(new Set(picked.map((x) => x.topicId)).size).toBe(4);
    // Default mix 20 / 50 / 30 percent: 2 easy, 5 medium, 3 hard out of 10.
    expect(picked.filter((x) => x.difficulty <= 2)).toHaveLength(2);
    expect(picked.filter((x) => x.difficulty === 3)).toHaveLength(5);
    expect(picked.filter((x) => x.difficulty >= 4)).toHaveLength(3);
    // Easier first.
    const order = ids.map((id) => pool.find((x) => x.id === id)!.difficulty);
    expect(order).toEqual([...order].sort((a, b) => a - b));
    expect(pickSection(pool, 101, new Set(), new Map(), "s")).toBeNull();
    expect(pickSection(pool, 0, new Set(), new Map(), "s")).toBeNull();
    expect(pickSection(pool.slice(0, 3), 3, new Set([pool[0]!.id]), new Map(), "s")).toBeNull();
  });

  it("pickSection prefers least-used questions", () => {
    const pool = q("quant", 10, { topics: 1, difficulty: () => 3 });
    const usage = new Map(pool.slice(0, 5).map((x) => [x.id, 2]));
    expect(pickSection(pool, 5, new Set(), usage, "s")!.sort()).toEqual(pool.slice(5).map((x) => x.id).sort());
  });
});

describe("practice and one-section patterns", () => {
  it("titles say practice, and a one-section pattern gets no sectional tests", () => {
    const sections: ComposerSection[] = [{ code: "practice", name: "Practice", questionCount: 5, topicPrefixes: ["law."] }];
    const plan = composeMocks({ ...base, sections, pool: q("law", 30), practice: true });
    expect(plan.create.every((m) => m.kind === "full")).toBe(true);
    expect(plan.create[0]?.title).toBe("SSC CGL: practice test 1");
    expect(plan.create.map((m) => m.free)).toEqual([true, true, false]);
  });
});

// ---- use cases over a fake store

class FakeStore implements MockBuilderStore {
  mocks: (ExistingAutoMock & { examCode: string; paperId: string })[] = [];
  constructor(
    public examRows: { examCode: string; examName: string; pattern: PatternedExam | null }[],
    public pools: Record<string, PoolQuestion[]>,
  ) {}
  async exams() { return this.examRows; }
  async pool(examCode: string) { return this.pools[examCode] ?? []; }
  async autoMocks(examCode: string) { return this.mocks.filter((m) => m.examCode === examCode); }
  async createMocks(exam: PatternedExam, drafts: readonly { code: string; kind: "full" | "sectional"; free: boolean; sections: ExistingAutoMock["sections"] }[]) {
    let n = 0;
    for (const d of drafts) {
      if (this.mocks.some((m) => m.code === d.code)) continue;
      this.mocks.push({ id: `id-${d.code}`, code: d.code, kind: d.kind, free: d.free, status: "published", sections: d.sections, examCode: exam.examCode, paperId: exam.paperId });
      n++;
    }
    return n;
  }
  async archiveMocks(ids: readonly string[]) {
    let n = 0;
    for (const m of this.mocks) if (ids.includes(m.id) && m.status === "published") { m.status = "archived"; n++; }
    return n;
  }
}

const pattern = (examCode: string, examName: string, answerMode: PatternedExam["answerMode"] = "objective_cbt"): PatternedExam => ({
  examCode, examName, paperId: `paper-${examCode}`, paperName: `${examName} paper`, schemeVersion: 2, answerMode, durationMinutes: 15, totalQuestions: 10, sections: SECTIONS, practice: false,
});

const settings = (values: Record<string, number> = {}): SettingsPort => ({
  int: async (k, f) => values[k] ?? f,
  text: async (_k, f) => f,
});

describe("build-mocks use case", () => {
  const store = () =>
    new FakeStore(
      [
        { examCode: "ssc-cgl", examName: "SSC CGL", pattern: pattern("ssc-cgl", "SSC CGL") },
        { examCode: "ibps-po", examName: "IBPS PO", pattern: pattern("ibps-po", "IBPS PO") },
        { examCode: "upsc-mains", examName: "UPSC Mains", pattern: pattern("upsc-mains", "UPSC Mains", "descriptive") },
        { examCode: "ctet", examName: "CTET", pattern: null },
      ],
      { "ssc-cgl": [...q("reasoning", 60), ...q("quant", 60)], "ibps-po": q("reasoning", 20) },
    );

  it("builds up to the targets from settings, idempotently", async () => {
    const s = store();
    const d = { store: s, settings: settings({ "exam_hall.mock_target_full": 2, "exam_hall.mock_target_sectional": 1, "exam_hall.mock_free_full": 1 }), now: () => 0 };
    const r = await buildMocks(d, { budgetMs: 10_000 });
    expect(r).toEqual({ done: true, exams: 2, created: 2 + 2 + 1, archived: 0, blocked: 0 });
    expect(s.mocks.filter((m) => m.examCode === "ssc-cgl" && m.kind === "full").map((m) => m.free)).toEqual([true, false]);
    expect(s.mocks.filter((m) => m.examCode === "ibps-po").map((m) => m.code)).toEqual(["auto-ibps-po-sec-reasoning-1"]);
    expect(await buildMocks(d, { budgetMs: 10_000 })).toEqual({ done: true, exams: 2, created: 0, archived: 0, blocked: 0 });
  });

  it("one exam only, and the default targets", async () => {
    const s = store();
    const r = await buildMocks({ store: s, settings: settings(), now: () => 0 }, { budgetMs: 10_000, examCode: "ssc-cgl" });
    expect(r.exams).toBe(1);
    expect(s.mocks.filter((m) => m.kind === "full")).toHaveLength(10);
    expect(s.mocks.filter((m) => m.kind === "full" && m.free)).toHaveLength(2);
    expect(s.mocks.filter((m) => m.kind === "sectional")).toHaveLength(10);
  });

  it("stops at the time budget and says it is not done", async () => {
    let t = 0;
    const r = await buildMocks({ store: store(), settings: settings(), now: () => (t += 600) }, { budgetMs: 1_000 });
    expect(r.done).toBe(false);
    expect(r.exams).toBe(1);
  });

  it("archives and replaces after a question is unpublished", async () => {
    const s = store();
    const d = { store: s, settings: settings({ "exam_hall.mock_target_full": 1, "exam_hall.mock_target_sectional": 0 }), now: () => 0 };
    await buildMocks(d, { budgetMs: 10_000, examCode: "ssc-cgl" });
    const used = s.mocks[0]!.sections[0]!.questionIds[0]!;
    s.pools["ssc-cgl"] = s.pools["ssc-cgl"]!.filter((x) => x.id !== used);
    expect(await buildMocks(d, { budgetMs: 10_000, examCode: "ssc-cgl" })).toMatchObject({ created: 1, archived: 1 });
  });

  it("retires mocks built for a paper the pattern no longer uses", async () => {
    const s = store();
    const d = { store: s, settings: settings({ "exam_hall.mock_target_full": 1, "exam_hall.mock_target_sectional": 0 }), now: () => 0 };
    await buildMocks(d, { budgetMs: 10_000, examCode: "ssc-cgl" });
    s.examRows[0]!.pattern = { ...s.examRows[0]!.pattern!, paperId: "official-paper" };
    expect(await buildMocks(d, { budgetMs: 10_000, examCode: "ssc-cgl" })).toMatchObject({ created: 1, archived: 1 });
    expect(s.mocks.filter((m) => m.status === "published").map((m) => m.paperId)).toEqual(["official-paper"]);
  });

  it("negative settings are treated as zero", async () => {
    const s = store();
    await buildMocks({ store: s, settings: settings({ "exam_hall.mock_target_full": -1, "exam_hall.mock_target_sectional": -3, "exam_hall.mock_free_full": -2 }), now: () => 0 }, { budgetMs: 10_000 });
    expect(s.mocks).toEqual([]);
  });

  it("coverage explains each exam in plain words", async () => {
    const s = store();
    const d = { store: s, settings: settings({ "exam_hall.mock_target_full": 1, "exam_hall.mock_target_sectional": 0 }), now: () => 0 };
    const before = await mockCoverage(d);
    expect(before.targets).toEqual({ full: 1, sectional: 0, freeFull: 2, mix: { easy: 20, medium: 50, hard: 30 }, mixValid: true });
    const byCode = Object.fromEntries(before.items.map((i) => [i.examCode, i]));
    expect(byCode["ssc-cgl"]).toMatchObject({ fullPossible: true, liveFull: 0, missing: "Ready: the next run builds more full mocks." });
    expect(byCode["ibps-po"]).toMatchObject({ fullPossible: false, missing: "Needs more reviewed questions: Quantitative aptitude 0 of 5." });
    expect(byCode["upsc-mains"]?.missing).toBe("Descriptive paper: no timed mock on the phone.");
    expect(byCode["ctet"]).toMatchObject({ paperName: null, missing: "No official pattern yet. Add the exam's written paper and marking scheme in Tracks." });
    await buildMocks(d, { budgetMs: 10_000 });
    const after = Object.fromEntries((await mockCoverage(d)).items.map((i) => [i.examCode, i]));
    expect(after["ssc-cgl"]).toMatchObject({ liveFull: 1, liveFree: 1, liveSectional: 0, archived: 0, missing: null });
  });

  it("coverage: sections that share one pool too small for a full mock", async () => {
    const shared: ComposerSection[] = [
      { code: "a", name: "A", questionCount: 3, topicPrefixes: ["gs."] },
      { code: "b", name: "B", questionCount: 3, topicPrefixes: ["gs."] },
    ];
    const s = new FakeStore([{ examCode: "x", examName: "X", pattern: { ...pattern("x", "X"), sections: shared, totalQuestions: 6 } }], { x: q("gs", 4) });
    const [row] = (await mockCoverage({ store: s, settings: settings(), now: () => 0 })).items;
    expect(row).toMatchObject({ fullPossible: false, missing: "Sections share questions: there are not enough different questions for one full mock yet." });
  });

  it("the module exposes build and coverage; without a store it refuses clearly", async () => {
    const s = store();
    const hall = createExamHallModule({
      repository: {} as never, papers: {} as never, questions: {} as never, builder: s, clock: new FakeClock("2026-12-03T00:00:00.000Z"),
    });
    expect((await hall.buildMocks({ budgetMs: 10_000, examCode: "ibps-po" })).created).toBe(5);
    expect((await hall.mockCoverage()).items).toHaveLength(4);
    const bare = createExamHallModule({ repository: {} as never, papers: {} as never, questions: {} as never, clock: new FakeClock("2026-12-03T00:00:00.000Z") });
    expect(() => bare.mockCoverage()).toThrow("no mock builder store");
  });
});


describe("full test quality gate and difficulty mix", () => {
  const withPattern = (over: Partial<PatternedExam>, pool = [...q("reasoning", 60), ...q("quant", 60)]) =>
    new FakeStore([{ examCode: "x", examName: "X", pattern: { ...pattern("x", "X"), ...over } }], { x: pool });
  const deps = (store: MockBuilderStore, values: Record<string, number> = {}) => ({ store, settings: settings({ "exam_hall.mock_target_full": 1, "exam_hall.mock_target_sectional": 1, ...values }), now: () => 0 });

  it("a paper with no time limit builds no test and says why in Desk", async () => {
    const s = withPattern({ durationMinutes: 0 });
    expect(await buildMocks(deps(s), { budgetMs: 10_000 })).toMatchObject({ created: 0, blocked: 1 });
    const [row] = (await mockCoverage(deps(s))).items;
    expect(row?.issues).toEqual(["No time limit is set for this paper. Add the official duration in Tracks."]);
    expect(row?.missing).toBe("Full tests are paused until the pattern problems below are fixed.");
  });

  it("a paper whose sections do not add up to its question count builds no test", async () => {
    const s = withPattern({ totalQuestions: 12 });
    // Sectional tests (own section, own timer) still build; the full test waits for the pattern fix.
    expect(await buildMocks(deps(s), { budgetMs: 10_000 })).toMatchObject({ created: 2, blocked: 1 });
    expect(s.mocks.some((m) => m.kind === "full")).toBe(false);
    expect((await mockCoverage(deps(s))).items[0]?.issues).toEqual(["The sections add up to 10 questions, but the paper says 12."]);
  });

  it("a complete pattern builds, and Desk sees its time, count and a clean list", async () => {
    const s = withPattern({});
    expect(await buildMocks(deps(s), { budgetMs: 10_000 })).toMatchObject({ created: 3, blocked: 0 });
    const [row] = (await mockCoverage(deps(s))).items;
    expect(row).toMatchObject({ issues: [], liveIssues: [], durationMinutes: 15, totalQuestions: 10, notes: [] });
  });

  it("a practice pattern still builds but is flagged as a note", async () => {
    const s = withPattern({ practice: true });
    await buildMocks(deps(s), { budgetMs: 10_000 });
    expect((await mockCoverage(deps(s))).items[0]?.notes[0]).toMatch(/practice pattern, not the official exam pattern/);
  });

  it("a live full test that no longer matches the pattern is listed with the reason", async () => {
    const s = withPattern({});
    await buildMocks(deps(s), { budgetMs: 10_000 });
    const full = s.mocks.find((m) => m.kind === "full")!;
    full.sections[0]!.questionIds.pop();
    const [row] = (await mockCoverage(deps(s))).items;
    expect(row?.liveIssues).toEqual([
      `${full.code}: Reasoning has 4 questions; the exam asks 5.`,
      `${full.code}: The test has 9 questions; the exam asks 10.`,
    ]);
  });

  it("the Desk mix steers the builder: all hard when asked, and a short pool is reported, not invented", async () => {
    const pool = [...q("reasoning", 40, { difficulty: (i) => (i < 3 ? 5 : 2) }), ...q("quant", 40, { difficulty: () => 2 })];
    const s = withPattern({}, pool);
    const d = deps(s, { "exam_hall.mock_mix_easy": 0, "exam_hall.mock_mix_medium": 0, "exam_hall.mock_mix_hard": 100, "exam_hall.mock_target_sectional": 0 });
    await buildMocks(d, { budgetMs: 10_000 });
    const full = s.mocks.find((m) => m.kind === "full")!;
    const diff = new Map(pool.map((x) => [x.id, x.difficulty]));
    const reasoning = full.sections.find((x) => x.sectionCode === "reasoning")!.questionIds.map((id) => diff.get(id));
    expect(reasoning.filter((n) => n === 5)).toHaveLength(3); // every hard question there is
    expect(reasoning).toHaveLength(5); // the rest spills to the easier band
    const [row] = (await mockCoverage(d)).items;
    expect(row?.difficulty).toEqual({ easy: 77, medium: 0, hard: 3 });
    expect(row?.needsHard).toBe(2 /* reasoning: wants 5, has 3 */ + 5 /* quant: wants 5, has 0 */);
  });

  it("a mix that does not add up to 100 falls back to 20 / 50 / 30 and says so", async () => {
    const s = withPattern({});
    const cov = await mockCoverage(deps(s, { "exam_hall.mock_mix_easy": 50, "exam_hall.mock_mix_medium": 50, "exam_hall.mock_mix_hard": 50 }));
    expect(cov.targets).toMatchObject({ mix: { easy: 20, medium: 50, hard: 30 }, mixValid: false });
  });
});
