import { describe, expect, it } from "vitest";
import { createStudio, questionProblems, readingMinutes, type QuestionDraftInput, type StudioStore } from "../../src/modules/content/index.js";
import type { ReviewStore } from "../../src/modules/content/application/review.js";

const ME = { userId: "00000000-0000-7000-8000-000000000001", role: "CREATOR" };
const OTHER = { userId: "00000000-0000-7000-8000-000000000002", role: "CREATOR" };
const ADMIN = { userId: "00000000-0000-7000-8000-000000000003", role: "ADMIN" };
const TOPIC = "00000000-0000-7000-8000-0000000000bb";

const good: QuestionDraftInput = {
  topicId: TOPIC,
  stem: "In which year did the Battle of Adyar take place?",
  options: [
    { id: "a", text: "1740" },
    { id: "b", text: "1744" },
    { id: "c", text: "1746" },
    { id: "d", text: "1750" },
  ],
  correctOptionIds: ["c"],
  explanationMarkdown: "The battle was fought in 1746 during the First Carnatic War.",
  difficulty: 3,
  language: "en",
  source: { citation: "TN Class 11 History, Term 2", url: "https://www.tnschools.gov.in", kind: "textbook" },
};

function setup(autoPublish?: number) {
  const items = new Map<string, { kind: string; createdBy: string | null; status: string }>();
  const audit: string[] = [];
  let n = 0;
  const store: StudioStore = {
    counts: async () => ({ drafts: 0, inReview: 0, needsChanges: 0, verified: 0 }),
    list: async () => ({ items: [], total: 0 }),
    owner: async (_k, id) => {
      const i = items.get(id);
      return i ? { createdBy: i.createdBy, status: i.status } : null;
    },
    createQuestion: async (_i, author) => {
      const id = `q${++n}`;
      items.set(id, { kind: "question", createdBy: author, status: "draft" });
      return id;
    },
    updateQuestion: async () => true,
    createLesson: async (_i, _m, author) => {
      const id = `l${++n}`;
      items.set(id, { kind: "lesson", createdBy: author, status: "draft" });
      return id;
    },
    updateLesson: async () => true,
    submit: async (_k, id) => {
      const i = items.get(id);
      if (!i || i.status !== "draft") return false;
      i.status = "in_review";
      return true;
    },
    publish: async (_k, id) => {
      const i = items.get(id);
      if (!i || i.status !== "draft") return false;
      i.status = "published";
      return true;
    },
  };
  const studio = createStudio({
    store,
    reviewStore: {} as ReviewStore,
    audit: { record: async (e) => void audit.push(e.action), recordIn: async () => {} },
    syllabus: {
      topic: async (id) => (id === TOPIC ? ({ id } as never) : null),
      topicsForExam: async () => [],
    },
    ...(autoPublish === undefined ? {} : { settings: { int: async (_k: string, fallback: number) => (autoPublish < 0 ? fallback : autoPublish) } }),
  });
  return { studio, items, audit };
}

describe("Studio (BOLT-0127)", () => {
  it("a good question has no problems; a bad one lists each", () => {
    expect(questionProblems(good)).toEqual([]);
    const bad = questionProblems({
      ...good,
      stem: "Hi",
      options: [
        { id: "a", text: "x" },
        { id: "b", text: "X" },
      ],
      correctOptionIds: ["z"],
      source: { citation: "", url: "http://x", kind: "pyq" },
    });
    expect(bad).toEqual(
      expect.arrayContaining([
        "Write the question (at least 10 characters).",
        "Options must be different from each other.",
        "The correct option must be one of the options.",
        "Cite the source (title of the paper, textbook or page).",
        "The source link must start with https://.",
        "A past-paper question needs the exam and year.",
      ]),
    );
  });

  it("saves a draft, then submits it once", async () => {
    const { studio, items, audit } = setup();
    const r = await studio.saveQuestion(ME, good, undefined, true);
    expect(r.status).toBe("in_review");
    expect(items.get(r.id)?.status).toBe("in_review");
    expect(audit).toEqual(["studio.question_create", "studio.submit"]);
    await expect(studio.submit(ME, "question", r.id)).rejects.toMatchObject({ code: "STUDIO_NOT_DRAFT" });
  });

  it("submitting publishes at once by default, and waits for a reviewer when content.auto_publish is 0 (D-2026-12-30-02)", async () => {
    const on = setup(-1);
    const r = await on.studio.saveQuestion(ME, good, undefined, true);
    expect(r.status).toBe("published");
    expect(on.items.get(r.id)?.status).toBe("published");
    expect(on.audit).toEqual(["studio.question_create", "studio.publish"]);
    await expect(on.studio.submit(ME, "question", r.id)).rejects.toMatchObject({ code: "STUDIO_NOT_DRAFT" });
    const imported = await on.studio.importQuestions(ME, [good, { ...good, correctOptionIds: [] }]);
    expect(imported.created).toBe(1);
    expect(on.items.get(imported.ids[0]!)?.status).toBe("published");

    const off = setup(0);
    expect((await off.studio.saveQuestion(ME, good, undefined, true)).status).toBe("in_review");
    const waiting = await off.studio.importQuestions(ME, [good]);
    expect(off.items.get(waiting.ids[0]!)?.status).toBe("draft");
  });

  it("nothing invalid is published, whatever the setting", async () => {
    const { studio, items } = setup(1);
    await expect(studio.saveQuestion(ME, { ...good, correctOptionIds: [] }, undefined, true)).rejects.toMatchObject({ code: "STUDIO_INVALID" });
    expect(items.size).toBe(0);
  });

  it("refuses invalid drafts and unknown topics", async () => {
    const { studio } = setup();
    await expect(studio.saveQuestion(ME, { ...good, stem: "x" })).rejects.toMatchObject({ code: "STUDIO_INVALID" });
    await expect(studio.saveQuestion(ME, { ...good, topicId: "00000000-0000-7000-8000-0000000000cc" })).rejects.toMatchObject({
      code: "TOPIC_NOT_FOUND",
    });
  });

  it("only the author or an Admin edits a draft", async () => {
    const { studio } = setup();
    const r = await studio.saveQuestion(ME, good);
    await expect(studio.saveQuestion(OTHER, good, r.id)).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(studio.saveQuestion(ADMIN, good, r.id)).resolves.toMatchObject({ id: r.id });
  });

  it("bulk import creates valid rows and reports the rest", async () => {
    const { studio } = setup();
    const r = await studio.importQuestions(ME, [good, { ...good, correctOptionIds: [] }, good]);
    expect(r.created).toBe(2);
    expect(r.errors).toEqual([{ row: 2, problems: ["Mark exactly one correct option."] }]);
  });

  it("lessons need a body and a source; reading time is estimated", async () => {
    const { studio } = setup();
    await expect(
      studio.saveLesson(ME, { topicId: TOPIC, title: "Sangam Age", bodyMarkdown: "short", sourceCitation: "" }),
    ).rejects.toMatchObject({ code: "STUDIO_INVALID" });
    expect(readingMinutes("word ".repeat(360))).toBe(2);
  });
});
