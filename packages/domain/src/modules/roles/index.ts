/**
 * Public API of the `roles` module. Role assignments and server-side permission checks (blueprint §15, §16).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { Role } from "@heymey/contracts";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/ports.js";
import {
  grantRole,
  grantStaffRole,
  listStaff,
  lookupStaffByEmail,
  revokeStaffRole,
  rolesOf,
  userCanUseDesk,
  type GrantRoleInput,
  type RoleRepository,
} from "./application/roles-service.js";
import { PrismaRoleRepository } from "./infrastructure/prisma-role-repository.js";
import { PrismaStaffAccess } from "./infrastructure/prisma-staff-access.js";
import { hasPermission, type PermissionKey } from "./domain/permissions.js";
import * as access from "./application/staff-access.js";

export { PERMISSIONS, MATRIX_ROLES, ADMIN_ONLY_PERMISSIONS, permissionProblem, hasPermission, assertAdminSurvives } from "./domain/permissions.js";
export type { PermissionKey } from "./domain/permissions.js";
export type { StaffAccessRepository } from "./application/staff-access.js";

export const RolesModule = { name: "roles" } as const;

export type { GrantRoleInput, RoleRepository, StaffLookupView } from "./application/roles-service.js";
export { canUseDesk } from "./domain/roles.js";

export interface RolesApi {
  /** Active roles in contract order. */
  rolesOf(userId: string): Promise<Role[]>;
  /** Grant a role (no-op if already held). Audited as `role.grant`. Returns true if newly granted. */
  grant(input: GrantRoleInput): Promise<boolean>;
  canUseDesk(userId: string): Promise<boolean>;
  /** Admin Desk (caller checks ADMIN). */
  listStaff(): ReturnType<typeof listStaff>;
  /** The caller must be a live ADMIN (re-read from the database); ADMIN needs a reason; never your own roles. */
  grantByEmail(actor: Actor, email: string, role: Role, reason?: string): Promise<boolean>;
  revoke(actor: Actor, userId: string, role: Role, reason?: string): Promise<boolean>;
  lookupByEmail(actor: Actor, email: string): ReturnType<typeof lookupStaffByEmail>;
  /** Role definitions: the catalogue and what each role may do. */
  matrix(): ReturnType<typeof access.roleMatrix>;
  setPermissions(actor: Actor, role: Role, keys: readonly string[]): ReturnType<typeof access.setRolePermissions>;
  setStaffEnabled(actor: Actor, userId: string, enabled: boolean, reason: string | null): ReturnType<typeof access.setStaffEnabled>;
  /** Which of these staff are switched off. */
  disabledAmong(userIds: readonly string[]): ReturnType<access.StaffAccessRepository["disabledAmong"]>;
  /** Server-side permission check from the editable matrix. */
  can(roles: readonly Role[], key: PermissionKey): Promise<boolean>;
}

export function createRolesModule(
  deps: ({ prisma: PrismaClient } | { repository: RoleRepository }) & { audit: AuditApi; now?: () => Date; access?: access.StaffAccessRepository },
): RolesApi {
  const now = deps.now ?? (() => new Date());
  const repo = "repository" in deps ? deps.repository : new PrismaRoleRepository(deps.prisma, now);
  const acc = deps.access ?? ("prisma" in deps ? new PrismaStaffAccess(deps.prisma) : undefined);
  const need = (): access.StaffAccessRepository => {
    if (!acc) throw new Error("roles: staff access repository not configured");
    return acc;
  };
  return {
    rolesOf: (userId) => rolesOf(repo, userId),
    grant: (input) => grantRole(repo, deps.audit, input),
    canUseDesk: (userId) => userCanUseDesk(repo, userId),
    listStaff: () => listStaff(repo),
    grantByEmail: (actor, email, role, reason) => grantStaffRole(repo, deps.audit, actor, email, role, reason),
    revoke: (actor, userId, role, reason) => revokeStaffRole(repo, deps.audit, actor, userId, role, now(), reason),
    lookupByEmail: (actor, email) => lookupStaffByEmail(repo, deps.audit, actor, email),
    matrix: () => access.roleMatrix(need()),
    setPermissions: (actor, role, keys) => access.setRolePermissions(need(), deps.audit, actor, role, keys, now()),
    setStaffEnabled: (actor, userId, enabled, reason) => access.setStaffEnabled(need(), deps.audit, actor, userId, enabled, reason, now()),
    disabledAmong: (ids) => need().disabledAmong(ids),
    can: async (roles, key) => hasPermission(await need().matrix(), roles, key),
  };
}
