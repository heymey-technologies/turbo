import { describe, expect, it } from "vitest";
import { createSquadsModule, type JoinRequestRow, type JoinRequestStore, type MemberRow, type SquadRow, type SquadStore } from "../../src/modules/squads/index.js";

const OWNER = "00000000-0000-7000-8000-00000000000a";
const ASHA = "00000000-0000-7000-8000-00000000000b";
const RAVI = "00000000-0000-7000-8000-00000000000c";
let now = new Date("2026-12-05T10:00:00Z");

function setup(isOpen = false) {
  const squad: SquadRow = {
    id: "s1", name: "Night owls", description: "", examCode: "TNPSC_G4", district: null, language: "en", isOpen,
    inviteCode: "ABCDEFGH", capacity: 3, memberCount: 1, ownerId: OWNER, createdAt: now,
  };
  const members = new Map<string, MemberRow>([[OWNER, { userId: OWNER, role: "captain", showStudying: true, joinedAt: now }]]);
  const rows = new Map<string, JoinRequestRow>();
  const store = {
    get: async () => squad,
    mine: async (u: string) => (members.has(u) ? [squad] : []),
    member: async (_s: string, u: string) => members.get(u) ?? null,
    members: async () => [...members.values()],
    join: async (_s: string, u: string, role: string, at: Date) => {
      if (squad.memberCount >= squad.capacity) return false;
      squad.memberCount++;
      members.set(u, { userId: u, role, showStudying: true, joinedAt: at });
      return true;
    },
  } as unknown as SquadStore;
  const requests: JoinRequestStore = {
    get: async (_s, u) => rows.get(u) ?? null,
    upsertPending: async (s, u, at) => void rows.set(u, { squadId: s, userId: u, status: "pending", createdAt: at, decidedAt: null }),
    pending: async () => [...rows.values()].filter((r) => r.status === "pending"),
    decide: async (_s, u, status, at) => {
      const r = rows.get(u);
      if (r) Object.assign(r, { status, decidedAt: at });
    },
    find: async (q) => (squad.name.toLowerCase().includes(q.toLowerCase()) ? [squad] : []),
  };
  const api = createSquadsModule({
    store,
    requests,
    moderation: { activeRestrictions: async () => [], fileReport: async () => ({ caseId: "c", isNew: true }), actionedTargets: async () => new Set() },
    names: { displayNames: async (ids) => new Map(ids.map((i) => [i, i === ASHA ? "Asha" : "Ravi"])) },
    now: () => now,
  });
  return { api, members, squad };
}

describe("squad join requests", () => {
  it("a private group shows in search with joinState none, then pending after asking", async () => {
    const { api } = setup();
    expect((await api.find(ASHA, "owls"))[0]?.joinState).toBe("none");
    const r = await api.requestJoin(ASHA, "s1");
    expect(r.created).toBe(true);
    expect(r.admins).toEqual([OWNER]);
    expect((await api.find(ASHA, "owls"))[0]?.joinState).toBe("pending");
  });

  it("asking twice does not tell the admins twice", async () => {
    const { api } = setup();
    await api.requestJoin(ASHA, "s1");
    expect((await api.requestJoin(ASHA, "s1")).created).toBe(false);
  });

  it("an open group is joined directly, not requested", async () => {
    const { api } = setup(true);
    await expect(api.requestJoin(ASHA, "s1")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("only the captain or an admin sees and answers requests, with display names only", async () => {
    const { api } = setup();
    await api.requestJoin(ASHA, "s1");
    await expect(api.pendingRequests(RAVI, "s1")).rejects.toBeTruthy();
    expect(await api.pendingRequests(OWNER, "s1")).toEqual([{ userId: ASHA, displayName: "Asha", createdAt: now }]);
  });

  it("accepting makes the person a member", async () => {
    const { api, members } = setup();
    await api.requestJoin(ASHA, "s1");
    const r = await api.decideRequest(OWNER, "s1", ASHA, true);
    expect(r).toMatchObject({ accepted: true, squadName: "Night owls" });
    expect(members.get(ASHA)?.role).toBe("member");
    await expect(api.decideRequest(OWNER, "s1", ASHA, true)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("rejecting leaves the person out and blocks a new request for a week", async () => {
    const { api, members } = setup();
    await api.requestJoin(ASHA, "s1");
    await api.decideRequest(OWNER, "s1", ASHA, false);
    expect(members.has(ASHA)).toBe(false);
    await expect(api.requestJoin(ASHA, "s1")).rejects.toMatchObject({ code: "JOIN_REQUEST_DECLINED" });
    now = new Date("2026-12-13T10:00:00Z");
    expect((await api.requestJoin(ASHA, "s1")).created).toBe(true);
  });

  it("search needs two letters", async () => {
    const { api } = setup();
    expect(await api.find(ASHA, "n")).toEqual([]);
  });
});
