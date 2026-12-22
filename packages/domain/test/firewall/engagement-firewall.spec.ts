// PERMANENT (r23 engagement). Milestones and the daily surprise bonus pay Points only: never Sparks, never money.
// Never delete, skip or weaken (blueprint §26.2 rule 3). IDs live in MANIFEST.json.
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { assertPointsReason, assertSparksSource, createEconomyProgression, MILESTONE_REWARD_MAX_POINTS } from "../../src/modules/economy/index.js";
import { DEFAULT_SURPRISE_ODDS, rollSurprise } from "../../src/modules/engagement/index.js";
import { FakeEconomyRepo, fakePeople } from "../modules/economy.fakes.js";

const firewallError = expect.objectContaining({ code: "FIREWALL_VIOLATION" });
const modules = join(__dirname, "../../src/modules");
function sources(dir: string): string[] {
  return readdirSync(dir).flatMap((f) => {
    const p = join(dir, f);
    return statSync(p).isDirectory() ? sources(p) : p.endsWith(".ts") ? [readFileSync(p, "utf8")] : [];
  });
}

describe("engagement firewall", () => {
  it("FW-033 Engagement milestones and the daily surprise bonus pay Points only through the economy API: 1 to 50, reason milestone:<code>, idempotent, never Sparks; minors never roll", async () => {
    expect(() => assertPointsReason("milestone:first_lesson")).not.toThrow();
    expect(() => assertPointsReason("milestone:")).toThrow(firewallError);
    for (const s of ["milestone:first_lesson", "surprise", "surprise:2026-12-01"]) expect(() => assertSparksSource(s)).toThrow(firewallError);

    const repo = new FakeEconomyRepo();
    const api = createEconomyProgression({
      repository: repo,
      clock: new FakeClock("2026-12-01T04:30:00.000Z"),
      people: fakePeople({}),
      learning: { subjectFullyLit: async () => false },
    });
    const u = "0199f5a0-0000-7000-8000-000000000001";
    expect(await api.awardMilestonePoints({ userId: u, code: "first_lesson", amount: 20 })).toBe(true);
    expect(await api.awardMilestonePoints({ userId: u, code: "first_lesson", amount: 20 })).toBe(false);
    expect(repo.points.map((p) => [p.reason, p.delta])).toEqual([["milestone:first_lesson", 20]]);
    for (const bad of [0, -5, 1.5, MILESTONE_REWARD_MAX_POINTS + 1]) {
      await expect(api.awardMilestonePoints({ userId: u, code: "x", amount: bad })).rejects.toEqual(firewallError);
    }

    // Published odds stay within the cap, and minors never get a chance-based reward.
    for (const p of DEFAULT_SURPRISE_ODDS.points) expect(p).toBeLessThanOrEqual(MILESTONE_REWARD_MAX_POINTS);
    expect(rollSurprise({ completedToday: true, minor: true }, DEFAULT_SURPRISE_ODDS, () => 0)).toBe(0);

    const engagement = sources(join(modules, "engagement")).join("\n");
    expect(engagement).not.toMatch(/sparks|wallet|billing|entitlement|razorpay/i);
  });
});
