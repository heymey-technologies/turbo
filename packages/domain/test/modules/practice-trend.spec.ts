// Study stats: weekly practice trend (Phase 5). Pure function plus the use case over the in-memory repository.
import { describe, expect, it } from "vitest";
import { mondayOf, trendStart, weeklyTrend } from "../../src/modules/practice/index.js";

describe("practice trend", () => {
  it("finds the Monday of a week", () => {
    expect(mondayOf("2026-11-30")).toBe("2026-11-30"); // Monday
    expect(mondayOf("2026-12-06")).toBe("2026-11-30"); // Sunday
    expect(mondayOf("2026-12-02")).toBe("2026-11-30");
  });

  it("starts seven weeks before this week's Monday", () => {
    expect(trendStart("2026-12-02")).toBe("2026-10-12");
  });

  it("buckets days into 8 weeks, oldest first, with honest nulls", () => {
    const t = weeklyTrend(
      [
        { istDay: "2026-12-01", answered: 10, correct: 7 },
        { istDay: "2026-12-02", answered: 10, correct: 9 },
        { istDay: "2026-10-12", answered: 4, correct: 1 },
        { istDay: "2026-10-11", answered: 99, correct: 99 }, // before the window
      ],
      "2026-12-02",
    );
    expect(t.weeks).toHaveLength(8);
    expect(t.weeks[0]).toEqual({ weekStart: "2026-10-12", answered: 4, correct: 1, accuracyPct: 25 });
    expect(t.weeks[7]).toEqual({ weekStart: "2026-11-30", answered: 20, correct: 16, accuracyPct: 80 });
    expect(t.weeks[3]?.accuracyPct).toBeNull();
    expect(t.totalAnswered).toBe(24);
    expect(t.totalCorrect).toBe(17);
  });

  it("never reports more correct than answered", () => {
    const t = weeklyTrend([{ istDay: "2026-12-01", answered: 2, correct: 5 }], "2026-12-01");
    expect(t.weeks[7]?.accuracyPct).toBe(100);
  });

  it("is empty but complete with no answers", () => {
    const t = weeklyTrend([], "2026-12-01");
    expect(t.weeks.every((w) => w.answered === 0 && w.accuracyPct === null)).toBe(true);
    expect(t.totalAnswered).toBe(0);
  });
});
