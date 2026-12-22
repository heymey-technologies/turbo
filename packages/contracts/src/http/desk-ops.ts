import { z } from "../zod.js";
import { Role } from "./reference.js";

/** r22 Desk operations: Growth cards, Finance, institution onboarding, role permissions, seasonal challenges. */

// ---------------------------------------------------------------------------------------------------- Growth

export const GrowthRangeQuery = z.object({ days: z.coerce.number().int().optional() }).openapi("GrowthRangeQuery");

export const GrowthCard = z
  .object({
    key: z.string(),
    ok: z.boolean(),
    /** Plain-words reason when ok is false; the other cards are unaffected. */
    reason: z.string().nullable(),
    /** Card figures. Shapes per key are documented in the Desk Growth screen; every rate may be null (no base yet). */
    data: z.record(z.string(), z.unknown()).nullable(),
  })
  .openapi("GrowthCard");

export const DeskGrowthInsights = z
  .object({ range: z.number().int(), days: z.array(z.string()), cards: z.array(GrowthCard), generatedAt: z.iso.datetime() })
  .openapi("DeskGrowthInsights");

// ---------------------------------------------------------------------------------------------------- Finance

/** goodwill: any amount, the learner keeps the time paid for. other: Admin only. */
export const RefundReason = z.enum(["duplicate_charge", "not_delivered", "legal", "goodwill", "other"]).openapi("RefundReason");

export const FinancePayment = z
  .object({
    id: z.uuid(),
    userId: z.uuid(),
    email: z.string().nullable(),
    productId: z.string(),
    productTitle: z.string(),
    productKind: z.string(),
    orderId: z.string(),
    paymentId: z.string().nullable(),
    amountPaise: z.number().int().nullable(),
    refundedPaise: z.number().int(),
    status: z.string(),
    createdAt: z.iso.datetime(),
    paidAt: z.iso.datetime().nullable(),
    invoiceNumber: z.string().nullable(),
  })
  .openapi("FinancePayment");

export const FinancePaymentsQuery = z.object({
  status: z.enum(["pending", "paid", "refunded", "failed"]).optional(),
  plan: z.string().max(40).optional(),
  from: z.iso.datetime().optional(),
  to: z.iso.datetime().optional(),
  before: z.uuid().optional(),
  limit: z.coerce.number().int().min(1).max(100).default(25),
});

export const FinancePaymentPage = z.object({ items: z.array(FinancePayment), nextBefore: z.string().nullable() }).openapi("FinancePaymentPage");

export const FinanceRefund = z
  .object({
    id: z.uuid(),
    amountPaise: z.number().int(),
    reason: z.string(),
    note: z.string(),
    status: z.string(),
    razorpayRefundId: z.string().nullable(),
    createdAt: z.iso.datetime(),
  })
  .openapi("FinanceRefund");

export const FinanceDetail = z
  .object({
    payment: FinancePayment,
    invoice: z.object({ id: z.uuid(), number: z.string(), totalPaise: z.number().int() }).nullable(),
    entitlement: z.object({ kind: z.string(), startsAt: z.iso.datetime(), endsAt: z.iso.datetime().nullable(), revokedAt: z.iso.datetime().nullable() }).nullable(),
    subscription: z.object({ razorpaySubscriptionId: z.string(), status: z.string() }).nullable(),
    refunds: z.array(FinanceRefund),
    /** What the documented refund rule allows right now, in plain words. */
    refundHint: z.string(),
  })
  .openapi("FinanceDetail");

export const RefundBody = z
  .object({
    /** Omit for the whole remaining amount. */
    amountPaise: z.int().min(1).max(100_000_00).optional(),
    reason: RefundReason,
    note: z.string().trim().min(5).max(300),
  })
  .strict()
  .openapi("RefundBody");

export const RefundResult = z.object({ refundId: z.uuid(), status: z.literal("processed"), amountPaise: z.number().int() }).openapi("RefundResult");

export const FinanceRangeQuery = z.object({ from: z.iso.datetime().optional(), to: z.iso.datetime().optional() });

