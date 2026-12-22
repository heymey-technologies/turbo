-- 038_direct_messages: one-to-one chats (r29). Run after 013 (jobs) and 012 (rights).
-- Messages are stored only as AES-256-GCM ciphertext (the API holds the key in CHAT_ENCRYPTION_KEY; the key is never in
-- the database or the repo). Each chat has a disappearing-message timer (0 = off, 86400 = 24 h, 604800 = 7 days, the
-- default). The API hides expired messages on every read; the heymey-purge-direct-messages job deletes them in chunks.
-- Safe to run again.

BEGIN;

CREATE TABLE IF NOT EXISTS "DirectChat" (
    "id" UUID NOT NULL,
    "userLow" UUID NOT NULL,
    "userHigh" UUID NOT NULL,
    "disappearSeconds" INTEGER NOT NULL DEFAULT 604800,
    "lastMessageAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "DirectChat_pkey" PRIMARY KEY ("id"),
    CONSTRAINT "DirectChat_pair_order" CHECK ("userLow" < "userHigh"),
    CONSTRAINT "DirectChat_disappear_allowed" CHECK ("disappearSeconds" IN (0, 86400, 604800))
);

CREATE TABLE IF NOT EXISTS "DirectChatMember" (
    "chatId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "mutedAt" TIMESTAMP(3),
    "clearedAt" TIMESTAMP(3),
    "lastReadAt" TIMESTAMP(3),
    CONSTRAINT "DirectChatMember_pkey" PRIMARY KEY ("chatId", "userId")
);

CREATE TABLE IF NOT EXISTS "DirectMessage" (
    "id" UUID NOT NULL,
    "chatId" UUID NOT NULL,
    "senderId" UUID NOT NULL,
    "ciphertext" BYTEA NOT NULL,
    "nonce" BYTEA NOT NULL,
    "keyVersion" INTEGER NOT NULL DEFAULT 1,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3),
    "hiddenAt" TIMESTAMP(3),
    CONSTRAINT "DirectMessage_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "DirectChat_userLow_userHigh_key" ON "DirectChat"("userLow", "userHigh");
CREATE INDEX IF NOT EXISTS "DirectChat_userHigh_idx" ON "DirectChat"("userHigh");
CREATE INDEX IF NOT EXISTS "DirectChatMember_userId_idx" ON "DirectChatMember"("userId");
CREATE INDEX IF NOT EXISTS "DirectMessage_chatId_createdAt_idx" ON "DirectMessage"("chatId", "createdAt");
CREATE INDEX IF NOT EXISTS "DirectMessage_expiresAt_idx" ON "DirectMessage"("expiresAt");

-- Same lock-down as 012: RLS on, no policies, no rights for anon and authenticated. Only the API (server role) reads these.
ALTER TABLE "DirectChat" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "DirectChatMember" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "DirectMessage" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "DirectChat", "DirectChatMember", "DirectMessage" FROM anon, authenticated;
  END IF;
END $$;

-- Purge expired messages: every 10 minutes the API deletes a chunk of rows whose expiresAt has passed and answers
-- done=false while more are left (the next call carries on). Idempotent. Needs heymey_run_job from 013.
SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname = 'heymey-purge-direct-messages';
SELECT cron.schedule('heymey-purge-direct-messages', '*/10 * * * *', $$SELECT public.heymey_run_job('purge-direct-messages')$$);

COMMIT;

-- Verify: missing must be 0, job must be 1.
SELECT '038_direct_messages' AS file,
  3 - count(to_regclass(format('public.%I', t))) AS missing,
  (SELECT count(*) FROM cron.job WHERE jobname = 'heymey-purge-direct-messages') AS job
FROM unnest(ARRAY['DirectChat', 'DirectChatMember', 'DirectMessage']::text[]) AS t;
