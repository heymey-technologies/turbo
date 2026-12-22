import { randomInt } from "node:crypto";
import { DomainError, type Actor, type Clock, type SettingsPort } from "../../../shared/index.js";
import { currentNotice, NOTICE_VERSION } from "../domain/notice.js";

/** The acting staff member's id; a system actor never reaches these writes. */
function actorId(a: Actor): string {
  if (!a.userId) throw new DomainError("FORBIDDEN");
  return a.userId;
}

const DAY_MS = 86_400_000;
const IST_MS = 330 * 60_000;

export type InstitutionType = "school" | "college" | "coaching";
export type InstitutionStatus = "active" | "suspended";

export interface InstitutionRow {
  id: string;
  name: string;
  type: InstitutionType;
  contactName: string;
  contactEmail: string;
  contactPhone: string | null;
  status: InstitutionStatus;
}
export interface BatchRow {
  id: string;
  institutionId: string;
  name: string;
  examCode: string;
  examDate: string | null;
  archivedAt: Date | null;
}
export interface InviteRow {
  id: string;
  batchId: string;
  code: string;
  expiresAt: Date | null;
  revokedAt: Date | null;
}
export interface PlanRow {
  id: string;
  institutionId: string;
  seats: number;
  startsAt: Date;
  endsAt: Date;
  pricePaise: number;
  status: "pending" | "active" | "cancelled";
  paidVia: string;
  paymentRef: string | null;
}
export interface SeatRow {
  id: string;
  institutionId: string;
  batchId: string;
  planId: string;
  userId: string;
  status: "active" | "left" | "removed";
  consentAt: Date;
  consentVersion: string;
  joinedAt: Date;
}
export type SeatEnd = "left" | "removed" | "plan_cancelled" | "plan_ended" | "account_deleted";

/** Persistence port. The Prisma adapter makes `claimSeat` atomic; the fake in tests mimics it. */
export interface InstitutionsStore {
  createInstitution(i: Omit<InstitutionRow, "id" | "status"> & { createdBy: string; at: Date }): Promise<InstitutionRow>;
  institution(id: string): Promise<InstitutionRow | null>;
  institutions(ids: string[] | null): Promise<InstitutionRow[]>;
  updateInstitution(id: string, patch: Partial<Omit<InstitutionRow, "id">>): Promise<InstitutionRow>;

  adminInstitutionIds(userId: string): Promise<string[]>;
  isAdminOf(userId: string, institutionId: string): Promise<boolean>;
  admins(institutionId: string): Promise<{ userId: string; grantedAt: Date }[]>;
  addAdmin(institutionId: string, userId: string, by: string, at: Date): Promise<boolean>;
  removeAdmin(institutionId: string, userId: string, at: Date): Promise<boolean>;

  createBatch(b: { institutionId: string; name: string; examCode: string; examDate: string | null; createdBy: string; at: Date }): Promise<BatchRow>;
  batch(id: string): Promise<BatchRow | null>;
  batches(institutionId: string): Promise<BatchRow[]>;
  updateBatch(id: string, patch: { name?: string; examDate?: string | null; archivedAt?: Date | null }): Promise<BatchRow>;

  /** Revokes the batch's live code (if any) and stores a new one. False if the code is already taken. */
  rotateInvite(i: { batchId: string; code: string; expiresAt: Date | null; by: string; at: Date }): Promise<boolean>;
  revokeInvites(batchId: string, at: Date): Promise<void>;
  liveInvites(batchIds: string[]): Promise<InviteRow[]>;
  inviteByCode(code: string): Promise<InviteRow | null>;

  createPlan(p: Omit<PlanRow, "id" | "status"> & { status?: "pending" | "active"; createdBy: string; at: Date }): Promise<PlanRow>;
  /** The plan bought with this Razorpay order (paymentRef), if any. */
  planByPaymentRef(ref: string): Promise<PlanRow | null>;
  /** pending -> active with its final dates. False if it was not pending (a repeat). */
  activatePlan(id: string, startsAt: Date, endsAt: Date): Promise<boolean>;
  plan(id: string): Promise<PlanRow | null>;
  plans(institutionId: string): Promise<PlanRow[]>;
  cancelPlan(id: string, at: Date): Promise<boolean>;

