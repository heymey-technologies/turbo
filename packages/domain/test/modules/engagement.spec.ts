import { describe, expect, it } from "vitest";
import {
  DEFAULT_TEMPLATES,
  buildProfile,
  detectMilestones,
  emptyLearnerState,
  nextActions,
  pickNudge,
  rollSurprise,
  type LearnerState,
} from "../../src/modules/engagement/index.js";

const NOW = new Date("2026-12-01T03:00:00.000Z"); // 08:30 IST, Tuesday
const U = "0199f5a0-0000-7000-8000-000000000001";
const state = (o: Partial<LearnerState>): LearnerState => ({ ...emptyLearnerState(U), lastActiveAt: new Date("2026-11-30T12:00:00Z"), ...o });

describe("nudge planner: one meaningful nudge from real state", () => {
  it("names the actual topic when a Lit check is waiting after a finished lesson", () => {
    const n = pickNudge(state({ litCheckPending: { topicId: "t1", topicName: "Fundamental Rights" } }), DEFAULT_TEMPLATES, { now: NOW });
    expect(n).toMatchObject({ templateKey: "nudge.lit_check_pending", trigger: "motivated", category: "study" });
    expect(n?.body).toContain("Fundamental Rights");
    expect(n?.route).toBe("/topic/t1");
  });

  it("an unfinished mock comes before everything else that is not a return", () => {
    const n = pickNudge(
      state({ mockInProgress: { attemptId: "a1", title: "Group 4 Mock 2" }, litCheckPending: { topicId: "t1", topicName: "X" }, recallDue: { count: 3, topicName: "Y" } }),
      DEFAULT_TEMPLATES,
      { now: NOW },
    );
    expect(n?.templateKey).toBe("nudge.mock_in_progress");
    expect(n?.body).toContain("Group 4 Mock 2");
  });

  it("someone back after days away gets the topic they left, not a generic plea", () => {
    const n = pickNudge(state({ lastActiveAt: new Date("2026-11-25T12:00:00Z"), lastTopicName: "Percentages", recallDue: { count: 2, topicName: "Y" } }), DEFAULT_TEMPLATES, { now: NOW });
    expect(n?.templateKey).toBe("nudge.return_pickup");
    expect(n?.body).toContain("Percentages");
    expect(`${n?.title} ${n?.body}`).not.toMatch(/miss you|streak|lost|hurry|last chance/i);
  });

  it("counts lamps due for recall and says how many", () => {
    const n = pickNudge(state({ recallDue: { count: 3, topicName: "Rivers of India" } }), DEFAULT_TEMPLATES, { now: NOW });
    expect(n?.templateKey).toBe("nudge.recall_due");
    expect(n?.body).toMatch(/3 lamps/);
  });

  it("an exam within the window is named with its real day count", () => {
    const n = pickNudge(state({ examSoon: { examName: "TNPSC Group 4", days: 12 } }), DEFAULT_TEMPLATES, { now: NOW });
    expect(n).toMatchObject({ templateKey: "nudge.exam_soon", category: "exam" });
    expect(n?.body).toContain("12 days");
  });

  it("minors never get social nudges", () => {
    const s = state({ social: { newFollowers: 2, newComments: 1 } });
    expect(pickNudge(s, DEFAULT_TEMPLATES, { now: NOW })?.templateKey).toBe("nudge.social_new");
    expect(pickNudge({ ...s, minor: true }, DEFAULT_TEMPLATES, { now: NOW })).toBeNull();
  });

  it("nothing real to say means no nudge", () => {
    expect(pickNudge(state({}), DEFAULT_TEMPLATES, { now: NOW })).toBeNull();
  });

  it("a switched-off template is skipped and the next real signal is used", () => {
    const templates = DEFAULT_TEMPLATES.map((t) => (t.key === "nudge.recall_due" ? { ...t, active: false } : t));
    const n = pickNudge(state({ recallDue: { count: 1, topicName: "A" }, planStep: { title: "Practice: Ratios", minutes: 15 } }), templates, { now: NOW });
    expect(n?.templateKey).toBe("nudge.plan_next");
    expect(n?.body).toContain("Practice: Ratios");
  });

  it("singular wording for one", () => {
    const n = pickNudge(state({ recallDue: { count: 1, topicName: "A" } }), DEFAULT_TEMPLATES, { now: NOW });
    expect(n?.body).toMatch(/1 lamp\b/);
  });

  it("the Sunday report nudge only on Sunday with a real report", () => {
    const sunday = new Date("2026-12-06T04:00:00Z");
    expect(pickNudge(state({ weeklyReportId: "r1" }), DEFAULT_TEMPLATES, { now: sunday })?.templateKey).toBe("nudge.weekly_report");
    expect(pickNudge(state({ weeklyReportId: "r1" }), DEFAULT_TEMPLATES, { now: NOW })).toBeNull();
  });

  it("a trophy close to unlock says exactly what is left", () => {
    const n = pickNudge(state({ trophyClose: { title: "Ten Lamps", remaining: 2 } }), DEFAULT_TEMPLATES, { now: NOW });
    expect(n?.body).toContain("2 more");
    expect(n?.body).toContain("Ten Lamps");
  });
});

