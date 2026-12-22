-- 041_chat_squad_features: WhatsApp-style squad chat (r30). Run after 007 and 038. Safe to run again.
-- Adds to squads and their chat: group icon, pinned message, mute, delivery and seen receipts, message kinds (text,
-- image, share, system), reply, forward, delete for everyone, and the tables for reactions, stars and "delete for me".
-- Fresh databases get the same columns from 007 (generated from the Prisma schema); this file brings older ones up.

BEGIN;

ALTER TABLE "Squad" ADD COLUMN IF NOT EXISTS "iconKey" TEXT NOT NULL DEFAULT 'lamp';
ALTER TABLE "Squad" ADD COLUMN IF NOT EXISTS "pinnedMessageId" UUID;

ALTER TABLE "SquadMember" ADD COLUMN IF NOT EXISTS "mutedAt" TIMESTAMP(3);
ALTER TABLE "SquadMember" ADD COLUMN IF NOT EXISTS "lastDeliveredAt" TIMESTAMP(3);
ALTER TABLE "SquadMember" ADD COLUMN IF NOT EXISTS "lastSeenReceiptAt" TIMESTAMP(3);

ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "kind" TEXT NOT NULL DEFAULT 'text';
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "replyToId" UUID;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "forwarded" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "imagePath" TEXT;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "shareType" TEXT;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "shareId" TEXT;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "shareTitle" TEXT;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "shareSubtitle" TEXT;
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "deletedAt" TIMESTAMP(3);
ALTER TABLE "ChatMessage" ADD COLUMN IF NOT EXISTS "deletedBy" UUID;

CREATE TABLE IF NOT EXISTS "ChatMessageReaction" (
    "messageId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "emoji" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ChatMessageReaction_pkey" PRIMARY KEY ("messageId", "userId")
);

CREATE TABLE IF NOT EXISTS "ChatMessageStar" (
    "messageId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ChatMessageStar_pkey" PRIMARY KEY ("messageId", "userId")
);

CREATE TABLE IF NOT EXISTS "ChatMessageHidden" (
    "messageId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ChatMessageHidden_pkey" PRIMARY KEY ("messageId", "userId")
);

CREATE INDEX IF NOT EXISTS "ChatMessageStar_userId_createdAt_idx" ON "ChatMessageStar"("userId", "createdAt");
CREATE INDEX IF NOT EXISTS "ChatMessageHidden_userId_idx" ON "ChatMessageHidden"("userId");

-- Same lock-down as 012: RLS on, no policies, no rights for anon and authenticated. Only the API reads these.
ALTER TABLE "ChatMessageReaction" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "ChatMessageStar" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "ChatMessageHidden" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "ChatMessageReaction", "ChatMessageStar", "ChatMessageHidden" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: missing must be 0 and new_columns must be 15.
SELECT '041_chat_squad_features' AS file,
  3 - count(to_regclass(format('public.%I', t))) AS missing,
  (SELECT count(*) FROM information_schema.columns WHERE table_schema = 'public'
     AND ((table_name = 'Squad' AND column_name IN ('iconKey', 'pinnedMessageId'))
       OR (table_name = 'SquadMember' AND column_name IN ('mutedAt', 'lastDeliveredAt', 'lastSeenReceiptAt'))
       OR (table_name = 'ChatMessage' AND column_name IN ('kind', 'replyToId', 'forwarded', 'imagePath', 'shareType', 'shareId', 'shareTitle', 'shareSubtitle', 'deletedAt', 'deletedBy')))) AS new_columns
FROM unnest(ARRAY['ChatMessageReaction', 'ChatMessageStar', 'ChatMessageHidden']::text[]) AS t;
