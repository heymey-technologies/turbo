import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  DeskLessonDraft,
  DeskSubject,
  DeskSubjectCreate,
  DeskSubjectPatch,
  DeskSyllabus,
  DeskSyllabusTopic,
  DeskTopicCreate,
  DeskTopicPatch,
} from "./syllabus-desk.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const subjectParam = z.object({ code: z.string().regex(/^[a-z0-9-]{2,40}$/) });
const topicParam = z.object({ topicId: z.uuid() });

/** Desk syllabus editor (r21 bolt B): subjects, levels and topics per exam. Role OPS, CREATOR or ADMIN. Every write is audited. */
export const syllabusDeskRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/desk/syllabus/{examCode}", tags: ["syllabus", "desk"], operationId: "getDeskSyllabus",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(240, 600),
    summary: "One exam's syllabus by subject and level, retired topics included.",
    request: { params: z.object({ examCode: z.string().regex(/^[a-z0-9-]{2,40}$/) }) },
    responses: { 200: { description: "Syllabus", ...json(DeskSyllabus) }, ...authErrors, 404: err("EXAM_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/syllabus/subjects", tags: ["syllabus", "desk"], operationId: "createDeskSubject",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Add a subject. Audited.",
    request: { headers: idempotency, body: json(DeskSubjectCreate) },
    responses: { 201: { description: "Created", ...json(DeskSubject) }, ...authErrors, 409: err("SUBJECT_CODE_TAKEN") },
  },
  {
    method: "patch", path: "/v1/desk/syllabus/subjects/{code}", tags: ["syllabus", "desk"], operationId: "updateDeskSubject",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "Rename or reorder a subject. Audited.",
    request: { headers: idempotency, params: subjectParam, body: json(DeskSubjectPatch) },
    responses: { 200: { description: "Updated", ...json(DeskSubject) }, ...authErrors, 404: err("SUBJECT_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/syllabus/topics", tags: ["syllabus", "desk"], operationId: "createDeskTopic",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Add a topic to a subject at a level, tagged to one or more exams. It goes to the end of its level. Audited.",
    request: { headers: idempotency, body: json(DeskTopicCreate) },
    responses: {
      201: { description: "Created", ...json(DeskSyllabusTopic) }, ...authErrors,
      404: err("SUBJECT_NOT_FOUND or EXAM_NOT_FOUND"), 409: err("TOPIC_CODE_TAKEN"),
    },
  },
  {
    method: "patch", path: "/v1/desk/syllabus/topics/{topicId}", tags: ["syllabus", "desk"], operationId: "updateDeskTopic",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "Rename, move to another level, reorder, retire or restore a topic, or change its exams. The id never changes. Audited.",
    request: { headers: idempotency, params: topicParam, body: json(DeskTopicPatch) },
    responses: { 200: { description: "Updated", ...json(DeskSyllabusTopic) }, ...authErrors, 404: err("TOPIC_NOT_FOUND or EXAM_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/desk/syllabus/topics/{topicId}/lesson-draft", tags: ["syllabus", "desk", "ai"], operationId: "draftDeskLesson",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(20, 3600),
    summary:
      "Ask the AI gateway (free models first) for a lesson DRAFT for this topic. Saved as a Studio draft; never shown to learners until a reviewer approves it. Off unless the setting ai.lesson_drafts_enabled is 1. Role CREATOR or ADMIN.",
    request: { headers: idempotency, params: topicParam },
    responses: {
      201: { description: "Draft saved", ...json(DeskLessonDraft) }, ...authErrors,
      404: err("TOPIC_NOT_FOUND"), 409: err("AI_DRAFTS_OFF"), 503: err("AI_BUSY"),
    },
  },
];
