// r22: the in-app inbox and the new-follower alert (inbox row, push through the send log, settings and minors).
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  createNotificationsModule,
  decideSend,
  defaultPrefs,
  type AlertPreferenceRepository,
  type AlertPrefs,
  type NoticeRepository,
  type NoticeRow,
  type PushTokenRepository,
  type SendLogRepository,
  type SendLogRow,
} from "../../src/modules/notifications/index.js";

const F = "0199f5a0-0000-7000-8000-00000000000f";
const T = "0199f5a0-0000-7000-8000-00000000000a";
const NOON_IST = new Date("2026-12-02T06:30:00.000Z");
const NIGHT_IST = new Date("2026-12-02T17:30:00.000Z");

class MemNotices implements NoticeRepository {
  rows: NoticeRow[] = [];
  private seq = 0;
  async create(n: Omit<NoticeRow, "id" | "readAt">) {
    if (this.rows.some((r) => r.dedupeKey === n.dedupeKey)) return false;
    this.rows.push({ ...n, id: `n${String(++this.seq).padStart(3, "0")}`, readAt: null });
    return true;
  }
  async page(userId: string, before: { at: Date; id: string } | null, limit: number) {
    return this.rows
      .filter((r) => r.userId === userId)
      .sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime() || b.id.localeCompare(a.id))
      .filter((r) => !before || r.createdAt < before.at || (r.createdAt.getTime() === before.at.getTime() && r.id < before.id))
      .slice(0, limit);
  }
  async unread(userId: string) {
    return this.rows.filter((r) => r.userId === userId && !r.readAt).length;
  }
  async markRead(userId: string, at: Date) {
    let n = 0;
    for (const r of this.rows) if (r.userId === userId && !r.readAt) { r.readAt = at; n++; }
    return n;
  }
  async forgetUser(userId: string) {
    const n = this.rows.length;
    this.rows = this.rows.filter((r) => r.userId !== userId && r.actorId !== userId);
    return n - this.rows.length;
  }
}

function setup(at = NOON_IST, prefs?: Partial<AlertPrefs>) {
  const clock = new FakeClock(at);
  const notices = new MemNotices();
  const log: SendLogRow[] = [];
  const dispatched: string[] = [];
  const store = new Map<string, AlertPrefs>();
  if (prefs) store.set(T, { ...defaultPrefs(), ...prefs });
  const sendLog: SendLogRepository = {
    async record(input, decide) {
      const ex = log.find((r) => r.dedupeKey === input.dedupeKey);
      if (ex) return { row: ex, created: false };
      const n = log.filter((r) => r.userId === input.userId && r.category !== "exam" && ["queued", "sent"].includes(r.status)).length;
      const row: SendLogRow = { ...input, id: `log${log.length + 1}`, status: decide(n) };
      log.push(row);
      return { row, created: true };
    },
    get: async (id) => log.find((r) => r.id === id) ?? null,
    transition: async () => true,
    listHeld: async () => [],
  };
  const prefsRepo = { get: async (u: string) => store.get(u) ?? null, put: async (u: string, p: AlertPrefs) => void store.set(u, p), usersDueForMorning: async () => [] } as AlertPreferenceRepository;
  const tokens = { removeAllForUser: async () => 0 } as unknown as PushTokenRepository;
  const api = createNotificationsModule({
    repositories: { tokens, prefs: prefsRepo, sendLog, notices },
    clock,
    consent: { offersGranted: async () => false },
    dispatcher: { dispatch: async (id) => void dispatched.push(id) },
  });
  return { api, clock, notices, log, dispatched };
}

