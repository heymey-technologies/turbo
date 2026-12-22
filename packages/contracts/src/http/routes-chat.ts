import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  AddSquadMembersBody,
  AddSquadMembersResult,
  ChatImageUpload,
  ChatImageUploadBody,
  ChatPresence,
  ChatPresenceQuery,
  ChatPrivacy,
  ChatPrivacyBody,
  DeleteMessageBody,
  ForwardBody,
  ForwardResult,
  MessageInfo,
  MuteSquadBody,
  PinMessageBody,
  ChatReactBody,
  SetSquadAdminBody,
  ShareToChatBody,
  ShareToChatResult,
  StarBody,
  StarredList,
  UpdateSquadInfoBody,
} from "./chat.js";
import { Ok } from "./squads.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const squadId = z.object({ squadId: z.uuid() });
const messageId = z.object({ messageId: z.uuid() });
const memberParams = z.object({ squadId: z.uuid(), userId: z.uuid() });
const okRoute = (description: string) => ({ 200: { description, ...json(Ok) }, ...authErrors });

/** WhatsApp-style squad chat (r30). Squad messages themselves stay on the routes in routes.ts. */
export const chatRoutes: HmRoute[] = [
  {
    method: "post", path: "/v1/squads/{squadId}/info", tags: ["squads"], operationId: "updateSquadInfo",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Admins: change the group description or pick a new group icon from the in-app set. Adds a line to the chat.",
    request: { params: squadId, headers: idempotency, body: json(UpdateSquadInfoBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/squads/{squadId}/members", tags: ["squads"], operationId: "addSquadMembers",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Admins: add people I follow and who follow me back. Others are skipped with a reason.",
    request: { params: squadId, headers: idempotency, body: json(AddSquadMembersBody) },
    responses: { 200: { description: "Result", ...json(AddSquadMembersResult) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/squads/{squadId}/members/{userId}/remove", tags: ["squads"], operationId: "removeSquadMember",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Admins: remove a member. Only the captain can remove another admin.",
    request: { params: memberParams, headers: idempotency },
    responses: okRoute("Removed"),
  },
  {
    method: "post", path: "/v1/squads/{squadId}/members/{userId}/admin", tags: ["squads"], operationId: "setSquadAdmin",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Admins: make a member an admin, or take admin back.",
    request: { params: memberParams, headers: idempotency, body: json(SetSquadAdminBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/squads/{squadId}/delete", tags: ["squads"], operationId: "deleteSquad",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(10, 600),
    summary: "Admins: delete the squad for everyone, with its messages and photos.",
    request: { params: squadId, headers: idempotency },
    responses: okRoute("Deleted"),
  },
  {
    method: "post", path: "/v1/squads/{squadId}/mute", tags: ["squads"], operationId: "muteSquad",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Mute or unmute the chat badge of this squad.",
    request: { params: squadId, headers: idempotency, body: json(MuteSquadBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/squads/{squadId}/pin", tags: ["squads"], operationId: "pinSquadMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Admins: pin one message to the top of the chat, or send messageId null to unpin.",
    request: { params: squadId, headers: idempotency, body: json(PinMessageBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/squads/{squadId}/images", tags: ["squads"], operationId: "createChatImageUpload",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(40, 600),
    summary: "A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.",
    request: { params: squadId, headers: idempotency, body: json(ChatImageUploadBody) },
    responses: { 200: { description: "Upload URL", ...json(ChatImageUpload) }, 503: err("IMAGE_UPLOADS_DISABLED"), ...authErrors },
  },
  {
    method: "post", path: "/v1/squads/messages/{messageId}/react", tags: ["squads"], operationId: "reactToSquadMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "React with an emoji. The same emoji again, or null, takes it back.",
    request: { params: messageId, headers: idempotency, body: json(ChatReactBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/squads/messages/{messageId}/star", tags: ["squads"], operationId: "starSquadMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "Star or unstar a message. Stars are private to me.",
    request: { params: messageId, headers: idempotency, body: json(StarBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/squads/messages/{messageId}/delete", tags: ["squads"], operationId: "deleteSquadMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Delete for me, or for everyone (the sender within 48 hours, an admin any time).",
    request: { params: messageId, headers: idempotency, body: json(DeleteMessageBody) },
    responses: okRoute("Deleted"),
  },
  {
    method: "get", path: "/v1/squads/messages/{messageId}/info", tags: ["squads"], operationId: "squadMessageInfo",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "Message info for my own message: who has it and who has seen it (seen only with read receipts on).",
    request: { params: messageId },
    responses: { 200: { description: "Info", ...json(MessageInfo) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/chats/starred", tags: ["squads"], operationId: "starredChatMessages",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(300, 600),
    summary: "My starred squad messages, newest first.",
    responses: { 200: { description: "Starred", ...json(StarredList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/chats/forward", tags: ["squads"], operationId: "forwardChatMessages",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(30, 600),
    summary: "Forward up to 5 text or shared-item messages to up to 5 squads or people. Photos are skipped.",
    request: { headers: idempotency, body: json(ForwardBody) },
    responses: { 200: { description: "Result", ...json(ForwardResult) }, 422: err("SQUAD_MESSAGE_BLOCKED"), ...authErrors },
  },
  {
    method: "post", path: "/v1/chats/share", tags: ["squads"], operationId: "shareToChat",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Share a post, doubt or any object into a squad or one-to-one chat as a preview card. Not for under-18 accounts.",
    request: { headers: idempotency, body: json(ShareToChatBody) },
    responses: { 200: { description: "Shared", ...json(ShareToChatResult) }, 422: err("SQUAD_MESSAGE_BLOCKED"), ...authErrors },
  },
  {
    method: "get", path: "/v1/chats/privacy", tags: ["squads"], operationId: "getChatPrivacy",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(120, 600),
    summary: "My last seen and read receipt settings.",
    responses: { 200: { description: "Settings", ...json(ChatPrivacy) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/chats/privacy", tags: ["squads"], operationId: "setChatPrivacy",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Choose who sees my last seen (everyone, my contacts, nobody) and turn read receipts on or off.",
    request: { headers: idempotency, body: json(ChatPrivacyBody) },
    responses: { 200: { description: "Saved", ...json(ChatPrivacy) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/chats/presence", tags: ["squads"], operationId: "getChatPresence",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(1200, 600),
    summary: "Active now and last seen for up to 50 people, as far as each person allows.",
    request: { query: ChatPresenceQuery },
    responses: { 200: { description: "Presence", ...json(ChatPresence) }, ...authErrors },
  },
];
