import { z } from "../zod.js";

/** Invite codes (plan v2 Phase 4). Rewards are Points only, for both sides, once the friend studies on 3 different days. */
export const InviteStatus = z.enum(["joined", "studying", "rewarded"]).openapi("InviteStatus");

export const MyReferral = z
  .object({
    code: z.string(),
    link: z.url(),
    rewardPoints: z.int(),
    daysToQualify: z.int(),
    monthlyCap: z.int(),
    /** Days after joining in which a friend can still use a code (a Desk setting). */
    claimWindowDays: z.int(),
    joined: z.int(),
    qualified: z.int(),
    pointsEarned: z.int(),
    /** One row per friend who used my code. No names: only how far along they are. */
    invites: z.array(z.object({ status: InviteStatus, studyDays: z.int(), joinedAt: z.iso.datetime() })),
    /** Set when I joined with someone's code. */
    invitedBy: z.object({ status: InviteStatus, studyDays: z.int() }).nullable(),
  })
  .openapi("MyReferral");
export type MyReferral = z.infer<typeof MyReferral>;

export const ClaimReferralBody = z
  .object({ code: z.string().trim().min(4).max(12) })
  .strict()
  .openapi("ClaimReferralBody");

export const ClaimReferralResult = z
  .object({ claimed: z.boolean(), status: InviteStatus })
  .openapi("ClaimReferralResult");
