-- r32_catch_up: everything release r32 added to the database, in order, in one paste. Safe to run again.
-- Run in the Supabase SQL editor of the project the app talks to (staging first, then production).
-- Needs 038, 041, 060 and 021 to have been run before (they were part of earlier releases).
-- Contents: 064 direct chat parity, 065 chat image index, 066 comment replies, 067 comment likes, 068 product promos.
-- After it runs, run 012_rls_grants.sql once more (row level security for anything new), then check the SELECT at the bottom.

-- ===== 064_direct_chat_parity =====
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

-- ===== 065_direct_chat_image_index =====
-- 065_direct_chat_image_index: lets the API check in one lookup that a chat photo was not already used (r32).
-- Run after 064. Safe to run again.

BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS "DirectMessage_imagePath_key" ON "DirectMessage"("imagePath") WHERE "imagePath" IS NOT NULL;

COMMIT;

-- ===== 066_comment_replies =====
-- 066_comment_replies: threaded replies on post comments (r32). Run after 060. Safe to run again.
-- Replies are one level deep: "parentCommentId" always points at a top-level comment. Row level security stays on
-- (it was enabled for "PostComment" in 007 and 012); nothing here changes who can read or write through the API.

BEGIN;

ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "parentCommentId" UUID;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "replyToUserId" UUID;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "likeCount" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "replyCount" INTEGER NOT NULL DEFAULT 0;

CREATE INDEX IF NOT EXISTS "PostComment_parentCommentId_createdAt_idx" ON "PostComment"("parentCommentId", "createdAt");

ALTER TABLE "PostComment" ENABLE ROW LEVEL SECURITY;

COMMIT;

SELECT '066_comment_replies' AS file,
       (SELECT count(*) FROM information_schema.columns
         WHERE table_name = 'PostComment' AND column_name IN ('parentCommentId','replyToUserId','likeCount','replyCount')) AS columns_present_of_4,
       (SELECT relrowsecurity FROM pg_class WHERE relname = 'PostComment') AS rls_on;

-- ===== 067_comment_likes =====
-- 067_comment_likes: one like per person per comment or reply (r32). Run after 066. Safe to run again.

BEGIN;

CREATE TABLE IF NOT EXISTS "PostCommentLike" (
    "commentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PostCommentLike_pkey" PRIMARY KEY ("commentId","userId")
);

CREATE INDEX IF NOT EXISTS "PostCommentLike_userId_idx" ON "PostCommentLike"("userId");

ALTER TABLE "PostCommentLike" ENABLE ROW LEVEL SECURITY;

COMMIT;

SELECT '067_comment_likes' AS file,
       (SELECT count(*) FROM information_schema.tables WHERE table_name = 'PostCommentLike') AS table_present,
       (SELECT relrowsecurity FROM pg_class WHERE relname = 'PostCommentLike') AS rls_on;

-- ===== 068_product_promos =====
-- 068_product_promos: real promotions on Product (Desk Finance). Run after 021. Safe to run again.
-- A promo is real only while "listPricePaise" is above "pricePaise" and "promoEndsAt" (if set) is in the future.
-- "razorpayPlans" holds one Razorpay plan per mode and amount ("test:12900" -> plan id), so a promo price gets its
-- own plan and the normal price keeps its plan. Existing subscriptions keep the amount they were created at.
BEGIN;

ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "razorpayPlans" jsonb NOT NULL DEFAULT '{}'::jsonb;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "listPricePaise" integer;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "promoLabel" text;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "promoEndsAt" timestamptz;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Product_promo_prices_check') THEN
    ALTER TABLE "Product" ADD CONSTRAINT "Product_promo_prices_check"
      CHECK ("listPricePaise" IS NULL OR "listPricePaise" > "pricePaise");
  END IF;
END $$;

COMMIT;

-- ===== check: every row below must say ok = true =====
SELECT c.tbl, c.col,
       EXISTS (SELECT 1 FROM information_schema.columns i
               WHERE i.table_schema = 'public' AND i.table_name = c.tbl AND i.column_name = c.col) AS ok
FROM (VALUES
  ('DirectMessage', 'replyToId'), ('DirectMessage', 'forwarded'), ('DirectMessage', 'imagePath'),
  ('DirectMessage', 'deletedAt'), ('DirectMessage', 'deletedBy'),
  ('DirectChatMember', 'lastDeliveredAt'), ('DirectChatMember', 'lastSeenReceiptAt'),
  ('DirectChat', 'pinnedMessageId'), ('PostComment', 'parentCommentId')
) AS c(tbl, col);
