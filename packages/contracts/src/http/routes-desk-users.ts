import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { DeskUserDetail, DeskUserPage, DeskUserRevealBody, DeskUserRevealedEmail, DeskUsersQuery } from "./desk-users.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const userParam = z.object({ userId: z.uuid() });

/** Desk Users (staff only). Every response is private and never cached. */
export const deskUsersRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/desk/users", tags: ["desk"], operationId: "deskUsers",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Search and list learners: by display name or email prefix, with track, plan and activity filters. Email is never returned. Role SUPPORT_AGENT, OPS or ADMIN.",
    request: { query: DeskUsersQuery },
    responses: { 200: { description: "A page of learners", ...json(DeskUserPage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/users/{userId}", tags: ["desk"], operationId: "deskUser",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "One learner: profile, progress, activity and recent events. Email masked. Writes an audit row for every view. Role SUPPORT_AGENT, OPS or ADMIN.",
    request: { params: userParam },
    responses: { 200: { description: "Learner", ...json(DeskUserDetail) }, ...authErrors, 404: err("USER_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/users/{userId}/reveal-email", tags: ["desk"], operationId: "deskUserRevealEmail",
    auth: "desk", idempotent: true, sensitiveResponse: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Show the learner's email to staff. A reason is required and the reveal is audited. Role SUPPORT_AGENT, OPS or ADMIN.",
    request: { params: userParam, headers: idempotency, body: json(DeskUserRevealBody) },
    responses: { 200: { description: "Email", ...json(DeskUserRevealedEmail) }, ...authErrors, 404: err("USER_NOT_FOUND") },
  },
];
