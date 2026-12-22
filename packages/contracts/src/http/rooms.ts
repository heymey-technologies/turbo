import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/**
 * Cam study rooms and the calendar subscription feed (ADR 0016). Video and audio go peer to peer (WebRTC); the API
 * relays signalling text only and keeps the room timer. Nothing is recorded.
 */
export const Room = z
  .object({
    id: z.uuid(),
    title: z.string(),
    squadId: z.uuid().nullable(),
    maxPeople: z.int(),
    /** Only shown to people in the room, for rooms that are not squad rooms. */
    inviteCode: z.string().nullable(),
    status: z.enum(["open", "closed"]),
    isOwner: z.boolean(),
    createdAt: z.iso.datetime(),
    endsAt: z.iso.datetime(),
  })
  .openapi("Room");

export const RoomListItem = Room.extend({ peopleNow: z.int(), joined: z.boolean() }).openapi("RoomListItem");
export const RoomList = z.object({ items: z.array(RoomListItem) }).openapi("RoomList");

export const RoomPeer = z
  .object({
    userId: z.uuid(),
    displayName: z.string(),
    isOwner: z.boolean(),
    isMe: z.boolean(),
    joinedAt: z.iso.datetime(),
  })
  .openapi("RoomPeer");

export const RoomIceServer = z
  .object({ urls: z.array(z.string()), username: z.string().nullable(), credential: z.string().nullable() })
  .openapi("RoomIceServer");

export const RoomState = z
  .object({
    room: Room,
    /** People actually connected right now (still polling). Never padded. */
    peers: z.array(RoomPeer),
    /** Server time, so the app shows the shared timer against `room.endsAt` without trusting the phone clock. */
    serverNow: z.iso.datetime(),
    /** STUN (and, if configured, TURN) servers for WebRTC. */
    iceServers: z.array(RoomIceServer),
    /** How often to poll for signals, in milliseconds. */
    pollMs: z.int(),
  })
  .openapi("RoomState");

export const CreateRoomBody = z
  .object({
    title: z.string().trim().min(1).max(60),
    squadId: z.uuid().nullable().optional(),
    minutes: z.int().min(15).max(900),
    maxPeople: z.int().min(2).max(6).optional(),
  })
  .openapi("CreateRoomBody");

export const JoinRoomBody = z
  .object({ roomId: z.uuid().optional(), inviteCode: z.string().trim().min(4).max(12).optional() })
  .refine((b) => Boolean(b.roomId) !== Boolean(b.inviteCode), { message: "Send roomId or inviteCode" })
  .openapi("JoinRoomBody");

export const RoomSignalKind = z.enum(["offer", "answer", "ice", "bye"]).openapi("RoomSignalKind");

export const SendSignalBody = z
  .object({ toUserId: z.uuid(), kind: RoomSignalKind, payload: z.string().min(1).max(8192) })
  .openapi("SendSignalBody");

export const SignalSent = z.object({ id: z.uuid() }).openapi("SignalSent");

export const RoomSignal = z
  .object({
    id: z.uuid(),
    fromUserId: z.uuid(),
    kind: RoomSignalKind,
    payload: z.string(),
    createdAt: z.iso.datetime(),
  })
  .openapi("RoomSignal");

export const RoomSignalList = z
  .object({ items: z.array(RoomSignal), serverNow: z.iso.datetime() })
  .openapi("RoomSignalList");

export const SignalsQuery = z.object({ after: z.iso.datetime().optional() });

export const RemovePeerBody = z.object({ userId: z.uuid() }).openapi("RemovePeerBody");

export const ReportRoomBody = z
  .object({
    reason: z.enum(["harassment", "spam", "hate", "self_harm", "cheating", "other"]),
    note: z.string().max(500).nullable().optional(),
  })
  .openapi("ReportRoomBody");

export const RoomDone = z.object({ ok: z.boolean() }).openapi("RoomDone");

// ------------------------------------------------------------------ calendar feed

export const CalendarFeedStatus = z
  .object({ active: z.boolean(), createdAt: z.iso.datetime().nullable() })
  .openapi("CalendarFeedStatus");

/** The secret link, shown once. Anyone with it can read the calendar, so the app says so and offers "Make a new link". */
export const CalendarFeedLink = z
  .object({
    /** Path on the API host, for example /v1/calendar/abc.ics. The app adds its API base URL (https://) and offers webcal://. */
    path: z.string(),
    createdAt: z.iso.datetime(),
  })
  .openapi("CalendarFeedLink");

export const CalendarFeedToken = z.object({ token: z.string() });
