import type { Role } from "@heymey/contracts";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import { DESK_ROLES, ROLES } from "@heymey/contracts";
import { DomainError } from "../../../shared/index.js";
import { canUseDesk, sortRoles } from "../domain/roles.js";

/** Port: active role assignments. */
export interface RoleRepository {
  /** Active (not revoked) roles of a user, any order. */
  activeRoles(userId: string): Promise<Role[]>;
  /** Creates an active assignment unless one exists. Returns true if a row was created. */
  grantIfAbsent(input: { userId: string; role: Role; grantedBy: string; scopeId?: string | null }): Promise<boolean>;
  /** Everyone with at least one active Desk role, with when each role was given. */
  listStaff(deskRoles: readonly Role[]): Promise<{ userId: string; email: string | null; roles: { role: Role; grantedAt: Date }[] }[]>;
  /** The existing, not-deleted user with this (normalised) email. Never creates an account. */
  findUserByEmail(email: string): Promise<{ id: string; isMinor: boolean } | null>;
  /** Marks the active assignment revoked. Returns true if one was revoked. */
  revoke(userId: string, role: Role, at: Date): Promise<boolean>;
  /** How many users hold an active ADMIN role. */
  countActive(role: Role): Promise<number>;
}

export interface GrantRoleInput {
  userId: string;
  role: Role;
  /** Who grants. `actor.userId` null = the system (e.g. sign-up); then the user id is recorded as grantor. */
  actor: Actor;
  scopeId?: string | null;
  /** Why, for the audit row (required by Desk for ADMIN). */
  reason?: string;
}

export async function rolesOf(repo: RoleRepository, userId: string): Promise<Role[]> {
  return sortRoles(await repo.activeRoles(userId));
}

export async function grantRole(repo: RoleRepository, audit: AuditApi, input: GrantRoleInput): Promise<boolean> {
  const created = await repo.grantIfAbsent({
    userId: input.userId,
    role: input.role,
    grantedBy: input.actor.userId ?? input.userId,
    scopeId: input.scopeId ?? null,
  });
  if (created) {
    await audit.record({ actor: input.actor, action: "role.grant", target: `user:${input.userId}`, after: { role: input.role, ...(input.reason ? { reason: input.reason } : {}) } });
  }
  return created;
}

/** Admin Desk: everyone with a Desk role (BOLT-0123). The caller checks the ADMIN role. */
export async function listStaff(repo: RoleRepository) {
  const rows = await repo.listStaff(DESK_ROLES);
  return rows
    .map((r) => ({ ...r, roles: [...r.roles].sort((a, b) => ROLES.indexOf(a.role) - ROLES.indexOf(b.role)) }))
    .sort((a, b) => (a.email ?? "").localeCompare(b.email ?? ""));
}

/**
 * Every staff-management call re-reads the caller's roles from the database, so a token that still says ADMIN after the
 * role was removed (or an actor with no user, such as the system) cannot change anyone's access.
 */
async function requireLiveAdmin(repo: RoleRepository, actor: Actor): Promise<string> {
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  if (!(await repo.activeRoles(actor.userId)).includes("ADMIN")) throw new DomainError("FORBIDDEN");
  return actor.userId;
}

/** The ADMIN role is the keys to Desk: giving or taking it away needs a written reason that goes to the audit log. */
function adminReason(reason: string | undefined): string {
  const r = (reason ?? "").trim();
  if (r.length < 10) throw new DomainError("REASON_REQUIRED");
  return r;
}

/**
 * Admin Desk: give a Desk role by exact email to an account that already exists (the teammate signs up in the app first,
 * so a typo can never mint a staff role for a stranger). Rules: the caller is a live ADMIN; never your own roles; never an
 * under-18 account; ADMIN needs a reason. Audited with the reason.
 */
export async function grantStaffRole(
  repo: RoleRepository,
  audit: AuditApi,
  actor: Actor,
  email: string,
  role: Role,
  reason?: string,
): Promise<boolean> {
  if (!DESK_ROLES.includes(role)) throw new DomainError("ROLE_NOT_ALLOWED");
  const actorId = await requireLiveAdmin(repo, actor);
  const why = role === "ADMIN" ? adminReason(reason) : undefined;
  const user = await repo.findUserByEmail(email.trim().toLowerCase());
  if (!user) throw new DomainError("USER_NOT_FOUND");
  if (user.id === actorId) throw new DomainError("SELF_ROLE_EDIT");
  if (user.isMinor) throw new DomainError("ROLE_NOT_ALLOWED");
  return grantRole(repo, audit, { userId: user.id, role, actor, ...(why ? { reason: why } : {}) });
}

/**
 * Admin Desk: take a Desk role away. Never your own (an Admin cannot demote themselves; another Admin does it), never the
 * last Admin, and removing ADMIN needs a reason. The caller then ends the person's sessions so it takes effect at once.
 */
export async function revokeStaffRole(
  repo: RoleRepository,
  audit: AuditApi,
  actor: Actor,
  userId: string,
  role: Role,
  at: Date,
  reason?: string,
): Promise<boolean> {
  if (!DESK_ROLES.includes(role)) throw new DomainError("ROLE_NOT_ALLOWED");
  const actorId = await requireLiveAdmin(repo, actor);
  const why = role === "ADMIN" ? adminReason(reason) : undefined;
  if (actorId === userId) throw new DomainError(role === "ADMIN" ? "SELF_LOCKOUT" : "SELF_ROLE_EDIT");
  if (role === "ADMIN" && (await repo.activeRoles(userId)).includes("ADMIN") && (await repo.countActive("ADMIN")) <= 1) {
    throw new DomainError("LAST_ADMIN");
  }
  const revoked = await repo.revoke(userId, role, at);
  if (revoked) {
    await audit.record({ actor, action: "role.revoke", target: `user:${userId}`, before: { role }, ...(why ? { after: { reason: why } } : {}) });
  }
  return revoked;
}

export interface StaffLookupView {
  found: boolean;
  userId: string | null;
  email: string | null;
  roles: Role[];
  canHoldStaffRole: boolean;
}

/** Admin Desk: one account by exact email, so a role can be given. Audited without the email address. */
export async function lookupStaffByEmail(repo: RoleRepository, audit: AuditApi, actor: Actor, email: string): Promise<StaffLookupView> {
  await requireLiveAdmin(repo, actor);
  const normalised = email.trim().toLowerCase();
  const user = await repo.findUserByEmail(normalised);
  await audit.record({ actor, action: "staff.lookup", target: user ? `user:${user.id}` : "user:none", after: { found: user !== null } });
  if (!user) return { found: false, userId: null, email: null, roles: [], canHoldStaffRole: false };
  return { found: true, userId: user.id, email: normalised, roles: sortRoles(await repo.activeRoles(user.id)), canHoldStaffRole: !user.isMinor };
}

export async function userCanUseDesk(repo: RoleRepository, userId: string): Promise<boolean> {
  return canUseDesk(await repo.activeRoles(userId));
}
