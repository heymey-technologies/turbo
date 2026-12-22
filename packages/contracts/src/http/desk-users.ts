import { z } from "../zod.js";

/**
 * Desk "Users": a staff-only directory of learners and a read-only view of what one learner is doing.
 * Privacy (DPDP): email is masked unless revealed with a reason (audited); never exact date of birth, tokens, devices,
 * IP, location, chat or direct-message text. A learner under 18 shows no behavioural activity at all.
 */

export const DeskUserPlan = z.enum(["free", "pro"]);
export const DeskUserActive = z.enum(["24h", "7d", "30d", "never"]);
export const DeskUserSort = z.enum(["last_active", "joined"]);

export const DeskUsersQuery = z.object({
  q: z.string().trim().max(80).optional(),
  track: z.string().trim().min(1).max(40).optional(),
  plan: DeskUserPlan.optional(),
  active: DeskUserActive.optional(),
  sort: DeskUserSort.default("last_active"),
  cursor: z.string().max(200).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(25),
});

export const DeskUserRow = z
  .object({
    id: z.uuid(),
    displayName: z.string(),
    avatarKey: z.string().nullable(),
    tracks: z.array(z.string()),
    plan: DeskUserPlan,
    joinedAt: z.iso.datetime(),
    /** Null when the person never opened the app, or is under 18 (activity is not shown). */
    lastActiveAt: z.iso.datetime().nullable(),
    /** True for an under-18 account: only identity, track and plan are shown. */
    restricted: z.boolean(),
  })
  .openapi("DeskUserRow");

export const DeskUserPage = z.object({ items: z.array(DeskUserRow), nextCursor: z.string().nullable() }).openapi("DeskUserPage");

const Readiness = z.object({
  day: z.string(),
  label: z.string(),
  coverage: z.int().nullable(),
  memory: z.int().nullable(),
  examPerformance: z.int().nullable(),
  speed: z.int().nullable(),
  litPct: z.int(),
  steadyPct: z.int(),
  goldPct: z.int(),
});

export const DeskUserTimelineKind = z.enum([
  "lesson_done",
  "lit_pass",
  "lit_fail",
  "recall_pass",
  "recall_fail",
  "relight",
  "gold",
  "practice",
  "mock",
  "post",
  "squad_join",
  "purchase",
  "sign_in",
]);

export const DeskUserDetail = z
  .object({
    profile: z.object({
      id: z.uuid(),
      displayName: z.string(),
      avatarKey: z.string().nullable(),
      joinedAt: z.iso.datetime(),
      lastActiveAt: z.iso.datetime().nullable(),
      plan: DeskUserPlan,
      planEndsAt: z.iso.datetime().nullable(),
      /** A band only: under_18, 18_24, 25_34, 35_44, 45_plus, or unknown. Never the date of birth. */
      ageBand: z.string(),
      onboarding: z.enum(["profile_pending", "track_pending", "complete"]),
      /** Daily study goal in minutes; null when the learner never changed it. */
      dailyGoalMinutes: z.int().nullable(),
      maskedEmail: z.string().nullable(),
      isGuest: z.boolean(),
      restricted: z.boolean(),
    }),
    tracks: z.array(z.object({ examCode: z.string(), isMain: z.boolean(), readiness: Readiness.nullable() })),
    /** Null for an under-18 account. */
    activity: z
      .object({
        studyDays: z.array(z.object({ day: z.string(), minutes: z.int() })),
        totalStudyMinutes: z.int(),
        lamps: z.object({ lit: z.int(), steady: z.int(), gold: z.int(), bright: z.int(), dimming: z.int(), dim: z.int() }),
        practice: z.object({ answered: z.int(), correct: z.int(), accuracyPct: z.int().nullable() }),
        mocks: z.object({
          taken: z.int(),
          recent: z.array(
            z.object({ id: z.uuid(), title: z.string(), submittedAt: z.iso.datetime(), scorePct: z.int().nullable(), correct: z.int().nullable(), wrong: z.int().nullable() }),
          ),
        }),
        activeDays30: z.int(),
        /** Consecutive days with study, counted back from today or yesterday, over the last 60 days. */
        currentStreak: z.int(),
        timeline: z.array(z.object({ at: z.iso.datetime(), kind: DeskUserTimelineKind, label: z.string() })),
      })
      .nullable(),
    squads: z.array(z.object({ id: z.uuid(), name: z.string(), role: z.string(), joinedAt: z.iso.datetime() })),
    tickets: z.object({ total: z.int(), open: z.int() }),
  })
  .openapi("DeskUserDetail");

export const DeskUserRevealBody = z
  .object({ reason: z.string().trim().min(5).max(300).refine((v) => !v.includes("@"), "Do not write an email address in the reason.") })
  .strict()
  .openapi("DeskUserRevealBody");

export const DeskUserRevealedEmail = z.object({ email: z.string().nullable() }).openapi("DeskUserRevealedEmail");