  seatsUsed(planIds: string[]): Promise<Map<string, number>>;
  learnersIn(batchIds: string[]): Promise<Map<string, number>>;
  /** Atomically picks an active plan of the institution with a free seat (earliest ending first) and creates the seat. */
  claimSeat(s: { userId: string; institutionId: string; batchId: string; consentVersion: string; at: Date }): Promise<{ seat: SeatRow; plan: PlanRow } | "no_seats" | "already">;
  seat(id: string): Promise<SeatRow | null>;
  activeSeatOf(userId: string): Promise<SeatRow | null>;
  activeSeatsOfBatch(batchId: string): Promise<SeatRow[]>;
  activeSeatsOfPlan(planId: string): Promise<SeatRow[]>;
  /** Active -> ended. False if it was not active (a repeat). */
  endSeat(id: string, status: "left" | "removed", reason: SeatEnd, by: string | null, at: Date): Promise<boolean>;
  /** Active seats whose plan has ended or was cancelled. */
  overdueSeats(now: Date, limit: number): Promise<{ seat: SeatRow; reason: "plan_cancelled" | "plan_ended" }[]>;
}

export interface WeeklyProgress {
  studySeconds: number;
  lampsLit: number;
  mocksTaken: number;
  mockPercentSum: number;
}

export interface InstitutionsDeps {
  store: InstitutionsStore;
  billing: {
    grantSeat(g: { userId: string; seatId: string; endsAt: Date }): Promise<void>;
    revokeSeat(seatId: string): Promise<void>;
    /** Razorpay order for a seat plan (billing's createSeatOrder). Absent: online purchase is off. */
    createSeatOrder?(a: { userId: string; email: string | null; institutionId: string; amountPaise: number; description: string }): Promise<SeatCheckout>;
  };
  people: {
    account(userId: string): Promise<{ isGuest: boolean } | null>;
    /** Display names only. Never email or anything else. */
    displayNames(userIds: string[]): Promise<Map<string, string>>;
    emails(userIds: string[]): Promise<Map<string, string | null>>;
    /** The user with this email, created if they never signed in. */
    userIdByEmail(email: string): Promise<string | null>;
  };
  roles: { grantInstitutionAdmin(actor: Actor, userId: string): Promise<void>; revokeInstitutionAdmin(actor: Actor, userId: string): Promise<void> };
  tracks: { exists(examCode: string): Promise<boolean> };
  progress: { weekly(userIds: string[], from: Date, to: Date): Promise<Map<string, WeeklyProgress>> };
  audit: { record(e: { actor: Actor; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
  settings: SettingsPort;
  clock: Clock;
  randomCode: () => string;
}

/** Who is calling a Desk route: the actor for the audit log plus the roles from the verified session. */
export interface Caller extends Actor {
  userId: string;
  roles: readonly string[];
}

const CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
export const generateBatchCode = (): string => Array.from({ length: 8 }, () => CODE_ALPHABET[randomInt(CODE_ALPHABET.length)]).join("");

const isoDate = (d: Date) => d.toISOString().slice(0, 10);

// ---------------------------------------------------------------------------------------------------- access

type Level = "read" | "write";

/**
 * The one authorisation gate for every Desk route. ADMIN may act on any institution. INSTITUTION_ADMIN may act only on an
 * institution they are a member of (checked in the database, not from the token), and only read when it is suspended.
 * Anyone else, and an institution admin of another institution, gets the same "not found" as a missing institution.
 */
async function authorise(d: InstitutionsDeps, caller: Caller, institutionId: string, level: Level): Promise<{ institution: InstitutionRow; actor: Actor }> {
  const isAdmin = caller.roles.includes("ADMIN");
  const isInst = caller.roles.includes("INSTITUTION_ADMIN");
  if (!isAdmin && !isInst) throw new DomainError("FORBIDDEN");
  const institution = await d.store.institution(institutionId);
  if (!institution) throw new DomainError("INSTITUTION_NOT_FOUND");
  if (!isAdmin && !(await d.store.isAdminOf(caller.userId, institutionId))) throw new DomainError("INSTITUTION_NOT_FOUND");
  if (!isAdmin && level === "write" && institution.status === "suspended") throw new DomainError("INSTITUTION_SUSPENDED");
  return { institution, actor: { userId: caller.userId, role: isAdmin ? "ADMIN" : "INSTITUTION_ADMIN", ip: caller.ip, requestId: caller.requestId } };
}

function requireAdmin(caller: Caller): Actor {
  if (!caller.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
  return { userId: caller.userId, role: "ADMIN", ip: caller.ip, requestId: caller.requestId };
}

async function inInstitution<T extends { institutionId: string }>(row: T | null, institutionId: string): Promise<T> {
  if (!row || row.institutionId !== institutionId) throw new DomainError("INSTITUTION_NOT_FOUND");
  return row;
}

// ---------------------------------------------------------------------------------------------------- Desk views

async function summaries(d: InstitutionsDeps, rows: InstitutionRow[]) {
  const now = d.clock.now();
  return Promise.all(
    rows.map(async (i) => {
      const [batches, plans] = await Promise.all([d.store.batches(i.id), d.store.plans(i.id)]);
      const live = plans.filter((p) => p.status === "active" && p.startsAt <= now && p.endsAt > now);
      const used = await d.store.seatsUsed(live.map((p) => p.id));
      return {
        id: i.id,
        name: i.name,
        type: i.type,
        status: i.status,
        contactName: i.contactName,
        contactEmail: i.contactEmail,
        batches: batches.filter((b) => !b.archivedAt).length,
        seatsTotal: live.reduce((n, p) => n + p.seats, 0),
        seatsUsed: [...used.values()].reduce((n, x) => n + x, 0),
      };
    }),
  );
}

export async function listInstitutions(d: InstitutionsDeps, caller: Caller) {
  if (caller.roles.includes("ADMIN")) return { items: await summaries(d, await d.store.institutions(null)) };
  if (!caller.roles.includes("INSTITUTION_ADMIN")) throw new DomainError("FORBIDDEN");
  const ids = await d.store.adminInstitutionIds(caller.userId);
  return { items: await summaries(d, ids.length ? await d.store.institutions(ids) : []) };
}

const batchView = (b: BatchRow, invite: InviteRow | undefined, learners: number) => ({
  id: b.id,
  name: b.name,
  examCode: b.examCode,
  examDate: b.examDate,
  archived: !!b.archivedAt,
  inviteCode: invite?.code ?? null,
  inviteExpiresAt: invite?.expiresAt?.toISOString() ?? null,
  learners,
});

async function oneBatchView(d: InstitutionsDeps, b: BatchRow) {
  const [inv, counts] = await Promise.all([d.store.liveInvites([b.id]), d.store.learnersIn([b.id])]);
  const now = d.clock.now();
  const live = inv.find((i) => !i.revokedAt && (!i.expiresAt || i.expiresAt > now));
  return batchView(b, live, counts.get(b.id) ?? 0);
}

async function detail(d: InstitutionsDeps, institution: InstitutionRow) {
  const now = d.clock.now();
  const [batches, plans, admins] = await Promise.all([d.store.batches(institution.id), d.store.plans(institution.id), d.store.admins(institution.id)]);
  const [invites, learners, used, emails, [summary]] = await Promise.all([
    d.store.liveInvites(batches.map((b) => b.id)),
    d.store.learnersIn(batches.map((b) => b.id)),
    d.store.seatsUsed(plans.map((p) => p.id)),
    d.people.emails(admins.map((a) => a.userId)),
    summaries(d, [institution]),
  ]);
  return {
    institution: { ...(summary as NonNullable<typeof summary>), contactPhone: institution.contactPhone },
    batches: batches.map((b) => batchView(b, invites.find((i) => i.batchId === b.id && (!i.expiresAt || i.expiresAt > now)), learners.get(b.id) ?? 0)),
    seatPlans: plans.map((p) => planView(p, used.get(p.id) ?? 0)),
    admins: admins.map((a) => ({ userId: a.userId, email: emails.get(a.userId) ?? null, grantedAt: a.grantedAt.toISOString() })),
  };
}

const planView = (p: PlanRow, used: number) => ({
  id: p.id,
  seats: p.seats,
  seatsUsed: used,
  startsAt: p.startsAt.toISOString(),
  endsAt: p.endsAt.toISOString(),
  pricePaise: p.pricePaise,
  status: p.status,
  paidVia: p.paidVia,
  paymentRef: p.paymentRef,
});

export async function getInstitution(d: InstitutionsDeps, caller: Caller, id: string) {
  const { institution } = await authorise(d, caller, id, "read");
  return detail(d, institution);
}

export async function createInstitution(
  d: InstitutionsDeps,
  caller: Caller,
  input: { name: string; type: InstitutionType; contactName: string; contactEmail: string; contactPhone?: string | null | undefined },
) {
  const actor = requireAdmin(caller);
  const row = await d.store.createInstitution({ ...input, contactPhone: input.contactPhone ?? null, createdBy: actorId(actor), at: d.clock.now() });
  await d.audit.record({ actor, action: "institution.create", target: `institution:${row.id}`, after: { name: row.name, type: row.type } });
  return detail(d, row);
}

export async function updateInstitution(
  d: InstitutionsDeps,
  caller: Caller,
  id: string,
  patch: { name?: string | undefined; contactName?: string | undefined; contactEmail?: string | undefined; contactPhone?: string | null | undefined; status?: InstitutionStatus | undefined },
) {
  const actor = requireAdmin(caller);
  const before = await d.store.institution(id);
  if (!before) throw new DomainError("INSTITUTION_NOT_FOUND");
  const clean = Object.fromEntries(Object.entries(patch).filter(([, v]) => v !== undefined)) as Partial<InstitutionRow>;
  const after = await d.store.updateInstitution(id, clean);
  await d.audit.record({
    actor,
    action: clean.status && clean.status !== before.status ? `institution.${clean.status === "suspended" ? "suspend" : "reactivate"}` : "institution.update",
    target: `institution:${id}`,
    before: Object.fromEntries(Object.keys(clean).map((k) => [k, before[k as keyof InstitutionRow]])),
    after: clean,
  });
  return detail(d, after);
}

// ---------------------------------------------------------------------------------------------------- batches and codes

async function newInvite(d: InstitutionsDeps, batchId: string, by: string, days: number | undefined) {
  const now = d.clock.now();
  const ttl = days ?? (await d.settings.int("institutions.invite_expiry_days", 30));
  const expiresAt = new Date(now.getTime() + ttl * DAY_MS);
  for (let i = 0; i < 5; i++) {
    if (await d.store.rotateInvite({ batchId, code: d.randomCode(), expiresAt, by, at: now })) return;
  }
  throw new DomainError("INTERNAL_ERROR", { reason: "could not make a unique invite code" });
}

export async function createBatch(d: InstitutionsDeps, caller: Caller, institutionId: string, input: { name: string; examCode: string; examDate?: string | null | undefined }) {
  const { actor } = await authorise(d, caller, institutionId, "write");
  if (!(await d.tracks.exists(input.examCode))) throw new DomainError("EXAM_NOT_FOUND");
  const batch = await d.store.createBatch({ institutionId, name: input.name, examCode: input.examCode, examDate: input.examDate ?? null, createdBy: actorId(actor), at: d.clock.now() });
  await newInvite(d, batch.id, actorId(actor), undefined);
  await d.audit.record({ actor, action: "institution.batch_create", target: `batch:${batch.id}`, after: { institutionId, name: batch.name, examCode: batch.examCode } });
  return oneBatchView(d, batch);
}

export async function updateBatch(d: InstitutionsDeps, caller: Caller, institutionId: string, batchId: string, patch: { name?: string | undefined; examDate?: string | null | undefined; archived?: boolean | undefined }) {
  const { actor } = await authorise(d, caller, institutionId, "write");
  const before = await inInstitution(await d.store.batch(batchId), institutionId);
  const now = d.clock.now();
  const data: { name?: string; examDate?: string | null; archivedAt?: Date | null } = {};
  if (patch.name !== undefined) data.name = patch.name;
  if (patch.examDate !== undefined) data.examDate = patch.examDate;
  if (patch.archived !== undefined) data.archivedAt = patch.archived ? (before.archivedAt ?? now) : null;
  const after = await d.store.updateBatch(batchId, data);
  if (patch.archived === true) await d.store.revokeInvites(batchId, now);
  if (patch.archived === false && before.archivedAt) await newInvite(d, batchId, actorId(actor), undefined);
  await d.audit.record({ actor, action: "institution.batch_update", target: `batch:${batchId}`, before: { name: before.name, examDate: before.examDate, archived: !!before.archivedAt }, after: patch });
  return oneBatchView(d, after);
}

export async function rotateInvite(d: InstitutionsDeps, caller: Caller, institutionId: string, batchId: string, expiresInDays?: number) {
  const { actor } = await authorise(d, caller, institutionId, "write");
  const batch = await inInstitution(await d.store.batch(batchId), institutionId);
  if (batch.archivedAt) throw new DomainError("VALIDATION_FAILED", { reason: "batch is archived" });
  await newInvite(d, batchId, actorId(actor), expiresInDays);
  // The code itself is a secret: the audit trail records that it changed, never the value.
  await d.audit.record({ actor, action: "institution.invite_rotate", target: `batch:${batchId}` });
  return oneBatchView(d, batch);
}

// ---------------------------------------------------------------------------------------------------- seat plans

export async function createSeatPlan(d: InstitutionsDeps, caller: Caller, institutionId: string, input: { seats: number; startsAt: string; endsAt: string; pricePaise?: number | undefined; invoiceRef: string }) {
  const actor = requireAdmin(caller);
  const institution = await d.store.institution(institutionId);
  if (!institution) throw new DomainError("INSTITUTION_NOT_FOUND");
  const now = d.clock.now();
  const startsAt = new Date(input.startsAt);
  const endsAt = new Date(input.endsAt);
  const max = await d.settings.int("institutions.max_seats_per_plan", 10_000);
  if (!(endsAt > startsAt) || !(endsAt > now) || input.seats < 1 || input.seats > max) throw new DomainError("SEAT_PLAN_INVALID");
  let price = input.pricePaise;
  if (price === undefined) {
    const each = await d.settings.int("institutions.seat_price_paise", 0);
    // No default price is set: the price must be typed in, never guessed.
    if (each <= 0) throw new DomainError("SEAT_PLAN_INVALID", { reason: "price is required" });
    price = each * input.seats;
  }
  const plan = await d.store.createPlan({ institutionId, seats: input.seats, startsAt, endsAt, pricePaise: price, paidVia: "invoice", paymentRef: input.invoiceRef, createdBy: actorId(actor), at: now });
  await d.audit.record({ actor, action: "institution.plan_create", target: `plan:${plan.id}`, after: { institutionId, seats: plan.seats, startsAt, endsAt, pricePaise: plan.pricePaise, invoiceRef: input.invoiceRef } });
  return planView(plan, 0);
}

async function endSeatAndRevoke(d: InstitutionsDeps, seat: SeatRow, status: "left" | "removed", reason: SeatEnd, by: string | null): Promise<boolean> {
  const ended = await d.store.endSeat(seat.id, status, reason, by, d.clock.now());
  // Revoke even on a repeat: it is idempotent and repairs a crash between the two steps.
  await d.billing.revokeSeat(seat.id);
  return ended;
}

export async function cancelSeatPlan(d: InstitutionsDeps, caller: Caller, institutionId: string, planId: string) {
  const actor = requireAdmin(caller);
  const plan = await inInstitution(await d.store.plan(planId), institutionId);
  const seats = await d.store.activeSeatsOfPlan(planId);
  // Cancel first so no new learner is placed on it while the seats below are removed.
  await d.store.cancelPlan(planId, d.clock.now());
  for (const s of seats) await endSeatAndRevoke(d, s, "removed", "plan_cancelled", actor.userId);
  await d.audit.record({ actor, action: "institution.plan_cancel", target: `plan:${plan.id}`, after: { institutionId, seatsRemoved: seats.length } });
  return { ok: true as const };
}

export interface SeatCheckout {
  orderId: string;
  productId: string;
  amountPaise: number;
  currency: "INR";
  keyId: string;
  name: string;
  description: string;
  prefillEmail: string | null;
}

/** Most a single seat-plan checkout may charge, in paise, unless Desk sets `institutions.max_checkout_paise`. */
const MAX_CHECKOUT_PAISE = 50_000_000;

/**
 * An institution admin (or ADMIN) buys seats online. The amount is seats x months x `institutions.seat_price_paise` on
 * the server, never from the client. The plan waits as `pending` (no seats) until billing sees the payment; then
 * `activatePaidPlan` starts it from the payment date. The buyer gets no Pro: the seats are the institution's.
 */
export async function checkoutSeatPlan(d: InstitutionsDeps, caller: Caller, institutionId: string, input: { seats: number; months: number }) {
  const { institution, actor } = await authorise(d, caller, institutionId, "write");
  if (!d.billing.createSeatOrder) throw new DomainError("PAYMENTS_NOT_SET_UP");
  const [each, maxSeats, maxPaise] = await Promise.all([
    d.settings.int("institutions.seat_price_paise", 0),
    d.settings.int("institutions.max_seats_per_plan", 10_000),
    d.settings.int("institutions.max_checkout_paise", MAX_CHECKOUT_PAISE),
  ]);
  // No price set: online purchase stays off. The price is the founder's, never guessed.
  if (each <= 0) throw new DomainError("PAYMENTS_NOT_SET_UP", { reason: "seat price not set" });
  const { seats, months } = input;
  if (!Number.isInteger(seats) || seats < 1 || seats > maxSeats || !Number.isInteger(months) || months < 1 || months > 12) throw new DomainError("SEAT_PLAN_INVALID");
  const amountPaise = each * seats * months;
  if (!Number.isSafeInteger(amountPaise) || amountPaise > maxPaise) throw new DomainError("SEAT_PLAN_INVALID", { reason: "amount over the online limit" });
  const email = (await d.people.emails([caller.userId])).get(caller.userId) ?? null;
  const checkout = await d.billing.createSeatOrder({
    userId: caller.userId,
    email,
    institutionId,
    amountPaise,
    description: `${seats} seats for ${months} month${months === 1 ? "" : "s"}, ${institution.name}`.slice(0, 120),
  });
  const now = d.clock.now();
  const plan = await d.store.createPlan({
    institutionId,
    seats,
    startsAt: now,
    endsAt: new Date(now.getTime() + months * 30 * DAY_MS),
    pricePaise: amountPaise,
    paidVia: "razorpay",
    paymentRef: checkout.orderId,
    status: "pending",
    createdBy: caller.userId,
    at: now,
  });
  await d.audit.record({ actor, action: "institution.plan_checkout", target: `plan:${plan.id}`, after: { institutionId, seats, months, amountPaise, orderId: checkout.orderId } });
  return { planId: plan.id, checkout };
}

/**
 * Billing saw the seat-plan order paid: the plan starts now, for the length that was bought. Idempotent: a repeat finds
 * the plan already active and answers the same, so the invoice repair path still has the institution's name.
 */
export async function activatePaidPlan(d: InstitutionsDeps, orderId: string): Promise<{ title: string; buyerName: string } | null> {
  const plan = await d.store.planByPaymentRef(orderId);
  if (!plan || plan.paidVia !== "razorpay") return null;
  const institution = await d.store.institution(plan.institutionId);
  if (!institution) return null;
  if (plan.status === "pending") {
    const now = d.clock.now();
    const length = plan.endsAt.getTime() - plan.startsAt.getTime();
    if (await d.store.activatePlan(plan.id, now, new Date(now.getTime() + length))) {
      await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "institution.plan_paid", target: `plan:${plan.id}`, after: { institutionId: plan.institutionId, seats: plan.seats, orderId } });
    }
  }
  return { title: `Institute seat plan: ${plan.seats} seats`, buyerName: institution.name };
}

/** The seat-plan payment was refunded: the plan is cancelled and its seats (and their Pro) end. Idempotent. */
export async function refundPaidPlan(d: InstitutionsDeps, orderId: string): Promise<void> {
  const plan = await d.store.planByPaymentRef(orderId);
  if (!plan || plan.paidVia !== "razorpay") return;
  const seats = await d.store.activeSeatsOfPlan(plan.id);
  await d.store.cancelPlan(plan.id, d.clock.now());
  for (const s of seats) await endSeatAndRevoke(d, s, "removed", "plan_cancelled", null);
  await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "institution.plan_refunded", target: `plan:${plan.id}`, after: { seatsRemoved: seats.length } });
}

