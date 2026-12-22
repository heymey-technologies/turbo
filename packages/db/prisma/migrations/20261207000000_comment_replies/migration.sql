-- Threaded comment replies and comment likes (r32). Mirrors infra/supabase/sql/066 and 067.
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "parentCommentId" UUID;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "replyToUserId" UUID;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "likeCount" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "replyCount" INTEGER NOT NULL DEFAULT 0;
CREATE INDEX IF NOT EXISTS "PostComment_parentCommentId_createdAt_idx" ON "PostComment"("parentCommentId", "createdAt");

CREATE TABLE IF NOT EXISTS "PostCommentLike" (
    "commentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PostCommentLike_pkey" PRIMARY KEY ("commentId","userId")
);
CREATE INDEX IF NOT EXISTS "PostCommentLike_userId_idx" ON "PostCommentLike"("userId");
ALTER TABLE "PostCommentLike" ENABLE ROW LEVEL SECURITY;
