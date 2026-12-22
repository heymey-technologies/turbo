// Daily chest (plan v2 section 5): state, unlock rule, once per IST day, server-side draw from the published odds.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { DomainError } from "../../src/shared/errors.js";
import { DEFAULT_CHEST_ODDS, chestOddsPublic, createEconomyProgression, drawChest, parseChestOdds } from "../../src/modules/economy/index.js";
import { FakeEconomyRepo, fakePeople } from "./economy.fakes.js";

const U1 = "0199f5a0-0000-7000-8000-000000000001";
const T1 = "0199f5a0-0000-7000-9000-000000000001";

function make(opts: { odds?: string; roll?: number } = {}) {
  const clock = new FakeClock("2026-11-25T04:30:00.000Z");
  const repo = new FakeEconomyRepo();
  const settings = { int: async (_k: string, f: number) => f, text: async (k: string, f: string) => (k === "chest.odds" && opts.odds !== undefined ? opts.odds : f) };
  const rolls: number[] = [];
  const api = createEconomyProgression({
    repository: repo,
    clock,
    people: fakePeople({ [U1]: { nickname: "Kavi" } }),
    learning: { subjectFullyLit: async () => false },
    settings,
    randomInt: (max) => {
      rolls.push(max);
      return opts.roll ?? 0;
    },
  });
  return { api, repo, clock, rolls };
}

describe("daily chest", () => {
  it("is locked until a check-in or a study task today", async () => {
    const { api } = make();
    const s = await api.chest(U1);
    expect(s.status).toBe("study_first");
    expect(s.rewardPoints).toBeNull();
    await expect(api.openChest(U1)).rejects.toMatchObject({ code: "CHEST_LOCKED" });
    await expect(api.openChest(U1)).rejects.toBeInstanceOf(DomainError);
  });

  it("opens after the check-in, once per IST day, and a retry returns the same prize", async () => {
    const { api, repo, rolls } = make({ roll: 99 });
    await api.checkIn(U1);
    expect((await api.chest(U1)).status).toBe("ready");
    const first = await api.openChest(U1);
    expect(first).toMatchObject({ status: "opened", rewardPoints: 50, day: "2026-11-25" });
    expect(await api.openChest(U1)).toMatchObject({ status: "opened", rewardPoints: 50 });
    expect(rolls).toEqual([100]);
    expect(repo.points.filter((p) => p.reason === "game:daily_chest")).toHaveLength(1);
  });

  it("opens after a study task (learning XP today) without a check-in", async () => {
    const { api, clock } = make();
    await api.onLearningEvent({ type: "mastery.lamp_changed", occurredAt: clock.now(), payload: { userId: U1, topicId: T1, source: "online", kinds: ["lesson_done"] } });
    expect((await api.openChest(U1)).rewardPoints).toBe(5);
  });

  it("a new IST day brings a new chest; yesterday's study does not unlock it", async () => {
    const { api, clock } = make();
    await api.checkIn(U1);
    await api.openChest(U1);
    clock.set("2026-11-25T18:31:00.000Z"); // 00:01 IST next day
    expect((await api.chest(U1)).status).toBe("study_first");
  });

  it("odds come from settings and bad settings fall back to the default table", () => {
    expect(parseChestOdds('[{"points":7,"weight":1}]')).toEqual([{ points: 7, weight: 1 }]);
    for (const bad of ["nope", "[]", '[{"points":500,"weight":1}]', '[{"points":5,"weight":0}]', '[{"points":5,"weight":1,"sparks":1}]', '[{"points":1.5,"weight":1}]']) {
      expect(parseChestOdds(bad)).toEqual(DEFAULT_CHEST_ODDS);
    }
    expect(chestOddsPublic(DEFAULT_CHEST_ODDS).map((o) => o.chancePercent)).toEqual([50, 30, 15, 5]);
    expect(drawChest(DEFAULT_CHEST_ODDS, 0).points).toBe(5);
    expect(drawChest(DEFAULT_CHEST_ODDS, 80).points).toBe(20);
  });

  it("uses the settings table for both the shown odds and the draw", async () => {
    const { api, rolls } = make({ odds: '[{"points":3,"weight":1},{"points":9,"weight":3}]', roll: 2 });
    await api.checkIn(U1);
    const s = await api.openChest(U1);
    expect(s.odds).toEqual([{ points: 3, chancePercent: 25 }, { points: 9, chancePercent: 75 }]);
    expect(s.rewardPoints).toBe(9);
    expect(rolls).toEqual([4]);
  });
});
