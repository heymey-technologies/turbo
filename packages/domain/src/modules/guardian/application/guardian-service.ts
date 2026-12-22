import type { GuardianChildSummary, z } from "@heymey/contracts";
import { istDayKey, type Clock } from "../../../shared/clock.js";
import { DomainError } from "../../../shared/errors.js";
import type { Actor, RateLimiter } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import { isDisposableEmail, normalizeEmail } from "../../auth/index.js";
import type { UsersApi } from "../../users/index.js";
import { eighteenthBirthday, isAdultOn, isMinorOn, thirteenthBirthday } from "../../users/index.js";
import { GUARDIAN_NOTICE } from "../domain/notice.js";
import { DAY_MS, GUARDIAN_POLICY, composeGuardianEmail, formatApprovalCode, parseApprovalCode } from "../domain/rules.js";

export interface RequestRow {
  id: string;
  ref: string;
  secretHash: string;
  pairingHash: string;
  guardianEmailHash: string;
  dateOfBirth: string; // YYYY-MM-DD
  attempts: number;
  lockedAt: Date | null;
  status: "pending" | "approved";
  approvedGuardianId: string | null;
  approvedAt: Date | null;
  consentVersion: string | null;
  expiresAt: Date;
  createdAt: Date;
}

export interface LinkRow {
  id: string;
  guardianId: string;
  childId: string;
  status: "approved" | "revoked";
  consentVersion: string;
  consentedAt: Date;
  pausedAt: Date | null;
  revokedAt: Date | null;
  revokedBy: string | null;
}

export interface GuardianStore {
  /** null = the public ref is taken (try another). */
  createRequest(
    r: Pick<RequestRow, "ref" | "secretHash" | "pairingHash" | "guardianEmailHash" | "dateOfBirth" | "expiresAt" | "createdAt">,
  ): Promise<RequestRow | null>;
  findById(id: string): Promise<RequestRow | null>;
  findByRef(ref: string): Promise<RequestRow | null>;
  /** Atomically counts one try. null = locked or already approved. */
  reserveAttempt(id: string, max: number): Promise<number | null>;
  lock(id: string, at: Date): Promise<void>;
  /** pending -> approved, only if pending and not expired. */
  markApproved(id: string, guardianId: string, consentVersion: string, at: Date, now: Date): Promise<boolean>;
  /** Deletes the request and returns it, only if it was approved (single use). */
  takeApproved(id: string): Promise<RequestRow | null>;
  deleteRequest(id: string): Promise<void>;
  deleteExpired(before: Date): Promise<number>;
  createLink(l: Pick<LinkRow, "guardianId" | "childId" | "consentVersion" | "consentedAt">): Promise<LinkRow>;
  linkByChild(childId: string): Promise<LinkRow | null>;
  linksByGuardian(guardianId: string): Promise<LinkRow[]>;
  updateLink(childId: string, patch: Partial<Pick<LinkRow, "status" | "pausedAt" | "revokedAt" | "revokedBy">>): Promise<void>;
}

export interface GuardianCrypto {
  hash(label: string, value: string): string;
  equals(a: string, b: string): boolean;
  ref(): string;
  secret(): string;
  pairingSecret(): string;
}

export interface GuardianMailer {
  send(m: { to: string; subject: string; text: string }): Promise<void>;
}

/** Filled by the composition root with auth: a code emailed to the guardian (OTP purpose guardian_action) and session end. */
export interface GuardianAuthPort {
  confirmStepUp(userId: string, code: string): Promise<void>;
  revokeSessions(userId: string, actor: Actor): Promise<void>;
}

export interface ChildProgressPort {
  progress(
    childId: string,
    today: string,
  ): Promise<{
    studyMinutesLast7Days: { day: string; minutes: number }[];
    lampsLit: number;
    lampsTotal: number;
    lastActiveAt: Date | null;
  }>;
}

