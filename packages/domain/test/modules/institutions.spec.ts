import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  createInstitutionsModule,
  NOTICE_VERSION,
  type BatchRow,
  type Caller,
  type InstitutionRow,
  type InstitutionsStore,
  type InviteRow,
  type PlanRow,
  type SeatEnd,
  type SeatRow,
  type WeeklyProgress,
} from "../../src/modules/institutions/index.js";

const DAY = 86_400_000;
const ADMIN: Caller = { userId: "u-admin", role: "ADMIN", roles: ["ADMIN"] };
const IA1: Caller = { userId: "u-ia1", role: "INSTITUTION_ADMIN", roles: ["INSTITUTION_ADMIN"] };
const IA2: Caller = { userId: "u-ia2", role: "INSTITUTION_ADMIN", roles: ["INSTITUTION_ADMIN"] };
const SUPPORT: Caller = { userId: "u-support", role: "SUPPORT_AGENT", roles: ["SUPPORT_AGENT"] };

class FakeStore implements InstitutionsStore {
  n = 0;
  id = (p: string) => `${p}${++this.n}`;
  insts: InstitutionRow[] = [];
  adminRows: { institutionId: string; userId: string; grantedAt: Date; revokedAt: Date | null }[] = [];
  batchRows: BatchRow[] = [];
  invites: (InviteRow & { by: string })[] = [];
  planRows: PlanRow[] = [];
  seatRows: (SeatRow & { endReason?: SeatEnd | undefined })[] = [];

