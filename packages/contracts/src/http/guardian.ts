import { z } from "../zod.js";

/**
 * Guardians and under-18 accounts (plan v2 Phase 7, DPDP verifiable parental consent).
 * A minor (13-17) asks a guardian to approve. Nothing but a hashed guardian email, the date of birth and two
 * hashed secrets is kept until the guardian approves. Under 13 stays on the waitlist.
 */
export const GuardianNotice = z
  .object({
    version: z.string(),
    title: z.string(),
    /** Plain English, read before approving. The app shows every section; nothing is pre-ticked. */
    sections: z.array(z.object({ heading: z.string(), body: z.string() })),
    /** Things HeyMey never does on an account approved for a minor. */
    neverDoes: z.array(z.string()),
  })
  .openapi("GuardianNotice");

export const CreateGuardianRequestBody = z
  .object({
    dateOfBirth: z.iso.date(),
    guardianEmail: z.email().max(254),
  })
  .strict()
  .openapi("CreateGuardianRequestBody");

export const GuardianRequestCreated = z
  .object({
    requestId: z.uuid(),
    /** Kept on the young person's device only. Shown once. Needed to check the status and to sign in after approval. */
    pairingSecret: z.string(),
    expiresAt: z.iso.datetime(),
    resendAfterSeconds: z.int(),
  })
  .openapi("GuardianRequestCreated", {
    description: "The same answer whether or not the guardian email already has a HeyMey account.",
  });

export const GuardianRequestStatus = z
  .object({ status: z.enum(["pending", "approved", "expired"]), expiresAt: z.iso.datetime().nullable() })
  .openapi("GuardianRequestStatus");

/** The "<requestId>.<pairingSecret>" pair, sent as the X-Guardian-Pairing header and inside OtpVerifyBody. */
export const GuardianPairing = z
  .object({ requestId: z.uuid(), secret: z.string().min(16).max(128) })
  .strict()
  .openapi("GuardianPairing");

export const GuardianApproveBody = z
  .object({
    /** From the approval email: 6 + 6 characters, written with a dash. */
    code: z.string().trim().min(12).max(14),
    noticeVersion: z.string(),
    /** The guardian states they are 18 or older and the parent or legal guardian. Never pre-ticked. */
    confirmAdultGuardian: z.boolean().refine((v) => v === true, "must be true"),
  })
  .strict()
  .openapi("GuardianApproveBody");

export const GuardianDeclineBody = z.object({ code: z.string().trim().min(12).max(14) }).strict().openapi("GuardianDeclineBody");

export const GuardianApproved = z.object({ approved: z.boolean() }).openapi("GuardianApproved");

export const GuardianChild = z
  .object({
    childId: z.uuid(),
    displayName: z.string(),
    status: z.enum(["active", "paused", "adult", "ended"]),
    consentVersion: z.string(),
    consentedAt: z.iso.datetime(),
    pausedAt: z.iso.datetime().nullable(),
    /** The day the young person turns 18 and the account stops being restricted. */
    adultOn: z.iso.date().nullable(),
  })
  .openapi("GuardianChild");

export const GuardianChildList = z.object({ items: z.array(GuardianChild) }).openapi("GuardianChildList");

export const GuardianChildSummary = z
  .object({
    child: GuardianChild,
    /** Minutes of focused study per IST day this week (Monday to Sunday). */
    studyMinutesLast7Days: z.array(z.object({ day: z.iso.date(), minutes: z.int() })),
    lampsLit: z.int(),
    lampsTotal: z.int(),
    lastActiveAt: z.iso.datetime().nullable(),
  })
  .openapi("GuardianChildSummary", { description: "A progress summary only. A guardian never sees messages, posts or answers." });

export const GuardianDeleteChildBody = z
  .object({ code: z.string().regex(/^\d{6}$/).openapi({ description: "Code emailed to the guardian (OTP purpose guardian_action)" }) })
  .strict()
  .openapi("GuardianDeleteChildBody");

export const GuardianDeleteChildResult = z
  .object({ deletionScheduledFor: z.iso.datetime() })
  .openapi("GuardianDeleteChildResult");

export const MyGuardian = z
  .object({
    linked: z.boolean(),
    status: z.enum(["active", "paused", "adult"]).nullable(),
    consentedAt: z.iso.datetime().nullable(),
    adultOn: z.iso.date().nullable(),
  })
  .openapi("MyGuardian");

/** Desk Support (audited). No guardian email or name is ever shown: only the link state. */
export const DeskGuardianLink = z
  .object({
    childId: z.uuid(),
    guardianId: z.uuid().nullable(),
    status: z.enum(["approved", "revoked", "none"]),
    consentVersion: z.string().nullable(),
    consentedAt: z.iso.datetime().nullable(),
    pausedAt: z.iso.datetime().nullable(),
    revokedAt: z.iso.datetime().nullable(),
    revokedBy: z.string().nullable(),
  })
  .openapi("DeskGuardianLink");

export const DeskGuardianRevokeBody = z
  .object({ reason: z.string().trim().min(10).max(500) })
  .strict()
  .openapi("DeskGuardianRevokeBody");
