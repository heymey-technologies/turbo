import { createHash, randomBytes } from "node:crypto";
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import { composeInviteEmail, type InviteRole } from "../domain/invite-email.js";

/**
 * Institution invitations. Staff invite an administrator or a teacher by email; they get a single-use, expiring set-up link.
 * Only a hash of the link token is stored. Learner-consent rules are untouched: an invitee gets staff access to one
 * institution and nothing about any learner until that learner joins and agrees.
 */
export const INVITE_TTL_MS = 7 * 24 * 3600 * 1000;
export type InviteStatus = "invited" | "accepted" | "revoked" | "expired";

export interface InviteRow {
  id: string;
  institutionId: string;
  email: string;
  contactName: string | null;
  role: InviteRole;
  status: InviteStatus;
  createdAt: Date;
  expiresAt: Date;
  lastSentAt: Date | null;
  sendCount: number;
  acceptedAt: Date | null;
}

export interface InviteStore {
  create(i: { institutionId: string; email: string; contactName: string | null; role: InviteRole; tokenHash: string; invitedBy: string; at: Date; expiresAt: Date }): Promise<InviteRow>;
  byId(id: string): Promise<InviteRow | null>;
  byTokenHash(hash: string): Promise<InviteRow | null>;
  listFor(institutionId: string): Promise<InviteRow[]>;
  /** New token and expiry for a resend. Only while the invite is still open (invited or expired). */
  rotate(id: string, tokenHash: string, expiresAt: Date, at: Date): Promise<boolean>;
  markSent(id: string, at: Date): Promise<void>;
  /** invited -> accepted, once. False when it was already taken (a race or a second click). */
  markAccepted(id: string, userId: string, at: Date): Promise<boolean>;
  revoke(id: string): Promise<boolean>;
  markExpired(id: string): Promise<void>;
}

export interface InviteDeps {
  store: InviteStore;
  institution(id: string): Promise<{ id: string; name: string; status: string } | null>;
  mailer: { send(m: { to: string; subject: string; text: string; html: string }): Promise<void> };
  /** Gives the account the role and, for an administrator, the institution link. Runs only after a valid accept. */
  provision(input: { role: InviteRole; institutionId: string; userId: string; actor: Actor }): Promise<void>;
  audit: { record(e: { actor: Actor; action: string; target?: string; before?: unknown; after?: unknown }): Promise<void> };
  now: () => Date;
  /** Origin of Desk, for the link (https://desk.heymey.app). */
  deskOrigin: string;
  randomToken?: () => string;
}

export const hashToken = (token: string) => createHash("sha256").update(token).digest("hex");
const newToken = () => randomBytes(32).toString("base64url");
const normEmail = (e: string) => e.trim().toLowerCase();

export function inviteLink(origin: string, token: string): string {
  return `${origin.replace(/\/+$/, "")}/invite#${token}`;
}

async function deliver(d: InviteDeps, row: InviteRow, token: string, institutionName: string): Promise<boolean> {
  const mail = composeInviteEmail({
    institutionName,
    contactName: row.contactName,
    role: row.role,
    link: inviteLink(d.deskOrigin, token),
    expiresAt: row.expiresAt,
  });
  try {
    await d.mailer.send({ to: row.email, ...mail });
    await d.store.markSent(row.id, d.now());
    return true;
  } catch {
    return false;
  }
}

export async function inviteToInstitution(
  d: InviteDeps,
  actor: Actor,
  institutionId: string,
  input: { email: string; contactName?: string | null | undefined; role: InviteRole },
): Promise<{ invite: InviteRow; delivered: boolean }> {
  const inst = await d.institution(institutionId);
  if (!inst) throw new DomainError("INSTITUTION_NOT_FOUND");
  if (inst.status === "suspended") throw new DomainError("INSTITUTION_SUSPENDED");
  const token = (d.randomToken ?? newToken)();
  const at = d.now();
  const invite = await d.store.create({
    institutionId,
    email: normEmail(input.email),
    contactName: input.contactName?.trim() || null,
    role: input.role,
    tokenHash: hashToken(token),
    invitedBy: actor.userId ?? "",
    at,
    expiresAt: new Date(at.getTime() + INVITE_TTL_MS),
  });
  await d.audit.record({ actor, action: "institution_invite.create", target: `institution:${institutionId}`, after: { inviteId: invite.id, role: invite.role } });
  const delivered = await deliver(d, invite, token, inst.name);
  return { invite: (await d.store.byId(invite.id)) ?? invite, delivered };
}

