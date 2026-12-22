-- 046_post_edited: the "edited" mark on feed posts (r30). Run after 007. Safe to run again.
-- editedAt stays empty until the author changes the text of a post.

BEGIN;

ALTER TABLE "Post" ADD COLUMN IF NOT EXISTS "editedAt" TIMESTAMP(3);

COMMIT;

-- Verify: missing must be 0.
SELECT '046_post_edited' AS file, 1 - count(*) AS missing
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'Post' AND column_name = 'editedAt';
