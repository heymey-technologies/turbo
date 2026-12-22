-- 039_follow_requests: private accounts, short bios and follow requests (r29). Run after 012.
-- No row in "UserSocial" means a public account with no bio and direct messages only between people who follow each
-- other. Safe to run again.

BEGIN;

CREATE TABLE IF NOT EXISTS "UserSocial" (
    "userId" UUID NOT NULL,
    "bio" TEXT NOT NULL DEFAULT '',
    "isPrivate" BOOLEAN NOT NULL DEFAULT false,
    "allowDmFromAnyone" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "UserSocial_pkey" PRIMARY KEY ("userId"),
    CONSTRAINT "UserSocial_bio_len" CHECK (char_length("bio") <= 160)
);

CREATE TABLE IF NOT EXISTS "FollowRequest" (
    "requesterId" UUID NOT NULL,
    "targetId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "FollowRequest_pkey" PRIMARY KEY ("requesterId", "targetId")
);

CREATE INDEX IF NOT EXISTS "FollowRequest_targetId_createdAt_idx" ON "FollowRequest"("targetId", "createdAt");

ALTER TABLE "UserSocial" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "FollowRequest" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "UserSocial", "FollowRequest" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: missing must be 0.
SELECT '039_follow_requests' AS file, 2 - count(to_regclass(format('public.%I', t))) AS missing
FROM unnest(ARRAY['UserSocial', 'FollowRequest']::text[]) AS t;
