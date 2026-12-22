import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { codeDefaults, type SettingsPort } from "../../src/shared/index.js";
import {
  DASH_RULES, buildCourse, courseDigest, createGames, maxScore, scoreChoices,
  type DashBoardEntry, type DashChoice, type DashCourseRow, type DashQuestion, type DashRepository, type DashRunRow,
} from "../../src/modules/games/index.js";
import { FakeGamesRepo, FakeRewards, fakeQuestions } from "./games.fakes.js";

const U = "0199f5a0-0000-7000-8000-000000000001";
const V = "0199f5a0-0000-7000-8000-000000000002";
const NOON = "2026-12-04T06:30:00.000Z"; // 12:00 IST

const pool = (n: number, over: Partial<DashQuestion> = {}): DashQuestion[] =>
  Array.from({ length: n }, (_, i) => ({
    id: `0199f5a1-0000-7000-8000-${String(i + 1).padStart(12, "0")}`, version: 1, kind: "single_choice", stem: `Capital of state ${i + 1}?`,
    options: [{ id: "a", text: `Right ${i}` }, { id: "b", text: `Wrong b${i}` }, { id: "c", text: `Wrong c${i}` }],
    correctOptionIds: ["a"], explanationMarkdown: `Because ${i + 1}`, ...over,
  }));

class FakeDashRepo implements DashRepository {
  courses: DashCourseRow[] = [];
  runs: DashRunRow[] = [];
  optIn = new Set<string>();
  /** Mates of each user (already filtered like the SQL: opted in both ways). */
  mates = new Map<string, string[]>();
  async course(day: string, examCode: string) { return this.courses.find((c) => c.day === day && c.examCode === examCode) ?? null; }
  async insertCourse(r: DashCourseRow) { if (await this.course(r.day, r.examCode)) return false; this.courses.push(r); return true; }
  async run(userId: string, day: string) { return this.runs.find((r) => r.userId === userId && r.day === day) ?? null; }
  async insertRun(r: DashRunRow) { if (await this.run(r.userId, r.day)) return false; this.runs.push({ ...r }); return true; }
  async finishRun(userId: string, day: string, f: Parameters<DashRepository["finishRun"]>[2]) {
    const r = await this.run(userId, day);
    if (!r || r.submittedAt) return false;
    Object.assign(r, f);
    return true;
  }
  async boardOptIn(userId: string) { return this.optIn.has(userId); }
  async setBoardOptIn(userId: string, on: boolean) { if (on) this.optIn.add(userId); else this.optIn.delete(userId); }
  async friendsBoard(userId: string, day: string): Promise<DashBoardEntry[]> {
    if (!this.optIn.has(userId)) return [];
    const ids = new Set([userId, ...(this.mates.get(userId) ?? []).filter((m) => this.optIn.has(m))]);
    return this.runs.filter((r) => ids.has(r.userId) && r.day === day && r.submittedAt && !r.notCounted)
      .sort((a, b) => b.score - a.score || (a.submittedAt as Date).getTime() - (b.submittedAt as Date).getTime())
      .map((r) => ({ userId: r.userId, displayName: r.userId === userId ? "Me" : "Mate", score: r.score }));
  }
}

function setup(o: { questions?: number; at?: string; settings?: SettingsPort } = {}) {
  const clock = new FakeClock(o.at ?? NOON);
  const dash = new FakeDashRepo();
  const rewards = new FakeRewards();
  const bank = pool(o.questions ?? 15);
  const games = createGames({
    repository: new FakeGamesRepo(), clock, rewards, questions: fakeQuestions(), randomInt: () => 0,
    flameDash: { repo: dash, questions: { pool: async () => bank }, settings: o.settings ?? codeDefaults },
  });
  return { games, clock, dash, rewards };
}

const stored = (s: ReturnType<typeof setup>) => (s.dash.courses[0] as DashCourseRow).gates;
/** All right lanes, answered at the middle of each gate window. */
const perfect = (s: ReturnType<typeof setup>): DashChoice[] =>
  stored(s).map((g) => ({ gate: g.index, lane: g.correctLane, atMs: g.opensAtMs + DASH_RULES.minReactionMs + 300 }));
const body = (digest: string, choices: DashChoice[]) => ({ examCode: "g4", digest, choices });
/** Move the clock to just after the last gate closes. */
const finishRun = (s: ReturnType<typeof setup>) => s.clock.set(new Date(new Date(NOON).getTime() + 59_000));

