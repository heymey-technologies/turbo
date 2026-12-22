import { describe, expect, it } from "vitest";
import { buildStudyMap, type TopicRow } from "../../src/modules/syllabus/index.js";
import { topicIdFor } from "../../src/modules/syllabus/application/syllabus-desk.js";

const row = (code: string, level: TopicRow["level"], order: number, exams: string[]): TopicRow => ({
  id: topicIdFor(code), code, name: code, order, level, subject: { code: "quant", name: "Quant", order: 1 }, examCodes: exams,
});

describe("study map levels", () => {
  it("orders a subject's lamps basics, core, advanced, practice and shows only the learner's exam", () => {
    const topics = [
      row("quant.d", "practice", 4, ["ssc-cgl"]),
      row("quant.b", "core", 1, ["ssc-cgl"]),
      row("quant.a", "basics", 9, ["ssc-cgl"]),
      row("quant.c", "advanced", 2, ["ssc-cgl"]),
      row("quant.x", "basics", 1, ["tnpsc-group-4"]),
    ];
    const map = buildStudyMap("ssc-cgl", topics, new Set(["ssc-cgl", "tnpsc-group-4"]), new Set());
    const t = map.subjects[0]!.topics;
    expect(t.map((x) => x.code)).toEqual(["quant.a", "quant.b", "quant.c", "quant.d"]);
    expect(t.map((x) => x.level)).toEqual(["basics", "core", "advanced", "practice"]);
    expect(map.totalTopics).toBe(4);
  });
  it("derives a stable topic id from the code", () => {
    expect(topicIdFor("quant.a")).toBe(topicIdFor("quant.a"));
    expect(topicIdFor("quant.a")).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-8[0-9a-f]{3}-[0-9a-f]{12}$/);
  });
});
