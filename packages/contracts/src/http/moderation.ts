import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Moderation (BOLT-0129). */
export const ModAction = z
  .enum(["dismiss", "hide", "warn", "mute_24h", "mute_7d", "remove_from_squad", "suspend"])
  .openapi("ModAction");

export const ModCase = z
  .object({
    id: z.uuid(),
    targetKind: z.string(),
    snapshot: z.string(),
    context: z.unknown().nullable(),
    squadName: z.string().nullable(),
    status: z.string(),
    autoFlagged: z.boolean(),
    reporterCount: z.int(),
    reasons: z.array(z.string()),
    action: z.string().nullable(),
    reasonShown: z.string().nullable(),
    internalNote: z.string().nullable(),
    decidedAt: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
    targetUserId: z.uuid().nullable(),
  })
  .openapi("ModCase");

export const ModSummary = z
  .object({ waiting: z.int(), autoFlagged: z.int(), actionedToday: z.int(), appealsOpen: z.int() })
  .openapi("ModSummary");

export const ModCasesQuery = z.object({
  tab: z.enum(["waiting", "auto", "done"]).default("waiting"),
  /** "feed" lists only cases filed from the learners' feed (posts and comments). */
  scope: z.enum(["all", "feed"]).default("all"),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(20),
});

export const ModCasePage = z
  .object({ items: z.array(ModCase), total: z.int(), guidelines: z.array(z.string()) })
  .openapi("ModCasePage");

export const ModCaseDetail = z
  .object({
    case: ModCase,
    authorName: z.string(),
    reports: z.array(z.object({ reason: z.string(), note: z.string().nullable(), createdAt: z.iso.datetime(), automatic: z.boolean() })),
    previous: z.array(ModCase),
    guidelines: z.array(z.string()),
  })
  .openapi("ModCaseDetail");

export const ModDecideBody = z
  .object({ action: ModAction, reasonShown: z.string().max(300).nullish(), internalNote: z.string().max(2000).nullish() })
  .strict()
  .openapi("ModDecideBody");

export const ModSanction = z
  .object({
    id: z.uuid(),
    kind: z.string(),
    reason: z.string(),
    until: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
    liftedAt: z.iso.datetime().nullable(),
    active: z.boolean().optional(),
  })
  .openapi("ModSanction");

export const ModDecided = z
  .object({ id: z.uuid(), status: z.string(), sanction: ModSanction.nullable() })
  .openapi("ModDecided");

export const ModAppeal = z
  .object({
    id: z.uuid(),
    sanctionId: z.uuid(),
    userId: z.uuid(),
    message: z.string(),
    status: z.string(),
    note: z.string().nullable(),
    decidedAt: z.iso.datetime().nullable(),
    createdAt: z.iso.datetime(),
  })
  .openapi("ModAppeal");

export const ModUserRecord = z
  .object({
    user: z.object({ id: z.uuid(), displayName: z.string(), joinedAt: z.iso.datetime().nullable() }),
    cases: z.array(ModCase),
    sanctions: z.array(ModSanction),
    appeals: z.array(ModAppeal),
  })
  .openapi("ModUserRecord");

export const ModLookupBody = z.object({ email: z.email().max(254) }).strict().openapi("ModLookupBody");
export const ModLookup = z.object({ userId: z.uuid() }).openapi("ModLookup");

export const ModLiftBody = z.object({ note: z.string().max(1000).nullish() }).strict().openapi("ModLiftBody");
export const ModLifted = z.object({ lifted: z.boolean() }).openapi("ModLifted");

export const ModAppealsQuery = z.object({
  status: z.enum(["open", "upheld", "overturned"]).optional(),
  offset: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(100).default(20),
});
export const ModAppealPage = z.object({ items: z.array(ModAppeal), total: z.int() }).openapi("ModAppealPage");

export const ModAppealDecideBody = z
  .object({ decision: z.enum(["uphold", "overturn"]), note: z.string().max(1000).nullish() })
  .strict()
  .openapi("ModAppealDecideBody");
export const ModAppealDecided = z.object({ id: z.uuid(), status: z.string() }).openapi("ModAppealDecided");

export const MySanctions = z
  .object({ items: z.array(ModSanction.extend({ appeal: ModAppeal.nullable() })) })
  .openapi("MySanctions");

export const AppealBody = z.object({ message: z.string().min(10).max(2000) }).strict().openapi("AppealBody");
