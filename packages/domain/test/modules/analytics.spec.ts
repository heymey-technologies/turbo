import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { createAnalyticsModule, engagementCards, sanitizeEvent, type AnalyticsRepository, type DailyRow, type EventRow } from "../../src/modules/analytics/index.js";

const NOW = new Date("2026-12-01T06:30:00.000Z"); // 12:00 IST
const U = "0199f5a0-0000-7000-8000-000000000001";

describe("event sanitising (no personal data)", () => {
  it("keeps a known event with short code props", () => {
    expect(sanitizeEvent({ name: "lesson_complete", at: NOW.toISOString(), props: { level: "core", minutes: 12, source: "today" } }, NOW)).toEqual({
      name: "lesson_complete",
      at: NOW,
      props: { level: "core", minutes: 12, source: "today" },
    });
  });

  it("drops unknown event names", () => {
    expect(sanitizeEvent({ name: "keystroke", at: NOW.toISOString() }, NOW)).toBeNull();
  });

  it("strips keys and values that could carry personal data", () => {
    const e = sanitizeEvent({ name: "screen_view", at: NOW.toISOString(), props: { email: "a@b.in", screen: "today", note: "call 9876543210", q: "x@y.com", name: "Kavi" } }, NOW);
    expect(e?.props).toEqual({ screen: "today" });
  });

  it("clamps a phone clock in the future or far past to server time", () => {
    expect(sanitizeEvent({ name: "app_open", at: "2030-01-01T00:00:00Z" }, NOW)?.at).toEqual(NOW);
    expect(sanitizeEvent({ name: "app_open", at: "2020-01-01T00:00:00Z" }, NOW)).toBeNull();
  });

  it("keeps only allow-listed prop keys", () => {
    const props = { screen: "today", count: 3, device_id: "abc", topic_title: "Polity notes", offline: true };
    expect(sanitizeEvent({ name: "screen_view", at: NOW.toISOString(), props }, NOW)?.props).toEqual({ screen: "today", count: 3 });
  });

  it("accepts every event name the app sends, plus install and first lesson", () => {
    for (const name of ["action_start", "activity_done", "next_chosen", "done_for_today", "notify_prompt", "milestone", "app_first_open", "first_lesson_complete", "paywall_view"]) {
      expect(sanitizeEvent({ name, at: NOW.toISOString() }, NOW), name).not.toBeNull();
    }
    expect(sanitizeEvent({ name: "search", at: NOW.toISOString(), props: { q: "my name" } }, NOW)).toBeNull();
  });
});

function memRepo() {
  const events: EventRow[] = [];
  const repo: AnalyticsRepository = {
    insert: async (rows) => void events.push(...rows),
    rollup: async () => 0,
    daily: async () => [],
    purge: async () => ({ events: 0, activeDays: 0 }),
    forgetUser: async (u) => {
      const n = events.length;
      events.splice(0, n, ...events.filter((e) => e.userId !== u));
      return n - events.length;
    },
  };
  return { repo, events };
}

describe("ingest", () => {
  const body = { events: [{ name: "app_open", at: NOW.toISOString() }, { name: "nope", at: NOW.toISOString() }] };

  it("needs analytics consent and an adult account", async () => {
    const m = memRepo();
    const api = createAnalyticsModule({ repository: m.repo, clock: new FakeClock(NOW), consent: { analyticsGranted: async () => false } });
    expect(await api.ingest(U, { minor: false }, body)).toEqual({ accepted: 0, dropped: 2 });
    expect(await api.ingest(U, { minor: true }, body)).toEqual({ accepted: 0, dropped: 2 });
    expect(m.events).toEqual([]);
  });

  it("stores the known events with their IST day", async () => {
    const m = memRepo();
    const api = createAnalyticsModule({ repository: m.repo, clock: new FakeClock(NOW), consent: { analyticsGranted: async () => true } });
    expect(await api.ingest(U, { minor: false }, body)).toEqual({ accepted: 1, dropped: 1 });
    expect(m.events).toEqual([expect.objectContaining({ userId: U, name: "app_open", istDay: "2026-12-01" })]);
  });
});

