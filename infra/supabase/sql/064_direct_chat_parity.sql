-- 064_direct_chat_parity: one-to-one chat gets the squad chat features (r32). Run after 038 and 041. Safe to run again.
-- DirectMessage: reply, forwarded flag, photo path (private chat-images bucket, direct/<chatId>/<id>), delete for everyone.
-- DirectChatMember: delivered and seen times for the ticks. DirectChat: one pinned message.
-- Reactions, stars and "delete for me" reuse the ChatMessageReaction, ChatMessageStar and ChatMessageHidden tables from
-- 041: they have no foreign key and message ids are unique across both kinds of chat.

BEGIN;

ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "replyToId" UUID;
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "forwarded" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "imagePath" TEXT;
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "deletedAt" TIMESTAMP(3);
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "deletedBy" UUID;

ALTER TABLE "DirectChatMember" ADD COLUMN IF NOT EXISTS "lastDeliveredAt" TIMESTAMP(3);
ALTER TABLE "DirectChatMember" ADD COLUMN IF NOT EXISTS "lastSeenReceiptAt" TIMESTAMP(3);

ALTER TABLE "DirectChat" ADD COLUMN IF NOT EXISTS "pinnedMessageId" UUID;

COMMIT;
