import { describe, expect, it } from "vitest";
import {
  ageBand,
  createUserDirectoryModule,
  currentStreak,
  decodeCursor,
  encodeCursor,
  studyByDay,
  type UserDirectoryStore,
  type UserFacts,
  type UserListRecord,
} from "../../src/modules/support/index.js";
import type { AuditEntry } from "../../src/modules/audit/index.js";
import { DomainError } from "../../src/shared/index.js";

const NOW = new Date("2026-12-08T10:00:00Z"); // 15:30 IST, 8 Dec
const AGENT = { userId: "00000000-0000-7000-8000-000000000009", role: "SUPPORT_AGENT" };
const U1 = "00000000-0000-7000-8000-000000000001";
const U2 = "00000000-0000-7000-8000-000000000002";
const MINOR = "00000000-0000-7000-8000-000000000003";

const facts = (over: Partial<UserFacts> = {}): UserFacts => ({
  id: U1,
  displayName: "Asha",
  avatarKey: "f_braids_diya",
  email: "asha.k@gmail.com",
  isGuest: false,
  createdAt: new Date("2026-11-01T00:00:00Z"),
  minorUntil: null,
  dateOfBirth: new Date("2000-03-02T00:00:00Z"),
  hasProfile: true,
  dailyGoalMinutes: 90,
  lastActiveAt: new Date("2026-12-08T08:00:00Z"),
  pro: false,
  proEndsAt: null,
  ...over,
});

function setup(opts: { users?: UserFacts[]; failAudit?: boolean } = {}) {
  const users = opts.users ?? [facts()];
  const audit: AuditEntry[] = [];
  const calls: string[] = [];
  let listFilter: Parameters<UserDirectoryStore["list"]>[0] | undefined;
  let listRows: UserListRecord[] = [];
  const store: UserDirectoryStore = {
    list: async (f) => {
      listFilter = f;
      return listRows;
    },
    facts: async (id) => (calls.push("facts"), users.find((u) => u.id === id) ?? null),
    tracks: async () => [{ examCode: "TNPSC_G4", isMain: true }],
    readiness: async () => (calls.push("readiness"), [{ examCode: "TNPSC_G4", day: "2026-12-07", label: "building", coverage: 40, memory: 30, examPerformance: null, speed: null, litPct: 40, steadyPct: 10, goldPct: 0 }]),
    focusSince: async () => {
      calls.push("focusSince");
      return [
        { startedAt: new Date("2026-12-08T04:00:00Z"), focusSeconds: 1800 },
        { startedAt: new Date("2026-12-08T09:00:00Z"), focusSeconds: 900 },
        { startedAt: new Date("2026-12-06T04:00:00Z"), focusSeconds: 3600 },
      ];
    },
    focusTotalSeconds: async () => 12_000,
    activeDays: async () => ["2026-12-08", "2026-12-07", "2026-12-06", "2026-12-02"],
    lamps: async () => ({ lit: 5, steady: 2, gold: 1, bright: 4, dimming: 1, dim: 0 }),
    practice: async () => ({ answered: 40, correct: 30 }),
    mocks: async () => ({ taken: 2, recent: [{ id: U2, title: "Group 4 Mock 1", submittedAt: new Date("2026-12-05T10:00:00Z"), scoreNum: 120, scoreDen: 200, correct: 60, wrong: 20 }] }),
    events: async () => [
      { at: new Date("2026-12-08T05:00:00Z"), kind: "lit_pass", detail: "Preamble" },
      { at: new Date("2026-12-08T09:00:00Z"), kind: "sign_in" },
      { at: new Date("2026-12-07T09:00:00Z"), kind: "squad_join", detail: "Night owls" },
    ],
    squads: async () => [{ id: U2, name: "Night owls", role: "member", joinedAt: new Date("2026-12-07T09:00:00Z") }],
    tickets: async () => ({ total: 3, open: 1 }),
  };
  const api = createUserDirectoryModule({
    store,
    audit: {
      record: async (e) => {
        if (opts.failAudit) throw new Error("audit down");
        audit.push(e);
      },
      recordIn: async () => undefined,
    },
    now: () => NOW,
  });
  return { api, audit, calls, setRows: (r: UserListRecord[]) => (listRows = r), filter: () => listFilter };
}

