import type { PermissionKey, RolesApi } from "@heymey/domain/modules/roles";
import { DomainError } from "@heymey/domain/shared";
import { type HmRequest, requireAuth } from "./request-context.js";

/**
 * Server-side permission check against the role definitions an Admin edits in Desk. Hiding a button is never security:
 * every Desk route that uses the matrix calls this first. ADMIN holds every permission.
 */
export async function requirePermission(roles: RolesApi, req: HmRequest, key: PermissionKey) {
  const auth = requireAuth(req);
  if (!(await roles.can(auth.roles, key))) throw new DomainError("FORBIDDEN");
  return auth;
}