export interface GuardianDeps {
  store: GuardianStore;
  clock: Clock;
  users: Pick<UsersApi, "getById" | "setMinorState" | "requestDeletion">;
  audit: AuditApi;
  crypto: GuardianCrypto;
  mailer: GuardianMailer;
  auth: GuardianAuthPort;
  progress: ChildProgressPort;
  rateLimiter: RateLimiter;
}

type Summary = z.infer<typeof GuardianChildSummary>;
export type ChildView = Summary["child"];

const SYSTEM: Actor = { userId: null, role: "SYSTEM" };
const emailHash = (d: GuardianDeps, email: string) => d.crypto.hash("guardian-email", normalizeEmail(email));
const splitPairing = (raw: string) => {
  const i = raw.indexOf(".");
  return i > 0 ? { id: raw.slice(0, i), secret: raw.slice(i + 1) } : null;
};

export function notice() {
  return GUARDIAN_NOTICE;
}

// ---------------------------------------------------------------- minor side

export async function createRequest(d: GuardianDeps, input: { dateOfBirth: string; guardianEmail: string }) {
  const now = d.clock.now();
  const today = istDayKey(now);
  const dob = input.dateOfBirth;
  if (isAdultOn(dob, today)) throw new DomainError("NOT_A_MINOR");
  if (today < thirteenthBirthday(dob)) throw new DomainError("UNDER_13");
  const email = normalizeEmail(input.guardianEmail);
  if (isDisposableEmail(email)) throw new DomainError("EMAIL_NOT_ALLOWED");
  const hash = emailHash(d, email);
  const rl = await d.rateLimiter.hit(`guardian:email:${hash}`, GUARDIAN_POLICY.emailsPerAddressPerDay, 24 * 3600);
  if (!rl.allowed) throw new DomainError("RATE_LIMITED", { retryAfterSeconds: rl.retryAfterSeconds });

  const pairing = d.crypto.pairingSecret();
  const secret = d.crypto.secret();
  let row: RequestRow | null = null;
  let ref = "";
  for (let i = 0; i < 5 && !row; i++) {
    ref = d.crypto.ref();
    row = await d.store.createRequest({
      ref,
      secretHash: d.crypto.hash("approval-secret", secret),
      pairingHash: d.crypto.hash("pairing", pairing),
      guardianEmailHash: hash,
      dateOfBirth: dob,
      expiresAt: new Date(now.getTime() + GUARDIAN_POLICY.requestTtlDays * DAY_MS),
      createdAt: now,
    });
  }
  if (!row) throw new DomainError("INTERNAL_ERROR");
  try {
    await d.mailer.send({ to: email, ...composeGuardianEmail(formatApprovalCode(ref, secret)) });
  } catch {
    await d.store.deleteRequest(row.id); // nothing is kept for a request that could not be delivered
    throw new DomainError("FEATURE_PAUSED");
  }
  await d.audit.record({ actor: { userId: null, role: "VISITOR" }, action: "guardian.request_created", target: `request:${row.id}` });
  return {
    requestId: row.id,
    pairingSecret: pairing,
    expiresAt: row.expiresAt.toISOString(),
    resendAfterSeconds: GUARDIAN_POLICY.resendAfterSeconds,
  };
}

async function pairedRequest(d: GuardianDeps, requestId: string, secret: string): Promise<RequestRow> {
  const row = await d.store.findById(requestId);
  // One answer for "no such request" and "wrong secret": nothing to learn.
  if (!row || !d.crypto.equals(row.pairingHash, d.crypto.hash("pairing", secret))) throw new DomainError("GUARDIAN_PAIRING_INVALID");
  return row;
}

export async function requestStatus(d: GuardianDeps, rawPairing: string) {
  const p = splitPairing(rawPairing);
  if (!p) throw new DomainError("GUARDIAN_PAIRING_INVALID");
  const row = await pairedRequest(d, p.id, p.secret);
  if (row.expiresAt <= d.clock.now()) return { status: "expired" as const, expiresAt: null };
  return { status: row.status, expiresAt: row.expiresAt.toISOString() };
}