describe("new follower", () => {
  it("writes an inbox row naming the follower and queues one push", async () => {
    const s = setup();
    expect(await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" })).toEqual({ notice: true, push: "queued" });
    const page = await s.api.notices(T, { limit: 20 });
    expect(page.items).toEqual([
      expect.objectContaining({ kind: "new_follower", actorId: F, title: "New follower", body: "Kavi started following you.", read: false }),
    ]);
    expect(page.unread).toBe(1);
    expect(s.log).toEqual([expect.objectContaining({ userId: T, category: "social", templateKey: "social.new_follower" })]);
    expect(s.dispatched).toHaveLength(1);
  });

  it("follow, unfollow, follow again is still one alert for the pair", async () => {
    const s = setup();
    await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" });
    expect(await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" })).toEqual({ notice: false, push: "skipped" });
    expect((await s.api.notices(T, { limit: 20 })).items).toHaveLength(1);
    expect(s.dispatched).toHaveLength(1);
  });

  it("two different followers give two alerts", async () => {
    const s = setup();
    await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" });
    await s.api.notifyNewFollower({ followerId: "0199f5a0-0000-7000-8000-0000000000f2", followeeId: T, followerName: "Arun" });
    expect((await s.api.notices(T, { limit: 20 })).items.map((i) => i.body)).toEqual(["Arun started following you.", "Kavi started following you."]);
  });

  it("the person can switch new-follower pushes off: the inbox row stays, no push goes out", async () => {
    const s = setup(NOON_IST, { socialAlerts: false });
    expect(await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" })).toEqual({ notice: true, push: "dropped_opted_out" });
    expect(s.dispatched).toEqual([]);
    expect((await s.api.notices(T, { limit: 20 })).unread).toBe(1);
  });

  it("quiet hours hold nothing back for the inbox, but no push is sent at night", async () => {
    const s = setup(NIGHT_IST);
    expect(await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" })).toEqual({ notice: true, push: "dropped_quiet" });
    expect(s.dispatched).toEqual([]);
  });

  it("the daily budget applies to social pushes", () => {
    expect(decideSend({ category: "social", at: NOON_IST, prefs: defaultPrefs(), nonExamCountedToday: 3, hasActiveExamHallAttempt: false, offersConsent: false })).toBe("dropped_budget");
    expect(decideSend({ category: "social", at: NOON_IST, prefs: { ...defaultPrefs(), socialAlerts: false }, nonExamCountedToday: 0, hasActiveExamHallAttempt: false, offersConsent: false })).toBe("dropped_opted_out");
  });

  it("a long display name is shortened, never dropped", async () => {
    const s = setup();
    await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "N".repeat(200) });
    const body = (await s.api.notices(T, { limit: 1 })).items[0]!.body;
    expect(body.length).toBeLessThanOrEqual(80);
    expect(body.endsWith("started following you.")).toBe(true);
  });
});

describe("the inbox", () => {
  it("pages newest first with a cursor and counts unread", async () => {
    const s = setup();
    for (let i = 0; i < 3; i++) {
      await s.notices.create({ userId: T, kind: "new_follower", actorId: null, title: "New follower", body: `b${i}`, dedupeKey: `k${i}`, createdAt: new Date(NOON_IST.getTime() + i * 60_000) });
    }
    const p1 = await s.api.notices(T, { limit: 2 });
    expect(p1.items.map((i) => i.body)).toEqual(["b2", "b1"]);
    expect(p1.nextCursor).not.toBeNull();
    const p2 = await s.api.notices(T, { limit: 2, cursor: p1.nextCursor });
    expect(p2.items.map((i) => i.body)).toEqual(["b0"]);
    expect(p2.nextCursor).toBeNull();
    expect(p2.unread).toBe(3);
  });

  it("marking read is idempotent and only touches my rows", async () => {
    const s = setup();
    await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" });
    expect(await s.api.markNoticesRead(F)).toEqual({ marked: 0 });
    expect(await s.api.markNoticesRead(T)).toEqual({ marked: 1 });
    expect(await s.api.markNoticesRead(T)).toEqual({ marked: 0 });
    expect(await s.api.unreadNotices(T)).toBe(0);
  });

  it("a garbled cursor is a validation error", async () => {
    const s = setup();
    await expect(s.api.notices(T, { limit: 5, cursor: "!!" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("erasing an account removes its inbox and the alerts it caused for others", async () => {
    const s = setup();
    await s.api.notifyNewFollower({ followerId: F, followeeId: T, followerName: "Kavi" });
    await s.api.forgetUser(F);
    expect((await s.api.notices(T, { limit: 20 })).items).toEqual([]);
  });
});
