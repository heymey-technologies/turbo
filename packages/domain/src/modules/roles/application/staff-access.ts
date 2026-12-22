import { DESK_ROLES, type Role } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import { MATRIX_ROLES, PERMISSIONS, assertAdminSurvives, assertNotSelfDisable, permissionProblem } from "../domain/permissions.js";

/** Port: the editable parts of staff access (role permissions, disabled staff). */
export interface StaffAccessRepository {
  matrix(): Promise<Map<string, Set<string>>>;
  replacePermissions(role: Role, keys: readonly string[], by: string | null, at: Date): Promise<void>;
  /** Enabled staff holding ADMIN. */
  activeAdminIds(): Promise<string[]>;
  disabledAmong(userIds: readonly string[]): Promise<Map<string, { at: Date; reason: string | null }>>;
  setDisabled(userId: string, by: string, at: Date, reason: string | null): Promise<boolean>;
  clearDisabled(userId: string): Promise<boolean>;
  holdsDeskRole(userId: string): Promise<boolean>;
}

export async function roleMatrix(repo: StaffAccessRepository) {
  const matrix = await repo.matrix();
  return {
    permissions: PERMISSIONS.map((p) => ({ ...p })),
    roles: MATRIX_ROLES.map((role) => ({ role, permissions: role === "ADMIN" ? PERMISSIONS.map((p) => p.key).sort() : [...(matrix.get(role) ?? [])].sort() })),
  };
}

/** Admin edits what a role may do. Audited with the permissions before and after. */
export async function setRolePermissions(
  repo: StaffAccessRepository,
  audit: AuditApi,
  actor: Actor,
  role: Role,
  keys: readonly string[],
  at: Date,
): Promise<{ role: Role; permissions: string[] }> {
  const problem = permissionProblem(role, keys);
  if (problem) throw new DomainError("PERMISSION_INVALID", { reason: problem });
  const before = [...((await repo.matrix()).get(role) ?? [])].sort();
  const after = [...keys].sort();
  if (before.join("|") === after.join("|")) return { role, permissions: after };
  await repo.replacePermissions(role, after, actor.userId, at);
  await audit.record({ actor, action: "permission.update", target: `role:${role}`, before: { permissions: before }, after: { permissions: after } });
  return { role, permissions: after };
}

/** Admin switches a staff member off or on. Never yourself, never the last Admin. Audited. */
export async function setStaffEnabled(
  repo: StaffAccessRepository,
  audit: AuditApi,
  actor: Actor,
  userId: string,
  enabled: boolean,
  reason: string | null,
  at: Date,
): Promise<{ changed: boolean }> {
  if (!enabled) {
    assertNotSelfDisable(actor.userId, userId);
    assertAdminSurvives("disable", { actorId: actor.userId, targetId: userId, activeAdminIds: await repo.activeAdminIds() });
  }
  if (!(await repo.holdsDeskRole(userId))) throw new DomainError("USER_NOT_FOUND");
  const changed = enabled ? await repo.clearDisabled(userId) : await repo.setDisabled(userId, actor.userId ?? userId, at, reason);
  if (changed) {
    await audit.record({
      actor,
      action: enabled ? "staff.enable" : "staff.disable",
      target: `user:${userId}`,
      before: { enabled: !enabled },
      after: { enabled, ...(reason ? { reason } : {}) },
    });
  }
  return { changed };
}

export const DESK_ROLE_LIST: readonly Role[] = DESK_ROLES;
