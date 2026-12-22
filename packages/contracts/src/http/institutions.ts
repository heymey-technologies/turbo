import { z } from "../zod.js";

/** Institutions, batches and seat plans (plan v2 Phase 8, D-2026-11-30-12). */
export const InstitutionType = z.enum(["school", "college", "coaching"]).openapi("InstitutionType");
export const InstitutionStatus = z.enum(["active", "suspended"]).openapi("InstitutionStatus");
export const SeatPlanStatus = z.enum(["pending", "active", "cancelled"]).openapi("SeatPlanStatus");

const Uuid = z.uuid();
const Name = z.string().trim().min(2).max(120);
const Email = z.string().trim().toLowerCase().pipe(z.email().max(254));

// ---------------------------------------------------------------------------------------------------- learner

/** One line of the sharing notice. `key` is stable; `label` is the plain-English text the learner reads. */
export const SharedItem = z.object({ key: z.enum(["study_hours", "lamps_lit", "mock_scores", "display_name"]), label: z.string() }).openapi("InstituteSharedItem");

/** What the learner is asked to agree to. The same notice is shown before joining and in "My institute". */
export const InstituteNotice = z
  .object({
    version: z.string(),
    shared: z.array(SharedItem),
    /** Things the institute never sees, said plainly. */
    notShared: z.array(z.string()),
    summary: z.string(),
  })
  .openapi("InstituteNotice");
export type InstituteNotice = z.infer<typeof InstituteNotice>;

export const InstituteCodeBody = z
  .object({ code: z.string().trim().toUpperCase().regex(/^[A-Z0-9]{6,12}$/) })
  .strict()
  .openapi("InstituteCodeBody");

export const InstitutePreview = z
  .object({
    institutionName: z.string(),
    institutionType: InstitutionType,
    batchName: z.string(),
    examCode: z.string(),
    notice: InstituteNotice,
  })
  .openapi("InstitutePreview");

export const JoinInstituteBody = z
  .object({
    code: z.string().trim().toUpperCase().regex(/^[A-Z0-9]{6,12}$/),
    /** Must be true. Joining without it is refused: sharing starts only after the learner agrees. */
    consent: z.boolean(),
    noticeVersion: z.string().min(1).max(40),
  })
  .strict()
  .openapi("JoinInstituteBody");

export const MyInstitute = z
  .object({
    institutionName: z.string(),
    institutionType: InstitutionType,
    batchName: z.string(),
    examCode: z.string(),
    joinedAt: z.iso.datetime(),
    consentAt: z.iso.datetime(),
    /** The Pro seat ends here unless the institute renews it. */
    seatEndsAt: z.iso.datetime(),
    notice: InstituteNotice,
  })
  .openapi("MyInstitute");

export const MyInstituteResponse = z.object({ institute: MyInstitute.nullable() }).openapi("MyInstituteResponse");

export const LeaveInstituteResult = z.object({ left: z.boolean() }).openapi("LeaveInstituteResult");

// ---------------------------------------------------------------------------------------------------- desk

export const CreateInstitutionBody = z
  .object({
    name: Name,
    type: InstitutionType,
    contactName: Name,
    contactEmail: Email,
    contactPhone: z.string().trim().min(6).max(20).nullable().optional(),
  })
  .strict()
  .openapi("CreateInstitutionBody");

export const UpdateInstitutionBody = z
  .object({
    name: Name.optional(),
    contactName: Name.optional(),
    contactEmail: Email.optional(),
    contactPhone: z.string().trim().min(6).max(20).nullable().optional(),
    status: InstitutionStatus.optional(),
  })
  .strict()
  .refine((b) => Object.keys(b).length > 0, { message: "Nothing to change" })
  .openapi("UpdateInstitutionBody");

export const InstitutionSummary = z
  .object({
    id: Uuid,
    name: z.string(),
    type: InstitutionType,
    status: InstitutionStatus,
    contactName: z.string(),
    contactEmail: z.string(),
    batches: z.int(),
    /** Seats in plans that are active now, and how many are taken. */
    seatsTotal: z.int(),
    seatsUsed: z.int(),
  })
  .openapi("InstitutionSummary");

export const InstitutionList = z.object({ items: z.array(InstitutionSummary) }).openapi("InstitutionList");

