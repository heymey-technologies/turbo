import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import { FlameDashBoardOptIn, FlameDashBoardOptInBody, FlameDashCourse, FlameDashQuery, FlameDashResult, FlameDashStartBody, FlameDashState, FlameDashSubmitBody, ConfidenceDuel, ConfidenceDuelQuery, DailySpinResult, DailySpinState, DuelResult, GameRules, SubmitDuelBody } from "./games.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];

/** Games: Daily Spin, solo Confidence Duel, Game Rules & Odds (BOLT-0115). No route takes a stake. */
export const gamesRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/games/rules", tags: ["games"], operationId: "getGameRules",
    auth: "public", idempotent: false,
    summary: "Game Rules & Odds: the Daily Spin prize table with exact odds, Confidence Duel scoring, limits and sleep hours.",
    responses: { 200: { description: "Rules", ...json(GameRules) }, 429: err("Rate limited") },
  },
  {
    method: "get", path: "/v1/games/daily-spin", tags: ["games"], operationId: "getDailySpin",
    auth: "user", idempotent: false, security: bearer,
    summary: "The published prize table with exact odds, and whether today's free spin is used.",
    responses: { 200: { description: "Spin state", ...json(DailySpinState) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/games/daily-spin", tags: ["games"], operationId: "spinDailySpin",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(20, 3600),
    summary: "Today's one free spin (IST day). The server draws with a CSPRNG. A second call the same day returns the same prize.",
    request: { headers: idempotency },
    responses: { 200: { description: "Prize", ...json(DailySpinResult) }, 409: err("Games are sleeping (12 AM to 5 AM IST)"), ...authErrors },
  },
  {
    method: "get", path: "/v1/games/confidence-duel", tags: ["games"], operationId: "startConfidenceDuel",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: perUser(60, 3600),
    summary: "Start a solo duel against the clock: 5 published practice questions (no answers) and the scoring rules.",
    request: { query: ConfidenceDuelQuery },
    responses: { 200: { description: "Duel", ...json(ConfidenceDuel) }, 404: err("Exam not found"), 409: err("Sleeping or not enough questions"), ...authErrors },
  },
  {
    method: "post", path: "/v1/games/confidence-duel/{duelId}/submit", tags: ["games"], operationId: "submitConfidenceDuel",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(60, 3600),
    summary: "Submit answers with a confidence (1 to 3) each. The server grades and scores calibration; Points are capped per day.",
    request: { headers: idempotency, params: z.object({ duelId: z.uuid() }), body: json(SubmitDuelBody) },
    responses: { 200: { description: "Graded", ...json(DuelResult) }, 404: err("Duel not found"), 409: err("Already submitted"), ...authErrors },
  },
  {
    method: "get", path: "/v1/games/flame-dash", tags: ["games"], operationId: "getFlameDash",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: perUser(120, 3600),
    summary: "Flame Dash today: rules, what is awarded, whether today's scored run is used, the friends board and the flame trail.",
    request: { query: FlameDashQuery },
    responses: { 200: { description: "State", ...json(FlameDashState) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/games/flame-dash/start", tags: ["games"], operationId: "startFlameDash",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 3600),
    summary: "Start today's scored run (the server clock starts) or, after it, a practice run. The course has no answers. A repeat call within the run returns the same run.",
    request: { headers: idempotency, body: json(FlameDashStartBody) },
    responses: { 200: { description: "Course", ...json(FlameDashCourse) }, 409: err("Sleeping, already played, practice not open yet or not enough questions"), ...authErrors },
  },
  {
    method: "post", path: "/v1/games/flame-dash/submit", tags: ["games"], operationId: "submitFlameDash",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 3600),
    summary: "Submit the lane choices with timestamps. The server scores them against the stored course and server time. One scored run a day.",
    request: { headers: idempotency, body: json(FlameDashSubmitBody) },
    responses: { 200: { description: "Scored", ...json(FlameDashResult) }, 404: err("No run started"), 409: err("Already played or the course changed"), ...authErrors },
  },
  {
    method: "post", path: "/v1/games/flame-dash/practice", tags: ["games"], operationId: "submitFlameDashPractice",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(60, 3600),
    summary: "Grade a practice run on the same course. Nothing is recorded and nothing is awarded. Opens after today's scored run.",
    request: { headers: idempotency, body: json(FlameDashSubmitBody) },
    responses: { 200: { description: "Graded", ...json(FlameDashResult) }, 409: err("Practice not open yet or the course changed"), ...authErrors },
  },
  {
    method: "put", path: "/v1/games/flame-dash/board", tags: ["games"], operationId: "setFlameDashBoard",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 3600),
    summary: "Opt in or out of the friends-only board. Your score shows only to mates and squad mates who also opted in. There is no public board.",
    request: { headers: idempotency, body: json(FlameDashBoardOptInBody) },
    responses: { 200: { description: "Saved", ...json(FlameDashBoardOptIn) }, ...authErrors },
  },
];
