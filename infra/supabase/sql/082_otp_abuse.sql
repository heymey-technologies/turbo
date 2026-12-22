-- 082_otp_abuse: blocks and an event log for abuse of the email-code request (docs/security/otp-abuse.md). Safe to run again.
-- Run it after 081 and BEFORE deploying the API that reads it. If a table is missing the API fails open: it keeps the
-- in-memory-free limits that live in "RateLimitCounter" and logs one warning, but it cannot block a client for hours.
--
-- "OtpAbuseBlock": one row per blocked client, keyed by an HMAC of the client address (never the address itself). It holds
-- how many times the client was blocked inside the last 7 days and when the current block ends. Blocks double each time.
-- "OtpAbuseEvent": append-only log of refusals: a reason code, what kind of subject (ip, range, device), the keyed hash,
-- and a coarse two-letter country from the edge header. No email, no IP address, no name. The daily `cleanup` job deletes
-- events after 30 days and blocks that have been idle for 7 days.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "OtpAbuseBlock" (
    "subject" TEXT NOT NULL,
    "strikes" INTEGER NOT NULL DEFAULT 0,
    "blockedUntil" TIMESTAMP(3),
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "OtpAbuseBlock_pkey" PRIMARY KEY ("subject")
);

CREATE INDEX IF NOT EXISTS "OtpAbuseBlock_blockedUntil_idx" ON "OtpAbuseBlock"("blockedUntil");
CREATE INDEX IF NOT EXISTS "OtpAbuseBlock_updatedAt_idx" ON "OtpAbuseBlock"("updatedAt");

CREATE TABLE IF NOT EXISTS "OtpAbuseEvent" (
    "id" BIGSERIAL NOT NULL,
    "at" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "subjectKind" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "country" TEXT,

    CONSTRAINT "OtpAbuseEvent_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "OtpAbuseEvent_at_idx" ON "OtpAbuseEvent"("at");
CREATE INDEX IF NOT EXISTS "OtpAbuseEvent_reason_at_idx" ON "OtpAbuseEvent"("reason", "at");

ALTER TABLE public."OtpAbuseBlock" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."OtpAbuseEvent" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."OtpAbuseBlock" FROM anon, authenticated;
    REVOKE ALL ON public."OtpAbuseEvent" FROM anon, authenticated;
    REVOKE ALL ON SEQUENCE public."OtpAbuseEvent_id_seq" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: tables 2, tables_without_rls 0, client_grants 0 (NULL off Supabase).
SELECT '082_otp_abuse' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename IN ('OtpAbuseBlock', 'OtpAbuseEvent')) AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename IN ('OtpAbuseBlock', 'OtpAbuseEvent')) AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name IN ('OtpAbuseBlock', 'OtpAbuseEvent')) AS client_grants;
