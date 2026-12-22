import { z } from "../zod.js";
import { Role } from "./reference.js";

/** Roles an Admin can give from Desk (BOLT-0123). Never ASPIRANT, VISITOR or SYSTEM. Same list as DESK_ROLES. */
export const StaffRole = z
  .enum(["CREATOR", "REVIEWER", "PUBLISHER", "INSTITUTION_ADMIN", "SUPPORT_AGENT", "MODERATOR", "OPS", "FINANCE", "ADMIN"])
  .openapi("StaffRole");

/** Why an Admin gives or takes away the ADMIN role. Required for ADMIN, kept in the audit log. */
const AdminChangeReason = z.string().trim().min(10).max(300);

export const StaffMember = z
  .object({
    userId: z.uuid(),
    email: z.string().nullable(),
    roles: z.array(z.object({ role: Role, grantedAt: z.iso.datetime() })),
    /** Switched off in Desk: the account stays, the Desk roles stop counting. */
    disabled: z.boolean(),
    disabledAt: z.iso.datetime().nullable(),
    disabledReason: z.string().nullable(),
  })
  .openapi("StaffMember");

export const StaffList = z.object({ members: z.array(StaffMember) }).openapi("StaffList");

/** `reason` is required when `role` is ADMIN (REASON_REQUIRED otherwise). The account must already exist: the teammate signs up in the app first. */
export const GrantStaffRoleBody = z.object({ email: z.email().max(254), role: StaffRole, reason: AdminChangeReason.optional() }).strict().openapi("GrantStaffRoleBody");

export const RevokeStaffRoleBody = z.object({ userId: z.uuid(), role: StaffRole, reason: AdminChangeReason.optional() }).strict().openapi("RevokeStaffRoleBody");

/** Exact-email lookup of one account, so an Admin can find a teammate who has signed up. Never a search. */
export const StaffLookupBody = z.object({ email: z.email().max(254) }).strict().openapi("StaffLookupBody");

export const StaffLookup = z
  .object({
    found: z.boolean(),
    userId: z.uuid().nullable(),
    email: z.string().nullable(),
    /** Roles they hold now (Desk roles of a switched-off member are not listed). */
    roles: z.array(Role),
    /** False for an under-18 account: those never get Desk roles. */
    canHoldStaffRole: z.boolean(),
  })
  .openapi("StaffLookup");

export const ResetStaffTotpBody = z.object({ userId: z.uuid() }).strict().openapi("ResetStaffTotpBody");

export const StaffTotpReset = z.object({ reset: z.boolean() }).openapi("StaffTotpReset");

export const StaffRoleChanged = z.object({ changed: z.boolean() }).openapi("StaffRoleChanged");
