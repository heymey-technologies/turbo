import { describe, expect, it } from "vitest";
import {
  createDeskInbox,
  createFlagReader,
  createLiveopsModule,
  FLAG_META,
  KNOWN_FLAGS,
  KNOWN_SETTINGS,
  noticeSignals,
  SWITCH_META,
  KNOWN_SWITCHES,
  type FlagStore,
  type NoticeRow,
  type NoticeStore,
} from "../../src/modules/liveops/index.js";

const admin = { userId: "00000000-0000-7000-8000-000000000001", role: "ADMIN" };

function flagStore(initial: { flags?: Record<string, boolean>; switches?: Record<string, boolean> } = {}) {
  const flags = new Map(Object.entries(initial.flags ?? {}));
  const switches = new Map(Object.entries(initial.switches ?? {}));
  const store: FlagStore = {
    flags: async () => [...flags].map(([key, enabled]) => ({ key, enabled, updatedBy: null, updatedAt: null })),
    setFlag: async (key, enabled) => void flags.set(key, enabled),
    switches: async () => [...switches].map(([key, on]) => ({ key, on, reason: null, updatedBy: null, updatedAt: null })),
    setSwitch: async (key, on) => void switches.set(key, on),
  };
  return store;
}

describe("flags and switches are read by the server (r22)", () => {
  it("an unset flag uses its default, a set flag wins, and a switch is read by name", async () => {
    let now = new Date("2026-12-02T00:00:00Z");
    const store = flagStore({ flags: { "squads.chat": false }, switches: { pause_games: true } });
    const reader = createFlagReader({ store, clock: { now: () => now } });
    expect(await reader.isOn("growth.pro_nudges")).toBe(true); // default on, nobody set it
    expect(await reader.isOn("squads.chat")).toBe(false); // set off
    expect(await reader.isOn("pause_games")).toBe(true);
    expect(await reader.isOn("pause_store")).toBe(false);
    expect(await reader.isOn("billing.live")).toBe(false);
    await store.setSwitch("pause_games", false, null, "x");
    expect(await reader.isOn("pause_games")).toBe(true); // cached for 15 seconds
    now = new Date(now.getTime() + 16_000);
    expect(await reader.isOn("pause_games")).toBe(false);
  });

  it("a failed read falls back to defaults instead of switching features off", async () => {
    const broken: FlagStore = { ...flagStore(), flags: async () => Promise.reject(new Error("db down")) };
    const reader = createFlagReader({ store: broken, clock: { now: () => new Date() } });
    expect(await reader.isOn("squads.chat")).toBe(true);
    expect(await reader.isOn("pause_games")).toBe(false);
  });

  it("growth.pro_nudges is listed, on by default, and Desk can switch it off", async () => {
    expect(KNOWN_FLAGS["growth.pro_nudges"]).toBeTruthy();
    expect(FLAG_META["growth.pro_nudges"]).toMatchObject({ group: "Growth", default: true, enforced: true });
    const unset = createFlagReader({ store: flagStore(), clock: { now: () => new Date() } });
    expect(await unset.isOn("growth.pro_nudges")).toBe(true);
    const off = createFlagReader({ store: flagStore({ flags: { "growth.pro_nudges": false } }), clock: { now: () => new Date() } });
    expect(await off.isOn("growth.pro_nudges")).toBe(false);
  });

  it("every flag and switch Desk lists says what it does and whether the server reads it", async () => {
    for (const key of Object.keys(KNOWN_FLAGS)) {
      expect(FLAG_META[key]?.effect.length, key).toBeGreaterThan(20);
      expect(FLAG_META[key]?.group, key).toBeTruthy();
    }
    for (const key of Object.keys(KNOWN_SWITCHES)) expect(SWITCH_META[key]?.effect.length, key).toBeGreaterThan(20);
    const ops = createLiveopsModule({ store: flagStore({ flags: { "squads.chat": false } }), audit: { record: async () => {}, recordIn: async () => {} } });
    const view = await ops.list();
    const chat = view.flags.find((f) => f.key === "squads.chat");
    expect(chat).toMatchObject({ enabled: false, default: true, enforced: true, group: "Community" });
    expect(view.flags.find((f) => f.key === "games.clue_poker")?.enforced).toBe(false);
    expect(view.switches.find((s) => s.key === "pause_games")).toMatchObject({ enforced: true, group: "Emergency" });
  });

  it("setting a flag tells the reader to drop its cache", async () => {
    let dropped = 0;
    const ops = createLiveopsModule({ store: flagStore(), audit: { record: async () => {}, recordIn: async () => {} }, onFlagChange: () => void dropped++ });
    await ops.setFlag(admin, "growth.pro_nudges", false);
    await ops.setSwitch(admin, "pause_games", true, "A game is misbehaving");
    expect(dropped).toBe(2);
  });

  it("every setting has a group and a plain-words effect with its range", async () => {
    const ops = createLiveopsModule({ store: flagStore(), audit: { record: async () => {}, recordIn: async () => {} } });
    const all = await ops.settings();
    expect(all).toHaveLength(Object.keys(KNOWN_SETTINGS).length);
    for (const s of all) {
      expect(s.group, s.key).not.toBe("Other");
      expect(s.effect, s.key).toMatch(/default|characters/);
    }
    expect(all.find((s) => s.key === "referrals.reward_points")?.group).toBe("Referrals");
  });
});

