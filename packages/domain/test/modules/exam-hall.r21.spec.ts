// Release 2.1 (CLAUDE.md 10a item 4): pattern timing, weekly free allowance from settings, Pro analysis.
import { beforeEach, describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createExamHallModule, type ExamHallApi } from "../../src/modules/exam-hall/index.js";
import { durationForMock, istMonthResetsAt, istMonthStart } from "../../src/modules/exam-hall/domain/rules.js";
import { frac } from "../../src/modules/exam-hall/domain/fraction.js";
import type { MockRecord, PaperView } from "../../src/modules/exam-hall/domain/types.js";
import { FakeExamHallRepo, FakePapers, FakeQuestions, section, uuid } from "./exam-hall.fakes.js";

const PAPER = uuid(17001);
const U1 = uuid(19001);
const U2 = uuid(19002);
const TOPIC = uuid(18001);

describe("durationForMock: real exam timing", () => {
  const scheme = {
    durationMinutes: 60,
    totalQuestions: 100,
    sections: [
      section("eng", { questionCount: 30, minutes: 20 }),
      section("qa", { questionCount: 35, minutes: 20 }),
      section("rea", { questionCount: 35, minutes: 20 }),
    ],
  };
  const ids = (n: number) => Array.from({ length: n }, (_, i) => uuid(30000 + i));

  it("a full-length mock gets the paper's own duration", () => {
    const full = [
      { sectionCode: "eng", questionIds: ids(30) },
      { sectionCode: "qa", questionIds: ids(35) },
      { sectionCode: "rea", questionIds: ids(35) },
    ];
    expect(durationForMock(scheme, full)).toBe(60);
  });

  it("a sectional test of one timed section gets that section's minutes", () => {
    expect(durationForMock(scheme, [{ sectionCode: "qa", questionIds: ids(35) }])).toBe(20);
  });

  it("a shorter mock without section timing is prorated, rounded up, at least 1 minute", () => {
    const untimed = { durationMinutes: 180, totalQuestions: 200, sections: [section("general", { questionCount: 200 })] };
    expect(durationForMock(untimed, [{ sectionCode: "general", questionIds: ids(10) }])).toBe(9);
    expect(durationForMock(untimed, [{ sectionCode: "general", questionIds: ids(1) }])).toBe(1);
    expect(durationForMock(untimed, [{ sectionCode: "general", questionIds: ids(200) }])).toBe(180);
  });

  it("a partial timed section is prorated within that section", () => {
    expect(durationForMock(scheme, [{ sectionCode: "eng", questionIds: ids(15) }])).toBe(10);
  });
});

describe("istMonthStart", () => {
  it("is the first of the IST month, as a date", () => {
    expect(istMonthStart(new Date("2026-12-01T04:00:00Z"))).toBe("2026-12-01");
    expect(istMonthStart(new Date("2026-11-30T18:29:59Z"))).toBe("2026-11-01"); // 30 Nov 23:59 IST
    expect(istMonthStart(new Date("2026-11-30T18:30:00Z"))).toBe("2026-12-01"); // 1 Dec 00:00 IST
  });
  it("resets at the first instant of the next IST month", () => {
    expect(istMonthResetsAt(new Date("2026-12-01T04:00:00Z")).toISOString()).toBe("2026-12-31T18:30:00.000Z");
    expect(istMonthResetsAt(new Date("2026-12-31T18:30:00Z")).toISOString()).toBe("2027-01-31T18:30:00.000Z");
  });
});

