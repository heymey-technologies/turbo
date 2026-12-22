-- 081_ai_abuse_state: shared abuse-detection counters for the AI guard layer (Thoon). Safe to run again. Run after 080.
-- Run it BEFORE deploying the API that reads it. If the table is missing the API fails open (no abuse counting) rather
-- than blocking learners, but the counters then stay per instance, so run this first.
--
-- "AiAbuseState" holds, per pseudonym (HMAC of the user id, never the id), the recent request times, hashes of
-- prompts (16 hex characters, never text), recent success flags and any block end time, as JSON. Rows expire a day
-- after the last write; the daily `cleanup` job removes them and the account erasure job deletes a person's row.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "AiAbuseState" (
    "subjectId" TEXT NOT NULL,
    "state" JSONB NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseState_pkey" PRIMARY KEY ("subjectId")
);

CREATE INDEX IF NOT EXISTS "AiAbuseState_expiresAt_idx" ON "AiAbuseState"("expiresAt");

ALTER TABLE public."AiAbuseState" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."AiAbuseState" FROM anon, authenticated;
  END IF;
END $$;

-- The Pro AI doubt limit is 30 a day (was seeded as 25). Only a row still at the old default is moved, so a number a
-- staff member typed in Desk is kept.
UPDATE "Setting" SET "value" = '30' WHERE "key" = 'limits.ai_doubt_pro' AND "value" = '25';

COMMIT;

-- Verify: tables 1, tables_without_rls 0, client_grants 0 (NULL off Supabase).
SELECT '081_ai_abuse_state' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename = 'AiAbuseState') AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename = 'AiAbuseState') AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name = 'AiAbuseState') AS client_grants;
