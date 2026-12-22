import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { AiUsageOverview, AiUsageQuery, AskDoubtBody, AskDoubtResult } from "./ai.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];

/** AI doubt help and the Desk usage card. */
export const aiRoutes: HmRoute[] = [
  {
    method: "post", path: "/v1/ai/doubt", tags: ["ai"], operationId: "askAiDoubt",
    auth: "user", idempotent: true, security: bearer, rateLimit: [{ scope: "user", limit: 12, windowSeconds: 600 }],
    summary: "Ask AI for help with one doubt. Free 3 a month, Pro 30 a day, decided on the server. When AI is busy the answer is a written fallback (state fallback) and the doubt is not counted.",
    request: { headers: idempotency, body: json(AskDoubtBody) },
    responses: {
      200: { description: "Answer or fallback", ...json(AskDoubtResult) },
      ...authErrors,
      422: err("AI_TOO_LARGE"),
      // AI_LIMIT_REACHED (plan or own token cap), AI_SLOW_DOWN and RATE_LIMITED carry Retry-After.
      429: err("AI_LIMIT_REACHED, AI_SLOW_DOWN or RATE_LIMITED (see Retry-After)"),
    },
  },
  {
    method: "get", path: "/v1/desk/ai/usage", tags: ["ai", "desk"], operationId: "getAiUsage",
    auth: "desk", idempotent: false, security: bearer, rateLimit: [{ scope: "user", limit: 60, windowSeconds: 600 }],
    summary: "AI tokens and cost per feature per day, top consumers by pseudonym (only with 5 or more users), spend against the monthly cap, and circuit breaker state. Role FINANCE or ADMIN.",
    request: { query: AiUsageQuery },
    responses: { 200: { description: "Overview", ...json(AiUsageOverview) }, ...authErrors, 429: err("Rate limited (see Retry-After)") },
  },
];