describe("free and Pro mocks", () => {
  let clock: FakeClock;
  let repo: FakeExamHallRepo;
  let papers: FakePapers;
  let questions: FakeQuestions;
  let pro: Set<string>;
  let weekly: number | undefined;
  let hall: ExamHallApi;
  const QIDS = [uuid(16001), uuid(16002), uuid(16003), uuid(16004)];

  const paperView = (): PaperView => ({
    examCode: "test-exam",
    paperCode: "paper-1",
    answerMode: "objective_cbt",
    qualifyingOnly: false,
    rankScope: "all-India",
    scheme: { version: 1, status: "published", durationMinutes: 60, totalQuestions: 4, sections: [section("S", { penaltyPerWrong: frac(1, 4) })] },
  });

  function addMock(over: Partial<MockRecord> = {}): MockRecord {
    const m: MockRecord = {
      id: uuid(),
      code: `r21-${repo.mocks.size}`,
      examCode: "test-exam",
      paperId: PAPER,
      schemeVersion: 1,
      title: "Mock",
      kind: "full",
      sections: [{ sectionCode: "S", questionIds: QIDS }],
      opensAt: null,
      lateJoinUntil: null,
      closesAt: null,
      rankPublishAt: null,
      free: false,
      status: "published",
      ...over,
    };
    repo.mocks.set(m.id, m);
    return m;
  }

  beforeEach(() => {
    clock = new FakeClock("2026-12-01T04:00:00.000Z");
    repo = new FakeExamHallRepo();
    papers = new FakePapers();
    questions = new FakeQuestions();
    pro = new Set();
    weekly = undefined;
    papers.add(PAPER, 1, paperView());
    QIDS.forEach((id) => questions.add(id, TOPIC, ["A"]));
    hall = createExamHallModule({
      repository: repo,
      papers,
      questions,
      clock,
      entitlements: { isPro: async (u) => pro.has(u) },
      settings: {
        int: async (key, fallback) => (key === "limits.mocks_per_month_free" && weekly !== undefined ? weekly : fallback),
        text: async (_key, fallback) => fallback,
      },
    });
  });

  it("free: one full mock per exam per IST month by default, then MOCK_FREE_LIMIT; sectional tests stay open; resets on the 1st", async () => {
    const m1 = addMock();
    const m2 = addMock();
    await hall.start(U1, m1.id, "cbt");
    await expect(hall.start(U1, m2.id, "cbt")).rejects.toMatchObject({ code: "MOCK_FREE_LIMIT" });
    await hall.start(U1, addMock({ kind: "sectional" }).id, "cbt");
    const list = await hall.listMocks(U1, "test-exam");
    expect(list.allowance).toEqual({ periodStart: "2026-12-01", resetsAt: "2026-12-31T18:30:00.000Z", freeFullMocksUsed: 1, freeFullMocksLimit: 1, pro: false });
    expect(list.items.find((i) => i.id === m2.id)?.locked).toBe(true);
    clock.set("2026-12-31T18:30:00.000Z");
    await hall.start(U1, m2.id, "cbt");
  });

  it("the allowance is per exam: a second exam has its own free full mock", async () => {
    await hall.start(U1, addMock().id, "cbt");
    await hall.start(U1, addMock({ examCode: "other-exam" }).id, "cbt");
    await expect(hall.start(U1, addMock({ examCode: "other-exam" }).id, "cbt")).rejects.toMatchObject({ code: "MOCK_FREE_LIMIT" });
  });

  it("the monthly limit comes from settings", async () => {
    weekly = 2;
    await hall.start(U1, addMock().id, "cbt");
    await hall.start(U1, addMock().id, "cbt");
    await expect(hall.start(U1, addMock().id, "cbt")).rejects.toMatchObject({ code: "MOCK_FREE_LIMIT" });
  });

  it("Pro: unlimited full mocks, no limit in the allowance", async () => {
    pro.add(U2);
    for (let i = 0; i < 3; i += 1) await hall.start(U2, addMock().id, "cbt");
    expect((await hall.listMocks(U2, "test-exam")).allowance).toMatchObject({ freeFullMocksLimit: null, pro: true });
  });

  it("free gets the short report; Pro gets sections, time per question and the accuracy trend", async () => {
    const answer = (questionId: string, chosen: string[], timeSpentSeconds: number) => ({
      questionId,
      chosenOptionIds: chosen,
      markedForReview: false,
      clientAt: clock.now().toISOString(),
      timeSpentSeconds,
    });
    const run = async (user: string) => {
      const a = await hall.start(user, addMock({ kind: "sectional" }).id, "cbt");
      await hall.saveAnswers(user, a.attemptId, [answer(QIDS[0]!, ["A"], 40), answer(QIDS[1]!, ["B"], 99_999)]);
      return hall.submit(user, a.attemptId);
    };
    const free = await run(U1);
    expect(free).toMatchObject({ correct: 1, wrong: 1, unanswered: 2, fullReportLocked: true, sections: [], analysis: null });

    pro.add(U2);
    await run(U2);
    clock.advanceMinutes(5);
    const full = await run(U2);
    expect(full.fullReportLocked).toBe(false);
    expect(full.sections).toHaveLength(1);
    expect(full.analysis?.timePerQuestion).toEqual([
      { questionId: QIDS[0], seconds: 40, outcome: "correct" },
      { questionId: QIDS[1], seconds: 3600, outcome: "wrong" }, // clamped to the paper's 60 minutes
      { questionId: QIDS[2], seconds: 0, outcome: "unanswered" },
      { questionId: QIDS[3], seconds: 0, outcome: "unanswered" },
    ]);
    expect(full.analysis?.accuracyTrend.map((t) => t.accuracyPercent)).toEqual([50, 50]);
  });

  it("the attempt's timer follows the mock's share of the paper", async () => {
    const a = await hall.start(U1, addMock({ kind: "sectional", sections: [{ sectionCode: "S", questionIds: QIDS.slice(0, 2) }] }).id, "cbt");
    expect(a.mock.durationMinutes).toBe(30);
    expect(new Date(a.deadlineAt).getTime() - new Date(a.startedAt).getTime()).toBe(30 * 60_000);
  });
});
