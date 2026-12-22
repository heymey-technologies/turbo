// Pure rules behind the full test quality gate and the difficulty mix.
import { describe, expect, it } from "vitest";
import { bandOf, bandTargets, DEFAULT_DIFFICULTY_MIX, fullMockIssues, normaliseMix, patternIssues, patternNotes } from "../../src/modules/exam-hall/domain/mock-quality.js";

const pattern = { durationMinutes: 60, totalQuestions: 20, sections: [{ code: "a", name: "A", questionCount: 10, minutes: 30 }, { code: "b", name: "B", questionCount: 10, minutes: 30 }] };
const ids = (code: string, n: number) => ({ sectionCode: code, questionIds: Array.from({ length: n }, (_, i) => `${code}${i}`) });

describe("patternIssues", () => {
  it("a complete pattern has none", () => expect(patternIssues(pattern)).toEqual([]));
  it("no time limit, no sections, wrong total, section times over the paper time", () => {
    expect(patternIssues({ ...pattern, durationMinutes: 0 })).toEqual(["No time limit is set for this paper. Add the official duration in Tracks."]);
    expect(patternIssues({ ...pattern, sections: [] })).toContain("The paper has no sections. Add them in Tracks.");
    expect(patternIssues({ ...pattern, totalQuestions: 1 })).toEqual(["The sections add up to 20 questions, but the paper says 1."]);
    expect(patternIssues({ ...pattern, durationMinutes: 40 })).toEqual(["The section times add up to 60 minutes, more than the 40 minutes for the whole paper."]);
  });
  it("notes: only a practice pattern", () => {
    expect(patternNotes(pattern)).toEqual([]);
    expect(patternNotes({ ...pattern, practice: true })).toHaveLength(1);
  });
});

describe("fullMockIssues", () => {
  it("a mock that matches the pattern has none", () => expect(fullMockIssues(pattern, [ids("a", 10), ids("b", 10)])).toEqual([]));
  it("a missing time limit, wrong counts, a stray section and repeats are all named", () => {
    expect(fullMockIssues({ ...pattern, durationMinutes: 0 }, [ids("a", 10), ids("b", 10)])).toEqual(["No time limit is set for this paper. Add the official duration in Tracks."]);
    expect(fullMockIssues(pattern, [ids("a", 9), ids("b", 10)])).toEqual(["A has 9 questions; the exam asks 10.", "The test has 19 questions; the exam asks 20."]);
    expect(fullMockIssues(pattern, [ids("a", 10), ids("b", 10), ids("c", 1)])).toContain('The section "c" is not part of this exam\'s pattern.');
    expect(fullMockIssues(pattern, [ids("a", 10), { sectionCode: "b", questionIds: ["a0", ...ids("b", 9).questionIds] }])).toContain("The same question appears twice.");
    expect(fullMockIssues(pattern, [ids("a", 10)])).toContain("B has 0 questions; the exam asks 10.");
  });
});

describe("difficulty mix", () => {
  it("bands: 1-2 easy, 3 medium, 4-5 hard", () => {
    expect([1, 2, 3, 4, 5].map(bandOf)).toEqual(["easy", "easy", "medium", "hard", "hard"]);
  });
  it("default is 20 / 50 / 30 and targets always add up to the count", () => {
    expect(DEFAULT_DIFFICULTY_MIX).toEqual({ easy: 20, medium: 50, hard: 30 });
    expect(bandTargets(100, DEFAULT_DIFFICULTY_MIX)).toEqual({ easy: 20, medium: 50, hard: 30 });
    for (const n of [1, 3, 5, 7, 25, 35, 75]) {
      const t = bandTargets(n, DEFAULT_DIFFICULTY_MIX);
      expect(t.easy + t.medium + t.hard).toBe(n);
    }
    expect(bandTargets(5, DEFAULT_DIFFICULTY_MIX)).toEqual({ easy: 1, medium: 2, hard: 2 });
  });
  it("normalise: only whole percents that add up to 100 are kept", () => {
    expect(normaliseMix({ easy: 10, medium: 40, hard: 50 })).toEqual({ mix: { easy: 10, medium: 40, hard: 50 }, valid: true });
    expect(normaliseMix({ easy: 10, medium: 40, hard: 40 })).toEqual({ mix: DEFAULT_DIFFICULTY_MIX, valid: false });
    expect(normaliseMix({ easy: -10, medium: 60, hard: 50 }).valid).toBe(false);
    expect(normaliseMix({ easy: 33.3, medium: 33.3, hard: 33.4 }).valid).toBe(false);
  });
});