export const FinanceSummary = z
  .object({
    from: z.iso.datetime(),
    to: z.iso.datetime(),
    count: z.number().int(),
    grossPaise: z.number().int(),
    refundedPaise: z.number().int(),
    keptPaise: z.number().int(),
    lines: z.array(z.object({ productId: z.string(), title: z.string(), count: z.number().int(), grossPaise: z.number().int(), refundedPaise: z.number().int(), keptPaise: z.number().int() })),
  })
  .openapi("FinanceSummary");

export const FinanceAttention = z
  .object({
    items: z.array(
      z.object({
        kind: z.enum(["pending_stuck", "failed_recent", "refund_failed", "paid_without_access", "refunded_still_active"]),
        purchaseId: z.uuid(),
        title: z.string(),
        amountPaise: z.number().int().nullable(),
        at: z.iso.datetime(),
      }),
    ),
  })
  .openapi("FinanceAttention");

export const FinanceReconciliation = z
  .object({
    checked: z.number().int(),
    matched: z.number().int(),
    issues: z.array(z.object({ purchaseId: z.uuid(), orderId: z.string(), problem: z.string(), detail: z.string() })),
  })
  .openapi("FinanceReconciliation");

export const FinanceExport = z.object({ filename: z.string(), rows: z.number().int(), csv: z.string() }).openapi("FinanceExport");

// ---------------------------------------------------------------------------------------------------- Institution onboarding

export const InviteRole = z.enum(["INSTITUTION_ADMIN", "MENTOR"]).openapi("InstitutionInviteRole");
export const InstitutionInviteStatusEnum = z.enum(["invited", "accepted", "revoked", "expired"]).openapi("InstitutionInviteStatus");
const Email = z.string().trim().toLowerCase().pipe(z.email().max(254));

export const InstitutionInvite = z
  .object({
    id: z.uuid(),
    email: z.string(),
    contactName: z.string().nullable(),
    role: InviteRole,
    status: InstitutionInviteStatusEnum,
    createdAt: z.iso.datetime(),
    expiresAt: z.iso.datetime(),
    lastSentAt: z.iso.datetime().nullable(),
    sendCount: z.number().int(),
    acceptedAt: z.iso.datetime().nullable(),
  })
  .openapi("InstitutionInvite");

export const InviteBody = z
  .object({ email: Email, contactName: z.string().trim().min(2).max(120).nullable().optional(), role: InviteRole })
  .strict()
  .openapi("InstitutionInviteBody");

export const InviteSent = z.object({ invite: InstitutionInvite, delivered: z.boolean() }).openapi("InstitutionInviteSent");
export const InviteRevoked = z.object({ revoked: z.boolean() }).openapi("InstitutionInviteRevoked");

export const OnboardingStatus = z.enum(["not_invited", "invited", "accepted", "active"]).openapi("InstitutionOnboardingStatus");
export const InstitutionOnboarding = z.object({ status: OnboardingStatus, invites: z.array(InstitutionInvite) }).openapi("InstitutionOnboarding");

export const OnboardInstitutionBody = z
  .object({
    name: z.string().trim().min(2).max(120),
    type: z.enum(["school", "college", "coaching"]),
    contactName: z.string().trim().min(2).max(120),
    contactEmail: Email,
    contactPhone: z.string().trim().min(6).max(20).nullable().optional(),
    seatPlan: z
      .object({
        seats: z.int().min(1).max(100_000),
        startsAt: z.iso.datetime(),
        endsAt: z.iso.datetime(),
        pricePaise: z.int().min(0).max(10_000_000_000).optional(),
        invoiceRef: z.string().trim().min(2).max(60),
      })
      .optional(),
    /** The admin contact is always invited as the institution administrator; add teachers or mentors here. */
    mentors: z.array(z.object({ email: Email, contactName: z.string().trim().min(2).max(120).nullable().optional() })).max(10).default([]),
  })
  .strict()
  .openapi("OnboardInstitutionBody");

export const OnboardInstitutionResult = z
  .object({
    institutionId: z.uuid(),
    seatPlanCreated: z.boolean(),
    invites: z.array(InviteSent),
  })
  .openapi("OnboardInstitutionResult");