describe("flame dash course", () => {
  it("is the same for the same day and exam, whatever order the pool arrives in", () => {
    const a = buildCourse("2026-12-04", "g4", pool(18)) ?? [];
    const b = buildCourse("2026-12-04", "g4", [...pool(18)].reverse()) ?? [];
    expect(courseDigest(a)).toBe(courseDigest(b));
    expect(a.length).toBeGreaterThanOrEqual(12);
    expect(courseDigest(buildCourse("2026-12-05", "g4", pool(18)) ?? [])).not.toBe(courseDigest(a));
    expect(courseDigest(buildCourse("2026-12-04", "ssc-cgl", pool(18)) ?? [])).not.toBe(courseDigest(a));
  });

  it("uses 12 to 15 gates with 2 or 3 lanes and one right lane", () => {
    expect(buildCourse("2026-12-04", "g4", pool(40))).toHaveLength(15);
    for (const g of buildCourse("2026-12-04", "g4", pool(40)) ?? []) {
      expect([2, 3]).toContain(g.lanes.length);
      expect(g.lanes.filter((l) => l.id === g.correctLane)).toHaveLength(1);
      expect(g.closesAtMs).toBeLessThanOrEqual(DASH_RULES.durationMs);
    }
  });

  it("skips long stems, image questions, multi-answer and long options, and says not enough when too few remain", () => {
    expect(buildCourse("d", "e", pool(11))).toBeNull();
    const mixed = [...pool(11), ...pool(5, { stem: "x".repeat(91) }), ...pool(5, { imageUrl: "https://x/y.png" }), ...pool(5, { kind: "multiple_choice" }), ...pool(5, { correctOptionIds: ["a", "b"] })];
    expect(buildCourse("d", "e", mixed)).toBeNull();
    expect(buildCourse("d", "e", [...mixed, ...pool(1).map((q) => ({ ...q, stem: "Capital of Kerala?", id: "0199f5a1-0000-7000-8000-0000000000ff" }))])).not.toBeNull();
    const longOpts = pool(14).map((q) => ({ ...q, options: [{ id: "a", text: "ok" }, { id: "b", text: "y".repeat(40) }] }));
    expect(buildCourse("d", "e", longOpts)).toBeNull();
  });

  it("keeps Flame Dash to quick-recall theory: no arithmetic, no number-crunching, no repeated question", () => {
    const calc = [
      "What is 17 x 23?", "Find 25% of 480", "Calculate the average of 4, 8 and 12", "Simplify 3/4 + 5/6",
      "A train 120 m long runs at 54 km/h. Time to pass a pole?", "If 5 + 3 = 8, what is 8 + 9?", "Next in the series 2, 4, 8, ?",
    ].map((stem, i) => pool(1, { stem, id: `0199f5a1-0000-7000-8000-00000000a0${i}` })[0] as DashQuestion);
    expect(buildCourse("d", "e", [...pool(11), ...calc])).toBeNull(); // none of the maths items counted
    expect(buildCourse("d", "e", [...pool(11), ...pool(1, { stem: "Which year did India become a republic?", options: [{ id: "a", text: "1950" }, { id: "b", text: "1947" }], id: "0199f5a1-0000-7000-8000-0000000000fe" })])).not.toBeNull();
    const dup = (n: number) => pool(14).map((q, i) => ({ ...q, stem: i < n ? "Same stem?" : q.stem }));
    expect((buildCourse("d", "e", dup(3)) ?? []).filter((g) => g.prompt === "Same stem?")).toHaveLength(1);
    expect(buildCourse("d", "e", dup(4))).toBeNull(); // only 11 distinct questions
  });

  it("never gives a client the right lane or the explanation", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    expect(JSON.stringify(c)).not.toMatch(/correctLane|explanation|Because/);
    expect(c.gates.length).toBeGreaterThanOrEqual(12);
  });

  it("caches the course on first request and shows the not-enough state", async () => {
    const s = setup();
    await s.games.flameDashState(U, "g4");
    await s.games.flameDashState(V, "g4");
    expect(s.dash.courses).toHaveLength(1);
    const few = setup({ questions: 5 });
    expect((await few.games.flameDashState(U, "g4")).status).toBe("not_enough_questions");
    await expect(few.games.startFlameDash(U, "g4", false)).rejects.toMatchObject({ code: "DASH_NOT_ENOUGH_QUESTIONS" });
  });
});

