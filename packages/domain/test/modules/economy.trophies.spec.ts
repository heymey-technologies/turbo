// r22: the trophy catalogue lives in the database and unlocks come from real, server-seen activity.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { DomainError } from "../../src/shared/errors.js";
import { createEconomyProgression, mockPercent, trophyProgress } from "../../src/modules/economy/index.js";
import { FakeEconomyRepo, fakePeople } from "./economy.fakes.js";

const U1 = "0199f5a0-0000-7000-8000-000000000001";
const U2 = "0199f5a0-0000-7000-8000-000000000002";

function make(external: Record<string, number> = {}) {
  const clock = new FakeClock("2026-11-25T04:30:00.000Z");
  const repo = new FakeEconomyRepo();
  const api = createEconomyProgression({
    repository: repo,
    clock,
    people: fakePeople({ [U1]: { nickname: "Kavi" } }),
    learning: { subjectFullyLit: async () => false },
    metrics: { value: async (_u, m) => external[m] ?? 0 },
  });
  return { api, repo, clock, external };
}

let n = 0;
const lit = (clock: FakeClock, userId = U1) => ({
  type: "mastery.lamp_changed",
  occurredAt: clock.now(),
  payload: { userId, topicId: `0199f5a0-0000-7000-9000-${String(++n).padStart(12, "0")}`, source: "online", kinds: ["lit"] },
});
const mockDone = (clock: FakeClock, correct: number, wrong: number, unanswered: number, attemptId: string) => ({
  type: "exam_hall.mock_submitted",
  occurredAt: clock.now(),
  payload: { userId: U1, attemptId, status: "submitted", correct, wrong, unanswered },
});
const item = async (api: ReturnType<typeof make>["api"], code: string) => (await api.trophies(U1)).items.find((t) => t.code === code)!;

describe("pure rules", () => {
  it("progress is clamped to the target and null when the measure is an event", () => {
    const def = { criteria: "lamps_lit", threshold: 10 };
    expect(trophyProgress(def, 3)).toEqual({ current: 3, target: 10 });
    expect(trophyProgress(def, 99)).toEqual({ current: 10, target: 10 });
    expect(trophyProgress({ criteria: "event", threshold: 1 }, 0)).toBeNull();
  });

  it("a mock percentage counts right answers over all questions, and is null for a blank mock", () => {
    expect(mockPercent({ correct: 7, wrong: 2, unanswered: 1 })).toBe(70);
    expect(mockPercent({ correct: 1, wrong: 0, unanswered: 2 })).toBe(33);
    expect(mockPercent({ correct: 0, wrong: 0, unanswered: 40 })).toBeNull();
  });
});

