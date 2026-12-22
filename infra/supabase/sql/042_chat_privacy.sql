-- 042_chat_privacy: last seen and read receipt settings (r30). Run after 041. Safe to run again.
-- One row per person who has been seen or has changed a setting. lastSeenAt is written by the API from signed-in
-- activity, at most once a minute. Defaults: last seen for mutual follows only, read receipts on.

BEGIN;

CREATE TABLE IF NOT EXISTS "ChatPrivacy" (
    "userId" UUID NOT NULL,
    "lastSeenAt" TIMESTAMP(3),
    "lastSeenVisibility" TEXT NOT NULL DEFAULT 'contacts',
    "readReceipts" BOOLEAN NOT NULL DEFAULT true,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ChatPrivacy_pkey" PRIMARY KEY ("userId"),
    CONSTRAINT "ChatPrivacy_visibility_allowed" CHECK ("lastSeenVisibility" IN ('everyone', 'contacts', 'nobody'))
);

ALTER TABLE "ChatPrivacy" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "ChatPrivacy" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: missing must be 0.
SELECT '042_chat_privacy' AS file, 1 - count(to_regclass('public."ChatPrivacy"')) AS missing;
