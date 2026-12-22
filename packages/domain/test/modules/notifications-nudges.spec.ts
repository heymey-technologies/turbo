// r23: planned nudges (inbox row + push through the send log), frequency, opens, FCM sending and erasure.
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  createNotificationsModule,
  defaultPrefs,
  type AlertPreferenceRepository,
  type AlertPrefs,
  type NoticeRepository,
  type NoticeRow,
  type PushTokenRepository,
  type SendLogRepository,
  type SendLogRow,
} from "../../src/modules/notifications/index.js";

const T = "0199f5a0-0000-7000-8000-00000000000a";
const NOON_IST = new Date("2026-12-02T06:30:00.000Z");
const NIGHT_IST = new Date("2026-12-02T17:30:00.000Z");
const nudge = { templateKey: "nudge.recall_due", category: "study" as const, title: "Time for a quick recall", body: "3 lamps due for recall.", route: "/relight" };

function setup(o: { at?: Date; prefs?: Partial<AlertPrefs>; cap?: number; devices?: number; plannedThisWeek?: number } = {}) {
  const clock = new FakeClock(o.at ?? NOON_IST);
  const notices: NoticeRow[] = [];
  const log: (SendLogRow & { openedAt?: Date })[] = [];
  const pushed: { token: string; title: string; body: string; route: string | null; noticeId: string | null }[] = [];
  const store = new Map<string, AlertPrefs>();
  if (o.prefs) store.set(T, { ...defaultPrefs(), ...o.prefs });
  const sendLog: SendLogRepository = {
    async record(input, decide) {
      const ex = log.find((r) => r.dedupeKey === input.dedupeKey);
      if (ex) return { row: ex, created: false };
      const n = log.filter((r) => r.userId === input.userId && r.category !== "exam" && ["queued", "sent"].includes(r.status)).length;
      const row = { ...input, id: `log${log.length + 1}`, status: decide(n) };
      log.push(row);
      return { row, created: true };
    },
    get: async (id) => log.find((r) => r.id === id) ?? null,
    transition: async (id, from, to) => {
      const r = log.find((x) => x.id === id && x.status === from);
      if (r) r.status = to;
      return !!r;
    },
    listHeld: async () => [],
    countPlannedSince: async () => o.plannedThisWeek ?? 0,
    markOpened: async (userId, dedupeKey, at) => {
      const r = log.find((x) => x.userId === userId && x.dedupeKey === dedupeKey && !x.openedAt);
      if (r) r.openedAt = at;
      return !!r;
    },
    forgetUser: async (userId) => {
      const n = log.length;
      log.splice(0, log.length, ...log.filter((r) => r.userId !== userId));
      return n - log.length;
    },
  };
  const noticeRepo: NoticeRepository = {
    create: async (n) => {
      if (notices.some((r) => r.dedupeKey === n.dedupeKey)) return false;
      notices.push({ route: null, ...n, id: `n${notices.length + 1}`, readAt: null });
      return true;
    },
    page: async (u, _b, limit, kinds) => notices.filter((r) => r.userId === u && (!kinds || kinds.includes(r.kind))).slice(0, limit),
    unread: async (u, kinds) => notices.filter((r) => r.userId === u && !r.readAt && (!kinds || kinds.includes(r.kind))).length,
    markRead: async () => 0,
    markOneRead: async (u, id, at) => {
      const r = notices.find((x) => x.userId === u && x.id === id);
      if (!r) return null;
      r.readAt ??= at;
      return r;
    },
    byDedupeKey: async (k) => notices.find((r) => r.dedupeKey === k) ?? null,
    forgetUser: async () => 0,
  };
  const prefsRepo = { get: async (u: string) => store.get(u) ?? null, put: async () => undefined, usersDueForMorning: async () => [] } as unknown as AlertPreferenceRepository;
  const tokens = {
    activeForUser: async () => Array.from({ length: o.devices ?? 1 }, (_, i) => ({ deviceId: `dev-${i}`, platform: "android" as const, token: `tok-${i}` })),
    revokeToken: async () => undefined,
    removeAllForUser: async () => 0,
  } as unknown as PushTokenRepository;
  const api = createNotificationsModule({
    repositories: { tokens, prefs: prefsRepo, sendLog, notices: noticeRepo },
    clock,
    consent: { offersGranted: async () => false },
    settings: { int: async (k, f) => (k === "notify.daily_cap" && o.cap !== undefined ? o.cap : f), text: async (_k, f) => f },
    sender: {
      send: async (m) => {
        pushed.push({ token: m.token, title: m.title ?? "", body: m.body ?? "", route: m.route ?? null, noticeId: m.noticeId ?? null });
        return "sent";
      },
    },
  });
  return { api, notices, log, pushed, clock };
}