/** For auth: is this pairing approved and usable by this email? Throws GUARDIAN_PAIRING_INVALID / GUARDIAN_SAME_PERSON. */
export async function assertRedeemable(d: GuardianDeps, g: { requestId: string; secret: string; childEmail: string }) {
  const row = await pairedRequest(d, g.requestId, g.secret);
  if (row.status !== "approved" || row.expiresAt <= d.clock.now()) throw new DomainError("GUARDIAN_PAIRING_INVALID");
  if (d.crypto.equals(row.guardianEmailHash, emailHash(d, g.childEmail))) throw new DomainError("GUARDIAN_SAME_PERSON");
  return { dateOfBirth: row.dateOfBirth };
}

/** For auth, right after the child account is created: it becomes a restricted account linked to the guardian. */
export async function redeem(d: GuardianDeps, g: { requestId: string; secret: string; childUserId: string }): Promise<void> {
  const row = await pairedRequest(d, g.requestId, g.secret);
  const taken = await d.store.takeApproved(row.id); // single use, and the pending record is erased here
  if (!taken || !taken.approvedGuardianId || !taken.approvedAt) throw new DomainError("GUARDIAN_PAIRING_INVALID");
  await d.users.setMinorState(g.childUserId, { minorUntil: eighteenthBirthday(taken.dateOfBirth) });
  await d.store.createLink({
    guardianId: taken.approvedGuardianId,
    childId: g.childUserId,
    consentVersion: taken.consentVersion ?? GUARDIAN_NOTICE.version,
    consentedAt: taken.approvedAt,
  });
  await d.audit.record({ actor: SYSTEM, action: "guardian.account_activated", target: `user:${g.childUserId}`, after: { guardianId: taken.approvedGuardianId } });
}

// ---------------------------------------------------------------- guardian side

async function adultGuardian(d: GuardianDeps, userId: string) {
  const u = await d.users.getById(userId);
  if (!u || u.deletedAt || u.isGuest || !u.email) throw new DomainError("GUARDIAN_NOT_ADULT");
  if (isMinorOn(u.minorUntil, istDayKey(d.clock.now()))) throw new DomainError("GUARDIAN_NOT_ADULT");
  return u;
}

/** Finds the request for a code the signed-in guardian typed and counts the try. Wrong code OR wrong email = one error. */
async function checkedRequest(d: GuardianDeps, guardian: { email: string | null }, rawCode: string): Promise<RequestRow> {
  const code = parseApprovalCode(rawCode);
  if (!code) throw new DomainError("GUARDIAN_CODE_INVALID");
  const row = await d.store.findByRef(code.ref);
  if (!row) throw new DomainError("GUARDIAN_CODE_INVALID");
  if (row.expiresAt <= d.clock.now()) throw new DomainError("GUARDIAN_REQUEST_EXPIRED");
  if (row.lockedAt) throw new DomainError("GUARDIAN_CODE_LOCKED");
  const attempt = await d.store.reserveAttempt(row.id, GUARDIAN_POLICY.maxCodeAttempts);
  if (attempt === null) throw new DomainError("GUARDIAN_CODE_LOCKED");
  const secretOk = d.crypto.equals(row.secretHash, d.crypto.hash("approval-secret", code.secret));
  const emailOk = d.crypto.equals(row.guardianEmailHash, emailHash(d, guardian.email ?? ""));
  if (!(secretOk && emailOk)) {
    if (attempt >= GUARDIAN_POLICY.maxCodeAttempts) {
      await d.store.lock(row.id, d.clock.now());
      throw new DomainError("GUARDIAN_CODE_LOCKED");
    }
    throw new DomainError("GUARDIAN_CODE_INVALID");
  }
  return row;
}

