import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";
import { ChatMessageView } from "./squads.js";

extendZodWithOpenApi(z);

/** WhatsApp-style chat (r30): reactions, stars, pins, deletes, forwarding, shares, group admin, images, presence. */

export const ChatTargetType = z.enum(["squad", "direct", "person"]);

export const UpdateSquadInfoBody = z
  .object({
    description: z.string().max(300).optional(),
    /** One of the in-app icon keys (lamp, book, rocket, target, trophy, flame, star, brain, owl, mountain, compass, pencil, clock, leaf, bolt, heart). */
    iconKey: z.string().min(2).max(20).optional(),
  })
  .strict()
  .openapi("UpdateSquadInfoBody");

export const AddSquadMembersBody = z.object({ userIds: z.array(z.uuid()).min(1).max(10) }).strict().openapi("AddSquadMembersBody");

export const AddSquadMembersResult = z
  .object({
    added: z.array(z.uuid()),
    skipped: z.array(
      z.object({ userId: z.uuid(), reason: z.enum(["already_in", "not_found", "not_contact", "squad_limit", "full", "not_available"]) }),
    ),
  })
  .openapi("AddSquadMembersResult");

export const SetSquadAdminBody = z.object({ admin: z.boolean() }).strict().openapi("SetSquadAdminBody");
export const MuteSquadBody = z.object({ muted: z.boolean() }).strict().openapi("MuteSquadBody");
export const LeaveSquadResult = z.object({ ok: z.boolean(), squadDeleted: z.boolean() }).openapi("LeaveSquadResult");

export const PinMessageBody = z.object({ messageId: z.uuid().nullable() }).strict().openapi("PinMessageBody");
/** An emoji, or null to take my reaction back. Choosing the same emoji again also takes it back. */
export const ChatReactBody = z.object({ emoji: z.string().min(1).max(16).nullable() }).strict().openapi("ChatReactBody");
export const StarBody = z.object({ starred: z.boolean() }).strict().openapi("StarBody");
export const DeleteMessageBody = z.object({ scope: z.enum(["me", "everyone"]) }).strict().openapi("DeleteMessageBody");

export const MessageInfoPerson = z.object({ userId: z.uuid(), displayName: z.string(), delivered: z.boolean(), seen: z.boolean() });
export const MessageInfo = z
  .object({
    sentAt: z.iso.datetime(),
    tick: z.enum(["sent", "delivered", "seen"]),
    /** False when I turned read receipts off: nobody is shown as having seen it. */
    receiptsOn: z.boolean(),
    seen: z.array(MessageInfoPerson),
    delivered: z.array(MessageInfoPerson),
    waiting: z.array(MessageInfoPerson),
  })
  .openapi("MessageInfo");

export const StarredList = z
  .object({ items: z.array(z.object({ squadId: z.uuid(), squadName: z.string(), message: ChatMessageView })) })
  .openapi("StarredList");

export const ChatImageUploadBody = z
  .object({ contentType: z.enum(["image/jpeg", "image/png", "image/webp"]) })
  .strict()
  .openapi("ChatImageUploadBody");

export const ChatImageUpload = z
  .object({ imageId: z.string(), uploadUrl: z.string(), expiresAt: z.iso.datetime(), maxBytes: z.int() })
  .openapi("ChatImageUpload");

export const ChatTarget = z.object({ targetType: ChatTargetType, targetId: z.string().min(1).max(64) }).strict().openapi("ChatTarget");

export const ForwardBody = z
  .object({ messageIds: z.array(z.uuid()).min(1).max(5), targets: z.array(ChatTarget).min(1).max(5) })
  .strict()
  .openapi("ForwardBody");
export const ForwardResult = z.object({ sent: z.int(), skipped: z.int() }).openapi("ForwardResult");

/**
 * Share anything into a chat as a preview card. `targetType` squad: `targetId` is the squad id. direct: the one-to-one
 * chat id. person: a user id (the chat is opened first, under the usual direct message rules). The card is drawn from
 * `title` and `subtitle`; the app opens the object from `objectType` and `objectId`.
 */
export const ShareToChatBody = z
  .object({
    targetType: ChatTargetType,
    targetId: z.string().min(1).max(64),
    objectType: z.string().regex(/^[a-z][a-z_]{1,23}$/),
    objectId: z.string().regex(/^[A-Za-z0-9_-]{1,64}$/),
    title: z.string().min(1).max(80),
    subtitle: z.string().max(140).nullish(),
    note: z.string().max(300).nullish(),
  })
  .strict()
  .openapi("ShareToChatBody");

export const ShareToChatResult = z
  .object({ targetType: z.enum(["squad", "direct"]), targetId: z.string(), messageId: z.string() })
  .openapi("ShareToChatResult");

export const ChatPrivacy = z
  .object({ lastSeenVisibility: z.enum(["everyone", "contacts", "nobody"]), readReceipts: z.boolean() })
  .openapi("ChatPrivacy");

export const ChatPrivacyBody = z
  .object({ lastSeenVisibility: z.enum(["everyone", "contacts", "nobody"]).optional(), readReceipts: z.boolean().optional() })
  .strict()
  .openapi("ChatPrivacyBody");

/** Comma separated user ids, at most 50. */
export const ChatPresenceQuery = z.object({ userIds: z.string().min(36).max(1900) });
export const ChatPresence = z
  .object({ items: z.array(z.object({ userId: z.uuid(), online: z.boolean(), lastSeenAt: z.iso.datetime().nullable() })) })
  .openapi("ChatPresence");
