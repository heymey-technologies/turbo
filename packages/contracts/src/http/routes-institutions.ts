import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  AddInstitutionAdminBody,
  BatchProgress,
  BatchProgressExport,
  BatchRow,
  CreateBatchBody,
  CreateInstitutionBody,
  CreateSeatPlanBody,
  InstituteCodeBody,
  InstitutePreview,
  InstitutionDetail,
  InstitutionList,
  InstitutionOk,
  JoinInstituteBody,
  LeaveInstituteResult,
  MyInstituteResponse,
  RotateInviteBody,
  SeatPlanCheckout,
  SeatPlanCheckoutBody,
  SeatPlanRow,
  UpdateBatchBody,
  UpdateInstitutionBody,
} from "./institutions.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const inst = z.object({ institutionId: z.uuid() });
const instBatch = inst.extend({ batchId: z.uuid() });

/** Institutions and seat plans (plan v2 Phase 8). Learner routes first, then Desk. */
export const institutionRoutes: HmRoute[] = [
  {
    method: "post", path: "/v1/institutes/preview", tags: ["institutions"], operationId: "previewInstituteCode",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(20, 3600),
    summary: "Look up an institute code: which institute and batch it is for, and exactly what would be shared. Nothing is joined.",
    request: { body: json(InstituteCodeBody) },
    responses: { 200: { description: "Preview", ...json(InstitutePreview) }, ...authErrors, 404: err("INSTITUTE_CODE_INVALID") },
  },
  {
    method: "post", path: "/v1/institutes/join", tags: ["institutions"], operationId: "joinInstitute",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 3600),
    summary: "Join a batch with an institute code. Needs consent = true and the current notice version. Sharing starts only now.",
    request: { headers: idempotency, body: json(JoinInstituteBody) },
    responses: {
      200: { description: "Joined", ...json(MyInstituteResponse) },
      ...authErrors,
      404: err("INSTITUTE_CODE_INVALID"),
      409: err("INSTITUTE_ALREADY_JOINED, INSTITUTE_NOTICE_CHANGED, INSTITUTE_NO_SEATS or INSTITUTION_SUSPENDED"),
    },
  },
  {
    method: "get", path: "/v1/me/institute", tags: ["institutions"], operationId: "getMyInstitute",
    auth: "user", idempotent: false, security: bearer,
    summary: "My institute batch and what it can see, or null when I am not in one.",
    responses: { 200: { description: "My institute", ...json(MyInstituteResponse) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/institute/leave", tags: ["institutions"], operationId: "leaveInstitute",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 3600),
    summary: "Leave my institute batch. Sharing stops at once and the institute seat's Pro ends.",
    request: { headers: idempotency },
    responses: { 200: { description: "Left", ...json(LeaveInstituteResult) }, ...authErrors },
  },

  // ---------------------------------------------------------------- Desk
  {
    method: "get", path: "/v1/desk/institutions", tags: ["institutions", "desk"], operationId: "listDeskInstitutions",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "ADMIN: every institution. INSTITUTION_ADMIN: only the institutions they administer.",
    responses: { 200: { description: "Institutions", ...json(InstitutionList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/institutions", tags: ["institutions", "desk"], operationId: "createDeskInstitution",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Role ADMIN. Create an institution. Audited.",
    request: { headers: idempotency, body: json(CreateInstitutionBody) },
    responses: { 200: { description: "Created", ...json(InstitutionDetail) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/institutions/{institutionId}", tags: ["institutions", "desk"], operationId: "getDeskInstitution",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Batches, seat plans, seat usage and admins. ADMIN, or an INSTITUTION_ADMIN of this institution.",
    request: { params: inst },
    responses: { 200: { description: "Institution", ...json(InstitutionDetail) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}", tags: ["institutions", "desk"], operationId: "updateDeskInstitution",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Role ADMIN. Edit contact details or suspend or reactivate. Suspending ends no seat; it stops new joins. Audited.",
    request: { headers: idempotency, params: inst, body: json(UpdateInstitutionBody) },
    responses: { 200: { description: "Updated", ...json(InstitutionDetail) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/batches", tags: ["institutions", "desk"], operationId: "createDeskBatch",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Create a batch with its first invite code. ADMIN, or an INSTITUTION_ADMIN of this institution. Audited.",
    request: { headers: idempotency, params: inst, body: json(CreateBatchBody) },
    responses: { 200: { description: "Created", ...json(BatchRow) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/batches/{batchId}", tags: ["institutions", "desk"], operationId: "updateDeskBatch",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Rename, change the exam date, or archive a batch. Archiving revokes its invite code. Audited.",
    request: { headers: idempotency, params: instBatch, body: json(UpdateBatchBody) },
    responses: { 200: { description: "Updated", ...json(BatchRow) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/batches/{batchId}/invite", tags: ["institutions", "desk"], operationId: "rotateDeskBatchInvite",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Make a new invite code for a batch. The old one stops working. Audited.",
    request: { headers: idempotency, params: instBatch, body: json(RotateInviteBody) },
    responses: { 200: { description: "Rotated", ...json(BatchRow) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/seat-plans", tags: ["institutions", "desk"], operationId: "createDeskSeatPlan",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Role ADMIN. Record a seat plan after an invoice or offline payment. Audited. Price falls back to seats x the Desk default seat price.",
    request: { headers: idempotency, params: inst, body: json(CreateSeatPlanBody) },
    responses: { 200: { description: "Created", ...json(SeatPlanRow) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/institutes/{institutionId}/seat-plans/checkout", tags: ["institutions", "billing"], operationId: "checkoutSeatPlan",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(10, 600),
    summary:
      "INSTITUTION_ADMIN of this institution, or ADMIN. Creates a Razorpay order for seats x months at the Desk seat price (never an amount from the app). " +
      "The plan stays pending, with no seats, until the payment is confirmed; then it starts and a receipt is issued to the institution. The buyer gets no Pro.",
    request: { headers: idempotency, params: inst, body: json(SeatPlanCheckoutBody) },
    responses: {
      200: { description: "Order for Razorpay Checkout", ...json(SeatPlanCheckout) },
      ...authErrors,
      400: err("Validation failed, or SEAT_PLAN_INVALID"),
      404: err("INSTITUTION_NOT_FOUND"),
      503: err("PAYMENTS_NOT_SET_UP (also when no seat price is set)"),
    },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/seat-plans/{planId}/cancel", tags: ["institutions", "desk"], operationId: "cancelDeskSeatPlan",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Role ADMIN. Cancel a seat plan: its seats are removed and their Pro from the seat is revoked. Audited.",
    request: { headers: idempotency, params: inst.extend({ planId: z.uuid() }) },
    responses: { 200: { description: "Cancelled", ...json(InstitutionOk) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/admins", tags: ["institutions", "desk"], operationId: "addDeskInstitutionAdmin",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Role ADMIN. Make a person an admin of this institution only. Audited.",
    request: { headers: idempotency, params: inst, body: json(AddInstitutionAdminBody) },
    responses: { 200: { description: "Added", ...json(InstitutionOk) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/admins/{userId}/remove", tags: ["institutions", "desk"], operationId: "removeDeskInstitutionAdmin",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Role ADMIN. Take away a person's admin access to this institution. Audited.",
    request: { headers: idempotency, params: inst.extend({ userId: z.uuid() }) },
    responses: { 200: { description: "Removed", ...json(InstitutionOk) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/seats/{seatId}/remove", tags: ["institutions", "desk"], operationId: "removeDeskSeat",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Remove a learner's seat. ADMIN, or an INSTITUTION_ADMIN of this institution. Sharing stops and the seat's Pro is revoked. Audited.",
    request: { headers: idempotency, params: inst.extend({ seatId: z.uuid() }) },
    responses: { 200: { description: "Removed", ...json(InstitutionOk) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "get", path: "/v1/desk/institutions/{institutionId}/batches/{batchId}/progress", tags: ["institutions", "desk"], operationId: "getDeskBatchProgress",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(60, 600),
    summary: "This week's batch totals and one row per learner who agreed to share. Display names only. Audited.",
    request: { params: instBatch },
    responses: { 200: { description: "Progress", ...json(BatchProgress) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "get", path: "/v1/desk/institutions/{institutionId}/batches/{batchId}/export", tags: ["institutions", "desk"], operationId: "exportDeskBatchProgress",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(10, 600),
    summary: "The same progress as plain-text CSV: consenting learners only, display names only. Audited.",
    request: { params: instBatch },
    responses: { 200: { description: "CSV", ...json(BatchProgressExport) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
];
