import { z } from "../zod.js";
import { PostAuthor } from "./feed.js";
import { ChatReaction } from "./squads.js";

/**
 * Direct messages (r29): one chat per pair of people. Messages are encrypted at rest and disappear after the chat's
 * timer (0 = never, 86400 = 24 hours, 604800 = 7 days, the default). People under 18 never appear here.
 */
export const DISAPPEAR_SECONDS = [0, 86400, 604800] as const;

export const DirectChatSummary = z
  .object({
    chatId: z.uuid(),
    person: PostAuthor,
    muted: z.boolean(),
    /** 0 = messages stay, otherwise they disappear this many seconds after they are sent. */
    disappearSeconds: z.int(),
  })
  .openapi("DirectChatSummary");

export const DirectChatItem = z
  .object({
    chatId: z.uuid(),
    person: PostAuthor,
    muted: z.boolean(),
    disappearSeconds: z.int(),
    unread: z.int(),
    last: z
      .object({ id: z.uuid(), body: z.string().nullable(), hidden: z.boolean(), mine: z.boolean(), createdAt: z.iso.datetime() })
      .nullable(),
  })
  .openapi("DirectChatItem");

/** Chats with something to show, newest first. `totalUnread` leaves out muted chats. */
export const DirectChatInbox = z
  .object({ items: z.array(DirectChatItem), totalUnread: z.int() })
  .openapi("DirectChatInbox");

export const OpenDirectChatBody = z.object({ userId: z.uuid() }).strict().openapi("OpenDirectChatBody");

export const DirectMessageKind = z.enum(["text", "image", "share"]);

export const DirectQuote = z
  .object({ id: z.uuid(), mine: z.boolean(), snippet: z.string(), kind: DirectMessageKind })
  .openapi("DirectQuote");

/**
 * One message. `tick` is only set on my own messages: sent (one tick), delivered (two) or seen (two yellow, only when
 * both people have read receipts on). `body` and `imageUrl` are null once a message is deleted or hidden by moderation.
 */
export const DirectMessageView = z
  .object({
    id: z.uuid(),
    mine: z.boolean(),
    /** null when a moderator removed it, it was deleted for everyone, or it cannot be read. */
    body: z.string().nullable(),
    hidden: z.boolean(),
    deleted: z.boolean(),
    kind: DirectMessageKind,
    createdAt: z.iso.datetime(),
    /** When it disappears; null when the chat timer was off. */
    expiresAt: z.iso.datetime().nullable(),
    tick: z.enum(["sent", "delivered", "seen"]).nullable(),
    replyTo: DirectQuote.nullable(),
    forwarded: z.boolean(),
    reactions: z.array(ChatReaction),
    starred: z.boolean(),
    imageUrl: z.string().nullable(),
  })
  .openapi("DirectMessageView");

/** Whether the other person is active now and when they were last seen, as far as both privacy settings allow. */
export const DirectPresence = z
  .object({ online: z.boolean(), lastSeenAt: z.iso.datetime().nullable() })
  .openapi("DirectPresence");

export const DirectMessages = z
  .object({
    items: z.array(DirectMessageView),
    pinned: DirectMessageView.nullable(),
    muted: z.boolean(),
    disappearSeconds: z.int(),
    person: PostAuthor.nullable(),
    presence: DirectPresence,
  })
  .openapi("DirectMessages");

export const DirectMessagesQuery = z.object({ after: z.iso.datetime().optional() });

/** Text, a reply, a forwarded text, or a photo (imageId from the upload step) with an optional caption. */
export const SendDirectMessageBody = z
  .object({
    body: z.string().max(1000),
    replyToId: z.uuid().optional(),
    imageId: z.string().min(1).max(80).optional(),
    forwarded: z.boolean().optional(),
  })
  .strict()
  .refine((b) => b.imageId !== undefined || b.body.trim().length > 0, { message: "A message needs text or a photo.", path: ["body"] })
  .openapi("SendDirectMessageBody");

export const DirectPinBody = z.object({ messageId: z.uuid().nullable() }).strict().openapi("DirectPinBody");

export const DirectChatSettingsBody = z
  .object({
    muted: z.boolean().optional(),
    disappearSeconds: z.int().min(0).max(604800).optional(),
  })
  .strict()
  .openapi("DirectChatSettingsBody");

export const DirectChatSettings = z
  .object({ muted: z.boolean(), disappearSeconds: z.int() })
  .openapi("DirectChatSettings");