describe("flame dash scoring", () => {
  const gates = buildCourse("d", "e", pool(12)) ?? [];
  const at = (g: (typeof gates)[number], extra = 0) => g.opensAtMs + DASH_RULES.minReactionMs + extra;

  it("scores 100 plus a growing combo bonus plus speed, and a wrong lane resets the combo", () => {
    const fast = gates.map((g) => ({ gate: g.index, lane: g.correctLane, atMs: at(g) }));
    const s = scoreChoices(gates, fast);
    expect(s.score).toBe(maxScore(12));
    expect(s.bestCombo).toBe(12);
    expect(s.accuracyPercent).toBe(100);
    const wrongLane = (g: (typeof gates)[number]) => (g.lanes.find((l) => l.id !== g.correctLane) as { id: string }).id;
    const broken = fast.map((c, i) => (i === 3 ? { ...c, lane: wrongLane(gates[3] as (typeof gates)[number]) } : c));
    const b = scoreChoices(gates, broken);
    expect(b.correctCount).toBe(11);
    expect(b.bestCombo).toBe(8);
    expect(b.score).toBeLessThan(s.score);
    expect(scoreChoices(gates, []).score).toBe(0);
  });

  it("gives less speed bonus for a slower tap", () => {
    const g = gates[0] as (typeof gates)[number];
    const quick = scoreChoices(gates, [{ gate: 0, lane: g.correctLane, atMs: at(g) }]).score;
    const slow = scoreChoices(gates, [{ gate: 0, lane: g.correctLane, atMs: g.closesAtMs }]).score;
    expect(quick).toBe(140);
    expect(slow).toBe(100);
  });

  it("no input can beat the maximum for the course", () => {
    const wild = gates.map((g) => ({ gate: g.index, lane: g.correctLane, atMs: 0 }));
    expect(scoreChoices(gates, wild).score).toBeLessThanOrEqual(maxScore(12));
  });
});

