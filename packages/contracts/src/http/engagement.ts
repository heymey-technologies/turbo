import { z } from "../zod.js";

/** r23 engagement: next best action, milestones, surprise bonus odds, first-party analytics events, data export. */

export const NextActionKind = z
  .enum(["mock_resume", "lit_check", "recall", "plan_step", "weak_topic", "first_lesson", "study_map", "quick_quiz"])
  .openapi("NextActionKind");

export const NextAction = z
  .object({
    kind: NextActionKind,
    title: z.string(),
    /** Plain words starting "Because ...", from the learner's real state. */
    reason: z.string(),
    minutes: z.number().int().min(0),
    /** App route to open, e.g. /topic/<id>, /relight, /today, /map, /practice?quick=1. */
    route: z.string(),
    topicId: z.uuid().nullable(),
  })
  .openapi("NextAction");

export const NextActions = z
  .object({
    best: NextAction,
    /** Up to two other good choices. */
    alternatives: z.array(NextAction).max(2),
    /** Always present: a 2-minute option for a busy moment. */
    quick: NextAction,
    generatedAt: z.iso.datetime(),
  })
  .openapi("NextActions");

export const EarnedMilestone = z
  .object({
    /** first_lesson | first_3_days | days_7 | first_hard_right | mock_personal_best | feature_<name> */
    code: z.string(),
    points: z.number().int().min(0),
  })
  .openapi("EarnedMilestone");

export const MilestoneCheck = z
  .object({
    /** Milestones reached just now (each is recorded once). */
    earned: z.array(EarnedMilestone),
    /** Points from today's surprise bonus when it was won just now; null otherwise. Odds: GET /v1/rewards/surprise-odds. */
    surprisePoints: z.number().int().min(1).nullable(),
  })
  .openapi("MilestoneCheck");

export const MilestoneItem = z
  .object({ code: z.string(), kind: z.enum(["milestone", "surprise"]), points: z.number().int().min(0), at: z.iso.datetime() })
  .openapi("MilestoneItem");

export const MilestoneList = z.object({ items: z.array(MilestoneItem) }).openapi("MilestoneList");

export const SurpriseOdds = z
  .object({
    /** Chance out of 100, once per IST day, only after a completed study activity. Adults only. */
    chancePercent: z.number().int().min(0).max(100),
    /** Equally likely Points amounts. Points only; never Sparks or anything worth money. */
    points: z.array(z.number().int().min(1)),
    rules: z.string(),
  })
  .openapi("SurpriseOdds");

/** Event names are a fixed list on the server; unknown names are dropped. Props are short codes, never personal data. */
export const AnalyticsEventIn = z.object({
  name: z.string().min(1).max(40),
  at: z.iso.datetime(),
  /** Short codes: string (max 64), number or boolean values. Anything else is dropped on the server. */
  props: z.record(z.string().max(32), z.unknown()).optional(),
});

export const AnalyticsEventsBody = z.object({ events: z.array(AnalyticsEventIn).min(1).max(50) }).openapi("AnalyticsEventsBody");

export const AnalyticsEventsAck = z
  .object({ accepted: z.number().int().min(0), dropped: z.number().int().min(0) })
  .openapi("AnalyticsEventsAck");

/** The learner's own data (DPDP right of access). Sections are plain JSON from each module. */
export const MyDataExport = z
  .object({
    generatedAt: z.iso.datetime(),
    account: z.record(z.string(), z.unknown()),
    settings: z.record(z.string(), z.unknown()),
    progress: z.record(z.string(), z.unknown()),
    /** { posts: [...] } */
    content: z.record(z.string(), z.unknown()),
    engagement: z.record(z.string(), z.unknown()),
  })
  .openapi("MyDataExport");

/** Consent to first-party product analytics (r23). Off by default; under-18 accounts cannot turn it on. */
export const AnalyticsConsent = z
  .object({
    granted: z.boolean(),
    at: z.iso.datetime().nullable(),
    noticeVersion: z.string(),
    /** Text to show next to the switch. */
    title: z.string(),
    description: z.string(),
  })
  .openapi("AnalyticsConsent");

export const PutAnalyticsConsentBody = z.object({ granted: z.boolean() }).openapi("PutAnalyticsConsentBody");
