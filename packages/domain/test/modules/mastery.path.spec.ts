// Open learning path (R29): nothing is locked; any topic can be opened and progress is kept.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { learningPathOf, type PathTopic } from "../../src/modules/mastery/index.js";
import { U1, U2, answersFor, makeMastery, topicId } from "./mastery.fakes.js";

const START = "2026-12-01T06:00:00.000Z";
const T = (n: number) => topicId(n);

const codeOf = async (p: Promise<unknown>) => {
  try {
    await p;
    return "ok";
  } catch (e) {
    return (e as { code?: string }).code ?? "error";
  }
};

async function lightTopic(api: ReturnType<typeof makeMastery>["api"], userId: string, id: string) {
  await api.completeLesson(userId, id);
  const c = await api.startCheck(userId, id, "lit");
  const r = await api.submitCheck(userId, c.checkId, answersFor(c.questions.map((q) => q.id), 3));
  expect(r.passed).toBe(true);
}

describe("learningPathOf (pure)", () => {
  const topics: PathTopic[] = [
    { id: "b2", code: "b.2", name: "B2", order: 2, level: "core", subjectCode: "b", subjectName: "B", subjectOrder: 2 },
    { id: "a2", code: "a.2", name: "A2", order: 1, level: "core", subjectCode: "a", subjectName: "A", subjectOrder: 1 },
    { id: "a1", code: "a.1", name: "A1", order: 9, level: "basics", subjectCode: "a", subjectName: "A", subjectOrder: 1 },
    { id: "b1", code: "b.1", name: "B1", order: 1, level: "core", subjectCode: "b", subjectName: "B", subjectOrder: 2 },
  ];

  it("orders by subject, level, then order; Lit topics are done and every other topic is open", () => {
    const p = learningPathOf(topics, new Set(["a1"]));
    expect(p.items.map((i) => [i.topicId, i.status])).toEqual([
      ["a1", "done"],
      ["a2", "current"],
      ["b1", "current"],
      ["b2", "current"],
    ]);
    expect(p.items.every((i) => i.blockedBy === null)).toBe(true);
  });

  it("a later topic that is Lit while an earlier one is not is done, and the earlier one stays open", () => {
    const p = learningPathOf(topics, new Set(["a2"]));
    expect(p.items.find((i) => i.topicId === "a2")?.status).toBe("done");
    expect(p.items.find((i) => i.topicId === "a1")?.status).toBe("current");
  });
});

describe("open progression on the server", () => {
  it("lesson-complete works on any topic without finishing the ones before it", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect(await codeOf(api.completeLesson(U1, T(2)))).toBe("ok");
    expect(await codeOf(api.completeLesson(U1, T(3)))).toBe("ok");
  });

  it("a Lit check on a later topic starts without finishing earlier ones", async () => {
    const { api } = makeMastery(new FakeClock(START));
    await api.completeLesson(U1, T(3));
    const c = await api.startCheck(U1, T(3), "lit");
    expect(c.questions).toHaveLength(3);
  });

  it("the very first lesson-complete then Lit check works with no earlier state", async () => {
    const { api } = makeMastery(new FakeClock(START));
    const state = await api.completeLesson(U2, T(1));
    expect(state.nextCheck).toBe("lit");
    const check = await api.startCheck(U2, T(1), "lit");
    expect(check.questions).toHaveLength(3);
  });

  it("assertTopicOpen: open for every topic, TOPIC_NOT_FOUND for an unknown one", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect(await codeOf(api.assertTopicOpen(U1, T(1)))).toBe("ok");
    expect(await codeOf(api.assertTopicOpen(U1, T(2)))).toBe("ok");
    expect(await codeOf(api.assertTopicOpen(U1, "00000000-0000-4000-8000-00000000ffff"))).toBe("TOPIC_NOT_FOUND");
  });

  it("learningPath: nothing is locked, progress is kept and a continue target is given", async () => {
    const { api } = makeMastery(new FakeClock(START));
    let p = await api.learningPath(U2, "exam-a");
    expect(p.items.map((i) => i.status)).toEqual(["current", "current", "current", "current"]);
    expect(p.continueTopicId).toBe(T(1));
    await api.completeLesson(U2, T(1));
    p = await api.learningPath(U2, "exam-a");
    expect(p.items[0]?.nextCheck).toBe("lit");
    await lightTopic(api, U2, T(1));
    p = await api.learningPath(U2, "exam-a");
    expect(p.items.map((i) => i.status)).toEqual(["done", "current", "current", "current"]);
    expect(p.continueTopicId).toBe(T(2));
  });

  it("learningPath for an exam the user does not follow is EXAM_NOT_FOUND", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect(await codeOf(api.learningPath(U1, "nope"))).toBe("EXAM_NOT_FOUND");
  });

  it("offline lesson_complete for any topic is applied", async () => {
    const { api } = makeMastery(new FakeClock(START));
    const r = await api.syncAction(U1, { clientActionId: "11111111-1111-4111-8111-111111111111", clientAt: START, kind: "lesson_complete", topicId: T(2), via: "lesson" });
    expect(r).not.toMatchObject({ status: "rejected" });
  });
});

describe("openTopicIds (batch for Today)", () => {
  it("returns every asked topic as open", async () => {
    const { api } = makeMastery(new FakeClock(START));
    const open = await api.openTopicIds(U2, [T(1), T(2), T(3), T(4)]);
    expect([...open].sort()).toEqual([T(1), T(2), T(3), T(4)].sort());
  });

  it("a topic outside the learner's exams is open, and an empty ask is empty", async () => {
    const { api } = makeMastery(new FakeClock(START));
    expect((await api.openTopicIds(U2, [T(5)])).has(T(5))).toBe(true);
    expect((await api.openTopicIds(U2, [])).size).toBe(0);
  });
});
