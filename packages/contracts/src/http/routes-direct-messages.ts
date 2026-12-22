import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  DirectChatInbox,
  DirectChatSettings,
  DirectChatSettingsBody,
  DirectChatSummary,
  DirectPinBody,
  DirectMessages,
  DirectMessagesQuery,
  DirectMessageView,
  OpenDirectChatBody,
  SendDirectMessageBody,
} from "./direct-messages.js";
import { ChatImageUpload, ChatImageUploadBody, ChatReactBody, DeleteMessageBody, StarBody } from "./chat.js";
import { Deleted } from "./feed.js";
import { Ok, ReportChatBody } from "./squads.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];
const chatId = z.object({ chatId: z.uuid() });
const notFound = { 404: err("NOT_FOUND") };
const messageId = z.object({ messageId: z.uuid() });
const okRoute = (description: string) => ({ 200: { description, ...json(Ok) }, ...authErrors, ...notFound });

/** One-to-one messages (r29). People under 18 are blocked from all of them (minors.ts). */
export const directMessageRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/chats/direct", tags: ["messages"], operationId: "listDirectChats",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(600, 600),
    summary: "My one-to-one chats with something to show: last message and unread count each, newest first. Polled about once a minute.",
    responses: { 200: { description: "Chats", ...json(DirectChatInbox) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/chats/direct", tags: ["messages"], operationId: "openDirectChat",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Open (or start) my chat with one person. Allowed between people who follow each other, or when they allow messages from anyone (DM_NOT_ALLOWED otherwise).",
    request: { headers: idempotency, body: json(OpenDirectChatBody) },
    responses: { 200: { description: "Chat", ...json(DirectChatSummary) }, ...authErrors, 404: err("USER_NOT_FOUND") },
  },
  {
    method: "get", path: "/v1/chats/direct/{chatId}/messages", tags: ["messages"], operationId: "listDirectMessages",
    auth: "user", idempotent: false, security: bearer, rateLimit: perUser(1200, 600),
    summary: "The newest 50 messages that have not disappeared, oldest first; `after` returns only newer ones.",
    request: { params: chatId, query: DirectMessagesQuery },
    responses: { 200: { description: "Messages", ...json(DirectMessages) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/chats/direct/{chatId}/messages", tags: ["messages"], operationId: "sendDirectMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Send a message, a reply, a forwarded text or a photo with an optional caption. Same text rules as squad chat (no phone numbers, links, emails or handles), also on a caption. Stored encrypted; it disappears after the chat timer.",
    request: { params: chatId, headers: idempotency, body: json(SendDirectMessageBody) },
    responses: { 200: { description: "Sent", ...json(DirectMessageView) }, ...authErrors, ...notFound, 422: err("SQUAD_MESSAGE_BLOCKED") },
  },
  {
    method: "post", path: "/v1/chats/direct/{chatId}/read", tags: ["messages"], operationId: "markDirectChatRead",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(600, 600),
    summary: "Mark this chat read up to now (when it is opened).",
    request: { params: chatId, headers: idempotency },
    responses: { 200: { description: "Done", ...json(Ok) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/chats/direct/{chatId}/settings", tags: ["messages"], operationId: "updateDirectChat",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Mute the chat, or set when new messages disappear: off, 24 hours or 7 days. The timer applies to messages sent from now on.",
    request: { params: chatId, headers: idempotency, body: json(DirectChatSettingsBody) },
    responses: { 200: { description: "Settings", ...json(DirectChatSettings) }, ...authErrors, ...notFound },
  },
  {
    method: "delete", path: "/v1/chats/direct/{chatId}", tags: ["messages"], operationId: "deleteDirectChat",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Delete the chat for me. The other person keeps their copy; a new message from them brings the chat back.",
    request: { headers: idempotency, params: chatId },
    responses: { 200: { description: "Deleted", ...json(Deleted) }, ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/chats/direct/{chatId}/images", tags: ["messages"], operationId: "createDirectChatImageUpload",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(40, 600),
    summary: "A short-lived signed URL to upload one chat photo (jpeg, png or webp, up to 5 MB) to private storage. Send the returned imageId in the message.",
    request: { params: chatId, headers: idempotency, body: json(ChatImageUploadBody) },
    responses: { 200: { description: "Upload URL", ...json(ChatImageUpload) }, 503: err("IMAGE_UPLOADS_DISABLED"), ...authErrors, ...notFound },
  },
  {
    method: "post", path: "/v1/chats/direct/{chatId}/pin", tags: ["messages"], operationId: "pinDirectMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(60, 600),
    summary: "Pin one message of this chat, or clear the pin with null. Either person may pin.",
    request: { params: chatId, headers: idempotency, body: json(DirectPinBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/chats/direct/messages/{messageId}/react", tags: ["messages"], operationId: "reactToDirectMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "React with an emoji. The same emoji again, or null, takes it back.",
    request: { params: messageId, headers: idempotency, body: json(ChatReactBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/chats/direct/messages/{messageId}/star", tags: ["messages"], operationId: "starDirectMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(240, 600),
    summary: "Star or unstar a message. Stars are private to me.",
    request: { params: messageId, headers: idempotency, body: json(StarBody) },
    responses: okRoute("Saved"),
  },
  {
    method: "post", path: "/v1/chats/direct/messages/{messageId}/delete", tags: ["messages"], operationId: "deleteDirectMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(120, 600),
    summary: "Delete for me, or for everyone (the sender, within 48 hours; CHAT_DELETE_EXPIRED after that).",
    request: { params: messageId, headers: idempotency, body: json(DeleteMessageBody) },
    responses: okRoute("Deleted"),
  },
  {
    method: "post", path: "/v1/chats/direct/messages/{messageId}/report", tags: ["messages"], operationId: "reportDirectMessage",
    auth: "user", idempotent: true, security: bearer, rateLimit: perUser(20, 600),
    summary: "Report a message to the moderators. They receive the stored text and a few messages around it.",
    request: { params: z.object({ messageId: z.uuid() }), headers: idempotency, body: json(ReportChatBody) },
    responses: { 200: { description: "Reported", ...json(Ok) }, ...authErrors, ...notFound },
  },
];