describe("trophies from the catalogue", () => {
  it("every locked trophy shows real progress from real activity", async () => {
    const { api, clock } = make();
    for (let i = 0; i < 3; i++) await api.onLearningEvent(lit(clock));
    const t = await item(api, "lamps_10");
    expect(t).toMatchObject({ unlockedAt: null, progress: { current: 3, target: 10 }, rewardPoints: 25 });
    expect(await item(api, "first_lamp")).toMatchObject({ unlockedAt: clock.now().toISOString(), progress: { current: 1, target: 1 } });
  });

  it("unlocking pays the catalogue's Points once, and a replayed event pays nothing more", async () => {
    const { api, clock } = make();
    const e = lit(clock);
    await api.onLearningEvent(e);
    await api.onLearningEvent(e);
    const p = await api.progress(U1);
    expect(p.trophies.map((x) => x.code)).toEqual(["first_lamp"]);
    expect(p.points).toBe(10);
  });

  it("the tenth lit lamp unlocks lamps_10", async () => {
    const { api, clock } = make();
    for (let i = 0; i < 10; i++) await api.onLearningEvent(lit(clock));
    expect((await item(api, "lamps_10")).unlockedAt).not.toBeNull();
    expect((await api.progress(U1)).points).toBe(10 + 25);
  });

  it("mock score trophies use the best finished mock; blank mocks and weaker mocks change nothing", async () => {
    const { api, clock } = make();
    await api.onLearningEvent(mockDone(clock, 0, 0, 30, "a0"));
    expect((await item(api, "mock_score_60")).progress).toEqual({ current: 0, target: 60 });
    await api.onLearningEvent(mockDone(clock, 7, 2, 1, "a1"));
    expect((await item(api, "mock_score_60")).unlockedAt).not.toBeNull();
    expect(await item(api, "mock_score_80")).toMatchObject({ unlockedAt: null, progress: { current: 70, target: 80 } });
    await api.onLearningEvent(mockDone(clock, 3, 5, 2, "a2"));
    expect((await item(api, "mock_score_80")).progress).toEqual({ current: 70, target: 80 });
  });

  it("level and study-day trophies come from XP", async () => {
    const { api, clock } = make();
    for (let i = 0; i < 20; i++) await api.onLearningEvent(lit(clock)); // 25 XP each = 500 XP = level 3
    expect((await item(api, "level_5")).progress).toEqual({ current: 3, target: 5 });
  });

  it("posts, followers and referrals come from the other modules, and unlock when evaluated", async () => {
    const { api, external } = make();
    external.posts = 1;
    external.followers = 7;
    expect(await api.evaluateTrophies(U1)).toEqual(["first_post"]);
    expect(await item(api, "followers_10")).toMatchObject({ unlockedAt: null, progress: { current: 7, target: 10 } });
    external.followers = 10;
    expect(await api.evaluateTrophies(U1)).toEqual(["followers_10"]);
    expect(await api.evaluateTrophies(U1)).toEqual([]);
  });

  it("listing trophies catches up on anything a missed hook should have unlocked", async () => {
    const { api, external } = make({ referrals: 1 });
    expect((await item(api, "first_referral")).unlockedAt).not.toBeNull();
    expect(external.referrals).toBe(1);
  });

  it("an event trophy has no progress bar and unlocks only when the server says so", async () => {
    const { api } = make();
    expect(await item(api, "subject_lit")).toMatchObject({ unlockedAt: null, progress: null });
    expect(await api.awardTrophy(U1, "subject_lit")).toBe(true);
    expect(await api.awardTrophy(U1, "subject_lit")).toBe(false);
    expect((await item(api, "subject_lit")).unlockedAt).not.toBeNull();
  });

  it("an unknown or switched-off code is refused", async () => {
    const { api, repo } = make();
    await expect(api.awardTrophy(U1, "free_sparks")).rejects.toThrow(DomainError);
    repo.catalogue.find((t) => t.code === "subject_lit")!.active = false;
    await expect(api.awardTrophy(U1, "subject_lit")).rejects.toThrow(DomainError);
  });

  it("a catalogue reward above the cap is never paid: the trophy unlocks as a badge only", async () => {
    const { api, repo, clock } = make();
    repo.catalogue.find((t) => t.code === "first_lamp")!.rewardPoints = 5000;
    await api.onLearningEvent(lit(clock));
    expect((await api.progress(U1)).trophies.map((x) => x.code)).toEqual(["first_lamp"]);
    expect((await api.progress(U1)).points).toBe(0);
  });

  it("a new unlock is uncelebrated until the app marks it seen, and marking twice is harmless", async () => {
    const { api, clock } = make();
    await api.onLearningEvent(lit(clock));
    expect((await item(api, "first_lamp")).celebrated).toBe(false);
    expect(await api.markTrophiesSeen(U1)).toEqual({ marked: 1 });
    expect(await api.markTrophiesSeen(U1)).toEqual({ marked: 0 });
    expect((await item(api, "first_lamp")).celebrated).toBe(true);
  });

  it("one person's activity never unlocks another person's trophy", async () => {
    const { api, clock } = make();
    await api.onLearningEvent(lit(clock, U2));
    expect((await api.trophies(U1)).items.filter((t) => t.unlockedAt)).toEqual([]);
  });

  it("a retired event trophy is never listed, even when it was earned", async () => {
    const { api, repo, clock } = make();
    repo.catalogue.push({ code: "expo_challenge", title: "Old event", description: "Old.", hint: "Old.", tier: "bronze", criteria: "event", threshold: 1, rewardPoints: 0, sortOrder: 60 });
    repo.trophies.push({ userId: U1, code: "expo_challenge", earnedAt: clock.now(), celebratedAt: null });
    const list = await api.trophies(U1);
    expect(list.items.map((t) => t.code)).not.toContain("expo_challenge");
    expect(list.unlocked).toBe(0);
  });

  it("the list reports unlocked and total counts from the catalogue", async () => {
    const { api, clock } = make();
    await api.onLearningEvent(lit(clock));
    const list = await api.trophies(U1);
    expect([list.unlocked, list.total]).toEqual([1, list.items.length]);
  });
});
