// R22 bug 6: opening a mock and leaving must be cheap. A light brief (no questions, no attempt row); one request to start.
import { beforeEach, describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createExamHallModule, type ExamHallApi } from "../../src/modules/exam-hall/index.js";
import { frac } from "../../src/modules/exam-hall/domain/fraction.js";
import type { MockRecord, PaperView } from "../../src/modules/exam-hall/domain/types.js";
import { FakeExamHallRepo, FakePapers, FakeQuestions, section, uuid } from "./exam-hall.fakes.js";

const PAPER = uuid(27001);
const U1 = uuid(29001);
const TOPIC = uuid(28001);
const QIDS = [uuid(26001), uuid(26002), uuid(26003), uuid(26004)];

describe("exam hall: cheap pre-start and one-request start (R22)", () => {
  let repo: FakeExamHallRepo;
  let papers: FakePapers;
  let paperReads: number;
  let questionReads: number;
  let hall: ExamHallApi;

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
      code: `r22-${repo.mocks.size}`,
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
      free: true,
      status: "published",
      ...over,
    };
    repo.mocks.set(m.id, m);
    return m;
  }

  beforeEach(() => {
    repo = new FakeExamHallRepo();
    papers = new FakePapers();
    const questions = new FakeQuestions();
    papers.add(PAPER, 1, paperView());
    QIDS.forEach((id) => questions.add(id, TOPIC, ["A"]));
    paperReads = 0;
    questionReads = 0;
    const origPaper = papers.paperForMock.bind(papers);
    papers.paperForMock = async (p, v) => {
      paperReads++;
      return origPaper(p, v);
    };
    const origQs = questions.withKeys.bind(questions);
    questions.withKeys = async (ids) => {
      questionReads++;
      return origQs(ids);
    };
    hall = createExamHallModule({
      repository: repo,
      papers,
      questions,
      clock: new FakeClock("2026-12-01T04:00:00.000Z"),
      entitlements: { isPro: async () => false },
    });
  });

  it("the brief carries rules and timing but no questions, and creates no attempt", async () => {
    const m = addMock();
    const brief = await hall.brief(U1, m.id);
    expect(brief).toMatchObject({ mode: "cbt", mock: { id: m.id, durationMinutes: 60, negativeMarking: true, questionCount: 4 } });
    expect(brief.sections).toEqual([expect.objectContaining({ code: "S", questionCount: 4, minutes: null })]);
    expect(JSON.stringify(brief)).not.toContain("stem");
    expect(questionReads).toBe(0);
    expect(repo.attempts.size).toBe(0);
  });

  it("the brief of a mock that is not published is MOCK_NOT_FOUND", async () => {
    const draft = addMock({ status: "draft" });
    await expect(hall.brief(U1, draft.id)).rejects.toMatchObject({ code: "MOCK_NOT_FOUND" });
  });

  it("start works without naming the mode: the paper decides, in one request", async () => {
    const m = addMock();
    const a = await hall.start(U1, m.id);
    expect(a.mode).toBe("cbt");
    expect(a.questions).toHaveLength(4);
  });

  it("start still refuses a wrong mode when one is sent", async () => {
    const m = addMock();
    await expect(hall.start(U1, m.id, "omr")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("start reads the paper once, not twice", async () => {
    const m = addMock();
    paperReads = 0;
    await hall.start(U1, m.id);
    expect(paperReads).toBe(1);
  });

  it("listing mocks reads each distinct paper once, however many mocks share it", async () => {
    addMock();
    addMock();
    addMock();
    paperReads = 0;
    const list = await hall.listMocks(U1, "test-exam");
    expect(list.items).toHaveLength(3);
    expect(paperReads).toBe(1);
  });
});
