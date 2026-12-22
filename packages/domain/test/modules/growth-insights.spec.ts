import { describe, expect, it } from "vitest";
import { matureCohort, percent, rangeOf, settleCard } from "../../src/modules/liveops/application/growth-insights.js";

describe("growth insights", () => {
  it("a failing card degrades to a reason and does not throw", async () => {
    const bad = await settleCard("mocks", async () => {
      throw new Error("relation does not exist: secret detail");
    });
    expect(bad).toEqual({ key: "mocks", ok: false, reason: expect.stringMatching(/could not be read/), data: null });
    expect(JSON.stringify(bad)).not.toMatch(/secret detail/);
    expect(await settleCard("ok", async () => ({ n: 1 }))).toEqual({ key: "ok", ok: true, reason: null, data: { n: 1 } });
  });

  it("gives no rate when there is nothing to divide by", () => {
    expect(percent(0, 0)).toBeNull();
    expect(percent(3, 12)).toBe(25);
    expect(percent(5, 4)).toBe(100);
  });

  it("only accepts the three date ranges", () => {
    expect(rangeOf(7)).toBe(7);
    expect(rangeOf(90)).toBe(90);
    expect(rangeOf(45)).toBe(30);
    expect(rangeOf(undefined)).toBe(30);
  });

  it("shows later weeks of a cohort only once every member has lived through them", () => {
    const c = { weekStart: "2026-11-02", size: 10, w1: 4, w2: 3, w4: 2 };
    const early = matureCohort(c, new Date("2026-11-12T00:00:00Z"));
    expect(early).toMatchObject({ w1Pct: null, w2Pct: null, w4Pct: null });
    const mid = matureCohort(c, new Date("2026-12-01T00:00:00Z"));
    expect(mid).toMatchObject({ w1Pct: 40, w2Pct: 30, w4Pct: null });
    expect(matureCohort(c, new Date("2026-12-20T00:00:00Z"))).toMatchObject({ w1Pct: 40, w2Pct: 30, w4Pct: 20 });
  });
});
