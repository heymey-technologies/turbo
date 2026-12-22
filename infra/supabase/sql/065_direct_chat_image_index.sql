-- 065_direct_chat_image_index: lets the API check in one lookup that a chat photo was not already used (r32).
-- Run after 064. Safe to run again.

BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS "DirectMessage_imagePath_key" ON "DirectMessage"("imagePath") WHERE "imagePath" IS NOT NULL;

COMMIT;
