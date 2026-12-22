-- 18: release 2.1 feed. Image posts, reactions, unique-viewer impressions, badge "seen" marks, and the private
-- post-images storage bucket. Run after 17. Idempotent: safe to re-run. Mirrors
-- packages/db/prisma/migrations/20261201120000_feed_v2 (tables) and adds the Supabase-only parts (bucket, RLS).
-- AlterTable
ALTER TABLE "Post" ADD COLUMN IF NOT EXISTS "viewerCount" INTEGER NOT NULL DEFAULT 0;

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostReaction" (
    "postId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PostReaction_pkey" PRIMARY KEY ("postId","userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostUpload" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usedAt" TIMESTAMP(3),
    "postId" UUID,

    CONSTRAINT "PostUpload_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostImage" (
    "id" UUID NOT NULL,
    "postId" UUID NOT NULL,
    "position" INTEGER NOT NULL,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,

    CONSTRAINT "PostImage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "PostView" (
    "postId" UUID NOT NULL,
    "viewerId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostView_pkey" PRIMARY KEY ("postId","viewerId","day")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "BadgeSeen" (
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "seenAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "BadgeSeen_pkey" PRIMARY KEY ("userId","kind")
);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "PostReaction_postId_type_idx" ON "PostReaction"("postId", "type");
CREATE INDEX IF NOT EXISTS "PostReaction_userId_idx" ON "PostReaction"("userId");
CREATE UNIQUE INDEX IF NOT EXISTS "PostUpload_path_key" ON "PostUpload"("path");
CREATE INDEX IF NOT EXISTS "PostUpload_userId_createdAt_idx" ON "PostUpload"("userId", "createdAt");
CREATE UNIQUE INDEX IF NOT EXISTS "PostImage_path_key" ON "PostImage"("path");
CREATE INDEX IF NOT EXISTS "PostImage_postId_position_idx" ON "PostImage"("postId", "position");
CREATE INDEX IF NOT EXISTS "PostView_viewerId_idx" ON "PostView"("viewerId");

-- Checks Prisma cannot express.
DO $$ BEGIN
  ALTER TABLE "PostReaction" ADD CONSTRAINT "PostReaction_type_check"
    CHECK ("type" IN ('like', 'support', 'love', 'insightful', 'funny', 'sad'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostUpload" ADD CONSTRAINT "PostUpload_limits_check"
    CHECK ("contentType" IN ('image/jpeg', 'image/png', 'image/webp') AND "bytes" > 0 AND "bytes" <= 5242880);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostImage" ADD CONSTRAINT "PostImage_position_check" CHECK ("position" BETWEEN 0 AND 3);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Existing likes become "like" reactions. Post.likeCount already counts them, so totals stay right.
INSERT INTO "PostReaction" ("postId", "userId", "type", "createdAt", "updatedAt")
SELECT "postId", "userId", 'like', "createdAt", "createdAt" FROM "PostLike"
ON CONFLICT ("postId", "userId") DO NOTHING;

-- Same lock-down as 03_security.sql for the new tables: RLS on, no policies, no rights for anon / authenticated.
ALTER TABLE "PostReaction" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PostUpload"   ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PostImage"    ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PostView"     ENABLE ROW LEVEL SECURITY;
ALTER TABLE "BadgeSeen"    ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "PostReaction", "PostUpload", "PostImage", "PostView", "BadgeSeen" FROM anon, authenticated;

-- Storage: one PRIVATE bucket. The API (service role) hands out short-lived signed upload URLs for one object path
-- each, and short-lived signed read URLs. Supabase itself also refuses files over 5 MB or of another type.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('post-images', 'post-images', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE
  SET public = false,
      file_size_limit = EXCLUDED.file_size_limit,
      allowed_mime_types = EXCLUDED.allowed_mime_types;

-- No public access: a RESTRICTIVE policy so that no permissive policy added later can open this bucket to the
-- publishable key or to signed-in Supabase users. Signed URLs made by the service role still work.
DO $$ BEGIN
  CREATE POLICY "post_images_no_client_access" ON storage.objects AS RESTRICTIVE FOR ALL TO anon, authenticated
    USING (bucket_id <> 'post-images') WITH CHECK (bucket_id <> 'post-images');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
