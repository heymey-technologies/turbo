// PERMANENT (r22 trophies). A trophy pays Points only, from the catalogue, capped: never Sparks, never money.
// Never delete, skip or weaken (blueprint §26.2 rule 3). IDs live in MANIFEST.json.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  TROPHY_REWARD_MAX_POINTS,
  assertPointsReason,
  assertTrophyReward,
  createEconomyProgression,
} from "../../src/modules/economy/index.js";
import { FakeEconomyRepo, fakePeople } from "../modules/economy.fakes.js";

const firewallError = expect.objectContaining({ code: "FIREWALL_VIOLATION" });
const U = "0199f5a0-0000-7000-8000-000000000001";

describe("trophy firewall", () => {
  it("FW-032 A trophy pays Points only: a positive whole number up to the cap, reason trophy:<code>, never Sparks or anything worth money", async () => {
    for (const bad of [0, -5, 1.5, TROPHY_REWARD_MAX_POINTS + 1]) expect(() => assertTrophyReward(bad), String(bad)).toThrow(firewallError);
    for (const ok of [1, 50, TROPHY_REWARD_MAX_POINTS]) expect(() => assertTrophyReward(ok)).not.toThrow();
    expect(() => assertPointsReason("trophy:first_lamp")).not.toThrow();
    expect(() => assertPointsReason("trophy:")).toThrow(firewallError);

    const repo = new FakeEconomyRepo();
    const clock = new FakeClock("2026-11-25T04:30:00.000Z");
    const api = createEconomyProgression({ repository: repo, clock, people: fakePeople({}), learning: { subjectFullyLit: async () => false } });
    repo.catalogue.find((t) => t.code === "first_lamp")!.rewardPoints = TROPHY_REWARD_MAX_POINTS + 1;
    await api.onLearningEvent({ type: "mastery.lamp_changed", occurredAt: clock.now(), payload: { userId: U, topicId: "t1", source: "online", kinds: ["lit"] } });
    expect(repo.points.filter((p) => p.reason.startsWith("trophy:"))).toEqual([]);
  });
});