describe("flame dash scored run", () => {
  it("scores a good run, pays the finish Points once and shows the right answers for the review", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    finishRun(s);
    const r = await s.games.submitFlameDash(U, body(c.digest, perfect(s)));
    expect(r.notCounted).toBe(false);
    expect(r.accuracyPercent).toBe(100);
    expect(r.pointsAwarded).toBe(10);
    expect(r.review[0]?.correctText).toMatch(/^Right/);
    expect(r.review[0]?.explanationMarkdown).toMatch(/^Because/);
    expect(s.rewards.awards).toEqual([{ userId: U, game: "flame_dash", amount: 10, sourceKey: `flame_dash:${U}:2026-12-04` }]);
  });

  it("allows one scored run a day: no second start, no second submit", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    finishRun(s);
    await s.games.submitFlameDash(U, body(c.digest, perfect(s)));
    await expect(s.games.submitFlameDash(U, body(c.digest, perfect(s)))).rejects.toMatchObject({ code: "DASH_ALREADY_PLAYED" });
    await expect(s.games.startFlameDash(U, "g4", false)).rejects.toMatchObject({ code: "DASH_ALREADY_PLAYED" });
    expect(s.rewards.awards).toHaveLength(1);
  });

  it("restores a running run: a second start returns the same start time", async () => {
    const s = setup();
    const a = await s.games.startFlameDash(U, "g4", false);
    s.clock.set(new Date(new Date(NOON).getTime() + 20_000));
    const b = await s.games.startFlameDash(U, "g4", false);
    expect(b.startedAt).toBe(a.startedAt);
    expect((await s.games.flameDashState(U, "g4")).status).toBe("in_progress");
  });

  it("does not count a run submitted before it could have been played (too fast for the server clock)", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    const r = await s.games.submitFlameDash(U, body(c.digest, perfect(s))); // no time has passed
    expect(r).toMatchObject({ notCounted: true, score: 0, pointsAwarded: 0 });
    expect(s.rewards.awards).toEqual([]);
    expect((await s.games.flameDashState(U, "g4")).status).toBe("played");
  });

  it("does not count superhuman reactions or taps outside the gate window", async () => {
    for (const mutate of [
      (g: DashCourseRow["gates"][number]) => g.opensAtMs + 10,
      (g: DashCourseRow["gates"][number]) => g.closesAtMs + 500,
    ]) {
      const s = setup();
      const c = await s.games.startFlameDash(U, "g4", false);
      finishRun(s);
      const choices = stored(s).map((g) => ({ gate: g.index, lane: g.correctLane, atMs: mutate(g) }));
      expect(await s.games.submitFlameDash(U, body(c.digest, choices))).toMatchObject({ notCounted: true, pointsAwarded: 0 });
    }
  });

  it("does not count a run that comes in long after time ran out", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    s.clock.set(new Date(new Date(NOON).getTime() + 5 * 60_000));
    expect(await s.games.submitFlameDash(U, body(c.digest, perfect(s)))).toMatchObject({ notCounted: true, score: 0 });
  });

  it("closes an abandoned run as not counted so the day stays one run", async () => {
    const s = setup();
    await s.games.startFlameDash(U, "g4", false);
    s.clock.set(new Date(new Date(NOON).getTime() + 5 * 60_000));
    expect((await s.games.flameDashState(U, "g4")).result).toMatchObject({ notCounted: true });
    await expect(s.games.startFlameDash(U, "g4", false)).rejects.toMatchObject({ code: "DASH_ALREADY_PLAYED" });
  });

  it("rejects malformed choices, a wrong digest, and a submit with no run", async () => {
    const s = setup();
    await expect(s.games.submitFlameDash(U, body("d".repeat(32), []))).rejects.toMatchObject({ code: "DASH_RUN_NOT_FOUND" });
    const c = await s.games.startFlameDash(U, "g4", false);
    finishRun(s);
    await expect(s.games.submitFlameDash(U, body("0".repeat(32), perfect(s)))).rejects.toMatchObject({ code: "DASH_COURSE_CHANGED" });
    const dup = [{ gate: 0, lane: "a", atMs: 4000 }, { gate: 0, lane: "a", atMs: 4100 }];
    await expect(s.games.submitFlameDash(U, body(c.digest, dup))).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.games.submitFlameDash(U, body(c.digest, [{ gate: 99, lane: "a", atMs: 4000 }]))).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.games.submitFlameDash(U, body(c.digest, [{ gate: 0, lane: "z", atMs: 4000 }]))).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    // The run is still open after bad requests.
    expect((await s.games.submitFlameDash(U, body(c.digest, perfect(s)))).notCounted).toBe(false);
  });

  it("sleeps from 12 AM to 5 AM IST", async () => {
    const s = setup({ at: "2026-12-04T20:00:00.000Z" }); // 01:30 IST
    expect((await s.games.flameDashState(U, "g4")).asleep).toBe(true);
    await expect(s.games.startFlameDash(U, "g4", false)).rejects.toMatchObject({ code: "GAMES_SLEEPING" });
  });

  it("clamps the Desk Points setting and pays nothing when it is zero", async () => {
    const mk = (v: number): SettingsPort => ({ int: async (k, f) => (k === "flame_dash.finish_points" ? v : f), text: async (_k, f) => f });
    for (const [setting, paid] of [[0, 0], [9999, 50], [-4, 0]] as const) {
      const s = setup({ settings: mk(setting) });
      const c = await s.games.startFlameDash(U, "g4", false);
      finishRun(s);
      expect((await s.games.submitFlameDash(U, body(c.digest, perfect(s)))).pointsAwarded).toBe(paid);
      expect(s.rewards.awards.reduce((n, a) => n + a.amount, 0)).toBe(paid);
    }
  });

  it("needs a bigger pool when Desk raises the minimum, never below 12", async () => {
    const mk = (v: number): SettingsPort => ({ int: async (k, f) => (k === "flame_dash.min_gates" ? v : f), text: async (_k, f) => f });
    expect((await setup({ questions: 14, settings: mk(16) }).games.flameDashState(U, "g4")).status).toBe("not_enough_questions");
    expect((await setup({ questions: 12, settings: mk(1) }).games.flameDashState(U, "g4")).status).toBe("ready");
  });
});