describe("next best action", () => {
  it("returns one best action, two alternatives and a 2-minute option, each with a reason", () => {
    const r = nextActions(
      state({ litCheckPending: { topicId: "t1", topicName: "Preamble" }, recallDue: { count: 2, topicName: "Rivers", topicId: "t2" }, planStep: { title: "Lesson: Ratios", minutes: 20 } }),
      { preferredSessionMinutes: 15, weakTopics: [{ topicId: "t9", topicName: "Simplification" }] },
    );
    expect(r.best).toMatchObject({ kind: "lit_check", topicId: "t1" });
    expect(r.best.reason).toMatch(/^Because /);
    expect(r.alternatives).toHaveLength(2);
    expect(r.alternatives.map((a) => a.kind)).toEqual(["recall", "plan_step"]);
    expect(r.quick.minutes).toBeLessThanOrEqual(2);
    expect(r.quick.reason).toMatch(/^Because /);
  });

  it("a brand new learner is pointed at a first lesson, never at nothing", () => {
    const r = nextActions(state({ lastActiveAt: null }), { preferredSessionMinutes: null, weakTopics: [] });
    expect(r.best.kind).toBe("first_lesson");
    expect(r.alternatives.length).toBeGreaterThanOrEqual(1);
    expect(r.quick.kind).toBe("quick_quiz");
  });

  it("weak topics feed the quick option", () => {
    const r = nextActions(state({}), { preferredSessionMinutes: 25, weakTopics: [{ topicId: "t9", topicName: "Simplification" }] });
    expect(r.quick).toMatchObject({ kind: "quick_quiz", topicId: "t9" });
    expect(r.quick.reason).toContain("Simplification");
  });
});

describe("profile signals", () => {
  it("learns the usual study hour and nudges 30 minutes before it", () => {
    const hours = Array(24).fill(0);
    hours[19] = 9;
    hours[7] = 3;
    const p = buildProfile({ istHourCounts: hours, sessionMinutes: [10, 20, 30, 25, 15] });
    expect(p.notifyMinute).toBe(18 * 60 + 30);
    expect(p.preferredSessionMinutes).toBe(20);
    expect(p.activeHours).toEqual([19, 7]);
  });

  it("too little activity: no learned hour (falls back to the default time)", () => {
    const p = buildProfile({ istHourCounts: Array(24).fill(0).map((_, i) => (i === 9 ? 2 : 0)), sessionMinutes: [] });
    expect(p.notifyMinute).toBeNull();
    expect(p.preferredSessionMinutes).toBeNull();
  });

  it("midnight study never schedules a nudge before midnight wraps badly", () => {
    const hours = Array(24).fill(0);
    hours[0] = 10;
    expect(buildProfile({ istHourCounts: hours, sessionMinutes: [] }).notifyMinute).toBe(23 * 60 + 30);
  });
});

describe("milestones", () => {
  it("detects each milestone from real facts, once", () => {
    const facts = { lessonsCompleted: 1, activeDays: 3, hardCorrect: 1, mockBestImproved: true, featuresUsed: ["focus"] };
    expect(detectMilestones(facts, new Set()).sort()).toEqual(["feature_focus", "first_3_days", "first_hard_right", "first_lesson", "mock_personal_best"].sort());
    expect(detectMilestones(facts, new Set(["first_lesson", "first_3_days", "first_hard_right", "feature_focus"]))).toEqual(["mock_personal_best"]);
    expect(detectMilestones({ ...facts, activeDays: 7 }, new Set())).toContain("days_7");
  });

  it("nothing done, nothing celebrated", () => {
    expect(detectMilestones({ lessonsCompleted: 0, activeDays: 0, hardCorrect: 0, mockBestImproved: false, featuresUsed: [] }, new Set())).toEqual([]);
  });
});