describe("Desk engagement cards", () => {
  const rows: DailyRow[] = [
    { istDay: "2026-11-30", metric: "dau", key: "", value: 40 },
    { istDay: "2026-12-01", metric: "dau", key: "", value: 60 },
    { istDay: "2026-12-01", metric: "wau", key: "", value: 120 },
    { istDay: "2026-12-01", metric: "sessions", key: "", value: 150 },
    { istDay: "2026-12-01", metric: "cohort_size", key: "2026-11-30", value: 10 },
    { istDay: "2026-12-01", metric: "ret_d1", key: "2026-11-30", value: 4 },
    { istDay: "2026-12-01", metric: "users:onboarding_done", key: "", value: 6 },
    { istDay: "2026-12-01", metric: "users:onboarding_step", key: "", value: 10 },
    { istDay: "2026-12-01", metric: "funnel:onboarding", key: "exam", value: 10 },
    { istDay: "2026-12-01", metric: "funnel:onboarding", key: "goal", value: 7 },
    { istDay: "2026-12-01", metric: "users:lesson_complete", key: "", value: 30 },
    { istDay: "2026-12-01", metric: "feature:focus", key: "", value: 12 },
    { istDay: "2026-11-30", metric: "screen", key: "today", value: 30 },
    { istDay: "2026-12-01", metric: "screen", key: "today", value: 25 },
    { istDay: "2026-12-01", metric: "screen", key: "map", value: 9 },
    { istDay: "2026-12-01", metric: "screen", key: "rare", value: 4 },
    { istDay: "2026-12-01", metric: "users:app_first_open", key: "", value: 20 },
    { istDay: "2026-12-01", metric: "users:first_lesson_complete", key: "", value: 8 },
    { istDay: "2026-12-01", metric: "users:paywall_view", key: "", value: 3 },
  ];
  const cards = engagementCards(rows, ["2026-11-30", "2026-12-01"], [{ templateKey: "nudge.recall_due", sent: 20, opened: 5 }]);
  const card = (k: string) => cards.find((c) => c.key === k)?.data as Record<string, unknown>;

  it("active learners per day and the latest WAU", () => {
    expect(card("engagement_active")).toMatchObject({ dau: [40, 60], wau: 120, sessionsPerActive: 2.5 });
  });

  it("retention as a rate per cohort, null when no cohort yet", () => {
    expect(card("engagement_retention")).toMatchObject({ d1: 0.4, d3: null, d7: null, d30: null });
  });

  it("onboarding completion, funnel and core actions", () => {
    expect(card("engagement_onboarding")).toMatchObject({ started: 10, completed: 6, rate: 0.6, steps: [{ step: "exam", users: 10 }, { step: "goal", users: 7 }] });
    expect(card("engagement_core_actions")).toMatchObject({ lesson_complete: 30, practice_done: 0 });
    expect(card("engagement_features")).toMatchObject({ focus: 12 });
  });

  it("top screens by learners, groups under 5 left out", () => {
    expect(card("engagement_screens")).toEqual({ minGroup: 5, screens: [{ screen: "today", users: 55 }, { screen: "map", users: 9 }] });
  });

  it("install to first lesson to Pro screen, a step under 5 is hidden", () => {
    expect(card("engagement_conversion")).toEqual({
      minGroup: 5,
      steps: [
        { event: "app_first_open", users: 20, rate: null },
        { event: "first_lesson_complete", users: 8, rate: 0.4 },
        { event: "paywall_view", users: null, rate: null },
      ],
    });
  });

  it("never shows a daily count under 5", () => {
    const small = engagementCards([{ istDay: "2026-12-01", metric: "dau", key: "", value: 3 }, { istDay: "2026-12-01", metric: "wau", key: "", value: 4 }], ["2026-12-01"], []);
    expect((small.find((c) => c.key === "engagement_active")?.data as Record<string, unknown>)).toMatchObject({ dau: [null], wau: null, sessionsPerActive: null });
  });

  it("open rate per template", () => {
    expect(card("engagement_notifications")).toEqual({ templates: [{ templateKey: "nudge.recall_due", sent: 20, opened: 5, openRate: 0.25 }] });
  });
});
