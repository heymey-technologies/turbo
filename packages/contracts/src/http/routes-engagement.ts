import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { DeskGrowthInsights, GrowthRangeQuery } from "./desk-ops.js";
import { AnalyticsConsent, PutAnalyticsConsentBody, AnalyticsEventsAck, AnalyticsEventsBody, MilestoneCheck, MilestoneList, MyDataExport, NextActions, SurpriseOdds } from "./engagement.js";
import { NoticeOpened } from "./notifications.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];

/** r23 engagement: next best action, milestones, surprise odds, analytics events, opens, export, Desk engagement cards. */
export const engagementRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/me/next", tags: ["engagement"], operationId: "getNextActions",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "The single best next study action, two alternatives and a 2-minute option, each with a plain reason. Built from real state only.",
    responses: { 200: { description: "Next actions", ...json(NextActions) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/milestones/check", tags: ["engagement"], operationId: "checkMilestones",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Call after an activity: records milestones reached by real activity (once each, Points only) and, once per IST day after completed study, rolls the published surprise bonus (adults only). Safe to repeat.",
    request: { headers: idempotency },
    responses: { 200: { description: "Checked", ...json(MilestoneCheck) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/me/milestones", tags: ["engagement"], operationId: "listMilestones",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Milestones reached and surprise bonuses won, oldest first.",
    responses: { 200: { description: "Milestones", ...json(MilestoneList) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/rewards/surprise-odds", tags: ["engagement"], operationId: "getSurpriseOdds",
    auth: "public", idempotent: false,
    rateLimit: [{ scope: "ip", limit: 120, windowSeconds: 600 }],
    summary: "Published odds of the daily surprise bonus (Game Rules & Odds page). Points only.",
    responses: { 200: { description: "Odds", ...json(SurpriseOdds) }, 429: err("Rate limited (see Retry-After)") },
  },
  {
    method: "post", path: "/v1/me/events", tags: ["analytics"], operationId: "ingestAnalyticsEvents",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "First-party product events, up to 50 per batch. Stored only for adults who gave analytics consent; otherwise every event is dropped. Unknown names and personal-data props are dropped.",
    request: { headers: idempotency, body: json(AnalyticsEventsBody) },
    responses: { 200: { description: "Counted", ...json(AnalyticsEventsAck) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/me/analytics-consent", tags: ["analytics"], operationId: "getAnalyticsConsent",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Whether I allow first-party product analytics, with the text to show. Off unless turned on.",
    responses: { 200: { description: "Consent", ...json(AnalyticsConsent) }, ...authErrors },
  },
  {
    method: "put", path: "/v1/me/analytics-consent", tags: ["analytics"], operationId: "putAnalyticsConsent",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 3600),
    summary: "Turn product analytics on or off (recorded as a consent row). Under-18 accounts cannot turn it on (MINOR_RESTRICTED).",
    request: { headers: idempotency, body: json(PutAnalyticsConsentBody) },
    responses: { 200: { description: "Saved", ...json(AnalyticsConsent) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/notices/{noticeId}/open", tags: ["notifications"], operationId: "openNotice",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "The learner tapped a notification or inbox row: marks it read and counts the open once. Returns the route to open.",
    request: { params: z.object({ noticeId: z.uuid() }), headers: idempotency },
    responses: { 200: { description: "Opened", ...json(NoticeOpened) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/me/export", tags: ["users"], operationId: "exportMyData",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(5, 3600), sensitiveResponse: true,
    summary: "A JSON copy of my own data: account, settings, progress, posts and engagement records.",
    responses: { 200: { description: "Export", ...json(MyDataExport) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/growth/engagement", tags: ["desk"], operationId: "getDeskGrowthEngagement",
    auth: "desk", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Desk Growth engagement cards for 7, 30 or 90 days: DAU and WAU, D1/D3/D7/D30 retention, sessions per active learner, core action completion, onboarding funnel, feature use, top screens, install to first lesson to Pro screen counts and notification open rate per template. Aggregates only, consenting adults only; any group under 5 learners is hidden (null or left out). Role OPS, FINANCE or ADMIN.",
    request: { query: GrowthRangeQuery },
    responses: { 200: { description: "Cards", ...json(DeskGrowthInsights) }, ...authErrors },
  },
];