describe("flame dash practice", () => {
  it("is locked until today's scored run is done, so it cannot leak the answers", async () => {
    const s = setup();
    await expect(s.games.startFlameDash(U, "g4", true)).rejects.toMatchObject({ code: "DASH_PRACTICE_LOCKED" });
    const c = await s.games.startFlameDash(U, "g4", false);
    await expect(s.games.practiceFlameDash(U, body(c.digest, []))).rejects.toMatchObject({ code: "DASH_PRACTICE_LOCKED" });
  });

  it("grades the same course with no record, no Points and no board entry, as often as wanted", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    finishRun(s);
    await s.games.submitFlameDash(U, body(c.digest, perfect(s)));
    const p = await s.games.startFlameDash(U, "g4", true);
    expect(p).toMatchObject({ practice: true, digest: c.digest });
    for (let i = 0; i < 3; i++) {
      const r = await s.games.practiceFlameDash(U, body(p.digest, perfect(s)));
      expect(r).toMatchObject({ practice: true, pointsAwarded: 0, board: [] });
      expect(r.score).toBeGreaterThan(0);
    }
    expect(s.dash.runs).toHaveLength(1);
    expect(s.rewards.awards).toHaveLength(1);
    await expect(s.games.practiceFlameDash(U, body("0".repeat(32), []))).rejects.toMatchObject({ code: "DASH_COURSE_CHANGED" });
    await expect(s.games.practiceFlameDash(U, body(p.digest, [{ gate: 99, lane: "a", atMs: 1 }]))).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("flame dash friends board", () => {
  async function play(s: ReturnType<typeof setup>, user: string, correctOnly: number) {
    const c = await s.games.startFlameDash(user, "g4", false);
    s.clock.set(new Date(s.clock.now().getTime() + 59_000));
    const choices = perfect(s).slice(0, correctOnly);
    const r = await s.games.submitFlameDash(user, body(c.digest, choices));
    s.clock.set(new Date(NOON));
    return r;
  }

  it("shows nothing until the player opts in, and only mates who also opted in", async () => {
    const s = setup();
    s.dash.mates.set(U, [V]);
    expect((await play(s, U, 12)).board).toEqual([]);
    await s.games.setFlameDashBoard(U, true);
    expect((await s.games.flameDashState(U, "g4")).board).toEqual([{ displayName: "Me", score: expect.any(Number), isMe: true }]);
    await play(s, V, 5);
    expect((await s.games.flameDashState(U, "g4")).board).toHaveLength(1); // V has not opted in
    await s.games.setFlameDashBoard(V, true);
    const board = (await s.games.flameDashState(U, "g4")).board;
    expect(board.map((b) => b.isMe)).toEqual([true, false]);
    expect(board[0]?.score).toBeGreaterThan(board[1]?.score ?? 0);
    expect(Object.keys(board[0] ?? {}).sort()).toEqual(["displayName", "isMe", "score"]);
    expect(await s.games.setFlameDashBoard(U, false)).toEqual({ optIn: false });
  });

  it("gives a cosmetic flame trail the next day to yesterday's top of a real friends board, never for a board of one", async () => {
    const s = setup();
    s.dash.mates.set(U, [V]);
    s.dash.mates.set(V, [U]);
    await s.games.setFlameDashBoard(U, true);
    await play(s, U, 12);
    s.clock.set(new Date("2026-12-05T06:30:00.000Z"));
    expect((await s.games.flameDashState(U, "g4")).flameTrailToday).toBe(false); // alone on the board
    s.clock.set(new Date(NOON));
    await s.games.setFlameDashBoard(V, true);
    await play(s, V, 4);
    s.clock.set(new Date("2026-12-05T06:30:00.000Z"));
    expect((await s.games.flameDashState(U, "g4")).flameTrailToday).toBe(true);
    expect((await s.games.flameDashState(V, "g4")).flameTrailToday).toBe(false);
  });

  it("keeps not-counted runs off the board", async () => {
    const s = setup();
    await s.games.setFlameDashBoard(U, true);
    const c = await s.games.startFlameDash(U, "g4", false);
    await s.games.submitFlameDash(U, body(c.digest, perfect(s))); // instantly: not counted
    expect((await s.games.flameDashState(U, "g4")).board).toEqual([]);
  });

  it("publishes the rules with no chance element, no stake and Points only", () => {
    const r = setup().games.rules().flameDash;
    expect(r).toMatchObject({ chanceElement: "none", stake: "none", scoredRunsPerDay: 1, prizeCurrencies: ["POINTS"], durationSeconds: 60 });
  });

  it("explains itself when Flame Dash is not wired", () => {
    const games = createGames({ repository: new FakeGamesRepo(), clock: new FakeClock(NOON), rewards: new FakeRewards(), questions: fakeQuestions(), randomInt: () => 0 });
    expect(() => games.flameDashState(U, "g4")).toThrow(/not wired/);
  });
});

describe("flame dash early finish", () => {
  it("does not count an empty run submitted the moment it starts, and pays nothing", async () => {
    const s = setup();
    const c = await s.games.startFlameDash(U, "g4", false);
    expect(await s.games.submitFlameDash(U, body(c.digest, []))).toMatchObject({ notCounted: true, pointsAwarded: 0 });
    expect(s.rewards.awards).toEqual([]);
  });
});
