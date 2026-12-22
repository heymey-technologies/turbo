// Daily study time can be up to 15 hours (900 minutes): real aspirants study 10 to 15 hours a day.
import { describe, expect, it } from "vitest";
import { PutPlanBody } from "../src/http/plan.js";

describe("PutPlanBody daily minutes", () => {
  it("accepts 15 minutes up to 900 minutes (15 h)", () => {
    expect(PutPlanBody.safeParse({ weekdayMinutes: 15, weekendMinutes: 900 }).success).toBe(true);
    expect(PutPlanBody.safeParse({ weekdayMinutes: 900, weekendMinutes: 720 }).success).toBe(true);
  });

  it("rejects more than 900 or fewer than 15 minutes", () => {
    expect(PutPlanBody.safeParse({ weekdayMinutes: 901, weekendMinutes: 60 }).success).toBe(false);
    expect(PutPlanBody.safeParse({ weekdayMinutes: 60, weekendMinutes: 14 }).success).toBe(false);
  });
});
