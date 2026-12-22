import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  DeskDistractingApp,
  DeskDistractingAppList,
  DistractingAppList,
  DistractingAppRemoved,
  RemoveDistractingAppBody,
  SaveDistractingAppBody,
} from "./focus-apps.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];

/** Distracting apps list for Focus blocking (CLAUDE.md section 10a, item 10). */
export const focusAppRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/focus/distracting-apps", tags: ["focus"], operationId: "distractingApps",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Known distracting Android apps with their category and whether they are blocked by default. Cacheable for an hour.",
    responses: { 200: { description: "List", ...json(DistractingAppList) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/ops/distracting-apps", tags: ["ops", "desk"], operationId: "deskDistractingApps",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Every entry of the distracting apps list, hidden ones too. Role OPS or ADMIN.",
    responses: { 200: { description: "List", ...json(DeskDistractingAppList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/ops/distracting-apps", tags: ["ops", "desk"], operationId: "saveDistractingApp",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Add or edit one entry. Essential apps (phone, messages, maps, banking, HeyMey) are refused. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, body: json(SaveDistractingAppBody) },
    responses: { 200: { description: "Saved", ...json(DeskDistractingApp) }, 409: err("ESSENTIAL_APP"), ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/ops/distracting-apps/remove", tags: ["ops", "desk"], operationId: "removeDistractingApp",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Remove one entry. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, body: json(RemoveDistractingAppBody) },
    responses: { 200: { description: "Removed", ...json(DistractingAppRemoved) }, ...authErrors },
  },
];