const row = (id: string, key: string, over: Partial<UserListRecord> = {}): UserListRecord => ({
  id,
  displayName: "Asha",
  avatarKey: null,
  createdAt: new Date("2026-11-01T00:00:00Z"),
  lastActiveAt: new Date(key),
  sortKey: new Date(key),
  tracks: ["TNPSC_G4"],
  plan: "free",
  minorUntil: null,
  dateOfBirth: null,
  ...over,
});

describe("pure helpers", () => {
  it("age band never leaks the date of birth", () => {
    expect(ageBand(new Date("2000-03-02"), null, NOW)).toBe("25_34");
    expect(ageBand(new Date("2006-12-09"), null, NOW)).toBe("18_24"); // still 19 until tomorrow
  });
  it("age band boundaries", () => {
    expect(ageBand(new Date("2008-12-09"), null, NOW)).toBe("under_18"); // 17 until tomorrow
    expect(ageBand(new Date("2008-12-08"), null, NOW)).toBe("18_24");
    expect(ageBand(new Date("1981-01-01"), null, NOW)).toBe("45_plus");
    expect(ageBand(null, null, NOW)).toBe("unknown");
    expect(ageBand(new Date("1990-01-01"), new Date("2027-01-01"), NOW)).toBe("under_18");
  });
  it("streak counts back from today, or from yesterday when today is empty", () => {
    expect(currentStreak(["2026-12-08", "2026-12-07", "2026-12-06", "2026-12-02"], NOW)).toBe(3);
    expect(currentStreak(["2026-12-07", "2026-12-06"], NOW)).toBe(2);
    expect(currentStreak(["2026-12-05"], NOW)).toBe(0);
    expect(currentStreak([], NOW)).toBe(0);
  });
  it("study by day is 14 zero-filled IST days, oldest first", () => {
    const d = studyByDay([{ startedAt: new Date("2026-12-07T19:00:00Z"), focusSeconds: 600 }], NOW); // 00:30 IST on the 8th
    expect(d).toHaveLength(14);
    expect(d[0]?.day).toBe("2026-11-25");
    expect(d[13]).toEqual({ day: "2026-12-08", minutes: 10 });
    expect(d[12]?.minutes).toBe(0);
  });
  it("malformed cursors are refused", () => {
    const enc = (o: unknown) => Buffer.from(JSON.stringify(o)).toString("base64url");
    for (const bad of [enc({ k: 1.5, id: U1 }), enc({ k: 1e20, id: U1 }), enc({ k: 5, id: "0000000000000000000000000000000000x0" }), enc({ k: 5, id: "zzzzzzzz-zzzz-zzzz-zzzz-zzzzzzzzzzzz" }), enc(null), enc({ k: "5", id: U1 }), enc({ id: U1 })]) {
      expect(() => decodeCursor(bad), bad).toThrowError(expect.objectContaining({ code: "VALIDATION_FAILED" }));
    }
  });
  it("a tampered cursor is refused", () => {
    expect(() => decodeCursor("not-a-cursor")).toThrow(DomainError);
    expect(decodeCursor(encodeCursor(new Date(5), U1))).toEqual({ key: new Date(5), id: U1 });
  });
});

