import { describe, expect, it } from "vitest";
import { questionBank } from "../../src/modules/content/application/question-bank.js";
import type { QuestionReader, QuestionWithKey } from "../../src/modules/content/domain/question.js";

const TOPIC = "0199f5a0-0000-7000-8000-000000000001";

function row(id: string, unverified: boolean, correct: string[] = ["a"]): QuestionWithKey {
  const source = { citation: "test", url: null, pyq: null, ...(unverified ? { unverified: true } : {}) };
  return {
    question: {
      id,
      version: 1,
      topicId: TOPIC,
      kind: "single_choice",
      language: "en",
      stem: id,
      options: [
        { id: "a", text: "A" },
        { id: "b", text: "B" },
      ],
      difficulty: 1,
      source,
      affectedNote: null,
    } as QuestionWithKey["question"],
    key: { questionId: id, topicId: TOPIC, correctOptionIds: correct, explanationMarkdown: "x", whyWrong: {}, source } as QuestionWithKey["key"],
  };
}

function build(published: number, review: number, opts: { noKeyFor?: string } = {}) {
  const pub = Array.from({ length: published }, (_, i) => row(`p${i}`, false));
  const rev = Array.from({ length: review }, (_, i) => row(`r${i}`, true, `r${i}` === opts.noKeyFor ? [] : ["a"]));
  const reader: QuestionReader = {
    withKeys: async (ids, o) => [...pub, ...(o?.includeInReview ? rev : [])].filter((r) => ids.includes(r.question.id)),
  };
  return questionBank(
    reader,
    { candidateIds: async () => pub.map((r) => r.question.id), reviewCandidateIds: async () => rev.map((r) => r.question.id) },
    () => 0,
  );
}
const spec = { topicId: TOPIC, count: 3, minDifficulty: 1 };

describe("question bank: thin topics", () => {
  it("3 published: only published, no practice label", async () => {
    const out = await build(3, 5).pick({ ...spec, allowPractice: true });
    expect(out).toHaveLength(3);
    expect(out.every((q) => !("unverified" in q.source))).toBe(true);
  });
  it("0 published + 3 in review: practice set, labelled unverified", async () => {
    const out = await build(0, 3).pick({ ...spec, allowPractice: true });
    expect(out).toHaveLength(3);
    expect(out.every((q) => (q.source as { unverified?: boolean }).unverified === true)).toBe(true);
  });
  it("1 published + 2 in review: published comes first, top up fills the rest", async () => {
    const out = await build(1, 4).pick({ ...spec, allowPractice: true });
    expect(out.map((q) => q.id).slice(0, 1)).toEqual(["p0"]);
    expect(out).toHaveLength(3);
  });
  it("2 published + 1 in review fills to 3", async () => {
    expect(await build(2, 1).pick({ ...spec, allowPractice: true })).toHaveLength(3);
  });
  it("2 usable in total returns nothing (calm preparing state)", async () => {
    expect(await build(1, 1).pick({ ...spec, allowPractice: true })).toEqual([]);
    expect(await build(0, 0).pick({ ...spec, allowPractice: true })).toEqual([]);
  });
  it("without allowPractice (Gold) never uses in-review questions", async () => {
    expect(await build(0, 5).pick(spec)).toEqual([]);
  });
  it("skips an in-review question with no answer key", async () => {
    const out = await build(0, 4, { noKeyFor: "r0" }).pick({ ...spec, allowPractice: true });
    expect(out.map((q) => q.id)).not.toContain("r0");
    expect(out).toHaveLength(3);
    expect(await build(0, 3, { noKeyFor: "r0" }).pick({ ...spec, allowPractice: true })).toEqual([]);
  });
  it("grades in-review questions and skips keyless ones", async () => {
    const bank = build(0, 2, { noKeyFor: "r1" });
    const g = await bank.grade([
      { questionId: "r0", chosenOptionIds: ["a"] },
      { questionId: "r1", chosenOptionIds: ["a"] },
    ]);
    expect(g.map((x) => x.questionId)).toEqual(["r0"]);
    expect(g[0]?.correct).toBe(true);
  });
});
