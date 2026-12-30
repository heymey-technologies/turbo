import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  CurrentAffairsPage,
  CurrentAffairsQuery,
  DeskCurrentAffairsCard,
  DeskCurrentAffairsPage,
  DeskCurrentAffairsQuery,
  PublishCurrentAffairsBody,
  SaveCurrentAffairsBody,
} from "./current-affairs.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const notReady = { 503: err("FEATURE_PAUSED: the database does not have the table yet") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const card = z.object({ cardId: z.uuid() });

/** Current affairs cards. Nothing is scraped or generated: staff write each card and a reviewer publishes it. */
export const currentAffairsRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/me/current-affairs", tags: ["exams"], operationId: "listCurrentAffairs",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Published cards from the last 60 days for the exams I follow and for every exam, newest event first. A change in Desk can take 5 minutes to show.",
    request: { query: CurrentAffairsQuery },
    responses: { 200: { description: "Cards", ...json(CurrentAffairsPage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/current-affairs", tags: ["exams", "desk"], operationId: "listDeskCurrentAffairs",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Cards of every status. Content editors see their own. Roles CREATOR, REVIEWER, ADMIN.",
    request: { query: DeskCurrentAffairsQuery },
    responses: { 200: { description: "Cards", ...json(DeskCurrentAffairsPage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/current-affairs", tags: ["exams", "desk"], operationId: "createCurrentAffairs",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Write a card. It is saved as a draft. The source must be an https page on an official site. Roles CREATOR, REVIEWER, ADMIN. Audited.",
    request: { headers: idempotency, body: json(SaveCurrentAffairsBody) },
    responses: { 200: { description: "Draft", ...json(DeskCurrentAffairsCard) }, ...authErrors, 404: err("EXAM_NOT_FOUND"), 422: err("ALERT_SOURCE_NOT_OFFICIAL"), ...notReady },
  },
  {
    method: "patch", path: "/v1/desk/current-affairs/{cardId}", tags: ["exams", "desk"], operationId: "editCurrentAffairs",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Replace the text of a draft or withdrawn card, which makes it a draft again. A published card must be withdrawn first. Content editors edit their own. Audited.",
    request: { params: card, headers: idempotency, body: json(SaveCurrentAffairsBody) },
    responses: { 200: { description: "Draft", ...json(DeskCurrentAffairsCard) }, ...authErrors, 404: err("No such card or exam"), 409: err("STUDIO_NOT_DRAFT"), 422: err("ALERT_SOURCE_NOT_OFFICIAL"), ...notReady },
  },
  {
    method: "post", path: "/v1/desk/current-affairs/{cardId}/publish", tags: ["exams", "desk"], operationId: "publishCurrentAffairs",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Show the card to learners. Refused if the card changed after the reviewer read it. Role REVIEWER or ADMIN. Audited.",
    request: { params: card, headers: idempotency, body: json(PublishCurrentAffairsBody) },
    responses: { 200: { description: "Published", ...json(DeskCurrentAffairsCard) }, ...authErrors, 404: err("No such card"), 409: err("ALREADY_REVIEWED"), ...notReady },
  },
  {
    method: "post", path: "/v1/desk/current-affairs/{cardId}/withdraw", tags: ["exams", "desk"], operationId: "withdrawCurrentAffairs",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Stop showing a published card. Role REVIEWER or ADMIN. Audited.",
    request: { params: card, headers: idempotency },
    responses: { 200: { description: "Withdrawn", ...json(DeskCurrentAffairsCard) }, ...authErrors, 404: err("No such card"), 409: err("ALREADY_REVIEWED"), ...notReady },
  },
];
