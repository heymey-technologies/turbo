import { describe, expect, it } from "vitest";
import { chatProblem, createSquadsModule, newInviteCode, type MemberRow, type MessageRow, type SquadRow, type SquadStore } from "../../src/modules/squads/index.js";
import { createFocusModule, istDay, istRange, type FocusStore, type SessionRow, type TaskRow } from "../../src/modules/focus/index.js";

const A = "00000000-0000-7000-8000-00000000000a";
const B = "00000000-0000-7000-8000-00000000000b";
const C = "00000000-0000-7000-8000-00000000000c";
let clock = new Date("2026-11-29T10:00:00Z");

function squadSetup(limits: Record<string, string[]> = {}, capacityFor?: (userId: string) => Promise<number>) {
  const squads = new Map<string, SquadRow>();
  const members = new Map<string, Map<string, MemberRow>>();
  const msgs: MessageRow[] = [];
  const reports: unknown[] = [];
  const nudges: { from: string; to: string; at: Date }[] = [];
  const reads = new Map<string, Date>();
  let n = 0;
  const store: SquadStore = {
    create: async (s, at) => {
      const row: SquadRow = { ...s, id: `s${++n}`, memberCount: 0, createdAt: at };
      squads.set(row.id, row);
      members.set(row.id, new Map());
      return row;
    },
    get: async (id) => squads.get(id) ?? null,
    byInvite: async (code) => [...squads.values()].find((s) => s.inviteCode === code) ?? null,
    mine: async (u) => [...squads.values()].filter((s) => members.get(s.id)?.has(u)),
    open: async (f) =>
      [...squads.values()].filter(
        (s) => s.isOpen && (!f.examCode || s.examCode === f.examCode) && (!f.district || s.district === f.district) && !members.get(s.id)?.has(f.excludeUser),
      ),
    members: async (id) => [...(members.get(id)?.values() ?? [])],
    member: async (id, u) => members.get(id)?.get(u) ?? null,
    join: async (id, u, role, at) => {
      const s = squads.get(id);
      if (!s || s.memberCount >= s.capacity) return false;
      s.memberCount++;
      members.get(id)?.set(u, { userId: u, role, showStudying: true, joinedAt: at });
      return true;
    },
    leave: async (id, u) => {
      const s = squads.get(id);
      const ok = members.get(id)?.delete(u) ?? false;
      if (ok && s) s.memberCount--;
      return ok;
    },
    setShowStudying: async (id, u, v) => {
      const m = members.get(id)?.get(u);
      if (m) m.showStudying = v;
    },
    setCaptain: async (id, u) => {
      const m = members.get(id)?.get(u);
      if (m) m.role = "captain";
    },
    post: async (squadId, userId, body, at) => {
      const m: MessageRow = { id: `m${++n}`, squadId, userId, body, createdAt: at, hiddenAt: null };
      msgs.push(m);
      return m;
    },
    messages: async (squadId) => msgs.filter((m) => m.squadId === squadId),
    message: async (id) => msgs.find((m) => m.id === id) ?? null,
    hide: async (ids, at) => msgs.filter((m) => ids.includes(m.id)).forEach((m) => (m.hiddenAt = at)),
    lastNudge: async (f, t) => nudges.filter((x) => x.from === f && x.to === t).at(-1)?.at ?? null,
    nudge: async (_s, from, to, at) => void nudges.push({ from, to, at }),
    unseenNudges: async () => [],
    markNudgesSeen: async () => {},
    squadsForExam: async () => [],
    markRead: async (squadId, userId, at) => void reads.set(`${squadId}:${userId}`, at),
    inbox: async (userId) =>
      [...squads.values()]
        .filter((s) => members.get(s.id)?.has(userId))
        .map((squad) => {
          const since = reads.get(`${squad.id}:${userId}`) ?? members.get(squad.id)!.get(userId)!.joinedAt;
          const mine = msgs.filter((m) => m.squadId === squad.id);
          return {
            squad,
            last: mine.at(-1) ?? null,
            unread: mine.filter((m) => m.userId !== userId && !m.hiddenAt && m.createdAt > since).length,
          };
        }),
  };
  const api = createSquadsModule({
    store,
    moderation: {
      activeRestrictions: async (u) => (limits[u] ?? []).map((kind) => ({ kind, until: null })),
      fileReport: async (i) => {
        reports.push(i);
        return { caseId: "case-1", isNew: true };
      },
      actionedTargets: async () => new Set<string>(),
    },
    names: { displayNames: async (ids) => new Map(ids.map((i) => [i, i === A ? "Arun" : "Bala"])) },
    now: () => clock,
    inviteCode: () => `CODE${n}XYZ`.slice(0, 8),
    ...(capacityFor ? { capacityFor } : {}),
  });
  return { api, squads, msgs, reports };
}