export const BatchRow = z
  .object({
    id: Uuid,
    name: z.string(),
    examCode: z.string(),
    examDate: z.iso.date().nullable(),
    archived: z.boolean(),
    inviteCode: z.string().nullable(),
    inviteExpiresAt: z.iso.datetime().nullable(),
    learners: z.int(),
  })
  .openapi("InstituteBatch");

export const SeatPlanRow = z
  .object({
    id: Uuid,
    seats: z.int(),
    seatsUsed: z.int(),
    startsAt: z.iso.datetime(),
    endsAt: z.iso.datetime(),
    pricePaise: z.int(),
    status: SeatPlanStatus,
    /** invoice (staff entered after payment) or razorpay. */
    paidVia: z.string(),
    paymentRef: z.string().nullable(),
  })
  .openapi("SeatPlanRow");

export const InstitutionAdminRow = z
  .object({ userId: Uuid, email: z.string().nullable(), grantedAt: z.iso.datetime() })
  .openapi("InstitutionAdminRow");

export const InstitutionDetail = z
  .object({
    institution: InstitutionSummary.extend({ contactPhone: z.string().nullable() }),
    batches: z.array(BatchRow),
    seatPlans: z.array(SeatPlanRow),
    admins: z.array(InstitutionAdminRow),
  })
  .openapi("InstitutionDetail");

export const CreateBatchBody = z
  .object({ name: Name, examCode: z.string().trim().min(2).max(60), examDate: z.iso.date().nullable().optional() })
  .strict()
  .openapi("CreateBatchBody");

export const UpdateBatchBody = z
  .object({ name: Name.optional(), examDate: z.iso.date().nullable().optional(), archived: z.boolean().optional() })
  .strict()
  .refine((b) => Object.keys(b).length > 0, { message: "Nothing to change" })
  .openapi("UpdateBatchBody");

export const RotateInviteBody = z
  .object({ expiresInDays: z.int().min(1).max(365).optional() })
  .strict()
  .openapi("RotateInviteBody");

/** Created by ADMIN after an offline or invoice payment. `pricePaise` falls back to seats x the Desk default seat price. */
export const CreateSeatPlanBody = z
  .object({
    seats: z.int().min(1).max(100_000),
    startsAt: z.iso.datetime(),
    endsAt: z.iso.datetime(),
    pricePaise: z.int().min(0).max(10_000_000_000).optional(),
    invoiceRef: z.string().trim().min(2).max(60),
  })
  .strict()
  .openapi("CreateSeatPlanBody");

/** Online purchase. The amount is seats x months x the Desk seat price, worked out on the server. */
export const SeatPlanCheckoutBody = z
  .object({
    seats: z.int().min(1).max(100_000),
    months: z.int().min(1).max(12),
  })
  .strict()
  .openapi("SeatPlanCheckoutBody");

export const SeatPlanCheckout = z
  .object({
    /** The plan, `pending` until the payment is confirmed. */
    planId: Uuid,
    checkout: z.object({
      orderId: z.string(),
      productId: z.string(),
      amountPaise: z.int(),
      currency: z.literal("INR"),
      keyId: z.string(),
      name: z.string(),
      description: z.string(),
      prefillEmail: z.string().nullable(),
    }),
  })
  .openapi("SeatPlanCheckout");

export const AddInstitutionAdminBody = z.object({ email: Email }).strict().openapi("AddInstitutionAdminBody");

export const InstitutionOk = z.object({ ok: z.boolean() }).openapi("InstitutionOk");

export const BatchProgressRow = z
  .object({
    seatId: Uuid,
    displayName: z.string(),
    studyMinutesWeek: z.int(),
    lampsLit: z.int(),
    mocksTaken: z.int(),
    /** Percent, one decimal. Null when the learner has taken no mock. */
    mockAveragePercent: z.number().nullable(),
    joinedAt: z.iso.datetime(),
  })
  .openapi("BatchProgressRow");

export const BatchProgress = z
  .object({
    batchId: Uuid,
    batchName: z.string(),
    weekFrom: z.iso.datetime(),
    weekTo: z.iso.datetime(),
    /** Learners who agreed to share. Everything below counts only them. */
    learners: z.int(),
    activeLearners: z.int(),
    studyHoursWeek: z.number(),
    lampsLit: z.int(),
    mockAveragePercent: z.number().nullable(),
    rows: z.array(BatchProgressRow),
  })
  .openapi("BatchProgress");

export const BatchProgressExport = z.object({ filename: z.string(), csv: z.string() }).openapi("BatchProgressExport");