/** In-memory notice store with the same rules as the Prisma one. */
function memInbox() {
  const rows: (NoticeRow & { dedupeKey: string; roles: string[] })[] = [];
  const reads = new Set<string>(); // `${user}|${id}`
  const tours = new Map<string, Set<string>>();
  let seq = 0;
  const sees = (r: { roles: string[] }, roles: string[]) => roles.includes("ADMIN") || r.roles.length === 0 || r.roles.some((x) => roles.includes(x));
  const store: NoticeStore = {
    upsert: async (n) => {
      const old = rows.find((r) => r.dedupeKey === n.dedupeKey);
      if (!old) {
        if (n.count === 0) return;
        rows.push({ id: `n${++seq}`, dedupeKey: n.dedupeKey, type: n.type, title: n.title, body: n.body, section: n.section, count: n.count, roles: n.roles, read: false, createdAt: n.at, updatedAt: n.at });
        return;
      }
      if (old.count === n.count && old.title === n.title) return;
      Object.assign(old, { title: n.title, body: n.body, count: n.count, updatedAt: n.at });
      if (n.count > 0) for (const k of [...reads]) if (k.endsWith(`|${old.id}`)) reads.delete(k);
    },
    page: async (u, roles, q) => {
      const mine = rows.filter((r) => sees(r, roles) && (!q.type || r.type === q.type));
      const isRead = (r: NoticeRow) => reads.has(`${u}|${r.id}`) || r.count === 0;
      const filtered = mine.filter((r) => (q.state === "unread" ? !isRead(r) : q.state === "read" ? isRead(r) : true));
      return {
        items: filtered.slice(q.offset, q.offset + q.limit).map((r) => ({ ...r, read: isRead(r) })),
        total: filtered.length,
        unread: mine.filter((r) => !isRead(r)).length,
      };
    },
    unread: async (u, roles) => rows.filter((r) => sees(r, roles) && r.count > 0 && !reads.has(`${u}|${r.id}`)).length,
    markRead: async (u, roles, ids) => {
      let n = 0;
      for (const r of rows.filter((x) => sees(x, roles) && (!ids || ids.includes(x.id)))) {
        if (!reads.has(`${u}|${r.id}`)) {
          reads.add(`${u}|${r.id}`);
          n++;
        }
      }
      return n;
    },
    toursSeen: async (u) => [...(tours.get(u) ?? [])],
    markTour: async (u, t) => void tours.set(u, (tours.get(u) ?? new Set()).add(t)),
  };
  return store;
}

describe("Desk notices and tours (r22)", () => {
  const clock = (iso: string) => ({ now: () => new Date(iso) });

  it("builds signals only for the summaries it was given, with roles", () => {
    const s = noticeSignals({ support: { waitingOnUs: 3 }, papers: { hidden: 0 } });
    expect(s.map((x) => x.key)).toEqual(["support.waitingOnUs", "papers.hidden"]);
    expect(s[0]).toMatchObject({ count: 3, roles: ["SUPPORT_AGENT", "ADMIN"], section: "support" });
  });

  it("a notice is per queue per day, updates in place, and is unread again when the count changes", async () => {
    const store = memInbox();
    const inbox = createDeskInbox({ store, clock: clock("2026-12-02T05:00:00Z") });
    const support = ["SUPPORT_AGENT"];
    await inbox.refresh(noticeSignals({ support: { waitingOnUs: 3 }, moderation: { waiting: 2 } }));
    expect(await inbox.unread("u1", support)).toBe(1); // moderation is not for support
    expect((await inbox.list("u1", support, { state: "all", offset: 0, limit: 25 })).items[0]?.title).toBe("3 help tickets waiting on us");
    expect(await inbox.markRead("u1", support, { all: true })).toEqual({ updated: 1, unread: 0 });
    await inbox.refresh(noticeSignals({ support: { waitingOnUs: 3 } }));
    expect(await inbox.unread("u1", support)).toBe(0); // same count: still read
    await inbox.refresh(noticeSignals({ support: { waitingOnUs: 5 } }));
    expect(await inbox.unread("u1", support)).toBe(1); // changed: news again
    expect((await inbox.list("u1", support, { state: "all", offset: 0, limit: 25 })).total).toBe(1); // one row, updated in place
  });

  it("a new day starts a new notice; a cleared queue reads as done; admin sees everything", async () => {
    const store = memInbox();
    const day1 = createDeskInbox({ store, clock: clock("2026-12-02T05:00:00Z") });
    await day1.refresh(noticeSignals({ review: { questionsWaiting: 4 } }));
    await day1.refresh(noticeSignals({ review: { questionsWaiting: 0 } })); // cleared the same day
    const day2 = createDeskInbox({ store, clock: clock("2026-12-03T05:00:00Z") });
    await day2.refresh(noticeSignals({ review: { questionsWaiting: 0, lessonsWaiting: 2 } })); // zero creates nothing
    const all = await day2.list("a1", ["ADMIN"], { state: "all", offset: 0, limit: 25 });
    expect(all.items.map((i) => i.title).sort()).toEqual(["2 lessons to review", "Cleared: questions to review"]);
    expect(await day2.unread("a1", ["ADMIN"])).toBe(1);
    expect((await day2.list("a1", ["ADMIN"], { state: "read", offset: 0, limit: 25 })).items.map((i) => i.count)).toEqual([0]);
  });

  it("remembers which tours a staff member has seen, once each", async () => {
    const inbox = createDeskInbox({ store: memInbox(), clock: clock("2026-12-02T05:00:00Z") });
    expect(await inbox.toursSeen("u1")).toEqual([]);
    await inbox.markTourSeen("u1", "flags");
    expect(await inbox.markTourSeen("u1", "flags")).toEqual(["flags"]);
    expect(await inbox.toursSeen("u2")).toEqual([]);
  });
});