// ---------------------------------------------------------------------------------------------------- admins

export async function addInstitutionAdmin(d: InstitutionsDeps, caller: Caller, institutionId: string, email: string) {
  const actor = requireAdmin(caller);
  if (!(await d.store.institution(institutionId))) throw new DomainError("INSTITUTION_NOT_FOUND");
  const userId = await d.people.userIdByEmail(email.trim().toLowerCase());
  if (!userId) throw new DomainError("VALIDATION_FAILED", { reason: "no account for that email" });
  const added = await d.store.addAdmin(institutionId, userId, actorId(actor), d.clock.now());
  // The role only opens Desk. What the person may see is decided by the membership row above.
  await d.roles.grantInstitutionAdmin(actor, userId);
  if (added) await d.audit.record({ actor, action: "institution.admin_add", target: `institution:${institutionId}`, after: { userId } });
  return { ok: true as const };
}

export async function removeInstitutionAdmin(d: InstitutionsDeps, caller: Caller, institutionId: string, userId: string) {
  const actor = requireAdmin(caller);
  if (!(await d.store.institution(institutionId))) throw new DomainError("INSTITUTION_NOT_FOUND");
  const removed = await d.store.removeAdmin(institutionId, userId, d.clock.now());
  if ((await d.store.adminInstitutionIds(userId)).length === 0) await d.roles.revokeInstitutionAdmin(actor, userId);
  if (removed) await d.audit.record({ actor, action: "institution.admin_remove", target: `institution:${institutionId}`, after: { userId } });
  return { ok: true as const };
}