export async function resendInvite(d: InviteDeps, actor: Actor, institutionId: string, inviteId: string): Promise<{ invite: InviteRow; delivered: boolean }> {
  const row = await d.store.byId(inviteId);
  if (!row || row.institutionId !== institutionId) throw new DomainError("INVITE_INVALID");
  if (row.status === "accepted") throw new DomainError("INVITE_ALREADY_USED");
  if (row.status === "revoked") throw new DomainError("INVITE_INVALID");
  const inst = await d.institution(institutionId);
  if (!inst) throw new DomainError("INSTITUTION_NOT_FOUND");
  const token = (d.randomToken ?? newToken)();
  const at = d.now();
  // A new token replaces the old one: the earlier link stops working.
  if (!(await d.store.rotate(inviteId, hashToken(token), new Date(at.getTime() + INVITE_TTL_MS), at))) throw new DomainError("INVITE_ALREADY_USED");
  const fresh = (await d.store.byId(inviteId)) as InviteRow;
  await d.audit.record({ actor, action: "institution_invite.resend", target: `institution:${institutionId}`, after: { inviteId, sendCount: fresh.sendCount } });
  const delivered = await deliver(d, fresh, token, inst.name);
  return { invite: (await d.store.byId(inviteId)) ?? fresh, delivered };
}

export async function revokeInvite(d: InviteDeps, actor: Actor, institutionId: string, inviteId: string): Promise<{ revoked: boolean }> {
  const row = await d.store.byId(inviteId);
  if (!row || row.institutionId !== institutionId) throw new DomainError("INVITE_INVALID");
  const revoked = await d.store.revoke(inviteId);
  if (revoked) await d.audit.record({ actor, action: "institution_invite.revoke", target: `institution:${institutionId}`, before: { inviteId, status: row.status } });
  return { revoked };
}

async function openInvite(d: InviteDeps, token: string): Promise<InviteRow> {
  const row = await d.store.byTokenHash(hashToken(token));
  if (!row) throw new DomainError("INVITE_INVALID");
  if (row.status === "accepted") throw new DomainError("INVITE_ALREADY_USED");
  if (row.status === "revoked") throw new DomainError("INVITE_INVALID");
  if (row.status === "expired" || row.expiresAt.getTime() <= d.now().getTime()) {
    if (row.status !== "expired") await d.store.markExpired(row.id);
    throw new DomainError("INVITE_EXPIRED");
  }
  return row;
}

const maskEmail = (e: string) => {
  const [name = "", host = ""] = e.split("@");
  return `${name.slice(0, 1)}${"*".repeat(Math.max(1, Math.min(6, name.length - 1)))}@${host}`;
};

/** Public: what the set-up page shows before sign-in. The address is masked. */
export async function previewInvite(d: InviteDeps, token: string) {
  const row = await openInvite(d, token);
  const inst = await d.institution(row.institutionId);
  if (!inst) throw new DomainError("INVITE_INVALID");
  return { institutionName: inst.name, role: row.role, emailHint: maskEmail(row.email), expiresAt: row.expiresAt };
}

/** The signed-in invitee accepts. The signed-in email must be the invited one. Runs once. */
export async function acceptInvite(d: InviteDeps, user: { userId: string; email: string | null }, token: string): Promise<{ institutionId: string; role: InviteRole }> {
  const row = await openInvite(d, token);
  if (!user.email || normEmail(user.email) !== row.email) throw new DomainError("INVITE_EMAIL_MISMATCH");
  if (!(await d.store.markAccepted(row.id, user.userId, d.now()))) throw new DomainError("INVITE_ALREADY_USED");
  const actor: Actor = { userId: user.userId, role: row.role };
  await d.provision({ role: row.role, institutionId: row.institutionId, userId: user.userId, actor });
  await d.audit.record({ actor, action: "institution_invite.accept", target: `institution:${row.institutionId}`, after: { inviteId: row.id, role: row.role } });
  return { institutionId: row.institutionId, role: row.role };
}

export type OnboardingStatus = "not_invited" | "invited" | "accepted" | "active";

/** Where an institution is in onboarding: invited, then accepted, then active once seats are live. */
export function onboardingStatus(f: { invites: readonly Pick<InviteRow, "status" | "role">[]; hasLiveSeatPlan: boolean; batchCount: number }): OnboardingStatus {
  const adminAccepted = f.invites.some((i) => i.status === "accepted" && i.role === "INSTITUTION_ADMIN");
  if (adminAccepted && (f.hasLiveSeatPlan || f.batchCount > 0)) return "active";
  if (adminAccepted) return "accepted";
  if (f.invites.some((i) => i.status === "invited")) return "invited";
  return "not_invited";
}