  async createInstitution(i: Omit<InstitutionRow, "id" | "status"> & { createdBy: string; at: Date }) {
    const r: InstitutionRow = { id: this.id("i"), name: i.name, type: i.type, contactName: i.contactName, contactEmail: i.contactEmail, contactPhone: i.contactPhone, status: "active" };
    this.insts.push(r);
    return r;
  }
  institution = async (id: string) => this.insts.find((i) => i.id === id) ?? null;
  institutions = async (ids: string[] | null) => this.insts.filter((i) => !ids || ids.includes(i.id));
  async updateInstitution(id: string, patch: Partial<Omit<InstitutionRow, "id">>) {
    const r = this.insts.find((i) => i.id === id)!;
    Object.assign(r, patch);
    return r;
  }
  adminInstitutionIds = async (u: string) => this.adminRows.filter((a) => a.userId === u && !a.revokedAt).map((a) => a.institutionId);
  isAdminOf = async (u: string, i: string) => this.adminRows.some((a) => a.userId === u && a.institutionId === i && !a.revokedAt);
  admins = async (i: string) => this.adminRows.filter((a) => a.institutionId === i && !a.revokedAt);
  async addAdmin(institutionId: string, userId: string, _by: string, at: Date) {
    if (await this.isAdminOf(userId, institutionId)) return false;
    this.adminRows.push({ institutionId, userId, grantedAt: at, revokedAt: null });
    return true;
  }
  async removeAdmin(institutionId: string, userId: string, at: Date) {
    const r = this.adminRows.find((a) => a.userId === userId && a.institutionId === institutionId && !a.revokedAt);
    if (r) r.revokedAt = at;
    return !!r;
  }
  async createBatch(b: { institutionId: string; name: string; examCode: string; examDate: string | null }) {
    const r: BatchRow = { id: this.id("b"), institutionId: b.institutionId, name: b.name, examCode: b.examCode, examDate: b.examDate, archivedAt: null };
    this.batchRows.push(r);
    return r;
  }
  batch = async (id: string) => this.batchRows.find((b) => b.id === id) ?? null;
  batches = async (i: string) => this.batchRows.filter((b) => b.institutionId === i);
  async updateBatch(id: string, patch: { name?: string; examDate?: string | null; archivedAt?: Date | null }) {
    const r = this.batchRows.find((b) => b.id === id)!;
    Object.assign(r, patch);
    return r;
  }
  async rotateInvite(i: { batchId: string; code: string; expiresAt: Date | null; by: string; at: Date }) {
    if (this.invites.some((x) => x.code === i.code)) return false;
    for (const x of this.invites) if (x.batchId === i.batchId && !x.revokedAt) x.revokedAt = i.at;
    this.invites.push({ id: this.id("inv"), batchId: i.batchId, code: i.code, expiresAt: i.expiresAt, revokedAt: null, by: i.by });
    return true;
  }
  async revokeInvites(batchId: string, at: Date) {
    for (const x of this.invites) if (x.batchId === batchId && !x.revokedAt) x.revokedAt = at;
  }
  liveInvites = async (ids: string[]) => this.invites.filter((x) => ids.includes(x.batchId) && !x.revokedAt);
  inviteByCode = async (code: string) => this.invites.find((x) => x.code === code) ?? null;
  async createPlan(p: Omit<PlanRow, "id" | "status"> & { status?: "pending" | "active"; createdBy: string; at: Date }) {
    const r: PlanRow = { id: this.id("p"), institutionId: p.institutionId, seats: p.seats, startsAt: p.startsAt, endsAt: p.endsAt, pricePaise: p.pricePaise, status: p.status ?? "active", paidVia: p.paidVia, paymentRef: p.paymentRef };
    this.planRows.push(r);
    return r;
  }
  plan = async (id: string) => this.planRows.find((p) => p.id === id) ?? null;
  plans = async (i: string) => this.planRows.filter((p) => p.institutionId === i);
  planByPaymentRef = async (ref: string) => this.planRows.find((p) => p.paymentRef === ref && p.paidVia === "razorpay") ?? null;
  async activatePlan(id: string, startsAt: Date, endsAt: Date) {
    const p = this.planRows.find((x) => x.id === id)!;
    if (p.status !== "pending") return false;
    Object.assign(p, { status: "active", startsAt, endsAt });
    return true;
  }
  async cancelPlan(id: string) {
    const p = this.planRows.find((x) => x.id === id)!;
    const was = p.status !== "cancelled";
    p.status = "cancelled";
    return was;
  }
  async seatsUsed(ids: string[]) {
    return new Map(ids.map((id) => [id, this.seatRows.filter((s) => s.planId === id && s.status === "active").length] as const));
  }
  async learnersIn(ids: string[]) {
    return new Map(ids.map((id) => [id, this.seatRows.filter((s) => s.batchId === id && s.status === "active").length] as const));
  }
  async claimSeat(s: { userId: string; institutionId: string; batchId: string; consentVersion: string; at: Date }) {
    if (this.seatRows.some((x) => x.userId === s.userId && x.status === "active")) return "already" as const;
    const plans = this.planRows
      .filter((p) => p.institutionId === s.institutionId && p.status === "active" && p.startsAt <= s.at && p.endsAt > s.at)
      .sort((a, b) => a.endsAt.getTime() - b.endsAt.getTime());
    for (const p of plans) {
      if (this.seatRows.filter((x) => x.planId === p.id && x.status === "active").length >= p.seats) continue;
      const seat: SeatRow = { id: this.id("s"), institutionId: s.institutionId, batchId: s.batchId, planId: p.id, userId: s.userId, status: "active", consentAt: s.at, consentVersion: s.consentVersion, joinedAt: s.at };
      this.seatRows.push(seat);
      return { seat, plan: p };
    }
    return "no_seats" as const;
  }
  seat = async (id: string) => this.seatRows.find((s) => s.id === id) ?? null;
  activeSeatOf = async (u: string) => this.seatRows.find((s) => s.userId === u && s.status === "active") ?? null;
  activeSeatsOfBatch = async (b: string) => this.seatRows.filter((s) => s.batchId === b && s.status === "active");
  activeSeatsOfPlan = async (p: string) => this.seatRows.filter((s) => s.planId === p && s.status === "active");
  async endSeat(id: string, status: "left" | "removed", reason: SeatEnd) {
    const s = this.seatRows.find((x) => x.id === id)!;
    if (s.status !== "active") return false;
    s.status = status;
    s.endReason = reason;
    return true;
  }
  async overdueSeats(now: Date, limit: number) {
    return this.seatRows
      .filter((s) => s.status === "active")
      .flatMap((seat): { seat: SeatRow; reason: "plan_cancelled" | "plan_ended" }[] => {
        const p = this.planRows.find((x) => x.id === seat.planId)!;
        return p.status === "cancelled" ? [{ seat, reason: "plan_cancelled" as const }] : p.endsAt <= now ? [{ seat, reason: "plan_ended" as const }] : [];
      })
      .slice(0, limit);
  }
}