export async function removeSeat(d: InstitutionsDeps, caller: Caller, institutionId: string, seatId: string) {
  const { actor } = await authorise(d, caller, institutionId, "write");
  const seat = await inInstitution(await d.store.seat(seatId), institutionId);
  if (await endSeatAndRevoke(d, seat, "removed", "removed", actor.userId)) {
    await d.audit.record({ actor, action: "institution.seat_remove", target: `seat:${seat.id}`, after: { institutionId, batchId: seat.batchId } });
  }
  return { ok: true as const };
}

// ---------------------------------------------------------------------------------------------------- progress (consented only)

/** Monday 00:00 IST to the next Monday, as instants. */
export function istWeek(now: Date): { from: Date; to: Date } {
  const ist = new Date(now.getTime() + IST_MS);
  const dow = (ist.getUTCDay() + 6) % 7; // Monday = 0
  const startIst = Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate() - dow);
  return { from: new Date(startIst - IST_MS), to: new Date(startIst - IST_MS + 7 * DAY_MS) };
}

async function progressOf(d: InstitutionsDeps, institutionId: string, batchId: string) {
  const batch = await inInstitution(await d.store.batch(batchId), institutionId);
  const seats = await d.store.activeSeatsOfBatch(batchId); // active seat = the learner consented and has not left
  const ids = seats.map((s) => s.userId);
  const { from, to } = istWeek(d.clock.now());
  const [names, prog] = ids.length ? await Promise.all([d.people.displayNames(ids), d.progress.weekly(ids, from, to)]) : [new Map<string, string>(), new Map<string, WeeklyProgress>()];
  const rows = seats
    .map((s) => {
      const p = prog.get(s.userId) ?? { studySeconds: 0, lampsLit: 0, mocksTaken: 0, mockPercentSum: 0 };
      return {
        seatId: s.id,
        displayName: names.get(s.userId) ?? "Learner",
        studyMinutesWeek: Math.floor(p.studySeconds / 60),
        lampsLit: p.lampsLit,
        mocksTaken: p.mocksTaken,
        mockAveragePercent: p.mocksTaken ? Math.round((p.mockPercentSum / p.mocksTaken) * 10) / 10 : null,
        joinedAt: s.joinedAt.toISOString(),
      };
    })
    .sort((a, b) => a.displayName.localeCompare(b.displayName) || a.seatId.localeCompare(b.seatId));
  const mocks = rows.reduce((n, r) => n + r.mocksTaken, 0);
  const pctSum = [...prog.values()].reduce((n, p) => n + p.mockPercentSum, 0);
  return {
    batchId,
    batchName: batch.name,
    weekFrom: from.toISOString(),
    weekTo: to.toISOString(),
    learners: rows.length,
    activeLearners: rows.filter((r) => r.studyMinutesWeek > 0).length,
    studyHoursWeek: Math.round((rows.reduce((n, r) => n + r.studyMinutesWeek, 0) / 60) * 10) / 10,
    lampsLit: rows.reduce((n, r) => n + r.lampsLit, 0),
    mockAveragePercent: mocks ? Math.round((pctSum / mocks) * 10) / 10 : null,
    rows,
  };
}

