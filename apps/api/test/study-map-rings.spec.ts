import { describe, expect, it, vi } from "vitest";
import { SyllabusController } from "../src/http/syllabus/syllabus.controller.js";

const UNLIT = { lit: false, steadyLevel: 0, gold: false, dim: "bright" as const };
const map = {
  examCode: "tnpsc-group-4",
  totalTopics: 2,
  subjects: [
    {
      code: "gk",
      name: "GK",
      order: 1,
      topics: [
        { id: "t1", name: "Important days", order: 1, level: "basics", hasLesson: true, examCodes: ["tnpsc-group-4"], ring: UNLIT },
        { id: "t2", name: "Books", order: 2, level: "basics", hasLesson: true, examCodes: ["tnpsc-group-4"], ring: UNLIT },
      ],
    },
  ],
};

function setup(userId?: string) {
  const headers: Record<string, string> = {};
  const reply = { header: (k: string, v: string) => ((headers[k] = v), reply) };
  const statesOf = vi.fn(async () => [{ topicId: "t1", ring: { lit: true, steadyLevel: 1, gold: false, dim: "bright" } }]);
  const controller = new SyllabusController(
    { studyMap: async () => map } as never,
    { publishedCodes: async () => new Set(["tnpsc-group-4"]) } as never,
    { topicsWithPublishedLesson: async () => new Set() } as never,
    { statesOf } as never,
  );
  const req = { auth: userId ? { userId } : undefined } as never;
  return { controller, req, reply: reply as never, headers, statesOf };
}

describe("study map lamps", () => {
  it("shows a signed-in learner's own lit lamps and never caches the page", async () => {
    const { controller, req, reply, headers, statesOf } = setup("u1");
    const out = await controller.studyMap("tnpsc-group-4", req, reply);
    expect(statesOf).toHaveBeenCalledWith("u1", ["t1", "t2"]);
    const topics = out.subjects[0]!.topics;
    expect(topics[0]!.ring.lit).toBe(true);
    expect(topics[1]!.ring.lit).toBe(false);
    expect(headers["Cache-Control"]).toBe("private, no-store");
  });

  it("gives anonymous callers the shared map from the edge cache, all unlit, with no state lookup", async () => {
    const { controller, req, reply, headers, statesOf } = setup();
    const out = await controller.studyMap("tnpsc-group-4", req, reply);
    expect(statesOf).not.toHaveBeenCalled();
    expect(out.subjects[0]!.topics.every((t) => !t.ring.lit)).toBe(true);
    expect(headers["Cache-Control"]).toMatch(/^public/);
  });
});
