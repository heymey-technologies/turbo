// Cam study rooms (ADR 0016): join rules, size limits, under-18 refusal and signal ownership.
import { describe, expect, it } from "vitest";
import {
  createRoomsModule,
  ROOM_MAX_PEOPLE,
  SIGNAL_MAX_BYTES,
  type PeerRow,
  type RoomRow,
  type RoomStore,
  type SignalRow,
} from "../../src/modules/focus/index.js";

const OWNER = "00000000-0000-7000-8000-000000000001";
const MATE = "00000000-0000-7000-8000-000000000002";
const STRANGER = "00000000-0000-7000-8000-000000000003";
const SQUAD = "00000000-0000-7000-8000-0000000000aa";

function setup(opts: { squadMembers?: string[]; actioned?: string[] } = {}) {
  let now = new Date("2026-11-30T10:00:00Z");
  const rooms = new Map<string, RoomRow>();
  const peers: PeerRow[] = [];
  const signals: SignalRow[] = [];
  const reports: { targetKind: string; targetId: string; reporterId: string | null }[] = [];
  let n = 0;
  const store: RoomStore = {
    create: async (r) => {
      const row: RoomRow = { ...r, id: `r${++n}`, status: "open", closedAt: null };
      rooms.set(row.id, row);
      return row;
    },
    get: async (id) => rooms.get(id) ?? null,
    byInvite: async (code) => [...rooms.values()].find((r) => r.inviteCode === code) ?? null,
    listOpen: async (f) =>
      [...rooms.values()].filter(
        (r) =>
          r.status === "open" &&
          r.endsAt > f.at &&
          ((r.squadId && f.squadIds.includes(r.squadId)) ||
            r.ownerId === f.userId ||
            peers.some((p) => p.roomId === r.id && p.userId === f.userId && !p.leftAt)),
      ),
    peers: async (roomId) => peers.filter((p) => p.roomId === roomId),
    upsertPeer: async (roomId, userId, at) => {
      const p = peers.find((x) => x.roomId === roomId && x.userId === userId);
      if (p) {
        p.leftAt = null;
        p.lastSeenAt = at;
        p.joinedAt = at;
      } else peers.push({ roomId, userId, joinedAt: at, lastSeenAt: at, leftAt: null, removed: false });
    },
    leaveAll: async (userId, at, exceptRoomId) => {
      for (const p of peers) if (p.userId === userId && !p.leftAt && p.roomId !== exceptRoomId) p.leftAt = at;
    },
    leave: async (roomId, userId, at, removed) => {
      const p = peers.find((x) => x.roomId === roomId && x.userId === userId && !x.leftAt);
      if (!p) return false;
      p.leftAt = at;
      if (removed) p.removed = true;
      return true;
    },
    touch: async (roomId, userId, at) => {
      const p = peers.find((x) => x.roomId === roomId && x.userId === userId);
      if (p) p.lastSeenAt = at;
    },
    close: async (roomId, at, by) => {
      const r = rooms.get(roomId);
      if (!r || r.status !== "open") return false;
      r.status = "closed";
      r.closedAt = at;
      r.closedBy = by;
      for (const p of peers) if (p.roomId === roomId && !p.leftAt) p.leftAt = at;
      return true;
    },
    addSignal: async (s) => {
      const row: SignalRow = { ...s, id: `g${++n}`, consumedAt: null };
      signals.push(row);
      return row;
    },
    sentSince: async (roomId, fromUserId, since) =>
      signals.filter((s) => s.roomId === roomId && s.fromUserId === fromUserId && s.createdAt >= since).length,
    inbox: async (roomId, toUserId, after) =>
      signals.filter(
        (s) => s.roomId === roomId && s.toUserId === toUserId && !s.consumedAt && (!after || s.createdAt > after),
      ),
    consume: async (ids, at) => {
      for (const s of signals) if (ids.includes(s.id)) s.consumedAt = at;
    },
  };
  const api = createRoomsModule({
    store,
    squads: { mySquadIds: async (u) => ((opts.squadMembers ?? [OWNER, MATE]).includes(u) ? [SQUAD] : []) },
    moderation: {
      fileReport: async (i) => {
        reports.push(i);
        return { caseId: "c1", isNew: true };
      },
      actionedTargets: async (_k, ids) => new Set(ids.filter((id) => (opts.actioned ?? []).includes(id))),
    },
    names: { displayNames: async (ids) => new Map(ids.map((id) => [id, `name-${id.slice(-1)}`])) },
    now: () => now,
    inviteCode: () => "ABCD2345",
  });
  return { api, rooms, peers, signals, reports, tick: (ms: number) => (now = new Date(now.getTime() + ms)) };
}

const adult = { minor: false };

