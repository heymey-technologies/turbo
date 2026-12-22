-- 083_email_send_log: one row per email send attempt, so Desk "Email and OTP usage" (ADMIN) can show how many go through Brevo and
-- through SMTP, what failed and why. Safe to run again.
-- Run it after 082 and BEFORE deploying the API that writes it. If the table is missing the API keeps sending mail exactly as
-- before (the write is best effort and logs one warning), and the Desk screen says "Recording starts after SQL 083 is run".
--
-- "EmailSendLog": append-only. provider brevo | smtp | resend | none, purpose login | password_reset | guardian | delete_account |
-- desk | other, outcome sent | failed | quota_exhausted | skipped, a short error code (an HTTP status like http_429, a transport
-- code like EAUTH, not_configured, send_failed) and optionally a 12-character keyed hash of the mailbox. NEVER the address,
-- the code or any message text. The daily `cleanup` job deletes rows after 30 days.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "EmailSendLog" (
    "id" BIGSERIAL NOT NULL,
    "sentAt" TIMESTAMP(3) NOT NULL,
    "provider" TEXT NOT NULL,
    "purpose" TEXT NOT NULL,
    "outcome" TEXT NOT NULL,
    "errorCode" TEXT,
    "mailboxHash" TEXT,

    CONSTRAINT "EmailSendLog_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "EmailSendLog_sentAt_idx" ON "EmailSendLog"("sentAt");
CREATE INDEX IF NOT EXISTS "EmailSendLog_provider_sentAt_idx" ON "EmailSendLog"("provider", "sentAt");

ALTER TABLE public."EmailSendLog" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."EmailSendLog" FROM anon, authenticated;
    REVOKE ALL ON SEQUENCE public."EmailSendLog_id_seq" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: tables 1, tables_without_rls 0, client_grants 0 (NULL off Supabase).
SELECT '083_email_send_log' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename = 'EmailSendLog') AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename = 'EmailSendLog') AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name = 'EmailSendLog') AS client_grants;
