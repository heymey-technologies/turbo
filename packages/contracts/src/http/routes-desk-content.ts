import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  BulkResult,
  DeskChanges,
  DeskChangesQuery,
  DeskFeedBulkBody,
  DeskFeedBulkResult,
  DeskNoticePage,
  DeskNoticeQuery,
  DeskNoticeRead,
  DeskNoticeReadBody,
  DeskPaperBulkBody,
  DeskQuestionBulkBody,
  DeskQuestionListQuery,
  DeskQuestionPage,
  DeskTourSeenBody,
  DeskToursSeen,
  DeskUnread,
  MediaSignature,
  MediaSignBody,
} from "./desk-content.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];

/** Desk content tools (release 2.2). */
export const deskContentRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/desk/questions", tags: ["content", "desk"], operationId: "listDeskQuestions",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Every question in the bank with filters (track, subject, topic, status, difficulty, language, source, year, picture, text) and paging. Content editors see their own. Roles CREATOR, REVIEWER, OPS, ADMIN.",
    request: { query: DeskQuestionListQuery },
    responses: { 200: { description: "Questions", ...json(DeskQuestionPage) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/questions/bulk", tags: ["content", "desk"], operationId: "bulkDeskQuestions",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Verify and activate, reject or move many questions at once: a chosen page of ids, or every question matching a filter in chunks of up to 200 (send the returned nextAfterId until done). Verify and reject need REVIEWER or ADMIN; move needs REVIEWER, OPS or ADMIN. Items that are not ready are skipped with a reason. A dry run only counts. Audited.",
    request: { headers: idempotency, body: json(DeskQuestionBulkBody) },
    responses: { 200: { description: "Chunk result", ...json(BulkResult) }, ...authErrors, 404: err("TOPIC_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/media/sign", tags: ["content", "desk"], operationId: "signDeskMediaUpload",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "A short-lived signed Cloudinary upload for a question or option picture (compressed to WebP, longest side 1280). The API secret never leaves the server. Roles CREATOR, REVIEWER, OPS, ADMIN.",
    request: { headers: idempotency, body: json(MediaSignBody) },
    responses: { 200: { description: "Signed upload", ...json(MediaSignature) }, ...authErrors, 503: err("MEDIA_UPLOADS_DISABLED") },
  },
  {
    method: "post", path: "/v1/desk/papers/bulk", tags: ["content", "desk"], operationId: "bulkDeskPapers",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Publish or unpublish many papers: chosen ids, or everything matching a filter in chunks of up to 200. Publishing needs confirmReviewed; papers without a year, an official source or a stored file are skipped. Role OPS or ADMIN. Audited.",
    request: { headers: idempotency, body: json(DeskPaperBulkBody) },
    responses: { 200: { description: "Chunk result", ...json(BulkResult) }, ...authErrors, 409: err("PAPER_REVIEW_NOT_CONFIRMED") },
  },
  {
    method: "post", path: "/v1/desk/feed/bulk", tags: ["feed", "moderation", "desk"], operationId: "bulkDeskFeed",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Hide or restore up to 100 posts. Hiding needs a community-guideline reason. Role MODERATOR or ADMIN. Audited.",
    request: { headers: idempotency, body: json(DeskFeedBulkBody) },
    responses: { 200: { description: "Result", ...json(DeskFeedBulkResult) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/notifications", tags: ["desk"], operationId: "listDeskNotifications",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "The signed-in staff member's notices (queues their roles can work) with read state, filters and paging.",
    request: { query: DeskNoticeQuery },
    responses: { 200: { description: "Notices", ...json(DeskNoticePage) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/notifications/unread", tags: ["desk"], operationId: "getDeskUnread",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(600, 600),
    summary: "How many unread notices the signed-in staff member has (the bell).",
    responses: { 200: { description: "Count", ...json(DeskUnread) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/notifications/read", tags: ["desk"], operationId: "markDeskNotificationsRead",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Mark chosen notices, or all of them, as read.",
    request: { headers: idempotency, body: json(DeskNoticeReadBody) },
    responses: { 200: { description: "Updated", ...json(DeskNoticeRead) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/tours", tags: ["desk"], operationId: "listDeskToursSeen",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Guided tours this staff member has already seen.",
    responses: { 200: { description: "Seen", ...json(DeskToursSeen) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/tours/seen", tags: ["desk"], operationId: "markDeskTourSeen",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Remember that this staff member has seen a guided tour.",
    request: { headers: idempotency, body: json(DeskTourSeenBody) },
    responses: { 200: { description: "Saved", ...json(DeskToursSeen) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/ops/changes", tags: ["desk", "ops"], operationId: "listDeskChanges",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Who changed a flag, switch or setting, when, and from what to what (from the audit log). Role OPS or ADMIN.",
    request: { query: DeskChangesQuery },
    responses: { 200: { description: "Changes", ...json(DeskChanges) }, ...authErrors },
  },
];