export async function approve(d: GuardianDeps, guardianId: string, body: { code: string; noticeVersion: string; confirmAdultGuardian: boolean }) {
  if (body.noticeVersion !== GUARDIAN_NOTICE.version) throw new DomainError("GUARDIAN_NOTICE_OUTDATED");
  if (!body.confirmAdultGuardian) throw new DomainError("GUARDIAN_NOT_ADULT");
  const guardian = await adultGuardian(d, guardianId);
  const row = await checkedRequest(d, guardian, body.code);
  const now = d.clock.now();
  if (!(await d.store.markApproved(row.id, guardianId, GUARDIAN_NOTICE.version, now, now))) throw new DomainError("GUARDIAN_CODE_INVALID");
  await d.audit.record({
    actor: { userId: guardianId, role: "ASPIRANT" },
    action: "guardian.request_approved",
    target: `request:${row.id}`,
    after: { consentVersion: GUARDIAN_NOTICE.version },
  });
  return { approved: true as const };
}

export async function decline(d: GuardianDeps, guardianId: string, code: string) {
  const guardian = await adultGuardian(d, guardianId);
  const row = await checkedRequest(d, guardian, code);
  await d.store.deleteRequest(row.id);
  await d.audit.record({ actor: { userId: guardianId, role: "ASPIRANT" }, action: "guardian.request_declined", target: `request:${row.id}` });
  return { declined: true as const };
}

async function childView(d: GuardianDeps, link: LinkRow): Promise<ChildView> {
  const child = await d.users.getById(link.childId);
  const today = istDayKey(d.clock.now());
  let status: ChildView["status"] = "active";
  if (link.status === "revoked" || !child || child.deletedAt || child.deletionRequestedAt) status = "ended";
  else if (!isMinorOn(child.minorUntil, today)) status = "adult";
  else if (link.pausedAt) status = "paused";
  return {
    childId: link.childId,
    displayName: child?.nickname ?? "Your child",
    status,
    consentVersion: link.consentVersion,
    consentedAt: link.consentedAt.toISOString(),
    pausedAt: link.pausedAt ? link.pausedAt.toISOString() : null,
    adultOn: child?.minorUntil ?? null,
  };
}

export async function listChildren(d: GuardianDeps, guardianId: string) {
  const links = (await d.store.linksByGuardian(guardianId)).filter((l) => l.status === "approved");
  return { items: await Promise.all(links.map((l) => childView(d, l))) };
}

/** The guardian's live link to this child, still a minor. Anything else looks the same as "no such child". */
async function controlledLink(d: GuardianDeps, guardianId: string, childId: string): Promise<LinkRow> {
  const link = await d.store.linkByChild(childId);
  if (!link || link.guardianId !== guardianId || link.status !== "approved") throw new DomainError("GUARDIAN_LINK_NOT_FOUND");
  const child = await d.users.getById(childId);
  if (!child || child.deletedAt || !isMinorOn(child.minorUntil, istDayKey(d.clock.now()))) throw new DomainError("GUARDIAN_LINK_NOT_FOUND");
  return link;
}

export async function childSummary(d: GuardianDeps, guardianId: string, childId: string): Promise<Summary> {
  const link = await controlledLink(d, guardianId, childId);
  const p = await d.progress.progress(childId, istDayKey(d.clock.now()));
  return {
    child: await childView(d, link),
    studyMinutesLast7Days: p.studyMinutesLast7Days,
    lampsLit: p.lampsLit,
    lampsTotal: p.lampsTotal,
    lastActiveAt: p.lastActiveAt ? p.lastActiveAt.toISOString() : null,
  };
}

