-- 045_post_boost: paid boosts for feed posts and their settings (r30). Run after 007 and 014, then run 012 again.
-- A boost is a spend of bought Sparks (SparksLedger, source "spend", reference boost:<postId>). Boosting stays OFF
-- until the founder sets the price and flips boost.enabled in Desk. Safe to run again.

BEGIN;

CREATE TABLE IF NOT EXISTS "PostBoost" (
    "id" UUID NOT NULL,
    "postId" UUID NOT NULL,
    "authorId" UUID NOT NULL,
    "trackCode" TEXT,
    "sparks" INTEGER NOT NULL,
    "startsAt" TIMESTAMP(3) NOT NULL,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "refundedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PostBoost_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "PostBoost_postId_endsAt_idx" ON "PostBoost"("postId", "endsAt");
CREATE INDEX IF NOT EXISTS "PostBoost_trackCode_endsAt_idx" ON "PostBoost"("trackCode", "endsAt");
CREATE INDEX IF NOT EXISTS "PostBoost_authorId_endsAt_idx" ON "PostBoost"("authorId", "endsAt");

ALTER TABLE "PostBoost" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "PostBoost" FROM anon, authenticated;
  END IF;
END $$;

-- Settings the founder edits in Desk. Existing values are never overwritten.
INSERT INTO "Setting" ("key", "value") VALUES
  ('boost.enabled',         '0'),
  ('boost.cost_sparks', '50'),
  ('boost.hours',           '24'),
  ('boost.max_live_slots',  '2')
ON CONFLICT ("key") DO NOTHING;

COMMIT;

-- Verify: missing must be 0, boost_enabled must be 0 until the founder switches it on.
SELECT '045_post_boost' AS file, 1 - count(to_regclass('public."PostBoost"')) AS missing,
       (SELECT "value"::text FROM "Setting" WHERE "key" = 'boost.enabled') AS boost_enabled;
