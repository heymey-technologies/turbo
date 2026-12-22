-- Avatars (release 2.1, item 9). DiceBear seed and colour set on the account; the app draws the SVG on the device.
-- Idempotent: safe to run again. New accounts get a random seed from the column default; existing accounts without a
-- chosen picture get one now. The old numeric avatarId stays as a fallback.
ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "avatarSeed" TEXT DEFAULT substr(md5((random())::text || (clock_timestamp())::text), 1, 12);
ALTER TABLE "User" ADD COLUMN IF NOT EXISTS "avatarStyle" TEXT;
ALTER TABLE "User" ALTER COLUMN "avatarSeed" SET DEFAULT substr(md5((random())::text || (clock_timestamp())::text), 1, 12);
UPDATE "User" SET "avatarSeed" = substr(md5((random())::text || id::text), 1, 12)
  WHERE "avatarSeed" IS NULL AND "avatarId" IS NULL AND "deletedAt" IS NULL;

-- In-app update check (item 11). Defaults mean "no release published yet", so no prompt shows until staff set them.
INSERT INTO "Setting" ("key", "value") VALUES
  ('app.android.latest_version', '"0.0.0"'),
  ('app.android.min_version', '"0.0.0"'),
  ('app.android.release_notes', '"Fixes and small improvements."')
ON CONFLICT ("key") DO NOTHING;
