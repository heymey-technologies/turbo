import { describe, expect, it } from "vitest";
import { createReviewDesk, type ReviewStore } from "../../src/modules/content/index.js";
import type { QuestionForReview } from "../../src/modules/content/application/review.js";

const actor = { userId: "00000000-0000-7000-8000-000000000001", role: "REVIEWER" };
const Q = "00000000-0000-7000-8000-0000000000aa";
const TOPIC = "00000000-0000-7000-8000-0000000000bb";

function setup(over: Partial<QuestionForReview> = {}) {
  const audit: { action: string; target?: string }[] = [];
  let status = "in_review";
  const q: QuestionForReview = {
    id: Q,
    topicId: TOPIC,
    status,
    difficulty: 3,
    language: "en",
    pyq: { examCode: null, paperCode: null, year: null, number: null },
    version: 1,
    stem: "Who?",
    imageUrl: null,
    imageAlt: null,
    options: [
      { id: "a", text: "A", imageUrl: null, imageAlt: null },
      { id: "b", text: "B", imageUrl: null, imageAlt: null },
    ],
    correctOptionIds: ["a"],
    explanationMarkdown: "Because.",
    source: { citation: "TN Class 11 History", url: "https://example.org", kind: "textbook", answerKeySource: null },
    createdAt: new Date("2026-11-01T00:00:00Z"),
    ...over,
  };
  const store: ReviewStore = {
    summary: async () => ({ questionsWaiting: 1, lessonsWaiting: 0, verifiedThisWeek: 0, rejectedTotal: 0, reportsOpen: 0 }),
    queue: async () => ({
      items: [{ id: Q, kind: "question", preview: "Who?", topicId: TOPIC, sourceKind: "textbook", status, createdAt: q.createdAt }],
      total: 1,
    }),
    question: async (id) => (id === Q ? { ...q, status } : null),
    lesson: async () => null,
    decide: async (_k, _id, decision) => {
      if (status !== "in_review" && status !== "draft") return false;
      status = decision === "verify" ? "published" : decision === "needs_changes" ? "draft" : "retired";
      return true;
    },
    reports: async () => ({ items: [], total: 0 }),
    setReportStatus: async (id) => id === "r1",
  };
  const desk = createReviewDesk({
    store,
    audit: { record: async (e) => void audit.push(e), recordIn: async () => {} },
    syllabus: { topic: async () => ({ id: TOPIC, code: "t", name: "Carnatic Wars", order: 1, subject: { code: "h", name: "History", order: 1 }, examCodes: ["tnpsc-group-4"] }) },
    now: () => new Date("2026-11-29T00:00:00Z"),
  });
  return { desk, audit, status: () => status };
}

describe("Review Desk (BOLT-0126)", () => {
  it("labels queue items with exam and subject", async () => {
    const { desk } = setup();
    const page = await desk.queue({ offset: 0, limit: 20 });
    expect(page.items[0]?.topicLabel).toBe("Group 4 · History");
  });

  it("verify publishes and is audited", async () => {
    const { desk, audit, status } = setup();
    const r = await desk.decide(actor, { kind: "question", id: Q, decision: "verify" });
    expect(r.status).toBe("published");
    expect(status()).toBe("published");
    expect(audit[0]?.action).toBe("review.verify");
  });

  it("a second decision on the same item is refused", async () => {
    const { desk } = setup();
    await desk.decide(actor, { kind: "question", id: Q, decision: "verify" });
    await expect(desk.decide(actor, { kind: "question", id: Q, decision: "reject", note: "dup" })).rejects.toMatchObject({
      code: "ALREADY_REVIEWED",
    });
  });

  it("needs changes and reject need a note", async () => {
    const { desk } = setup();
    await expect(desk.decide(actor, { kind: "question", id: Q, decision: "needs_changes" })).rejects.toMatchObject({
      code: "REVIEW_NOTE_REQUIRED",
    });
    const r = await desk.decide(actor, { kind: "question", id: Q, decision: "needs_changes", note: "Fix option C" });
    expect(r.status).toBe("draft");
  });

  it("an unsourced question cannot be verified", async () => {
    const { desk } = setup({ source: null });
    await expect(desk.decide(actor, { kind: "question", id: Q, decision: "verify" })).rejects.toMatchObject({
      code: "REVIEW_SOURCE_MISSING",
    });
  });

  it("unknown items and reports are not found", async () => {
    const { desk } = setup();
    await expect(desk.question("00000000-0000-7000-8000-0000000000cc")).rejects.toMatchObject({ code: "QUESTION_NOT_FOUND" });
    await expect(desk.lesson(Q)).rejects.toMatchObject({ code: "LESSON_NOT_FOUND" });
    await expect(desk.setReportStatus(actor, "nope", "fixed")).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(desk.setReportStatus(actor, "r1", "fixed")).resolves.toEqual({ id: "r1", status: "fixed" });
  });
});
