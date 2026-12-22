import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  CalendarFeedLink,
  CalendarFeedStatus,
  CreateRoomBody,
  JoinRoomBody,
  RemovePeerBody,
  ReportRoomBody,
  Room,
  RoomDone,
  RoomList,
  RoomSignalList,
  RoomState,
  SendSignalBody,
  SignalSent,
  SignalsQuery,
} from "./rooms.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const roomId = z.object({ roomId: z.uuid() });
const notFound = { 404: err("ROOM_NOT_FOUND") };

/** Cam study rooms (ADR 0016). Adults only: every route here is refused for an under-18 account by the platform guard. */
export const roomRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/rooms", tags: ["rooms"], operationId: "listRooms",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "Open study rooms of my squads and rooms I started or am in.",
    responses: { 200: { description: "Rooms", ...json(RoomList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/rooms", tags: ["rooms"], operationId: "createRoom",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(20, 3600),
    summary: "Start a study room (2 to 6 people, 15 minutes to 15 hours). A squad room is for that squad; any other room gets an invite code.",
    request: { headers: idempotency, body: json(CreateRoomBody) },
    responses: { 200: { description: "Room", ...json(Room) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/rooms/join", tags: ["rooms"], operationId: "joinRoom",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Join a squad room by id (squad members only) or any room by its invite code. Leaves any other room.",
    request: { headers: idempotency, body: json(JoinRoomBody) },
    responses: {
      200: { description: "Room", ...json(Room) }, ...authErrors, ...notFound,
      409: err("ROOM_FULL or ROOM_CLOSED"),
    },
  },
  {
    method: "get", path: "/v1/rooms/{roomId}", tags: ["rooms"], operationId: "getRoom",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 60),
    summary: "The room I am in: people connected now, the shared timer and the ICE servers.",
    request: { params: roomId },
    responses: { 200: { description: "Room state", ...json(RoomState) }, ...authErrors, ...notFound, 409: err("ROOM_CLOSED") },
  },
  {
    method: "get", path: "/v1/rooms/{roomId}/signals", tags: ["rooms"], operationId: "listRoomSignals",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(150, 60),
    summary: "My unread signalling messages (oldest first); reading them marks them read and keeps me shown as present. Poll every 1 to 2 seconds while in the room only.",
    request: { params: roomId, query: SignalsQuery },
    responses: { 200: { description: "Signals", ...json(RoomSignalList) }, ...authErrors, ...notFound, 409: err("ROOM_CLOSED") },
  },
  {
    method: "post", path: "/v1/rooms/{roomId}/signals", tags: ["rooms"], operationId: "sendRoomSignal",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(300, 60),
    summary: "Send an offer, answer, ICE candidate or bye to one person in the room (at most 8 KB). Relayed as text, never stored after 10 minutes.",
    request: { params: roomId, headers: idempotency, body: json(SendSignalBody) },
    responses: {
      200: { description: "Sent", ...json(SignalSent) }, ...authErrors, ...notFound,
      409: err("ROOM_CLOSED"), 413: err("ROOM_SIGNAL_TOO_LARGE"),
    },
  },
  {
    method: "post", path: "/v1/rooms/{roomId}/leave", tags: ["rooms"], operationId: "leaveRoom",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Leave the room.",
    request: { params: roomId, headers: idempotency },
    responses: { 200: { description: "Left", ...json(RoomDone) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/rooms/{roomId}/close", tags: ["rooms"], operationId: "closeRoom",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "End the room for everyone. The person who started it only.",
    request: { params: roomId, headers: idempotency },
    responses: { 200: { description: "Closed", ...json(RoomDone) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/rooms/{roomId}/remove", tags: ["rooms"], operationId: "removeRoomPeer",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Remove a person from the room; they cannot rejoin it. The person who started it only.",
    request: { params: roomId, headers: idempotency, body: json(RemovePeerBody) },
    responses: { 200: { description: "Removed", ...json(RoomDone) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/rooms/{roomId}/report", tags: ["rooms", "moderation"], operationId: "reportRoom",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 3600),
    summary: "Report a room to moderators and leave it. A room a moderator acts on is hidden and closed to new joins.",
    request: { params: roomId, headers: idempotency, body: json(ReportRoomBody) },
    responses: { 200: { description: "Reported", ...json(RoomDone) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/desk/rooms/{roomId}/close", tags: ["rooms", "moderation", "desk"], operationId: "deskCloseRoom",
    auth: "desk", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Close a study room from Desk (for example after a report). Audited. Role MODERATOR or ADMIN.",
    request: { params: roomId, headers: idempotency },
    responses: { 200: { description: "Closed", ...json(RoomDone) }, ...authErrors, ...notFound },
  },

  // ---------------------------------------------------------------- calendar subscription feed
  {
    method: "get", path: "/v1/me/calendar-feed", tags: ["calendar"], operationId: "getCalendarFeed",
    auth: "user", idempotent: false, security: bearer,
    summary: "Whether I have a calendar subscription link. The link itself is shown only when made.",
    responses: { 200: { description: "Status", ...json(CalendarFeedStatus) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/calendar-feed", tags: ["calendar"], operationId: "createCalendarFeed",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 3600), sensitiveResponse: true,
    summary: "Make a new private calendar link (replaces the old one). Subscribe to it from Google Calendar (Other calendars, From URL) or any calendar app.",
    request: { headers: idempotency },
    responses: { 200: { description: "Link", ...json(CalendarFeedLink) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/calendar-feed/revoke", tags: ["calendar"], operationId: "revokeCalendarFeed",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 3600),
    summary: "Turn off my calendar link. Calendars subscribed to it stop updating.",
    request: { headers: idempotency },
    responses: { 200: { description: "Revoked", ...json(RoomDone) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/calendar/{token}.ics", tags: ["calendar"], operationId: "getCalendarFeedIcs",
    auth: "public", idempotent: false, rateLimit: [{ scope: "ip", limit: 60, windowSeconds: 600 }],
    summary: "The calendar (iCalendar, RFC 5545) for a private link: exam dates and planned study blocks for 14 days. Cached 15 minutes.",
    request: { params: z.object({ token: z.string().min(1).max(64) }) },
    responses: {
      200: { description: "iCalendar file", content: { "text/calendar": { schema: z.string() } } },
      404: err("CALENDAR_FEED_NOT_FOUND"),
      429: err("Rate limited (see Retry-After)"),
    },
  },
];