describe("list", () => {
  it("shapes rows, hides activity of a minor, and pages with a cursor", async () => {
    const s = setup();
    s.setRows([row(U1, "2026-12-08T08:00:00Z"), row(MINOR, "2026-12-07T08:00:00Z", { minorUntil: new Date("2028-01-01T00:00:00Z") }), row(U2, "2026-12-06T08:00:00Z")]);
    const page = await s.api.list(AGENT, { sort: "last_active", limit: 2 });
    expect(page.items).toHaveLength(2);
    expect(page.items[1]).toMatchObject({ id: MINOR, restricted: true, lastActiveAt: null });
    // The last row on the page is the minor: its cursor holds the epoch, never its real last-active time.
    expect(page.nextCursor).toBe(encodeCursor(new Date(0), MINOR));
    expect(decodeCursor(page.nextCursor as string).key.getTime()).toBe(0);
    expect(s.filter()?.limit).toBe(3); // one extra row tells there is a next page
    expect(JSON.stringify(page)).not.toMatch(/email|dateOfBirth|token/i);
  });

  it("a minor known only by date of birth is restricted in the list too", async () => {
    const s = setup();
    s.setRows([row(MINOR, "2026-12-07T08:00:00Z", { dateOfBirth: new Date("2010-05-05T00:00:00Z") })]);
    const page = await s.api.list(AGENT, { sort: "last_active", limit: 10 });
    expect(page.items[0]).toMatchObject({ restricted: true, lastActiveAt: null });
  });

  it("joined sort keeps the joined time in the cursor", async () => {
    const s = setup();
    s.setRows([row(U1, "2026-12-08T08:00:00Z"), row(MINOR, "2026-12-07T08:00:00Z", { minorUntil: new Date("2028-01-01T00:00:00Z") })]);
    const page = await s.api.list(AGENT, { sort: "joined", limit: 1 });
    expect(decodeCursor(page.nextCursor as string).key).toEqual(new Date("2026-12-08T08:00:00Z"));
  });

  it("email prefix search needs 3 characters; name search can be shorter", async () => {
    const s = setup();
    await s.api.list(AGENT, { q: "as", sort: "joined", limit: 10 });
    expect(s.filter()?.namePrefix).toBe("as");
    expect(s.filter()?.emailPrefix).toBeUndefined();
    await s.api.list(AGENT, { q: "asa", sort: "joined", limit: 10 });
    expect(s.filter()?.emailPrefix).toBe("asa");
  });

  it("the search is audited before the store is asked", async () => {
    const s = setup({ failAudit: true });
    await expect(s.api.list(AGENT, { q: "asha", sort: "joined", limit: 10 })).rejects.toThrow("audit down");
    expect(s.filter()).toBeUndefined();
  });

  it("last page has no cursor", async () => {
    const s = setup();
    s.setRows([row(U1, "2026-12-08T08:00:00Z")]);
    expect((await s.api.list(AGENT, { sort: "joined", limit: 25 })).nextCursor).toBeNull();
  });

  it("turns filters into store filters, escapes LIKE characters and caps the limit", async () => {
    const s = setup();
    await s.api.list(AGENT, { q: " 50%_Off ", track: "TNPSC_G4", plan: "pro", active: "7d", sort: "joined", limit: 500 });
    const f = s.filter();
    expect(f).toMatchObject({ namePrefix: "50\\%\\_off", emailPrefix: "50\\%\\_off", track: "TNPSC_G4", plan: "pro", sort: "joined", limit: 51 });
    expect(f?.activeSince).toEqual(new Date("2026-12-01T10:00:00Z"));
    await s.api.list(AGENT, { active: "never", sort: "last_active", limit: 10 });
    expect(s.filter()?.neverActive).toBe(true);
  });

  it("a search is audited without its text; a plain browse is not", async () => {
    const s = setup();
    await s.api.list(AGENT, { sort: "last_active", limit: 10 });
    expect(s.audit).toHaveLength(0);
    await s.api.list(AGENT, { q: "asha.k@gm", sort: "last_active", limit: 10 });
    expect(s.audit).toHaveLength(1);
    expect(s.audit[0]?.action).toBe("users.search");
    expect(JSON.stringify(s.audit[0])).not.toContain("asha");
  });

  it("a bad cursor is a validation error", async () => {
    await expect(setup().api.list(AGENT, { sort: "joined", limit: 10, cursor: "zzz" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("detail", () => {
  it("returns the learner's picture, masked email, and writes the audit row first", async () => {
    const s = setup();
    const d = await s.api.detail(AGENT, U1);
    expect(s.audit).toEqual([{ actor: AGENT, action: "users.view", target: `user:${U1}` }]);
    expect(d.profile).toMatchObject({ displayName: "Asha", plan: "free", ageBand: "25_34", onboarding: "complete", dailyGoalMinutes: 90, maskedEmail: "a•••@gmail.com", restricted: false });
    expect(d.activity?.totalStudyMinutes).toBe(200);
    expect(d.activity?.studyDays.at(-1)).toEqual({ day: "2026-12-08", minutes: 45 });
    expect(d.activity?.practice).toEqual({ answered: 40, correct: 30, accuracyPct: 75 });
    expect(d.activity?.mocks.recent[0]?.scorePct).toBe(60);
    expect(d.activity?.currentStreak).toBe(3);
    expect(d.activity?.activeDays30).toBe(4);
    expect(d.activity?.timeline.map((t) => t.kind)).toEqual(["sign_in", "lit_pass", "squad_join"]);
    expect(d.activity?.timeline[1]?.label).toBe("Passed the Lit check: Preamble");
    expect(d.tickets).toEqual({ total: 3, open: 1 });
  });

  it("never carries the email, date of birth or any secret", async () => {
    const d = await setup().api.detail(AGENT, U1);
    const text = JSON.stringify(d);
    expect(text).not.toContain("asha.k@gmail.com");
    expect(text).not.toMatch(/2000-03-02|dateOfBirth|password|token|otp|deviceId/i);
  });

  it("nothing is loaded when the audit write fails", async () => {
    const s = setup({ failAudit: true });
    await expect(s.api.detail(AGENT, U1)).rejects.toThrow("audit down");
    expect(s.calls).toEqual([]);
  });

  it("unknown or erased account is USER_NOT_FOUND, and the attempt is still audited", async () => {
    const s = setup();
    await expect(s.api.detail(AGENT, U2)).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
    expect(s.audit).toEqual([{ actor: AGENT, action: "users.view", target: `user:${U2}` }]);
  });

  it("an under-18 account shows identity, track and tickets only, and reads no activity", async () => {
    const s = setup({ users: [facts({ id: MINOR, minorUntil: new Date("2028-01-01T00:00:00Z") })] });
    const d = await s.api.detail(AGENT, MINOR);
    expect(d.profile).toMatchObject({ ageBand: "under_18", restricted: true, lastActiveAt: null });
    expect(d.activity).toBeNull();
    expect(d.squads).toEqual([]);
    expect(d.tracks[0]?.readiness).toBeNull();
    expect(s.calls).not.toContain("focusSince");
    expect(s.calls).not.toContain("readiness");
  });

  it("pro plan and onboarding states", async () => {
    const s = setup({ users: [facts({ pro: true, proEndsAt: new Date("2027-01-01T00:00:00Z"), hasProfile: false })] });
    const d = await s.api.detail(AGENT, U1);
    expect(d.profile).toMatchObject({ plan: "pro", planEndsAt: new Date("2027-01-01T00:00:00Z"), onboarding: "profile_pending" });
  });
});

describe("reveal email", () => {
  it("needs a reason, writes an audit row with the reason but not the address", async () => {
    const s = setup();
    await expect(s.api.revealEmail(AGENT, U1, "  hi ")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(s.api.revealEmail(AGENT, U1, "send to asha@gmail.com")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect(s.audit).toHaveLength(0);
    const r = await s.api.revealEmail(AGENT, U1, "Billing ticket #1405 asks to change email");
    expect(r.email).toBe("asha.k@gmail.com");
    expect(s.audit).toHaveLength(1);
    expect(s.audit[0]).toMatchObject({ action: "users.reveal_email", target: `user:${U1}`, after: { reason: "Billing ticket #1405 asks to change email" } });
    expect(JSON.stringify(s.audit[0])).not.toContain("asha.k@gmail.com");
  });

  it("does not reveal when the audit fails", async () => {
    await expect(setup({ failAudit: true }).api.revealEmail(AGENT, U1, "a good reason")).rejects.toThrow("audit down");
  });

  it("unknown learner is USER_NOT_FOUND", async () => {
    await expect(setup().api.revealEmail(AGENT, U2, "a good reason")).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
  });
});