describe("cam study rooms: creating and joining", () => {
  it("an owner opens an invite room for at most 6 people, joins it, and gets an invite code", async () => {
    const { api } = setup();
    const r = await api.create(OWNER, { title: "Group 4 maths", squadId: null, minutes: 60 }, adult);
    expect(r).toMatchObject({ maxPeople: 6, inviteCode: "ABCD2345", status: "open" });
    expect(r.endsAt.toISOString()).toBe("2026-11-30T11:00:00.000Z");
    const s = await api.state(OWNER, r.id);
    expect(s.peers.map((p) => p.userId)).toEqual([OWNER]);
    expect(ROOM_MAX_PEOPLE).toBe(6);
  });

  it("refuses a room larger than 6 or longer than 15 hours", async () => {
    const { api } = setup();
    await expect(
      api.create(OWNER, { title: "x", squadId: null, minutes: 60, maxPeople: 7 }, adult),
    ).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(api.create(OWNER, { title: "x", squadId: null, minutes: 901 }, adult)).rejects.toMatchObject({
      code: "VALIDATION_FAILED",
    });
  });

  it("an under-18 account can neither open nor join a room", async () => {
    const { api } = setup();
    await expect(api.create(OWNER, { title: "x", squadId: null, minutes: 30 }, { minor: true })).rejects.toMatchObject({
      code: "MINOR_RESTRICTED",
    });
    const r = await api.create(OWNER, { title: "x", squadId: null, minutes: 30 }, adult);
    await expect(api.join(MATE, { inviteCode: "ABCD2345" }, { minor: true })).rejects.toMatchObject({
      code: "MINOR_RESTRICTED",
    });
    expect((await api.state(OWNER, r.id)).peers).toHaveLength(1);
  });

  it("an invite room needs the invite code; knowing the id is not enough", async () => {
    const { api } = setup();
    const r = await api.create(OWNER, { title: "x", squadId: null, minutes: 30 }, adult);
    await expect(api.join(STRANGER, { roomId: r.id }, adult)).rejects.toMatchObject({ code: "ROOM_INVITE_ONLY" });
    await expect(api.join(STRANGER, { inviteCode: "WRONG234" }, adult)).rejects.toMatchObject({
      code: "ROOM_NOT_FOUND",
    });
    expect((await api.join(STRANGER, { inviteCode: "ABCD2345" }, adult)).id).toBe(r.id);
  });

  it("only squad members can open or join a squad room", async () => {
    const { api } = setup();
    await expect(api.create(STRANGER, { title: "x", squadId: SQUAD, minutes: 30 }, adult)).rejects.toMatchObject({
      code: "SQUAD_NOT_MEMBER",
    });
    const r = await api.create(OWNER, { title: "x", squadId: SQUAD, minutes: 30 }, adult);
    expect(r.inviteCode).toBeNull();
    await expect(api.join(STRANGER, { roomId: r.id }, adult)).rejects.toMatchObject({ code: "SQUAD_NOT_MEMBER" });
    await api.join(MATE, { roomId: r.id }, adult);
    expect((await api.list(MATE)).map((x) => x.id)).toEqual([r.id]);
    expect(await api.list(STRANGER)).toEqual([]);
  });

  it("a full room refuses the 7th person, and a closed or ended room refuses everyone", async () => {
    const [p0, p1, p2, p3, p4, p5, p6] = Array.from(
      { length: 7 },
      (_, i) => `00000000-0000-7000-8000-00000000010${i}`,
    ) as [string, string, string, string, string, string, string];
    const { api, tick } = setup();
    const r = await api.create(p0, { title: "x", squadId: null, minutes: 30 }, adult);
    for (const p of [p1, p2, p3, p4, p5]) await api.join(p, { inviteCode: "ABCD2345" }, adult);
    await expect(api.join(p6, { inviteCode: "ABCD2345" }, adult)).rejects.toMatchObject({ code: "ROOM_FULL" });
    tick(31 * 60_000);
    await expect(api.join(p6, { inviteCode: "ABCD2345" }, adult)).rejects.toMatchObject({ code: "ROOM_CLOSED" });
    expect(r.id).toBeTruthy();
  });

  it("a peer that stops polling no longer counts as present (honest presence) and frees its seat", async () => {
    const { api, tick } = setup();
    const r = await api.create(OWNER, { title: "x", squadId: null, minutes: 60 }, adult);
    await api.join(MATE, { inviteCode: "ABCD2345" }, adult);
    tick(40_000);
    await api.signals(OWNER, r.id, null);
    expect((await api.state(OWNER, r.id)).peers.map((p) => p.userId)).toEqual([OWNER]);
  });

  it("the owner can remove a peer, who cannot come back; only the owner can close", async () => {
    const { api } = setup();
    const r = await api.create(OWNER, { title: "x", squadId: null, minutes: 60 }, adult);
    await api.join(MATE, { inviteCode: "ABCD2345" }, adult);
    await expect(api.removePeer(MATE, r.id, OWNER)).rejects.toMatchObject({ code: "ROOM_NOT_OWNER" });
    await api.removePeer(OWNER, r.id, MATE);
    await expect(api.join(MATE, { inviteCode: "ABCD2345" }, adult)).rejects.toMatchObject({ code: "ROOM_REMOVED" });
    await expect(api.close(MATE, r.id)).rejects.toMatchObject({ code: "ROOM_NOT_OWNER" });
    await api.close(OWNER, r.id);
    expect(await api.list(OWNER)).toEqual([]);
  });

  it("a room a moderator acted on is hidden and cannot be joined; a report goes to moderation as kind room", async () => {
    const a = setup();
    const r = await a.api.create(OWNER, { title: "Bad title", squadId: null, minutes: 60 }, adult);
    await a.api.join(MATE, { inviteCode: "ABCD2345" }, adult);
    await a.api.report(MATE, r.id, "harassment", null);
    expect(a.reports[0]).toMatchObject({ targetKind: "room", targetId: r.id, reporterId: MATE });
    const b = setup({ actioned: ["r1"] });
    await b.api.create(OWNER, { title: "x", squadId: SQUAD, minutes: 60 }, adult);
    expect(await b.api.list(MATE)).toEqual([]);
    await expect(b.api.join(MATE, { roomId: "r1" }, adult)).rejects.toMatchObject({ code: "ROOM_NOT_FOUND" });
  });

  it("Desk can close any room", async () => {
    const { api, rooms } = setup();
    const r = await api.create(OWNER, { title: "x", squadId: null, minutes: 60 }, adult);
    expect(await api.deskClose(r.id)).toEqual({ closed: true });
    expect(rooms.get(r.id)?.closedBy).toBe("desk");
  });
});

