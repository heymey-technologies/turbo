import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import { ContentCoverage, ContentPublishBody, ContentPublishResult } from "./desk-ops-content.js";
import type { HmRoute } from "./common.js";
import {
  AuditExport,
  AuditExportQuery,
  BuildMocksBody,
  BuildMocksResult,
  MockCoverage,
  ChallengeBody,
  ChallengePatchBody,
  SeasonChallenge,
  SeasonChallengeList,
  DeskGrowthInsights,
  EmailUsage,
  FinanceAttention,
  FinanceDetail,
  FinanceExport,
  FinancePaymentPage,
  FinancePaymentsQuery,
  FinanceRangeQuery,
  FinanceReconciliation,
  FinanceSummary,
  GrowthRangeQuery,
  InstitutionOnboarding,
  InviteAccepted,
  InviteBody,
  InvitePreview,
  InvitePreviewBody,
  InviteRevoked,
  InviteSent,
  OnboardInstitutionBody,
  OnboardInstitutionResult,
  RefundBody,
  RefundResult,
  RoleMatrix,
  RolePermissionsSet,
  SetRolePermissionsBody,
  SetStaffEnabledBody,
  StaffEnabledSet,
} from "./desk-ops.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const inst = z.object({ institutionId: z.uuid() });
const invite = inst.extend({ inviteId: z.uuid() });
const purchase = z.object({ purchaseId: z.uuid() });
const challenge = z.object({ challengeId: z.uuid() });

