import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  CreateGuardianRequestBody,
  DeskGuardianLink,
  DeskGuardianRevokeBody,
  GuardianApproveBody,
  GuardianApproved,
  GuardianChild,
  GuardianChildList,
  GuardianChildSummary,
  GuardianDeclineBody,
  GuardianDeleteChildBody,
  GuardianDeleteChildResult,
  GuardianNotice,
  GuardianRequestCreated,
  GuardianRequestStatus,
  MyGuardian,
} from "./guardian.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const publicErrors = { 400: err("Validation failed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const childParam = z.object({ childId: z.uuid() });

/** Guardians and under-18 accounts (plan v2 Phase 7). */
export const guardianRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/guardian/notice", tags: ["guardian"], operationId: "getGuardianNotice",
    auth: "public", idempotent: false,
    summary: "The consent notice a guardian reads before approving. Versioned; the version is sent back when approving.",
    responses: { 200: { description: "Notice", ...json(GuardianNotice) }, ...publicErrors },
  },
  {
    method: "post", path: "/v1/guardian/requests", tags: ["guardian"], operationId: "createGuardianRequest",
    auth: "public", idempotent: true, sensitiveResponse: true,
    rateLimit: [{ scope: "ip", limit: 5, windowSeconds: 3600 }],
    summary:
      "A young person aged 13 to 17 asks a guardian to approve. Emails the guardian a one-time approval code. Stores no account. Answers the same whether or not the guardian email has an account.",
    request: { headers: idempotency, body: json(CreateGuardianRequestBody) },
    responses: {
      200: { description: "Request created", ...json(GuardianRequestCreated) },
      ...publicErrors,
      422: err("UNDER_13 (waitlist only), NOT_A_MINOR (18 or older) or EMAIL_NOT_ALLOWED"),
    },
  },
  {
    method: "get", path: "/v1/guardian/requests/status", tags: ["guardian"], operationId: "getGuardianRequestStatus",
    auth: "public", idempotent: false,
    rateLimit: [{ scope: "ip", limit: 120, windowSeconds: 600 }],
    summary: "Has the guardian approved yet? The X-Guardian-Pairing header carries '<requestId>.<secret>'.",
    request: { headers: z.object({ "x-guardian-pairing": z.string().min(20).max(200) }) },
    responses: { 200: { description: "Status", ...json(GuardianRequestStatus) }, ...publicErrors, 422: err("GUARDIAN_PAIRING_INVALID") },
  },
  {
    method: "post", path: "/v1/guardian/approve", tags: ["guardian"], operationId: "approveGuardianRequest",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 10, windowSeconds: 3600 }, { scope: "ip", limit: 20, windowSeconds: 3600 }],
    summary:
      "The guardian, signed in with the email the code was sent to, approves. The code, the email and the notice version must all match. 5 wrong tries lock the code.",
    request: { headers: idempotency, body: json(GuardianApproveBody) },
    responses: {
      200: { description: "Approved", ...json(GuardianApproved) },
      ...authErrors,
      409: err("GUARDIAN_NOTICE_OUTDATED"),
      410: err("GUARDIAN_REQUEST_EXPIRED"),
      422: err("GUARDIAN_CODE_INVALID, GUARDIAN_NOT_ADULT or GUARDIAN_SAME_PERSON"),
    },
  },
  {
    method: "post", path: "/v1/guardian/decline", tags: ["guardian"], operationId: "declineGuardianRequest",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 10, windowSeconds: 3600 }],
    summary: "The guardian says no. The pending request is erased at once.",
    request: { headers: idempotency, body: json(GuardianDeclineBody) },
    responses: { 200: { description: "Declined", ...json(z.object({ declined: z.boolean() })) }, ...authErrors, 422: err("GUARDIAN_CODE_INVALID") },
  },
  {
    method: "get", path: "/v1/guardian/children", tags: ["guardian"], operationId: "listGuardianChildren",
    auth: "user", idempotent: false, security: bearer,
    summary: "The young people this person has approved.",
    responses: { 200: { description: "Children", ...json(GuardianChildList) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/guardian/children/{childId}/summary", tags: ["guardian"], operationId: "getGuardianChildSummary",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 60, windowSeconds: 600 }],
    summary: "Study hours, lamps and last active. Never messages, posts or answers.",
    request: { params: childParam },
    responses: { 200: { description: "Summary", ...json(GuardianChildSummary) }, ...authErrors, 404: err("GUARDIAN_LINK_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/guardian/children/{childId}/pause", tags: ["guardian"], operationId: "pauseGuardianChild",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 20, windowSeconds: 3600 }],
    summary: "Pause the account: the child is signed out and cannot sign in until it is resumed.",
    request: { params: childParam, headers: idempotency },
    responses: { 200: { description: "Paused", ...json(GuardianChild) }, ...authErrors, 404: err("GUARDIAN_LINK_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/guardian/children/{childId}/resume", tags: ["guardian"], operationId: "resumeGuardianChild",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 20, windowSeconds: 3600 }],
    summary: "Resume a paused account.",
    request: { params: childParam, headers: idempotency },
    responses: { 200: { description: "Resumed", ...json(GuardianChild) }, ...authErrors, 404: err("GUARDIAN_LINK_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/guardian/children/{childId}/delete", tags: ["guardian"], operationId: "deleteGuardianChild",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 5, windowSeconds: 3600 }],
    summary:
      "Withdraw consent and delete the child's account (7-day grace like any deletion; the account is closed at once). Needs the emailed code (OTP purpose guardian_action).",
    request: { params: childParam, headers: idempotency, body: json(GuardianDeleteChildBody) },
    responses: {
      200: { description: "Scheduled", ...json(GuardianDeleteChildResult) },
      ...authErrors,
      404: err("GUARDIAN_LINK_NOT_FOUND"),
      422: err("OTP_INVALID, OTP_EXPIRED or OTP_LOCKED"),
    },
  },
  {
    method: "get", path: "/v1/me/guardian", tags: ["guardian"], operationId: "getMyGuardian",
    auth: "user", idempotent: false, security: bearer,
    summary: "For an under-18 account: has a guardian approved, and until when the account is restricted.",
    responses: { 200: { description: "Guardian state", ...json(MyGuardian) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/guardian/{childId}", tags: ["guardian", "desk"], operationId: "deskGuardianLink",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: [{ scope: "user", limit: 120, windowSeconds: 600 }],
    summary: "Guardian link state for a child account (SUPPORT_AGENT or ADMIN). No guardian email or name.",
    request: { params: childParam },
    responses: { 200: { description: "Link", ...json(DeskGuardianLink) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/guardian/{childId}/revoke", tags: ["guardian", "desk"], operationId: "deskGuardianRevoke",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: [{ scope: "user", limit: 30, windowSeconds: 600 }],
    summary: "Revoke a guardian link on the guardian's request: the child's account is closed and scheduled for deletion. Audited with the reason.",
    request: { params: childParam, headers: idempotency, body: json(DeskGuardianRevokeBody) },
    responses: { 200: { description: "Revoked", ...json(DeskGuardianLink) }, ...authErrors, 404: err("GUARDIAN_LINK_NOT_FOUND") },
  },
];