export const InvitePreviewBody = z.object({ token: z.string().min(20).max(200) }).strict().openapi("InvitePreviewBody");
export const InvitePreview = z
  .object({ institutionName: z.string(), role: InviteRole, emailHint: z.string(), expiresAt: z.iso.datetime() })
  .openapi("InvitePreview");
export const InviteAccepted = z.object({ institutionId: z.uuid(), role: InviteRole }).openapi("InviteAccepted");

// ---------------------------------------------------------------------------------------------------- Role permissions and staff status

export const PermissionDef = z.object({ key: z.string(), label: z.string(), group: z.string() }).openapi("PermissionDef");
export const RoleMatrix = z
  .object({
    permissions: z.array(PermissionDef),
    roles: z.array(z.object({ role: Role, permissions: z.array(z.string()) })),
  })
  .openapi("RoleMatrix");
export const SetRolePermissionsBody = z
  .object({ role: Role, permissions: z.array(z.string().max(40)).max(60) })
  .strict()
  .openapi("SetRolePermissionsBody");
export const RolePermissionsSet = z.object({ role: Role, permissions: z.array(z.string()) }).openapi("RolePermissionsSet");
export const SetStaffEnabledBody = z
  .object({ userId: z.uuid(), enabled: z.boolean(), reason: z.string().trim().min(3).max(200).nullable().optional() })
  .strict()
  .openapi("SetStaffEnabledBody");
export const StaffEnabledSet = z.object({ changed: z.boolean() }).openapi("StaffEnabledSet");

// ---------------------------------------------------------------------------------------------------- Audit export

export const AuditExportQuery = z.object({
  action: z.string().max(64).optional(),
  actorId: z.uuid().optional(),
  entityType: z.string().max(40).optional(),
  severity: z.enum(["info", "notice", "warning", "critical"]).optional(),
  q: z.string().max(80).optional(),
  from: z.iso.datetime().optional(),
  to: z.iso.datetime().optional(),
});
export const AuditExport = z.object({ filename: z.string(), rows: z.number().int(), truncated: z.boolean(), csv: z.string() }).openapi("AuditExport");

// ---------------------------------------------------------------------------------------------------- Seasonal challenges

export const ChallengeStatus = z.enum(["draft", "live", "archived"]).openapi("ChallengeStatus");
export const ChallengePhase = z.enum(["draft", "scheduled", "running", "ended", "archived"]).openapi("ChallengePhase");

export const ChallengeSettings = z.object({
  name: z.string().trim().min(3).max(80),
  venueTag: z.string().trim().min(1).max(40),
  startsAt: z.iso.datetime(),
  endsAt: z.iso.datetime(),
  passPercent: z.int().min(1).max(100),
  questionCount: z.int().min(3).max(50),
  timeLimitSeconds: z.int().min(15).max(3600),
  blockScreenshots: z.boolean(),
  maxLeaves: z.int().min(0).max(10),
  codePrefix: z.string().trim().toUpperCase().regex(/^[A-Z]{2,6}$/),
});

export const ChallengeBody = ChallengeSettings.strict().openapi("ChallengeBody");
export const ChallengePatchBody = ChallengeSettings.partial().strict().refine((b) => Object.keys(b).length > 0, { message: "Nothing to change" }).openapi("ChallengePatchBody");

export const SeasonChallenge = ChallengeSettings.extend({
  id: z.uuid(),
  slug: z.string(),
  setName: z.string(),
  status: ChallengeStatus,
  phase: ChallengePhase,
  activeQuestions: z.number().int(),
  /** Live counts from real attempts. */
  started: z.number().int(),
  submitted: z.number().int(),
  passed: z.number().int(),
  codesIssued: z.number().int(),
  codesRedeemed: z.number().int(),
}).openapi("SeasonChallenge");

export const SeasonChallengeList = z.object({ items: z.array(SeasonChallenge) }).openapi("SeasonChallengeList");

export const ChallengeCodeLookupQuery = z.object({ code: z.string().trim().min(3).max(20) });

