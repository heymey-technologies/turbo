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