export async function batchProgress(d: InstitutionsDeps, caller: Caller, institutionId: string, batchId: string) {
  const { actor } = await authorise(d, caller, institutionId, "read");
  const out = await progressOf(d, institutionId, batchId);
  await d.audit.record({ actor, action: "institution.progress_view", target: `batch:${batchId}`, after: { learners: out.learners } });
  return out;
}

/** Spreadsheet programs run text that starts with these as a formula. */
const csvCell = (v: string | number | null): string => {
  let s = v === null ? "" : String(v);
  if (/^[=+\-@\t\r]/.test(s)) s = `'${s}`;
  return /[",\n\r]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
};

export async function exportBatchProgress(d: InstitutionsDeps, caller: Caller, institutionId: string, batchId: string) {
  const { actor } = await authorise(d, caller, institutionId, "read");
  const p = await progressOf(d, institutionId, batchId);
  const lines = [
    ["Display name", "Study minutes this week", "Lamps lit", "Mocks taken", "Mock average percent"].join(","),
    ...p.rows.map((r) => [r.displayName, r.studyMinutesWeek, r.lampsLit, r.mocksTaken, r.mockAveragePercent].map(csvCell).join(",")),
  ];
  await d.audit.record({ actor, action: "institution.progress_export", target: `batch:${batchId}`, after: { learners: p.learners } });
  const slug = p.batchName.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "").slice(0, 40) || "batch";
  return { filename: `${slug}-${isoDate(d.clock.now())}.csv`, csv: lines.join("\n") + "\n" };
}