const base = { name: "Group 4 Tigers", description: "Daily mocks", examCode: "tnpsc-group-4", district: "Coimbatore", language: "en" as const, isOpen: true };

describe("Squads (BOLT-0133)", () => {
  it("chat refuses phone numbers, links, emails and handles", () => {
    expect(chatProblem("Call me 98765 43210")).toMatch(/Phone/);
    expect(chatProblem("see www.leaks.com")).toMatch(/Links/);
    expect(chatProblem("mail a@b.co")).toMatch(/Email/);
    expect(chatProblem("join my telegram")).toMatch(/inside HeyMey/);
    expect(chatProblem("Article 21 is about life and liberty")).toBeNull();
    expect(newInviteCode(() => 0)).toBe("AAAAAAAA");
  });

  it("the creator is captain; nearby squads come first; my squads are excluded", async () => {
    const { api } = squadSetup();
    const mine = await api.create(A, base);
    await api.create(B, { ...base, name: "Chennai VAO", district: "Chennai" });
    expect((await api.detail(A, mine.id)).me.role).toBe("captain");
    const found = await api.discover(C, { district: "Coimbatore", examCode: "tnpsc-group-4" }, "all", null);
    expect(found.map((s) => s.name)).toEqual(["Group 4 Tigers", "Chennai VAO"]);
    expect(found[0]?.nearby).toBe(true);
    expect(await api.discover(A, { district: "Coimbatore", examCode: "tnpsc-group-4" }, "nearby", null)).toEqual([]);
  });

  it("R31: squad size comes from the owner's plan; the default stays 30 without a policy", async () => {
    const policy = squadSetup({}, async (u) => (u === A ? 50 : 10));
    expect((await policy.api.create(A, base)).capacity).toBe(50);
    expect((await policy.api.create(B, { ...base, name: "Free squad" })).capacity).toBe(10);
    const plain = squadSetup();
    expect((await plain.api.create(A, base)).capacity).toBe(30);
  });

  it("invite-only squads need the code; joining is limited to 3 squads", async () => {
    const { api } = squadSetup();
    const closed = await api.create(A, { ...base, isOpen: false });
    await expect(api.join(B, { squadId: closed.id })).rejects.toMatchObject({ code: "SQUAD_INVITE_ONLY" });
    await expect(api.join(B, { inviteCode: closed.inviteCode.toLowerCase() })).resolves.toMatchObject({ id: closed.id });
    await api.create(C, { ...base, name: "One" });
    await api.create(C, { ...base, name: "Two" });
    await api.create(C, { ...base, name: "Three" });
    await expect(api.create(C, { ...base, name: "Four" })).rejects.toMatchObject({ code: "SQUAD_LIMIT" });
  });

  it("muted users cannot post; non-members cannot read", async () => {
    const { api } = squadSetup({ [B]: ["mute"] });
    const s = await api.create(A, base);
    await api.join(B, { squadId: s.id });
    await expect(api.post(B, s.id, "hello")).rejects.toMatchObject({ code: "SQUAD_RESTRICTED" });
    await expect(api.messages(C, s.id, null, null)).rejects.toMatchObject({ code: "SQUAD_NOT_MEMBER" });
    await expect(api.post(A, s.id, "my number 9876543210")).rejects.toMatchObject({ code: "SQUAD_MESSAGE_BLOCKED" });
  });

  it("reports send the stored text with context to moderation", async () => {
    const { api, reports } = squadSetup();
    const s = await api.create(A, base);
    await api.join(B, { squadId: s.id });
    const m = await api.post(B, s.id, "you are useless");
    await api.report(A, m.id, "harassment", null);
    expect(reports[0]).toMatchObject({ targetKind: "chat_message", targetId: m.id, targetUserId: B, snapshot: "you are useless" });
    await expect(api.report(B, m.id, "spam", null)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("a nudge can be sent once every 6 hours", async () => {
    const { api } = squadSetup();
    const s = await api.create(A, base);
    await api.join(B, { squadId: s.id });
    await api.nudge(A, s.id, B);
    await expect(api.nudge(A, s.id, B)).rejects.toMatchObject({ code: "NUDGE_TOO_SOON" });
    clock = new Date(clock.getTime() + 7 * 3600 * 1000);
    await expect(api.nudge(A, s.id, B)).resolves.toEqual({ nudged: true });
  });

  it("the captain leaving hands over the role", async () => {
    const { api } = squadSetup();
    const s = await api.create(A, base);
    await api.join(B, { squadId: s.id });
    await api.leave(A, s.id);
    expect((await api.detail(B, s.id)).me.role).toBe("captain");
  });

  it("the chats list shows each squad's last message and what I have not read yet", async () => {
    const { api, msgs } = squadSetup();
    const s = await api.create(A, base);
    const quiet = await api.create(A, { ...base, name: "Quiet room" });
    await api.join(B, { squadId: s.id });
    clock = new Date(clock.getTime() + 1000);
    await api.post(B, s.id, "Did you finish polity?");
    clock = new Date(clock.getTime() + 1000);
    await api.post(B, s.id, "Mock at 7");
    clock = new Date(clock.getTime() + 1000);
    await api.post(A, s.id, "Yes");
    let inbox = await api.chats(A);
    const row = inbox.items.find((i) => i.squad.id === s.id);
    expect(row?.last).toMatchObject({ displayName: "Arun", body: "Yes", mine: true, hidden: false });
    expect(row?.unread).toBe(2);
    expect(inbox.items.find((i) => i.squad.id === quiet.id)).toMatchObject({ last: null, unread: 0 });
    expect(inbox.totalUnread).toBe(2);
    expect(inbox.items[0]?.squad.id).toBe(s.id);

    clock = new Date(clock.getTime() + 1000);
    await api.markRead(A, s.id);
    inbox = await api.chats(A);
    expect(inbox.totalUnread).toBe(0);

    clock = new Date(clock.getTime() + 1000);
    const m = await api.post(B, s.id, "spam");
    msgs.find((x) => x.id === m.id)!.hiddenAt = clock;
    inbox = await api.chats(A);
    expect(inbox.items[0]?.last).toMatchObject({ body: null, hidden: true });
    expect(inbox.totalUnread).toBe(0);
    await expect(api.markRead(C, s.id)).rejects.toMatchObject({ code: "SQUAD_NOT_MEMBER" });
  });
});

function focusSetup() {
  const sessions: SessionRow[] = [];
  const tasks: (TaskRow & { userId: string })[] = [];
  let n = 0;
  let goal = 120;
  const store: FocusStore = {
    running: async (u) => sessions.find((s) => s.userId === u && s.status === "running") ?? null,
    start: async (s) => {
      const row: SessionRow = { id: `f${++n}`, userId: s.userId, subject: s.subject, mode: s.mode, plannedMinutes: s.plannedMinutes, startedAt: s.at, endedAt: null, focusSeconds: 0, breakSeconds: 0, interruptions: 0, status: "running" };
      sessions.push(row);
      return row;
    },
    finish: async (id, r) => {
      const s = sessions.find((x) => x.id === id);
      if (!s || s.status !== "running") return false;
      Object.assign(s, r);
      return true;
    },
    get: async (id) => sessions.find((s) => s.id === id) ?? null,
    sessions: async (u, from, to) => sessions.filter((s) => s.userId === u && s.startedAt >= from && s.startedAt < to),
    totals: async () => new Map(),
    runningFor: async () => new Map(),
    tasks: async (u, day) => tasks.filter((t) => t.userId === u && t.day === day),
    addTask: async (u, t, at) => {
      const row = { id: `t${++n}`, userId: u, ...t, done: false, doneAt: null, createdAt: at };
      tasks.push(row);
      return row;
    },
    setTask: async (u, id, p, at) => {
      const t = tasks.find((x) => x.id === id && x.userId === u);
      if (!t) return null;
      if (p.done !== undefined) {
        t.done = p.done;
        t.doneAt = p.done ? at : null;
      }
      if (p.title) t.title = p.title;
      return t;
    },
    deleteTask: async () => true,
    goal: async () => goal,
    setGoal: async (_u, m) => void (goal = m),
  };
  let now = new Date("2026-11-30T04:30:00Z"); // 10:00 IST Monday
  const api = createFocusModule({ store, now: () => now });
  return { api, advance: (s: number) => (now = new Date(now.getTime() + s * 1000)) };
}

describe("Study Timer (BOLT-0134)", () => {
  it("IST days and weeks start at local midnight and on Monday", () => {
    expect(istDay(new Date("2026-11-29T19:00:00Z"))).toBe("2026-11-30");
    const w = istRange(new Date("2026-12-02T10:00:00Z"), "week");
    expect(w.from.toISOString()).toBe("2026-11-29T18:30:00.000Z");
    expect(istRange(new Date("2026-12-31T20:00:00Z"), "month").from.toISOString()).toBe("2026-12-31T18:30:00.000Z");
  });

  it("focus time is capped at the real time that passed", async () => {
    const { api, advance } = focusSetup();
    const s = await api.start(A, { subject: "Polity", mode: "pomodoro", plannedMinutes: 25 });
    advance(10 * 60);
    const r = await api.finish(A, s.id, { focusSeconds: 3000, breakSeconds: 900, interruptions: 1, completed: true });
    expect(r.focusSeconds).toBe(600);
    expect(r.breakSeconds).toBe(0);
    await expect(api.finish(A, s.id, { focusSeconds: 1, breakSeconds: 0, interruptions: 0, completed: true })).rejects.toMatchObject({ code: "FOCUS_NOT_RUNNING" });
  });

  it("stats add up per subject and per day; starting again closes the old session", async () => {
    const { api, advance } = focusSetup();
    const a = await api.start(A, { subject: "Polity", mode: "pomodoro", plannedMinutes: 25 });
    advance(25 * 60);
    await api.finish(A, a.id, { focusSeconds: 1500, breakSeconds: 0, interruptions: 0, completed: true });
    await api.start(A, { subject: "History", mode: "stopwatch", plannedMinutes: 60 });
    advance(20 * 60);
    await api.start(A, { subject: "History", mode: "stopwatch", plannedMinutes: 60 });
    const st = await api.stats(A, "week");
    expect(st.days).toHaveLength(7);
    expect(st.subjects).toEqual([
      { subject: "Polity", focusSeconds: 1500 },
      { subject: "History", focusSeconds: 1200 },
    ]);
    expect(st.completed).toBe(1);
    expect(st.todaySeconds).toBe(2700);
    expect(st.hours).toHaveLength(24);
    expect(st.hours[10]).toBe(2700); // both started after 10:00 IST
    expect(st.hours.reduce((a, b) => a + b, 0)).toBe(2700);
  });

  it("planner tasks and the daily goal", async () => {
    const { api } = focusSetup();
    const t = await api.addTask(A, { title: "Revise Article 14-18" });
    expect(t.day).toBe("2026-11-30");
    expect((await api.setTask(A, t.id, { done: true })).done).toBe(true);
    await expect(api.setTask(B, t.id, { done: true })).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(api.setGoal(A, 5)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect(await api.setGoal(A, 180)).toEqual({ dailyGoalMinutes: 180 });
  });
});
