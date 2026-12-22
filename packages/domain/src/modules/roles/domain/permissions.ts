import { DomainError } from "../../../shared/errors.js";

/** Every permission Desk knows. The role-to-permission matrix is data (edited by an Admin); this list is the catalogue. */
export const PERMISSIONS = [
  { key: "support.tickets", label: "Answer support tickets", group: "Support" },
  { key: "codes.redeem", label: "Verify and redeem challenge codes", group: "Support" },
  { key: "moderation.queue", label: "Work the moderation queue", group: "Moderation" },
  { key: "feed.moderate", label: "Hide or restore feed posts", group: "Moderation" },
  { key: "review.queue", label: "Review content", group: "Content" },
  { key: "papers.review", label: "Review past-paper questions", group: "Content" },
  { key: "studio.edit", label: "Write and edit lessons and questions", group: "Content" },
  { key: "challenges.questions", label: "Edit challenge questions", group: "Challenges" },
  { key: "challenges.manage", label: "Create, publish and archive challenges", group: "Challenges" },
  { key: "ops.alerts", label: "Approve Exam Alerts and watcher changes", group: "Operations" },
  { key: "ops.flags", label: "Change feature flags and switches", group: "Operations" },
  { key: "tracks.edit", label: "Edit tracks and syllabus", group: "Operations" },
  { key: "growth.view", label: "See Growth numbers", group: "Operations" },
  { key: "finance.view", label: "See payments, invoices and revenue", group: "Finance" },
  { key: "finance.export", label: "Export finance data", group: "Finance" },
  { key: "finance.refund", label: "Refund a payment", group: "Finance" },
  { key: "institutions.manage", label: "Create and onboard institutions", group: "Institutions" },
  { key: "institutions.own", label: "Run their own institution", group: "Institutions" },
  { key: "staff.manage", label: "Manage staff, roles and permissions", group: "Admin" },
  { key: "audit.view", label: "Read the audit log", group: "Admin" },
  { key: "audit.export", label: "Export the audit log", group: "Admin" },
] as const;

export type PermissionKey = (typeof PERMISSIONS)[number]["key"];
export const PERMISSION_KEYS: readonly string[] = PERMISSIONS.map((p) => p.key);

/** Roles whose permissions can be edited. Others (visitors, learners, system) never have Desk permissions. */
export const MATRIX_ROLES = ["SUPPORT_AGENT", "MODERATOR", "REVIEWER", "PUBLISHER", "CREATOR", "OPS", "FINANCE", "INSTITUTION_ADMIN", "ADMIN"] as const;

/**
 * Permissions that belong to ADMIN alone. A role-permission edit can never give them to another role, so staff management,
 * role definitions and the audit log stay with Admins even if one edit goes wrong.
 */
export const ADMIN_ONLY_PERMISSIONS: readonly string[] = ["staff.manage", "audit.view", "audit.export"];

export function permissionProblem(role: string, keys: readonly string[]): string | null {
  if (!(MATRIX_ROLES as readonly string[]).includes(role)) return `${role} has no editable permissions.`;
  const unknown = keys.find((k) => !PERMISSION_KEYS.includes(k));
  if (unknown) return `Unknown permission ${unknown}.`;
  if (new Set(keys).size !== keys.length) return "A permission is listed twice.";
  const adminOnly = keys.find((k) => ADMIN_ONLY_PERMISSIONS.includes(k));
  if (adminOnly && role !== "ADMIN") return `${adminOnly} is for Admins only.`;
  if (role === "ADMIN") return "Admin always holds every permission, so this role is not edited.";
  return null;
}

/** True when any of the caller's roles holds the permission. ADMIN holds every permission by definition, so Desk can never lock itself out through the matrix. */
export function hasPermission(matrix: ReadonlyMap<string, ReadonlySet<string>>, roles: readonly string[], key: string): boolean {
  if (roles.includes("ADMIN")) return true;
  return roles.some((r) => matrix.get(r)?.has(key) ?? false);
}

export interface StaffChangeFacts {
  actorId: string | null;
  targetId: string;
  /** Enabled staff who currently hold ADMIN. */
  activeAdminIds: readonly string[];
}

/** Removing an Admin role or disabling an Admin: never yourself, and never the last one. */
export function assertAdminSurvives(change: "revoke_admin" | "disable", f: StaffChangeFacts): void {
  if (!f.activeAdminIds.includes(f.targetId)) return;
  if (f.actorId !== null && f.actorId === f.targetId) throw new DomainError("SELF_LOCKOUT");
  if (f.activeAdminIds.length <= 1) throw new DomainError("LAST_ADMIN");
  void change;
}

/** Disabling yourself is refused for any staff member, so nobody locks themselves out by mistake. */
export function assertNotSelfDisable(actorId: string | null, targetId: string): void {
  if (actorId !== null && actorId === targetId) throw new DomainError("SELF_LOCKOUT");
}