describe("cam study rooms: signalling", () => {
  async function pair() {
    const s = setup();
    const r = await s.api.create(OWNER, { title: "x", squadId: null, minutes: 60 }, adult);
    await s.api.join(MATE, { inviteCode: "ABCD2345" }, adult);
    return { ...s, roomId: r.id };
  }

  it("delivers an offer once, only to its addressee", async () => {
    const { api, roomId } = await pair();
    await api.sendSignal(OWNER, roomId, { toUserId: MATE, kind: "offer", payload: "v=0" });
    expect(await api.signals(OWNER, roomId, null)).toEqual([]);
    const got = await api.signals(MATE, roomId, null);
    expect(got).toMatchObject([{ fromUserId: OWNER, kind: "offer", payload: "v=0" }]);
    expect(await api.signals(MATE, roomId, null)).toEqual([]);
  });

  it("only present members may send or read, and only to another present member", async () => {
    const { api, roomId } = await pair();
    await expect(
      api.sendSignal(STRANGER, roomId, { toUserId: MATE, kind: "offer", payload: "x" }),
    ).rejects.toMatchObject({ code: "ROOM_NOT_IN" });
    await expect(api.signals(STRANGER, roomId, null)).rejects.toMatchObject({ code: "ROOM_NOT_IN" });
    await expect(
      api.sendSignal(OWNER, roomId, { toUserId: STRANGER, kind: "offer", payload: "x" }),
    ).rejects.toMatchObject({ code: "ROOM_NOT_IN" });
    await expect(api.sendSignal(OWNER, roomId, { toUserId: OWNER, kind: "offer", payload: "x" })).rejects.toMatchObject(
      { code: "VALIDATION_FAILED" },
    );
  });

  it("refuses a payload over 8 KB (counted in UTF-8 bytes)", async () => {
    const { api, roomId } = await pair();
    expect(SIGNAL_MAX_BYTES).toBe(8192);
    await expect(
      api.sendSignal(OWNER, roomId, { toUserId: MATE, kind: "ice", payload: "அ".repeat(2731) }),
    ).rejects.toMatchObject({ code: "ROOM_SIGNAL_TOO_LARGE" });
    await api.sendSignal(OWNER, roomId, { toUserId: MATE, kind: "ice", payload: "a".repeat(8192) });
  });

  it("limits how many signals one peer sends a minute", async () => {
    const { api, roomId } = await pair();
    for (let i = 0; i < 240; i++) await api.sendSignal(OWNER, roomId, { toUserId: MATE, kind: "ice", payload: "c" });
    await expect(api.sendSignal(OWNER, roomId, { toUserId: MATE, kind: "ice", payload: "c" })).rejects.toMatchObject({
      code: "ROOM_SIGNAL_RATE",
    });
  });

  it("joining a second room leaves the first", async () => {
    const { api, roomId } = await pair();
    const other = await api.create(MATE, { title: "y", squadId: SQUAD, minutes: 30 }, adult);
    expect((await api.state(OWNER, roomId)).peers.map((p) => p.userId)).toEqual([OWNER]);
    expect(other.id).not.toBe(roomId);
  });
});