describe("planned nudges", () => {
  it("lands in the inbox and is pushed at once with its own text and route", async () => {
    const s = setup({ devices: 2 });
    expect(await s.api.deliverNudge({ userId: T, dedupeKey: "nudge:2026-12-02:u", nudge })).toBe("sent");
    expect(s.notices).toEqual([expect.objectContaining({ kind: "nudge", title: nudge.title, body: nudge.body, route: "/relight" })]);
    expect(s.pushed.map((p) => [p.token, p.title, p.route, p.noticeId])).toEqual([
      ["tok-0", nudge.title, "/relight", "n1"],
      ["tok-1", nudge.title, "/relight", "n1"],
    ]);
    expect(s.log[0]).toMatchObject({ templateKey: "nudge.recall_due", status: "sent" });
  });

  it("the same day's nudge is decided once", async () => {
    const s = setup();
    await s.api.deliverNudge({ userId: T, dedupeKey: "nudge:d:u", nudge });
    expect(await s.api.deliverNudge({ userId: T, dedupeKey: "nudge:d:u", nudge })).toBe("existing");
    expect(s.pushed).toHaveLength(1);
  });

  it("no push after the day's cap of other alerts, but the inbox still has it", async () => {
    const s = setup({ cap: 1 });
    // With a live sender and no queue, an event alert is pushed at once.
    expect((await s.api.enqueue({ userId: T, category: "social", templateKey: "social.new_follower", dedupeKey: "f1" })).status).toBe("sent");
    expect(await s.api.deliverNudge({ userId: T, dedupeKey: "nudge:d:u", nudge })).toBe("dropped_budget");
    expect(s.notices).toHaveLength(1);
    expect(s.pushed.map((p) => p.title)).toEqual([""]);
  });

  it("quiet hours: inbox only", async () => {
    const s = setup({ at: NIGHT_IST });
    expect(await s.api.deliverNudge({ userId: T, dedupeKey: "k", nudge })).toBe("dropped_quiet");
    expect(s.pushed).toEqual([]);
  });

  it("frequency off: nothing at all; few a week: at most 3 in 7 days", async () => {
    expect(await setup({ prefs: { nudgeFrequency: "off" } }).api.deliverNudge({ userId: T, dedupeKey: "k", nudge })).toBe("dropped_opted_out");
    const few = setup({ prefs: { nudgeFrequency: "few_week" }, plannedThisWeek: 3 });
    expect(await few.api.deliverNudge({ userId: T, dedupeKey: "k", nudge })).toBe("dropped_frequency");
    expect(few.notices).toEqual([]);
    expect(await setup({ prefs: { nudgeFrequency: "few_week" }, plannedThisWeek: 2 }).api.deliverNudge({ userId: T, dedupeKey: "k", nudge })).toBe("sent");
  });

  it("the category switch applies: exam-date nudges follow Exam Alerts, study nudges follow study reminders", async () => {
    expect(await setup({ prefs: { studyReminders: false } }).api.deliverNudge({ userId: T, dedupeKey: "k", nudge })).toBe("dropped_opted_out");
    const exam = { ...nudge, templateKey: "nudge.exam_soon", category: "exam" as const };
    expect(await setup({ prefs: { examAlerts: false } }).api.deliverNudge({ userId: T, dedupeKey: "k", nudge: exam })).toBe("dropped_opted_out");
    // A planned exam-date nudge is not an official Exam Alert: quiet hours and the cap still apply.
    expect(await setup({ at: NIGHT_IST }).api.deliverNudge({ userId: T, dedupeKey: "k", nudge: exam })).toBe("dropped_quiet");
  });

  it("tapping marks the inbox row read and the send opened, once", async () => {
    const s = setup();
    await s.api.deliverNudge({ userId: T, dedupeKey: "nudge:d:u", nudge });
    expect(await s.api.openNotice(T, "n1")).toEqual({ opened: true, route: "/relight" });
    expect(s.log[0]?.openedAt).toEqual(NOON_IST);
    expect(await s.api.openNotice("someone-else", "n1")).toEqual({ opened: false, route: null });
  });

  it("older apps only see the kinds they know; newer apps ask for all", async () => {
    const s = setup();
    await s.api.deliverNudge({ userId: T, dedupeKey: "k", nudge });
    expect((await s.api.notices(T, { limit: 10 })).items).toEqual([]);
    expect((await s.api.notices(T, { limit: 10, all: true })).items).toEqual([expect.objectContaining({ kind: "nudge", route: "/relight" })]);
  });

  it("erasure removes the send log too", async () => {
    const s = setup();
    await s.api.deliverNudge({ userId: T, dedupeKey: "k", nudge });
    await s.api.forgetUser(T);
    expect(s.log).toEqual([]);
  });
});