export async function pause(d: GuardianDeps, guardianId: string, childId: string) {
  const link = await controlledLink(d, guardianId, childId);
  const now = d.clock.now();
  await d.store.updateLink(childId, { pausedAt: now });
  await d.users.setMinorState(childId, { pausedByGuardianAt: now });
  await d.auth.revokeSessions(childId, { userId: guardianId, role: "ASPIRANT" });
  await d.audit.record({ actor: { userId: guardianId, role: "ASPIRANT" }, action: "guardian.child_paused", target: `user:${childId}` });
  return childView(d, { ...link, pausedAt: now });
}

export async function resume(d: GuardianDeps, guardianId: string, childId: string) {
  const link = await controlledLink(d, guardianId, childId);
  await d.store.updateLink(childId, { pausedAt: null });
  await d.users.setMinorState(childId, { pausedByGuardianAt: null });
  await d.audit.record({ actor: { userId: guardianId, role: "ASPIRANT" }, action: "guardian.child_resumed", target: `user:${childId}` });
  return childView(d, { ...link, pausedAt: null });
}

async function endLink(d: GuardianDeps, childId: string, by: "guardian" | "support", actor: Actor, reason?: string) {
  const now = d.clock.now();
  await d.store.updateLink(childId, { status: "revoked", revokedAt: now, revokedBy: by, pausedAt: now });
  await d.users.setMinorState(childId, { pausedByGuardianAt: now }); // closed at once; erased after the 7-day grace
  const scheduled = await d.users.requestDeletion(childId, actor);
  await d.auth.revokeSessions(childId, actor);
  await d.audit.record({
    actor,
    action: by === "guardian" ? "guardian.consent_withdrawn" : "guardian.link_revoked_by_support",
    target: `user:${childId}`,
    ...(reason ? { after: { reason } } : {}),
  });
  return scheduled;
}

/** Consent withdrawal: needs the code emailed to the guardian. */
export async function deleteChild(d: GuardianDeps, guardianId: string, childId: string, code: string) {
  await controlledLink(d, guardianId, childId);
  await d.auth.confirmStepUp(guardianId, code);
  const scheduled = await endLink(d, childId, "guardian", { userId: guardianId, role: "ASPIRANT" });
  return { deletionScheduledFor: scheduled.toISOString() };
}

export async function myGuardian(d: GuardianDeps, childId: string) {
  const link = await d.store.linkByChild(childId);
  const child = await d.users.getById(childId);
  if (!link || link.status !== "approved" || !child) return { linked: false, status: null, consentedAt: null, adultOn: null };
  const adult = !isMinorOn(child.minorUntil, istDayKey(d.clock.now()));
  return {
    linked: true,
    status: adult ? ("adult" as const) : link.pausedAt ? ("paused" as const) : ("active" as const),
    consentedAt: link.consentedAt.toISOString(),
    adultOn: child.minorUntil,
  };
}

// ---------------------------------------------------------------- Desk Support (the caller checked the role)

export async function deskLink(d: GuardianDeps, childId: string) {
  const l = await d.store.linkByChild(childId);
  return {
    childId,
    guardianId: l?.guardianId ?? null,
    status: l ? l.status : ("none" as const),
    consentVersion: l?.consentVersion ?? null,
    consentedAt: l ? l.consentedAt.toISOString() : null,
    pausedAt: l?.pausedAt ? l.pausedAt.toISOString() : null,
    revokedAt: l?.revokedAt ? l.revokedAt.toISOString() : null,
    revokedBy: l?.revokedBy ?? null,
  };
}

export async function deskRevoke(d: GuardianDeps, actor: Actor, childId: string, reason: string) {
  const l = await d.store.linkByChild(childId);
  if (!l) throw new DomainError("GUARDIAN_LINK_NOT_FOUND");
  if (l.status === "approved") await endLink(d, childId, "support", actor, reason);
  return deskLink(d, childId);
}

/** Daily job: erase pending requests past their 7 days. Idempotent. */
export async function sweepExpired(d: GuardianDeps): Promise<number> {
  return d.store.deleteExpired(d.clock.now());
}
