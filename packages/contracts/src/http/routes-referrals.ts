import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { ClaimReferralBody, ClaimReferralResult, MyReferral } from "./referrals.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];

/** Invite friends (plan v2 Phase 4). */
export const referralRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/me/referral", tags: ["referrals"], operationId: "getMyReferral",
    auth: "user", idempotent: false, security: bearer,
    summary: "My invite code and link, and how my invites are going. Checks and pays rewards that are due (Points only).",
    responses: { 200: { description: "Referral", ...json(MyReferral) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/referrals/claim", tags: ["referrals"], operationId: "claimReferral",
    auth: "user", idempotent: true, security: bearer, rateLimit: [{ scope: "user", limit: 10, windowSeconds: 3600 }],
    summary: "Use a friend's invite code once, soon after signing up. Not your own code; guests cannot claim.",
    request: { headers: idempotency, body: json(ClaimReferralBody) },
    responses: {
      200: { description: "Claimed", ...json(ClaimReferralResult) },
      ...authErrors,
      404: err("REFERRAL_CODE_NOT_FOUND"),
      409: err("REFERRAL_ALREADY_CLAIMED, REFERRAL_CLAIM_CLOSED or REFERRAL_MUTUAL"),
    },
  },
];