describe("surprise bonus (Points only, bounded, published odds)", () => {
  const odds = { chancePercent: 10, points: [5, 10, 15, 20] };
  it("pays nothing without completed activity today", () => {
    expect(rollSurprise({ completedToday: false, minor: false }, odds, () => 0)).toBe(0);
  });
  it("minors get no chance-based rewards", () => {
    expect(rollSurprise({ completedToday: true, minor: true }, odds, () => 0)).toBe(0);
  });
  it("uses the published odds: a roll under the chance wins one of the published amounts", () => {
    const rolls = [3, 2]; // 3 < 10 -> win; index 2 -> 15
    expect(rollSurprise({ completedToday: true, minor: false }, odds, () => rolls.shift() ?? 0)).toBe(15);
    expect(rollSurprise({ completedToday: true, minor: false }, odds, () => 50)).toBe(0);
  });
});

// ------------------------------------------------------------------ application (fakes at the module's ports)

import { FakeClock } from "@heymey/testing";
import { createEngagementModule, type EngagementProfileRow, type EngagementRepository, type MilestoneRow } from "../../src/modules/engagement/index.js";

function fakeRepo(profiles: EngagementProfileRow[]) {
  const ms = new Map<string, MilestoneRow[]>();
  const repo: EngagementRepository = {
    templates: async () => [],
    profile: async (u) => profiles.find((p) => p.userId === u) ?? null,
    refreshedSince: async () => new Set<string>(),
    upsertProfile: async (p) => {
      const i = profiles.findIndex((x) => x.userId === p.userId);
      if (i >= 0) profiles[i] = p;
      else profiles.push(p);
    },
    dueForWindow: async (w, after, limit) =>
      profiles
        .filter((p) => (p.notifyMinute ?? w.defaultMinute) >= w.fromMinute && (p.notifyMinute ?? w.defaultMinute) <= w.toMinute && (p.lastActiveAt ?? new Date(0)) >= w.activeSince)
        .map((p) => p.userId)
        .sort()
        .filter((u) => !after || u > after)
        .slice(0, limit),
    milestones: async (u) => ms.get(u) ?? [],
    addMilestone: async (u, m) => {
      const l = ms.get(u) ?? [];
      if (l.some((x) => x.code === m.code)) return false;
      ms.set(u, [...l, m]);
      return true;
    },
    forgetUser: async (u) => (ms.delete(u) ? 1 : 0),
  };
  return repo;
}

const prof = (userId: string, notifyMinute: number | null): EngagementProfileRow => ({
  userId, notifyMinute, preferredSessionMinutes: null, activeHours: [], weakTopicIds: [], favouriteSubjectIds: [], lastActiveAt: new Date("2026-11-30T12:00:00Z"), minor: false, updatedAt: NOW,
});

describe("notify-plan job", () => {
  it("nudges only learners whose time is in this 10-minute window, once per IST day", async () => {
    const delivered: string[] = [];
    const api = createEngagementModule({
      repository: fakeRepo([prof("u1", 8 * 60 + 30), prof("u2", null), prof("u3", 8 * 60 + 35)]),
      clock: new FakeClock("2026-12-01T03:02:00.000Z"), // 08:32 IST
      facts: {
        states: async (ids) => new Map(ids.map((id) => [id, state({ userId: id, recallDue: { count: 2, topicName: "Rivers" } })])),
        activeUserIds: async () => [], profileFacts: async () => new Map(), weakTopics: async () => [],
        milestoneFacts: async () => { throw new Error("unused"); },
      },
      notifier: { deliver: async (a) => (delivered.push(`${a.userId}|${a.dedupeKey}|${a.nudge.templateKey}`), "queued") },
      points: { award: async () => true },
    });
    const r = await api.planNudges({ maxUsers: 50 });
    expect(r).toMatchObject({ users: 2, done: true, outcomes: { queued: 2 } });
    expect(delivered).toEqual(["u1|nudge:2026-12-01:u1|nudge.recall_due", "u3|nudge:2026-12-01:u3|nudge.recall_due"]);
  });

  it("stops at the chunk size and says it is not done", async () => {
    const api = createEngagementModule({
      repository: fakeRepo(["a", "b", "c"].map((u) => prof(u, null))),
      clock: new FakeClock("2026-12-01T02:00:00.000Z"), // 07:30 IST, the default time
      facts: { states: async () => new Map(), activeUserIds: async () => [], profileFacts: async () => new Map(), weakTopics: async () => [], milestoneFacts: async () => { throw new Error("unused"); } },
      notifier: { deliver: async () => "queued" },
      points: { award: async () => true },
    });
    expect(await api.planNudges({ maxUsers: 2 })).toMatchObject({ users: 2, done: false, outcomes: { no_state: 2 } });
  });
});