/** Exam Hall mock builder (R25): per exam, the pattern against the published question pool. */
export const MockCoverageRow = z
  .object({
    examCode: z.string(),
    examName: z.string(),
    paperName: z.string().nullable(),
    sections: z.array(
      z.object({
        code: z.string(),
        name: z.string(),
        needed: z.int(),
        available: z.int(),
        easy: z.int(),
        medium: z.int(),
        hard: z.int(),
        hardWanted: z.int(),
        hardShort: z.int(),
      }),
    ),
    fullPossible: z.boolean(),
    liveFull: z.int(),
    liveFree: z.int(),
    liveSectional: z.int(),
    archived: z.int(),
    practice: z.boolean(),
    missing: z.string().nullable(),
    issues: z.array(z.string()).describe("Problems with the paper pattern (no time limit, question count off). Full tests are paused while any remain."),
    notes: z.array(z.string()).describe("Worth knowing, not blocking, for example a practice pattern."),
    liveIssues: z.array(z.string()).describe("Live full tests that do not match the pattern, first five."),
    durationMinutes: z.int().nullable(),
    totalQuestions: z.int().nullable(),
    difficulty: z.object({ easy: z.int(), medium: z.int(), hard: z.int() }).describe("Published questions that fit the pattern, by difficulty band."),
    needsHard: z.int().describe("Hard questions still missing for one full test at the Desk difficulty mix."),
  })
  .openapi("MockCoverageRow");
export const MockCoverage = z
  .object({
    items: z.array(MockCoverageRow),
    targets: z.object({
      full: z.int(),
      sectional: z.int(),
      freeFull: z.int(),
      mix: z.object({ easy: z.int(), medium: z.int(), hard: z.int() }).describe("Difficulty mix of full tests in percent."),
      mixValid: z.boolean().describe("False when the Desk settings do not add up to 100 and the default mix is used."),
    }),
  })
  .openapi("MockCoverage");
export const BuildMocksBody = z.object({ examCode: z.string().min(2).max(64).optional() }).openapi("BuildMocksBody");
export const BuildMocksResult = z
  .object({ done: z.boolean(), exams: z.int(), created: z.int(), archived: z.int(), blocked: z.int().describe("Exams skipped because their pattern fails the quality check.") })
  .openapi("BuildMocksResult");

// ---------------------------------------------------------------------------------------------------- Email and OTP usage (ADMIN)

const EmailOutcomeCounts = z.object({ sent: z.number().int(), failed: z.number().int(), quotaExhausted: z.number().int(), skipped: z.number().int() });
const EmailUsageLevel = z.enum(["ok", "warn", "full", "off"]);
export const EmailUsage = z
  .object({
    generatedAt: z.iso.datetime(),
    dayKey: z.string().describe("Today in India, YYYY-MM-DD."),
    recording: z.object({ tableReady: z.boolean(), hasData: z.boolean() }),
    providers: z.array(
      z.object({
        provider: z.enum(["brevo", "smtp", "resend"]),
        configured: z.boolean(),
        role: z.enum(["primary", "fallback", "unused"]),
        dailyLimit: z.number().int(),
        used: z.number().int(),
        percentUsed: z.number().int().nullable(),
        remaining: z.number().int(),
        level: EmailUsageLevel,
        today: EmailOutcomeCounts,
        days: z.array(EmailOutcomeCounts.extend({ dayKey: z.string() })),
        byPurpose: z.array(EmailOutcomeCounts.extend({ purpose: z.string() })),
      }),
    ),
    purposesToday: z.array(EmailOutcomeCounts.extend({ purpose: z.string() })),
    abuse: z.object({
      guardEnabled: z.boolean(),
      refusedToday: z.number().int(),
      refusedByReason: z.array(z.object({ reason: z.string(), today: z.number().int(), last7Days: z.number().int() })),
      blocksActive: z.number().int(),
      disposableRefusalsToday: z.number().int(),
      budget: z.object({ used: z.number().int(), limit: z.number().int(), percentUsed: z.number().int().nullable(), signupStopAt: z.number().int(), signupStopped: z.boolean() }),
    }),
    failures: z.array(z.object({ at: z.iso.datetime(), provider: z.string(), purpose: z.string(), errorCode: z.string() })),
  })
  .openapi("EmailUsage");