/** r22 Desk operations. Roles are checked on the server in each controller; the contract only says who may sign in. */
export const deskOpsRoutes: HmRoute[] = [
  // ---- Growth
  {
    method: "get", path: "/v1/desk/growth/insights", tags: ["desk"], operationId: "getDeskGrowthInsights",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Desk Growth cards for 7, 30 or 90 days: sign-ups, activation, active learners by track, mocks, retention cohorts, referrals, Pro conversion, feed. Aggregates only; a card that cannot be read comes back with ok=false and the rest still load. Role OPS, FINANCE or ADMIN.",
    request: { query: GrowthRangeQuery },
    responses: { 200: { description: "Cards", ...json(DeskGrowthInsights) }, ...authErrors },
  },
  // ---- Exam Hall mock builder (R25)
  {
    method: "get", path: "/v1/desk/ops/mocks", tags: ["ops", "desk"], operationId: "deskMockCoverage",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Per published exam: the paper pattern against the published question pool, live mocks and what is missing. Role OPS or ADMIN.",
    responses: { 200: { description: "Coverage", ...json(MockCoverage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/ops/mocks/build", tags: ["ops", "desk"], operationId: "deskBuildMocks",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Build or top up auto mocks from published questions, for one exam or all. done=false means call again. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, body: json(BuildMocksBody) },
    responses: { 200: { description: "Built", ...json(BuildMocksResult) }, ...authErrors },
  },
  // ---- Ops: Content coverage (R30)
  {
    method: "get", path: "/v1/desk/ops/content-coverage", tags: ["ops", "desk"], operationId: "deskContentCoverage",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Per exam: topics, topics with lessons, topics with three or more published questions, official paper drafts (pending, auto-checked, approved) and published previous-year questions, sorted by the largest gap. Role OPS or ADMIN.",
    responses: { 200: { description: "Coverage", ...json(ContentCoverage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/ops/content-publish", tags: ["ops", "desk"], operationId: "deskContentPublish",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Publish, for one exam and in chunks, official-syllabus topics held for review (OPS or ADMIN), or lessons and practice questions waiting in review (ADMIN only). Questions stay labelled \"Practice set, not official\". The changed ids go to the Automation log, which can undo them. Audited.",
    request: { headers: idempotency, body: json(ContentPublishBody) },
    responses: { 200: { description: "Chunk result", ...json(ContentPublishResult) }, ...authErrors },
  },
  // ---- Finance
  {
    method: "get", path: "/v1/desk/finance/payments", tags: ["billing", "desk"], operationId: "listFinancePayments",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(240, 600),
    summary: "Razorpay payments, newest first, filtered by status, plan and date, paged by cursor. Role FINANCE or ADMIN.",
    request: { query: FinancePaymentsQuery },
    responses: { 200: { description: "Page", ...json(FinancePaymentPage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/finance/payments/{purchaseId}", tags: ["billing", "desk"], operationId: "getFinancePayment",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(240, 600),
    summary: "One payment with its invoice, access, subscription and refunds. Role FINANCE or ADMIN.",
    request: { params: purchase },
    responses: { 200: { description: "Detail", ...json(FinanceDetail) }, ...authErrors, 404: err("PAYMENT_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/finance/payments/{purchaseId}/refund", tags: ["billing", "desk"], operationId: "refundFinancePayment",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Refund a payment through Razorpay (server side). Follows the documented rule: double charge or not delivered in full; Sparks only when the law requires; other reasons are Admin only. Audited.",
    request: { headers: idempotency, params: purchase, body: json(RefundBody) },
    responses: { 200: { description: "Refund accepted by Razorpay", ...json(RefundResult) }, ...authErrors, 404: err("PAYMENT_NOT_FOUND"), 409: err("REFUND_NOT_ALLOWED"), 502: err("REFUND_FAILED") },
  },
  {
    method: "get", path: "/v1/desk/finance/summary", tags: ["billing", "desk"], operationId: "getFinanceSummary",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Revenue for a date range: gross, refunded, kept, and by product. Default: last 30 days. Role FINANCE or ADMIN.",
    request: { query: FinanceRangeQuery },
    responses: { 200: { description: "Summary", ...json(FinanceSummary) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/finance/attention", tags: ["billing", "desk"], operationId: "getFinanceAttention",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Payments that need a person: stuck pending, recently failed, refunds Razorpay did not accept. Role FINANCE or ADMIN.",
    responses: { 200: { description: "Items", ...json(FinanceAttention) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/finance/reconciliation", tags: ["billing", "desk"], operationId: "getFinanceReconciliation",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(30, 600),
    summary: "Compares recorded Razorpay payments with the access learners hold: paid without access, refunded still active, stuck. Role FINANCE or ADMIN.",
    request: { query: FinanceRangeQuery },
    responses: { 200: { description: "Report", ...json(FinanceReconciliation) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/finance/export", tags: ["billing", "desk"], operationId: "exportFinancePayments",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(10, 600),
    summary: "CSV of paid and refunded payments in a date range. Role FINANCE or ADMIN. Audited.",
    request: { query: FinanceRangeQuery },
    responses: { 200: { description: "CSV text", ...json(FinanceExport) }, ...authErrors },
  },
  // ---- Institution onboarding
  {
    method: "post", path: "/v1/desk/institutions/onboard", tags: ["institutions", "desk"], operationId: "onboardDeskInstitution",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Role ADMIN. Create an institution with its administrator contact, optional first seat plan and mentors, and email each invitation with a single-use, expiring set-up link. Audited.",
    request: { headers: idempotency, body: json(OnboardInstitutionBody) },
    responses: { 200: { description: "Created", ...json(OnboardInstitutionResult) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/institutions/{institutionId}/onboarding", tags: ["institutions", "desk"], operationId: "getDeskInstitutionOnboarding",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Onboarding status (invited, accepted, active) and the invitations of one institution.",
    request: { params: inst },
    responses: { 200: { description: "Status", ...json(InstitutionOnboarding) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/invites", tags: ["institutions", "desk"], operationId: "inviteDeskInstitutionPerson",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Invite an administrator (ADMIN only) or a mentor by email. Audited.",
    request: { headers: idempotency, params: inst, body: json(InviteBody) },
    responses: { 200: { description: "Invited", ...json(InviteSent) }, ...authErrors, 404: err("INSTITUTION_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/invites/{inviteId}/resend", tags: ["institutions", "desk"], operationId: "resendDeskInstitutionInvite",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Send the invitation again with a fresh link. The earlier link stops working. Audited.",
    request: { headers: idempotency, params: invite },
    responses: { 200: { description: "Sent", ...json(InviteSent) }, ...authErrors, 404: err("INVITE_INVALID"), 409: err("INVITE_ALREADY_USED") },
  },
  {
    method: "post", path: "/v1/desk/institutions/{institutionId}/invites/{inviteId}/revoke", tags: ["institutions", "desk"], operationId: "revokeDeskInstitutionInvite",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Cancel an invitation; its link stops working. Audited.",
    request: { headers: idempotency, params: invite },
    responses: { 200: { description: "Revoked", ...json(InviteRevoked) }, ...authErrors, 404: err("INVITE_INVALID") },
  },
  {
    method: "post", path: "/v1/institution-invites/preview", tags: ["institutions"], operationId: "previewInstitutionInvite",
    auth: "public", idempotent: false, rateLimit: [{ scope: "ip", limit: 20, windowSeconds: 600 }],
    summary: "What the set-up page shows before sign-in: the institution, the role and a masked email. The token is in the body, never the URL.",
    request: { body: json(InvitePreviewBody) },
    responses: { 200: { description: "Preview", ...json(InvitePreview) }, 400: err("Validation failed"), 404: err("INVITE_INVALID"), 410: err("INVITE_EXPIRED"), 429: err("Rate limited") },
  },
  {
    method: "post", path: "/v1/institution-invites/accept", tags: ["institutions"], operationId: "acceptInstitutionInvite",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 600),
    summary: "The signed-in invitee accepts. The signed-in email must be the invited one. Works once.",
    request: { headers: idempotency, body: json(InvitePreviewBody) },
    responses: { 200: { description: "Accepted", ...json(InviteAccepted) }, ...authErrors, 404: err("INVITE_INVALID"), 409: err("INVITE_ALREADY_USED"), 410: err("INVITE_EXPIRED") },
  },
  // ---- Role permissions and staff status
  {
    method: "get", path: "/v1/desk/admin/role-permissions", tags: ["roles", "desk"], operationId: "getRoleMatrix",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Role definitions: the catalogue of permissions and what each role holds. Role ADMIN.",
    responses: { 200: { description: "Matrix", ...json(RoleMatrix) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/admin/role-permissions", tags: ["roles", "desk"], operationId: "setRolePermissions",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Replace what one role may do. Admin always keeps staff management and audit access. Role ADMIN. Audited with before and after.",
    request: { headers: idempotency, body: json(SetRolePermissionsBody) },
    responses: { 200: { description: "Saved", ...json(RolePermissionsSet) }, ...authErrors, 422: err("PERMISSION_INVALID") },
  },
  {
    method: "post", path: "/v1/desk/admin/staff/status", tags: ["roles", "desk"], operationId: "setStaffEnabled",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Switch a staff member off or on. Switching off ends their Desk sessions. Never yourself, never the last Admin. Role ADMIN. Audited.",
    request: { headers: idempotency, body: json(SetStaffEnabledBody) },
    responses: { 200: { description: "Changed", ...json(StaffEnabledSet) }, ...authErrors, 409: err("SELF_LOCKOUT or LAST_ADMIN") },
  },
  {
    method: "get", path: "/v1/desk/admin/email-usage", tags: ["desk"], operationId: "getEmailUsage",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(60, 600),
    summary: "Emails and codes sent today and over 7 days per provider (Brevo, SMTP), quota used and left, split by purpose, the code abuse guard numbers and the last 20 failures (error codes only). Never an address, a code or a key. Role ADMIN. Response is Cache-Control: private, no-store.",
    responses: { 200: { description: "Usage", ...json(EmailUsage) }, ...authErrors },
  },
  // ---- Audit export
  {
    method: "get", path: "/v1/desk/admin/audit/export", tags: ["audit", "desk"], operationId: "exportAudit",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(10, 600),
    summary: "CSV of audit entries matching the filters (up to 5,000, newest first). Role ADMIN. The export itself is audited.",
    request: { query: AuditExportQuery },
    responses: { 200: { description: "CSV text", ...json(AuditExport) }, ...authErrors },
  },
  // ---- Seasonal challenges
  {
    method: "get", path: "/v1/desk/challenges", tags: ["expo", "desk"], operationId: "listSeasonChallenges",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Seasonal challenges with live attempt, pass and code counts. Role OPS, PUBLISHER or ADMIN.",
    responses: { 200: { description: "Challenges", ...json(SeasonChallengeList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/challenges", tags: ["expo", "desk"], operationId: "createSeasonChallenge",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Create a draft challenge for any season, event or venue. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, body: json(ChallengeBody) },
    responses: { 200: { description: "Created", ...json(SeasonChallenge) }, ...authErrors, 409: err("CHALLENGE_PREFIX_TAKEN") },
  },
  {
    method: "post", path: "/v1/desk/challenges/{challengeId}", tags: ["expo", "desk"], operationId: "updateSeasonChallenge",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Change a challenge's settings. An archived challenge is locked; a live one keeps its code prefix. Role OPS or ADMIN. Audited with before and after.",
    request: { headers: idempotency, params: challenge, body: json(ChallengePatchBody) },
    responses: { 200: { description: "Updated", ...json(SeasonChallenge) }, ...authErrors, 404: err("CHALLENGE_NOT_FOUND"), 409: err("CHALLENGE_LOCKED or CHALLENGE_PREFIX_TAKEN") },
  },
  {
    method: "post", path: "/v1/desk/challenges/{challengeId}/publish", tags: ["expo", "desk"], operationId: "publishSeasonChallenge",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Publish: needs enough active questions in its set. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, params: challenge },
    responses: { 200: { description: "Published", ...json(SeasonChallenge) }, ...authErrors, 404: err("CHALLENGE_NOT_FOUND"), 409: err("CHALLENGE_NOT_READY or CHALLENGE_LOCKED") },
  },
  {
    method: "post", path: "/v1/desk/challenges/{challengeId}/archive", tags: ["expo", "desk"], operationId: "archiveSeasonChallenge",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Archive a challenge: learners can no longer start it. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, params: challenge },
    responses: { 200: { description: "Archived", ...json(SeasonChallenge) }, ...authErrors, 404: err("CHALLENGE_NOT_FOUND") },
  },
];