describe("milestone check", () => {
  function setup(o: { minor?: boolean; rolls?: number[] } = {}) {
    const awards: string[] = [];
    const rolls = [...(o.rolls ?? [99])];
    const api = createEngagementModule({
      repository: fakeRepo([]),
      clock: new FakeClock("2026-12-01T10:00:00.000Z"),
      facts: {
        states: async () => new Map(), activeUserIds: async () => [], profileFacts: async () => new Map(), weakTopics: async () => [],
        milestoneFacts: async () => ({ lessonsCompleted: 1, activeDays: 1, hardCorrect: 0, mockBestImproved: true, featuresUsed: [], completedToday: true, latestMockAttemptId: "m1" }),
      },
      notifier: { deliver: async () => "queued" },
      points: { award: async (a) => (awards.push(`${a.code}=${a.amount}`), true) },
      randomInt: () => rolls.shift() ?? 99,
    });
    return { api, awards };
  }

  it("records each milestone once and pays its Points once", async () => {
    const { api, awards } = setup();
    const first = await api.checkMilestones(U, false);
    expect(first.earned.map((e) => e.code)).toEqual(["first_lesson", "mock_personal_best"]);
    expect((await api.checkMilestones(U, false)).earned).toEqual([]);
    expect(awards).toEqual(["first_lesson=20", "mock_personal_best:m1=30"]);
  });

  it("one surprise roll per IST day; a win pays published Points only", async () => {
    const { api, awards } = setup({ rolls: [0, 1] });
    expect((await api.checkMilestones(U, false)).surprisePoints).toBe(10);
    expect((await api.checkMilestones(U, false)).surprisePoints).toBeNull();
    expect(awards.filter((a) => a.startsWith("surprise:"))).toEqual(["surprise:2026-12-01=10"]);
  });

  it("minors never roll", async () => {
    const { api, awards } = setup({ minor: true, rolls: [0, 0] });
    expect((await api.checkMilestones(U, true)).surprisePoints).toBeNull();
    expect(awards.some((a) => a.startsWith("surprise:"))).toBe(false);
  });
});

describe("engagement-refresh job", () => {
  it("learns the profile from real facts, skips minors' habits, and moves on across calls", async () => {
    const profiles: EngagementProfileRow[] = [];
    const repo = { ...fakeRepo(profiles), refreshedSince: async (ids: readonly string[], since: Date) => new Set(profiles.filter((p) => ids.includes(p.userId) && p.updatedAt >= since).map((p) => p.userId)) };
    const hours = Array(24).fill(0);
    hours[20] = 6;
    const api = createEngagementModule({
      repository: repo,
      clock: new FakeClock(NOW),
      facts: {
        states: async () => new Map(),
        activeUserIds: async (_s, after, limit) => ["a", "b", "m"].filter((u) => !after || u > after).slice(0, limit),
        profileFacts: async (ids) => new Map(ids.map((id) => [id, { istHourCounts: hours, sessionMinutes: [20], weakTopicIds: ["t1"], favouriteSubjectIds: [], lastActiveAt: NOW, minor: id === "m" }])),
        weakTopics: async () => [],
        milestoneFacts: async () => { throw new Error("unused"); },
      },
      notifier: { deliver: async () => "queued" },
      points: { award: async () => true },
    });
    expect(await api.refreshProfiles({ maxUsers: 2 })).toEqual({ users: 2, done: false });
    expect(await api.refreshProfiles({ maxUsers: 2 })).toEqual({ users: 1, done: true });
    expect(profiles.find((p) => p.userId === "a")).toMatchObject({ notifyMinute: 19 * 60 + 30, preferredSessionMinutes: 20, weakTopicIds: ["t1"] });
    expect(profiles.find((p) => p.userId === "m")).toMatchObject({ notifyMinute: null, preferredSessionMinutes: null, activeHours: [], minor: true });
  });
});