// ---------------------------------------------------------------------------------------------------- learner

const learnerActor = (userId: string): Actor => ({ userId, role: "USER" });

async function liveInvite(d: InstitutionsDeps, code: string) {
  const inv = await d.store.inviteByCode(code);
  const now = d.clock.now();
  if (!inv || inv.revokedAt || (inv.expiresAt && inv.expiresAt <= now)) throw new DomainError("INSTITUTE_CODE_INVALID");
  const batch = await d.store.batch(inv.batchId);
  if (!batch || batch.archivedAt) throw new DomainError("INSTITUTE_CODE_INVALID");
  const institution = await d.store.institution(batch.institutionId);
  if (!institution) throw new DomainError("INSTITUTE_CODE_INVALID");
  return { batch, institution };
}

async function requireAccount(d: InstitutionsDeps, userId: string) {
  const acc = await d.people.account(userId);
  if (!acc) throw new DomainError("UNAUTHENTICATED");
  if (acc.isGuest) throw new DomainError("GUEST_NOT_ALLOWED");
}

export async function previewCode(d: InstitutionsDeps, userId: string, code: string) {
  await requireAccount(d, userId);
  const { batch, institution } = await liveInvite(d, code);
  return { institutionName: institution.name, institutionType: institution.type, batchName: batch.name, examCode: batch.examCode, notice: currentNotice() };
}