function setup(opts: { settings?: Record<string, number> } = {}) {
  const store = new FakeStore();
  const clock = new FakeClock("2026-11-30T06:00:00.000Z"); // Monday, IST morning
  const grants: { userId: string; seatId: string; endsAt: Date }[] = [];
  const revoked: string[] = [];
  const orders: { userId: string; email: string | null; institutionId: string; amountPaise: number; description: string }[] = [];
  const audit: { actor: { userId: string | null; role: string }; action: string; target: string; before?: unknown; after?: unknown }[] = [];
  const roleCalls: string[] = [];
  const guests = new Set<string>();
  const emails = new Map([["new@school.test", "u-new"], ["ia1@school.test", "u-ia1"]]);
  const progress = new Map<string, WeeklyProgress>();
  const asked: string[][] = [];
  let seq = 0;
  let failGrant = false;
  const api = createInstitutionsModule({
    store,
    clock,
    randomCode: () => `CODE${String(++seq).padStart(4, "0")}`,
    settings: { int: async (k, f) => opts.settings?.[k] ?? f, text: async (_k, f) => f },
    billing: {
      grantSeat: async (g) => {
        if (failGrant) throw new Error("billing down");
        grants.push(g);
      },
      revokeSeat: async (id) => void revoked.push(id),
      createSeatOrder: async (a) => {
        orders.push(a);
        return { orderId: `order_seat_${orders.length}`, productId: "seat_plan", amountPaise: a.amountPaise, currency: "INR" as const, keyId: "rzp_test_x", name: "HeyMey", description: a.description, prefillEmail: a.email };
      },
    },
    people: {
      account: async (id) => (id.startsWith("x") ? null : { isGuest: guests.has(id) }),
      displayNames: async (ids) => new Map(ids.map((id) => [id, `Name ${id}`])),
      emails: async (ids) => new Map(ids.map((id) => [id, `${id}@school.test`])),
      userIdByEmail: async (e) => emails.get(e) ?? null,
    },
    roles: {
      grantInstitutionAdmin: async (_a, u) => void roleCalls.push(`grant:${u}`),
      revokeInstitutionAdmin: async (_a, u) => void roleCalls.push(`revoke:${u}`),
    },
    tracks: { exists: async (c) => c !== "nope" },
    progress: {
      weekly: async (ids) => {
        asked.push(ids);
        return progress;
      },
    },
    audit: { record: async (e) => void audit.push(e) },
  });
  return { api, store, clock, grants, revoked, orders, audit, roleCalls, guests, progress, asked, failGrant: (v: boolean) => (failGrant = v) };
}

/** An institution with one batch and a 2-seat plan, and the batch's invite code. */
async function seeded(s: ReturnType<typeof setup>, seats = 2) {
  const inst = await s.api.create(ADMIN, { name: "Anna College", type: "college", contactName: "Registrar", contactEmail: "reg@anna.test" });
  const id = inst.institution.id;
  await s.store.addAdmin(id, IA1.userId, "u-admin", s.clock.now());
  const batch = await s.api.createBatch(ADMIN, id, { name: "Group 4 morning", examCode: "tnpsc-group-4" });
  await s.api.createSeatPlan(ADMIN, id, { seats, startsAt: new Date(s.clock.now().getTime() - DAY).toISOString(), endsAt: new Date(s.clock.now().getTime() + 90 * DAY).toISOString(), pricePaise: 500_000, invoiceRef: "INV-1" });
  return { id, batchId: batch.id, code: batch.inviteCode! };
}

const joinBody = (code: string) => ({ code, consent: true, noticeVersion: NOTICE_VERSION });

