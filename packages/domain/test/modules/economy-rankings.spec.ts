// Phase 4 rankings: who is opted in, and Points earned in a period (spending never lowers a rank).
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createEconomyProgression } from "../../src/modules/economy/index.js";
import { FakeEconomyRepo, fakePeople } from "./economy.fakes.js";

const U1 = "0199f5a0-0000-7000-8000-000000000001";
const U2 = "0199f5a0-0000-7000-8000-000000000002";

function make() {
  const clock = new FakeClock("2026-11-25T04:30:00.000Z");
  const repo = new FakeEconomyRepo();
  const api = createEconomyProgression({ repository: repo, clock, people: fakePeople({ [U1]: { nickname: "Kavi" } }), learning: { subjectFullyLit: async () => false } });
  return { api, repo };
}

describe("rankings inputs", () => {
  it("lists only users who opted in", async () => {
    const { api } = make();
    await api.setOptIn(U1, true);
    await api.setOptIn(U2, false);
    expect(await api.optedInUserIds()).toEqual([U1]);
  });

  it("sums only Points earned inside the period; spending is ignored", async () => {
    const { api, repo } = make();
    const inside = new Date("2026-11-24T00:00:00Z");
    await repo.awardPoints({ userId: U1, delta: 10, reason: "check_in", key: "a", at: inside });
    await repo.awardPoints({ userId: U1, delta: 25, reason: "game:spin", key: "b", at: inside });
    await repo.awardPoints({ userId: U1, delta: -30, reason: "spend:frame", key: "c", at: inside });
    await repo.awardPoints({ userId: U1, delta: 99, reason: "check_in", key: "d", at: new Date("2026-10-01T00:00:00Z") });
    const m = await api.pointsEarned([U1, U2], new Date("2026-11-23T00:00:00Z"), new Date("2026-11-30T00:00:00Z"));
    expect(m.get(U1)).toBe(35);
    expect(m.get(U2) ?? 0).toBe(0);
  });
});