async function myView(d: InstitutionsDeps, seat: SeatRow) {
  const [batch, institution, plan] = await Promise.all([d.store.batch(seat.batchId), d.store.institution(seat.institutionId), d.store.plan(seat.planId)]);
  if (!batch || !institution || !plan) return null;
  return {
    institutionName: institution.name,
    institutionType: institution.type,
    batchName: batch.name,
    examCode: batch.examCode,
    joinedAt: seat.joinedAt.toISOString(),
    consentAt: seat.consentAt.toISOString(),
    seatEndsAt: plan.endsAt.toISOString(),
    notice: currentNotice(),
  };
}

export async function myInstitute(d: InstitutionsDeps, userId: string) {
  const seat = await d.store.activeSeatOf(userId);
  return { institute: seat ? await myView(d, seat) : null };
}

export async function join(d: InstitutionsDeps, userId: string, input: { code: string; consent: boolean; noticeVersion: string }) {
  await requireAccount(d, userId);
  // Consent comes first and is never assumed: no flag, no join, nothing is read or stored.
  if (input.consent !== true) throw new DomainError("INSTITUTE_CONSENT_REQUIRED");
  if (input.noticeVersion !== NOTICE_VERSION) throw new DomainError("INSTITUTE_NOTICE_CHANGED");
  const { batch, institution } = await liveInvite(d, input.code);
  const existing = await d.store.activeSeatOf(userId);
  if (existing) {
    if (existing.batchId === batch.id) return myInstitute(d, userId); // a repeat of the same join
    throw new DomainError("INSTITUTE_ALREADY_JOINED");
  }
  if (institution.status !== "active") throw new DomainError("INSTITUTION_SUSPENDED");
  const now = d.clock.now();
  const claimed = await d.store.claimSeat({ userId, institutionId: institution.id, batchId: batch.id, consentVersion: NOTICE_VERSION, at: now });
  if (claimed === "no_seats") throw new DomainError("INSTITUTE_NO_SEATS");
  if (claimed === "already") throw new DomainError("INSTITUTE_ALREADY_JOINED");
  try {
    await d.billing.grantSeat({ userId, seatId: claimed.seat.id, endsAt: claimed.plan.endsAt });
  } catch (e) {
    // No Pro was granted, so do not keep a seat (and sharing) the learner cannot benefit from.
    await d.store.endSeat(claimed.seat.id, "removed", "removed", null, now);
    throw e;
  }
  await d.audit.record({ actor: learnerActor(userId), action: "institute.join", target: `seat:${claimed.seat.id}`, after: { institutionId: institution.id, batchId: batch.id, noticeVersion: NOTICE_VERSION } });
  return { institute: await myView(d, claimed.seat) };
}

export async function leave(d: InstitutionsDeps, userId: string) {
  const seat = await d.store.activeSeatOf(userId);
  if (!seat) return { left: false };
  await endSeatAndRevoke(d, seat, "left", "left", null);
  await d.audit.record({ actor: learnerActor(userId), action: "institute.leave", target: `seat:${seat.id}` });
  return { left: true };
}

/** Account deletion: sharing and the seat's Pro end with the account. */
export async function eraseLearner(d: InstitutionsDeps, userId: string): Promise<void> {
  const seat = await d.store.activeSeatOf(userId);
  if (seat) await endSeatAndRevoke(d, seat, "removed", "account_deleted", null);
}

/** Job: end seats whose plan ended or was cancelled, and revoke their Pro. Idempotent; run on a schedule. */
export async function sweep(d: InstitutionsDeps, opts: { limit: number }) {
  const due = await d.store.overdueSeats(d.clock.now(), opts.limit);
  let ended = 0;
  for (const { seat, reason } of due) {
    if (await endSeatAndRevoke(d, seat, "removed", reason, null)) ended++;
  }
  return { ended, more: due.length === opts.limit };
}