import { generateKeyPairSync } from "node:crypto";
import { FcmPushSender, parseServiceAccount } from "../../src/modules/notifications/index.js";

describe("FCM HTTP v1 sender", () => {
  const { privateKey } = generateKeyPairSync("rsa", { modulusLength: 2048 });
  const account = { client_email: "push@example.iam.gserviceaccount.com", private_key: privateKey.export({ type: "pkcs8", format: "pem" }).toString() };
  const msg = { sendLogId: "log1", deviceId: "d", platform: "android" as const, token: "tok", templateKey: "nudge.recall_due", title: "T", body: "B", route: "/relight", noticeId: "n1" };

  function fake(status: number, text = "{}") {
    const calls: { url: string; body: string }[] = [];
    const f = async (url: string, init: { body: string }) => {
      calls.push({ url, body: init.body });
      return url.includes("oauth2") ? { status: 200, text: async () => JSON.stringify({ access_token: "at", expires_in: 3600 }) } : { status, text: async () => text };
    };
    return { calls, f };
  }

  it("signs in once, then sends the text and the route; ids only in data", async () => {
    const { calls, f } = fake(200);
    const s = new FcmPushSender("proj", account, f, () => 1_000_000);
    expect(await s.send(msg)).toBe("sent");
    expect(await s.send(msg)).toBe("sent");
    expect(calls.filter((c) => c.url.includes("oauth2"))).toHaveLength(1);
    const sent = JSON.parse(calls[1]!.body);
    expect(sent.message).toMatchObject({ token: "tok", notification: { title: "T", body: "B" }, data: { route: "/relight", noticeId: "n1", sendLogId: "log1" } });
  });

  it("an unregistered token is reported so it is revoked; other errors are just failures", async () => {
    expect(await new FcmPushSender("p", account, fake(404).f, () => 0).send(msg)).toBe("invalid_token");
    expect(await new FcmPushSender("p", account, fake(400, '{"error":{"details":[{"errorCode":"UNREGISTERED"}]}}').f, () => 0).send(msg)).toBe("invalid_token");
    expect(await new FcmPushSender("p", account, fake(500).f, () => 0).send(msg)).toBe("failed");
  });

  it("a missing or broken service account means push stays off", () => {
    expect(parseServiceAccount(undefined)).toBeNull();
    expect(parseServiceAccount("not json")).toBeNull();
    expect(parseServiceAccount('{"client_email":"a"}')).toBeNull();
    expect(parseServiceAccount(JSON.stringify(account))).not.toBeNull();
  });
});