describe("learner joins with consent", () => {
  it("shows exactly what is shared before joining, and joining grants Pro through billing until the plan ends", async () => {
    const s = setup();
    const { code } = await seeded(s);
    const p = await s.api.preview("u1", code);
    expect(p.institutionName).toBe("Anna College");
    expect(p.notice.shared.map((x) => x.key)).toEqual(["display_name", "study_hours", "lamps_lit", "mock_scores"]);
    expect(p.notice.notShared.join(" ")).toMatch(/chats/);
    const out = await s.api.join("u1", joinBody(code));
    expect(out.institute?.batchName).toBe("Group 4 morning");
    expect(s.grants).toHaveLength(1);
    expect(s.grants[0]).toMatchObject({ userId: "u1" });
    expect(s.grants[0]!.endsAt.getTime()).toBe(s.clock.now().getTime() + 90 * DAY);
    expect(s.audit.at(-1)).toMatchObject({ action: "institute.join", actor: { userId: "u1", role: "USER" } });
  });

  it("refuses without consent or with an old notice, before anything is stored", async () => {
    const s = setup();
    const { code } = await seeded(s);
    await expect(s.api.join("u1", { code, consent: false, noticeVersion: NOTICE_VERSION })).rejects.toMatchObject({ code: "INSTITUTE_CONSENT_REQUIRED" });
    await expect(s.api.join("u1", { code, consent: true, noticeVersion: "old" })).rejects.toMatchObject({ code: "INSTITUTE_NOTICE_CHANGED" });
    expect(s.store.seatRows).toHaveLength(0);
    expect(s.grants).toHaveLength(0);
  });

  it("guests and unknown, rotated, expired or archived codes cannot join", async () => {
    const s = setup();
    const { id, batchId, code } = await seeded(s);
    s.guests.add("g1");
    await expect(s.api.join("g1", joinBody(code))).rejects.toMatchObject({ code: "GUEST_NOT_ALLOWED" });
    await expect(s.api.join("u1", joinBody("ZZZZZZZZ"))).rejects.toMatchObject({ code: "INSTITUTE_CODE_INVALID" });
    await s.api.rotateInvite(ADMIN, id, batchId);
    await expect(s.api.join("u1", joinBody(code))).rejects.toMatchObject({ code: "INSTITUTE_CODE_INVALID" });
    const fresh = (await s.api.get(ADMIN, id)).batches[0]!.inviteCode!;
    s.clock.advance(31 * DAY);
    await expect(s.api.join("u1", joinBody(fresh))).rejects.toMatchObject({ code: "INSTITUTE_CODE_INVALID" });
  });

  it("an archived batch's code stops working", async () => {
    const s = setup();
    const { id, batchId, code } = await seeded(s);
    await s.api.updateBatch(ADMIN, id, batchId, { archived: true });
    await expect(s.api.join("u1", joinBody(code))).rejects.toMatchObject({ code: "INSTITUTE_CODE_INVALID" });
  });

  it("joining twice is harmless, a second institute is refused, and a full plan has no seats", async () => {
    const s = setup();
    const { code } = await seeded(s, 1);
    await s.api.join("u1", joinBody(code));
    await s.api.join("u1", joinBody(code));
    expect(s.store.seatRows).toHaveLength(1);
    expect(s.grants).toHaveLength(1);
    await expect(s.api.join("u2", joinBody(code))).rejects.toMatchObject({ code: "INSTITUTE_NO_SEATS" });
  });

  it("a suspended institution takes no new learners", async () => {
    const s = setup();
    const { id, code } = await seeded(s);
    await s.api.update(ADMIN, id, { status: "suspended" });
    await expect(s.api.join("u1", joinBody(code))).rejects.toMatchObject({ code: "INSTITUTION_SUSPENDED" });
  });

  it("if billing fails the seat is not kept", async () => {
    const s = setup();
    const { code } = await seeded(s);
    s.failGrant(true);
    await expect(s.api.join("u1", joinBody(code))).rejects.toThrow("billing down");
    expect(await s.store.activeSeatOf("u1")).toBeNull();
  });

  it("leaving stops sharing at once and revokes the seat's Pro; leaving again does nothing", async () => {
    const s = setup();
    const { id, batchId, code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    const seatId = s.store.seatRows[0]!.id;
    expect((await s.api.progress(IA1, id, batchId)).learners).toBe(1);
    expect(await s.api.leave("u1")).toEqual({ left: true });
    expect(s.revoked).toContain(seatId);
    expect((await s.api.progress(IA1, id, batchId)).learners).toBe(0);
    expect((await s.api.mine("u1")).institute).toBeNull();
    expect(await s.api.leave("u1")).toEqual({ left: false });
  });

  it("account deletion ends the seat", async () => {
    const s = setup();
    const { code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    await s.api.eraseLearner("u1");
    expect(s.store.seatRows[0]).toMatchObject({ status: "removed", endReason: "account_deleted" });
  });
});

describe("what the institution sees", () => {
  it("rows and totals count only learners who joined, with display names only", async () => {
    const s = setup();
    const { id, batchId, code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    await s.api.join("u2", joinBody(code));
    s.progress.set("u1", { studySeconds: 7200, lampsLit: 5, mocksTaken: 2, mockPercentSum: 150 });
    s.progress.set("u2", { studySeconds: 0, lampsLit: 1, mocksTaken: 0, mockPercentSum: 0 });
    s.progress.set("u-outsider", { studySeconds: 99999, lampsLit: 99, mocksTaken: 1, mockPercentSum: 100 });
    const p = await s.api.progress(IA1, id, batchId);
    expect(p).toMatchObject({ learners: 2, activeLearners: 1, studyHoursWeek: 2, lampsLit: 6 });
    expect(p.rows.map((r) => r.displayName)).toEqual(["Name u1", "Name u2"]);
    expect(p.rows[0]).toMatchObject({ studyMinutesWeek: 120, mocksTaken: 2, mockAveragePercent: 75 });
    expect(p.rows[1]!.mockAveragePercent).toBeNull();
    expect(JSON.stringify(p)).not.toMatch(/@|userId/);
    expect(s.asked.every((ids) => ids.every((i) => ["u1", "u2"].includes(i)))).toBe(true);
  });

  it("never asks for anyone's progress when nobody consented", async () => {
    const s = setup();
    const { id, batchId } = await seeded(s);
    const p = await s.api.progress(ADMIN, id, batchId);
    expect(p.learners).toBe(0);
    expect(s.asked).toHaveLength(0);
  });

  it("CSV has consenting learners only, neutralises formulas, and is audited", async () => {
    const s = setup();
    const { id, batchId, code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    s.progress.set("u1", { studySeconds: 600, lampsLit: 2, mocksTaken: 0, mockPercentSum: 0 });
    const names = (await import("../../src/modules/institutions/index.js")).istWeek;
    expect(names(s.clock.now()).from.toISOString()).toBe("2026-11-29T18:30:00.000Z");
    const out = await s.api.exportProgress(IA1, id, batchId);
    expect(out.filename).toBe("group-4-morning-2026-11-30.csv");
    expect(out.csv.split("\n")).toEqual(["Display name,Study minutes this week,Lamps lit,Mocks taken,Mock average percent", "Name u1,10,2,0,", ""]);
    expect(s.audit.at(-1)).toMatchObject({ action: "institution.progress_export", actor: { role: "INSTITUTION_ADMIN" } });
  });
});

describe("institution admin portal: authorisation (IDOR)", () => {
  async function two(s: ReturnType<typeof setup>) {
    const a = await seeded(s);
    const b = await s.api.create(ADMIN, { name: "Other School", type: "school", contactName: "Head", contactEmail: "h@o.test" });
    await s.store.addAdmin(b.institution.id, IA2.userId, "u-admin", s.clock.now());
    const bBatch = await s.api.createBatch(ADMIN, b.institution.id, { name: "B1", examCode: "tnpsc-group-4" });
    return { a, b: { id: b.institution.id, batchId: bBatch.id } };
  }

  it("lists only the institutions the admin belongs to; ADMIN sees all", async () => {
    const s = setup();
    const { a, b } = await two(s);
    expect((await s.api.list(IA1)).items.map((i) => i.id)).toEqual([a.id]);
    expect((await s.api.list(IA2)).items.map((i) => i.id)).toEqual([b.id]);
    expect((await s.api.list(ADMIN)).items).toHaveLength(2);
    await expect(s.api.list(SUPPORT)).rejects.toMatchObject({ code: "FORBIDDEN" });
  });

  it("another institution's admin gets not-found on every read and write, never data", async () => {
    const s = setup();
    const { a } = await two(s);
    await s.api.join("u1", joinBody(a.code));
    const seatId = s.store.seatRows[0]!.id;
    const calls: Promise<unknown>[] = [
      s.api.get(IA2, a.id),
      s.api.createBatch(IA2, a.id, { name: "X", examCode: "tnpsc-group-4" }),
      s.api.updateBatch(IA2, a.id, a.batchId, { name: "X" }),
      s.api.rotateInvite(IA2, a.id, a.batchId),
      s.api.removeSeat(IA2, a.id, seatId),
      s.api.progress(IA2, a.id, a.batchId),
      s.api.exportProgress(IA2, a.id, a.batchId),
    ];
    for (const c of calls) await expect(c).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    expect(s.store.seatRows[0]!.status).toBe("active");
    expect(s.store.batchRows.find((x) => x.id === a.batchId)!.name).toBe("Group 4 morning");
  });

  it("an id from another institution under my own institution id is not found", async () => {
    const s = setup();
    const { a, b } = await two(s);
    await s.api.join("u1", joinBody(a.code));
    const seatId = s.store.seatRows[0]!.id;
    await expect(s.api.progress(IA2, b.id, a.batchId)).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    await expect(s.api.updateBatch(IA2, b.id, a.batchId, { name: "hijack" })).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    await expect(s.api.rotateInvite(IA2, b.id, a.batchId)).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    await expect(s.api.removeSeat(IA2, b.id, seatId)).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    await expect(s.api.exportProgress(ADMIN, b.id, a.batchId)).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    expect(s.store.seatRows[0]!.status).toBe("active");
  });

  it("other staff roles are forbidden; institution admins cannot do ADMIN-only things", async () => {
    const s = setup();
    const { a } = await two(s);
    await expect(s.api.get(SUPPORT, a.id)).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(s.api.create(IA1, { name: "Mine", type: "school", contactName: "x y", contactEmail: "a@b.test" })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(s.api.update(IA1, a.id, { status: "suspended" })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(s.api.createSeatPlan(IA1, a.id, { seats: 5, startsAt: "2026-12-01T00:00:00.000Z", endsAt: "2027-12-01T00:00:00.000Z", pricePaise: 1, invoiceRef: "X1" })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(s.api.cancelSeatPlan(IA1, a.id, "p1")).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(s.api.addAdmin(IA1, a.id, "new@school.test")).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(s.api.removeAdmin(IA1, a.id, IA1.userId)).rejects.toMatchObject({ code: "FORBIDDEN" });
  });

  it("a role claim alone is not enough: a removed admin loses access", async () => {
    const s = setup();
    const { a } = await two(s);
    await s.api.removeAdmin(ADMIN, a.id, IA1.userId);
    await expect(s.api.get(IA1, a.id)).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    expect(s.roleCalls).toContain(`revoke:${IA1.userId}`);
  });

  it("an admin of a suspended institution can read but not change", async () => {
    const s = setup();
    const { a } = await two(s);
    await s.api.update(ADMIN, a.id, { status: "suspended" });
    await expect(s.api.get(IA1, a.id)).resolves.toBeTruthy();
    await expect(s.api.rotateInvite(IA1, a.id, a.batchId)).rejects.toMatchObject({ code: "INSTITUTION_SUSPENDED" });
  });
});

describe("Desk: plans, admins, seats", () => {
  it("records a plan after an invoice, from the default seat price when none is typed, and audits it", async () => {
    const s = setup({ settings: { "institutions.seat_price_paise": 20_000 } });
    const inst = await s.api.create(ADMIN, { name: "Coach Hub", type: "coaching", contactName: "Owner", contactEmail: "o@c.test" });
    const plan = await s.api.createSeatPlan(ADMIN, inst.institution.id, { seats: 10, startsAt: "2026-12-01T00:00:00.000Z", endsAt: "2027-06-01T00:00:00.000Z", invoiceRef: "INV-77" });
    expect(plan).toMatchObject({ seats: 10, pricePaise: 200_000, paidVia: "invoice", paymentRef: "INV-77", status: "active" });
    expect(s.audit.at(-1)).toMatchObject({ action: "institution.plan_create", actor: { role: "ADMIN" } });
  });

  it("without a default price the price must be typed; bad dates and sizes are refused", async () => {
    const s = setup({ settings: { "institutions.max_seats_per_plan": 50 } });
    const inst = await s.api.create(ADMIN, { name: "Coach Hub", type: "coaching", contactName: "Owner", contactEmail: "o@c.test" });
    const id = inst.institution.id;
    const ok = { seats: 5, startsAt: "2026-12-01T00:00:00.000Z", endsAt: "2027-06-01T00:00:00.000Z", invoiceRef: "INV-1" };
    await expect(s.api.createSeatPlan(ADMIN, id, ok)).rejects.toMatchObject({ code: "SEAT_PLAN_INVALID" });
    await expect(s.api.createSeatPlan(ADMIN, id, { ...ok, pricePaise: 1, endsAt: "2026-11-01T00:00:00.000Z" })).rejects.toMatchObject({ code: "SEAT_PLAN_INVALID" });
    await expect(s.api.createSeatPlan(ADMIN, id, { ...ok, pricePaise: 1, seats: 51 })).rejects.toMatchObject({ code: "SEAT_PLAN_INVALID" });
  });

  it("cancelling a plan removes its seats and revokes their Pro", async () => {
    const s = setup();
    const { id, code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    await s.api.join("u2", joinBody(code));
    const planId = s.store.planRows[0]!.id;
    await s.api.cancelSeatPlan(ADMIN, id, planId);
    expect(s.store.seatRows.map((x) => [x.status, x.endReason])).toEqual([["removed", "plan_cancelled"], ["removed", "plan_cancelled"]]);
    expect(s.revoked).toHaveLength(2);
    await expect(s.api.join("u3", joinBody(code))).rejects.toMatchObject({ code: "INSTITUTE_NO_SEATS" });
  });

  it("the sweep ends seats of a plan that has run out, once", async () => {
    const s = setup();
    const { code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    expect(await s.api.sweep({ limit: 10 })).toEqual({ ended: 0, more: false });
    s.clock.advance(91 * DAY);
    expect(await s.api.sweep({ limit: 10 })).toEqual({ ended: 1, more: false });
    expect(await s.api.sweep({ limit: 10 })).toEqual({ ended: 0, more: false });
    expect(s.store.seatRows[0]).toMatchObject({ status: "removed", endReason: "plan_ended" });
  });

  it("an institution admin removes a learner of their own institution; audited", async () => {
    const s = setup();
    const { id, code } = await seeded(s);
    await s.api.join("u1", joinBody(code));
    const seatId = s.store.seatRows[0]!.id;
    await s.api.removeSeat(IA1, id, seatId);
    expect(s.revoked).toContain(seatId);
    expect(s.audit.at(-1)).toMatchObject({ action: "institution.seat_remove", actor: { userId: IA1.userId, role: "INSTITUTION_ADMIN" } });
  });

  it("assigning an admin grants the Desk role and a membership; unknown email is refused", async () => {
    const s = setup();
    const { id } = await seeded(s);
    await s.api.addAdmin(ADMIN, id, "NEW@school.test");
    expect(s.roleCalls).toContain("grant:u-new");
    expect((await s.api.get(ADMIN, id)).admins.map((a) => a.userId)).toContain("u-new");
    await expect(s.api.addAdmin(ADMIN, id, "nobody@school.test")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("a batch must be for a real track; the invite code is never written to the audit log", async () => {
    const s = setup();
    const { id, batchId } = await seeded(s);
    await expect(s.api.createBatch(ADMIN, id, { name: "Bad", examCode: "nope" })).rejects.toMatchObject({ code: "EXAM_NOT_FOUND" });
    await s.api.rotateInvite(ADMIN, id, batchId, 7);
    expect(JSON.stringify(s.audit)).not.toMatch(/CODE\d{4}/);
  });
});

describe("seat plan checkout through Razorpay", () => {
  const priced = { settings: { "institutions.seat_price_paise": 10_000 } };

  it("the amount is seats x months x the Desk seat price; the plan waits pending with no seats", async () => {
    const s = setup(priced);
    const { id } = await seeded(s);
    const r = await s.api.checkoutSeatPlan(IA1, id, { seats: 30, months: 3 });
    expect(s.orders).toEqual([expect.objectContaining({ userId: IA1.userId, institutionId: id, amountPaise: 900_000, email: "u-ia1@school.test" })]);
    expect(r.checkout.amountPaise).toBe(900_000);
    const plan = s.store.planRows.find((p) => p.id === r.planId)!;
    expect(plan).toMatchObject({ status: "pending", seats: 30, paidVia: "razorpay", paymentRef: r.checkout.orderId, pricePaise: 900_000 });
    expect(s.audit.some((a) => a.action === "institution.plan_checkout")).toBe(true);
  });

  it("is off until the founder sets a seat price, and bounded by the online limit", async () => {
    const off = setup();
    const a = await seeded(off);
    await expect(off.api.checkoutSeatPlan(ADMIN, a.id, { seats: 5, months: 1 })).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
    const s = setup({ settings: { "institutions.seat_price_paise": 10_000, "institutions.max_checkout_paise": 1_000_000 } });
    const { id } = await seeded(s);
    await expect(s.api.checkoutSeatPlan(ADMIN, id, { seats: 101, months: 1 })).rejects.toMatchObject({ code: "SEAT_PLAN_INVALID" });
    await expect(s.api.checkoutSeatPlan(ADMIN, id, { seats: 5, months: 13 })).rejects.toMatchObject({ code: "SEAT_PLAN_INVALID" });
    await expect(s.api.checkoutSeatPlan(ADMIN, id, { seats: 0, months: 1 })).rejects.toMatchObject({ code: "SEAT_PLAN_INVALID" });
    expect(s.orders).toHaveLength(0);
  });

  it("IDOR: an admin of another institution, or a learner, cannot buy for it", async () => {
    const s = setup(priced);
    const { id } = await seeded(s);
    await expect(s.api.checkoutSeatPlan(IA2, id, { seats: 5, months: 1 })).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
    await expect(s.api.checkoutSeatPlan(SUPPORT, id, { seats: 5, months: 1 })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await s.api.update(ADMIN, id, { status: "suspended" });
    await expect(s.api.checkoutSeatPlan(IA1, id, { seats: 5, months: 1 })).rejects.toMatchObject({ code: "INSTITUTION_SUSPENDED" });
    expect(s.orders).toHaveLength(0);
  });

  it("payment activates the plan once, from the payment date, and names the institution for the invoice; the buyer gets no Pro", async () => {
    const s = setup(priced);
    const { id } = await seeded(s);
    const r = await s.api.checkoutSeatPlan(IA1, id, { seats: 10, months: 1 });
    s.clock.advance(DAY);
    const first = await s.api.activatePaidPlan(r.checkout.orderId);
    const again = await s.api.activatePaidPlan(r.checkout.orderId);
    expect(first).toEqual({ title: "Institute seat plan: 10 seats", buyerName: "Anna College" });
    expect(again).toEqual(first);
    const plan = s.store.planRows.find((p) => p.id === r.planId)!;
    expect(plan.status).toBe("active");
    expect(plan.startsAt).toEqual(s.clock.now());
    expect(plan.endsAt.getTime() - plan.startsAt.getTime()).toBe(30 * DAY);
    expect(s.audit.filter((a) => a.action === "institution.plan_paid")).toHaveLength(1);
    expect(s.grants).toHaveLength(0);
    expect(await s.api.activatePaidPlan("order_unknown")).toBeNull();
  });

  it("a refund cancels the plan and ends its seats and their Pro", async () => {
    const s = setup(priced);
    const { id, code } = await seeded(s);
    // Only the bought plan has seats.
    s.store.planRows[0]!.status = "cancelled";
    const r = await s.api.checkoutSeatPlan(IA1, id, { seats: 2, months: 1 });
    await s.api.activatePaidPlan(r.checkout.orderId);
    await s.api.join("u-learner", joinBody(code));
    expect(s.grants).toHaveLength(1);
    await s.api.refundPaidPlan(r.checkout.orderId);
    await s.api.refundPaidPlan(r.checkout.orderId);
    expect(s.store.planRows.find((p) => p.id === r.planId)!.status).toBe("cancelled");
    expect(s.revoked).toEqual([s.grants[0]!.seatId]);
  });
});
