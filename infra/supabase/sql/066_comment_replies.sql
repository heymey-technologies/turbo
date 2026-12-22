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
