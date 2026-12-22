import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/** Ops and Admin Desk (BOLT-0130). */
export const AlertKind = z.enum(["notification", "date_change", "admit_card", "result", "answer_key", "other"]).openapi("AlertKind");

export const OpsSummary = z
  .object({
    pendingChanges: z.int(),
    draftsWaiting: z.int(),
    sentThisWeek: z.int(),
    flagsOn: z.int(),
    switchesOn: z.int(),
    sources: z.array(z.object({ url: z.string(), lastChangeAt: z.iso.datetime(), changes: z.int(), pending: z.int() })),
  })
  .openapi("OpsSummary");

export const AlertDraft = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    kind: z.string(),
    title: z.string(),
    summary: z.string(),
    officialUrl: z.string(),
    status: z.string(),
    createdBy: z.uuid(),
    createdAt: z.iso.datetime(),
    decidedAt: z.iso.datetime().nullable(),
    alertId: z.uuid().nullable(),
    mine: z.boolean(),
  })
  .openapi("AlertDraft");

export const AlertDraftBody = z
  .object({
    examCode: z.string().min(1).max(64),
    kind: AlertKind,
    title: z.string().min(5).max(120),
    summary: z.string().min(10).max(600),
    officialUrl: z.url().max(500),
  })
  .strict()
  .openapi("AlertDraftBody");

export const AlertDraftsQuery = z.object({ status: z.enum(["waiting", "published", "discarded"]).default("waiting") });
export const AlertDrafts = z.object({ items: z.array(AlertDraft) }).openapi("AlertDrafts");
export const AlertDraftDecided = z
  .object({ id: z.uuid(), status: z.string(), alertId: z.uuid().nullable() })
  .openapi("AlertDraftDecided");

export const SentAlert = z
  .object({
    id: z.uuid(),
    examCode: z.string(),
    kind: z.string(),
    title: z.string(),
    summary: z.string(),
    officialUrl: z.string(),
    publishedAt: z.iso.datetime(),
    fromWatcher: z.boolean(),
  })
  .openapi("SentAlert");
export const SentAlertsQuery = z.object({ before: z.iso.datetime().optional() });
export const SentAlerts = z.object({ items: z.array(SentAlert) }).openapi("SentAlerts");

export const FlagsView = z
  .object({
    flags: z.array(
      z.object({
        key: z.string(),
        description: z.string(),
        /** What flipping it does, in plain words. */
        effect: z.string(),
        group: z.string(),
        enabled: z.boolean(),
        /** The value used while nobody has set it. */
        default: z.boolean(),
        locked: z.boolean(),
        /** False when no server code reads it yet; Desk says so instead of pretending. */
        enforced: z.boolean(),
        updatedBy: z.string().nullable(),
        updatedAt: z.iso.datetime().nullable(),
      }),
    ),
    switches: z.array(
      z.object({
        key: z.string(),
        description: z.string(),
        effect: z.string(),
        group: z.string(),
        on: z.boolean(),
        enforced: z.boolean(),
        reason: z.string().nullable(),
        updatedBy: z.string().nullable(),
        updatedAt: z.iso.datetime().nullable(),
      }),
    ),
  })
  .openapi("FlagsView");

export const SetFlagBody = z.object({ key: z.string().min(3).max(64), enabled: z.boolean() }).strict().openapi("SetFlagBody");
export const SetSwitchBody = z
  .object({ key: z.string().min(3).max(64), on: z.boolean(), reason: z.string().max(300).nullish() })
  .strict()
  .openapi("SetSwitchBody");
export const FlagSet = z.object({ key: z.string(), enabled: z.boolean() }).openapi("FlagSet");
export const SwitchSet = z.object({ key: z.string(), on: z.boolean() }).openapi("SwitchSet");

export const AuditQuery = z.object({
  action: z.string().max(64).optional(),
  actorId: z.uuid().optional(),
  target: z.string().max(100).optional(),
  entityType: z.string().max(40).optional(),
  severity: z.enum(["info", "notice", "warning", "critical"]).optional(),
  /** Free text over the action, the target and the request id. */
  q: z.string().max(80).optional(),
  from: z.iso.datetime().optional(),
  to: z.iso.datetime().optional(),
  before: z.string().regex(/^[0-9]{1,19}$/).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(50),
});

export const AuditEntryView = z
  .object({
    id: z.string(),
    at: z.iso.datetime(),
    actorId: z.uuid().nullable(),
    actorEmail: z.string().nullable(),
    actorRole: z.string(),
    action: z.string(),
    target: z.string().nullable(),
    before: z.unknown().nullable(),
    after: z.unknown().nullable(),
    severity: z.string(),
    entityType: z.string().nullable(),
    entityId: z.string().nullable(),
    /** Coarse hash of the caller network, never the address. */
    ipHash: z.string().nullable(),
    /** Browser and system summary, e.g. Chrome 131 on Windows. */
    userAgent: z.string().nullable(),
    requestId: z.string().nullable(),
  })
  .openapi("AuditEntryView");

export const AuditPage = z
  .object({ items: z.array(AuditEntryView), nextBefore: z.string().nullable() })
  .openapi("AuditPage");

/** Runtime settings (liveops). Only known keys exist; each has a type and a range. Role ADMIN to change. */
export const SettingView = z
  .object({
    key: z.string(),
    kind: z.enum(["int", "text"]),
    description: z.string(),
    group: z.string(),
    /** Why it exists and what changes when it moves. */
    effect: z.string(),
    updatedBy: z.string().nullable(),
    value: z.unknown().openapi({ description: "Integer or text, per kind" }),
    default: z.unknown().openapi({ description: "Integer or text, per kind" }),
    min: z.int().optional(),
    max: z.int().optional(),
    maxLength: z.int().optional(),
    updatedAt: z.iso.datetime().nullable(),
  })
  .openapi("SettingView");
export const SettingsList = z.object({ items: z.array(SettingView) }).openapi("SettingsList");
export const SetSettingBody = z
  .object({ key: z.string().min(3).max(64), value: z.unknown().openapi({ description: "Integer or text (max 300), checked against the setting kind and range" }) })
  .strict()
  .openapi("SetSettingBody");
export const SettingSet = z.object({ key: z.string(), value: z.unknown() }).openapi("SettingSet");
