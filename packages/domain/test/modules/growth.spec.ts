import { describe, expect, it } from "vitest";
import { composeGrowth, growthWindow } from "../../src/modules/liveops/index.js";

describe("Desk Growth", () => {
  it("covers the last N IST days, oldest first, ending today in India", () => {
    // 20:00 UTC on 29 Nov is 01:30 on 30 Nov in India.
    const w = growthWindow(new Date("2026-11-29T20:00:00Z"), 3);
    expect(w.days).toEqual(["2026-11-28", "2026-11-29", "2026-11-30"]);
    // Midnight IST on 28 Nov.
    expect(w.since.toISOString()).toBe("2026-11-27T18:30:00.000Z");
  });

  it("fills empty days with zero and ignores rows outside the window", () => {
    const g = composeGrowth(["2026-11-29", "2026-11-30"], {
      signups: [{ day: "2026-11-30", n: 4 }, { day: "2026-10-01", n: 99 }],
      posts: [],
      comments: [{ day: "2026-11-29", n: 2 }],
      focusMinutes: [{ day: "2026-11-29", n: 50 }],
      proPurchases: [],
      active: [],
    });
    const by = Object.fromEntries(g.series.map((s) => [s.key, s]));
    expect(by.signups!.points).toEqual([0, 4]);
    expect(by.signups!.total).toBe(4);
    expect(by.posts!.points).toEqual([0, 0]);
    expect(by.comments!.points).toEqual([2, 0]);
    expect(by.focusMinutes!.total).toBe(50);
  });

  it("counts a learner active once per day across every study source", () => {
    const g = composeGrowth(["2026-11-30"], {
      signups: [],
      posts: [],
      comments: [],
      focusMinutes: [],
      proPurchases: [],
      active: [
        [{ day: "2026-11-30", userId: "a" }, { day: "2026-11-30", userId: "b" }],
        [{ day: "2026-11-30", userId: "a" }],
      ],
    });
    const active = g.series.find((s) => s.key === "activeLearners")!;
    expect(active.points).toEqual([2]);
    // Distinct learners do not add up across days, so the total is the busiest day, not a sum.
    expect(active.total).toBe(2);
  });
});
