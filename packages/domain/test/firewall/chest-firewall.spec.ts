// PERMANENT. The daily chest pays Points only, from the published odds, once a day, with no entry payment.
// Never delete, skip or weaken (blueprint §26.2 rule 3). IDs live in MANIFEST.json.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { ChestState, routes } from "@heymey/contracts";
import { CHEST_MAX_POINTS, DEFAULT_CHEST_ODDS, chestOddsPublic, createEconomyProgression, parseChestOdds } from "../../src/modules/economy/index.js";
import { FakeEconomyRepo, fakePeople } from "../modules/economy.fakes.js";

const U = "0199f5a0-0000-7000-8000-000000000001";
const economyDir = join(import.meta.dirname, "../../src/modules/economy");

describe("chest firewall", () => {
  it("FW-031 The daily chest pays only Points from its published odds: never Sparks, XP or anything worth money, and it takes no payment", async () => {
    // Every possible roll pays Points through the ledger, never XP or Sparks, and never more than the cap.
    for (let roll = 0; roll < 100; roll += 7) {
      const repo = new FakeEconomyRepo();
      const economy = createEconomyProgression({
        repository: repo,
        clock: new FakeClock("2026-11-25T04:30:00.000Z"),
        people: fakePeople({}),
        learning: { subjectFullyLit: async () => false },
        randomInt: () => roll,
      });
      await economy.checkIn(U);
      const xpBefore = repo.xp.length;
      const s = await economy.openChest(U);
      expect(repo.xp.length).toBe(xpBefore);
      const chest = repo.points.filter((p) => p.reason !== "check_in");
      expect(chest).toHaveLength(1);
      expect(chest[0]!.reason).toBe("game:daily_chest");
      expect(chest[0]!.delta).toBe(s.rewardPoints);
      expect(chest[0]!.delta).toBeGreaterThan(0);
      expect(chest[0]!.delta).toBeLessThanOrEqual(CHEST_MAX_POINTS);
    }
    // The odds shown are the table drawn from, and they hold only Points.
    expect(chestOddsPublic(DEFAULT_CHEST_ODDS).reduce((s, o) => s + o.chancePercent, 0)).toBeCloseTo(100, 5);
    expect(parseChestOdds('[{"points":5,"weight":1,"currency":"SPARKS"}]')).toEqual(DEFAULT_CHEST_ODDS);
    expect(Object.keys(ChestState.shape).sort()).toEqual(["day", "odds", "rewardPoints", "status"]);
    // No chest route takes a body (no stake or payment).
    const chestRoutes = routes.filter((r) => r.path.includes("/chest"));
    expect(chestRoutes).toHaveLength(2);
    for (const r of chestRoutes) expect((r.request as { body?: unknown } | undefined)?.body).toBeUndefined();
    const src = ["domain/chest.ts", "application/chest.ts"].map((f) => readFileSync(join(economyDir, f), "utf8").replace(/\/\*[\s\S]*?\*\/|\/\/.*$/gm, "")).join("\n");
    expect(src).not.toMatch(/sparks|awardXp|xpAward|billing|entitlement/i);
  });
});
