-- 076_webhook_events_rls_sweep: security sweep (Kaaval). Safe to run again. Run after 075; no other file has to run first.
--
-- 1. "WebhookEvent": the ids of Razorpay webhook events already handled (header x-razorpay-event-id), so a replayed
--    delivery is skipped. The API writes a row only after the signature was verified and the event was processed.
--    Rows older than their "expiresAt" (30 days) are removed by the daily `cleanup` job.
-- 2. Row Level Security on EVERY table in "public", and no rights for anon and authenticated. This repeats the table
--    part of 012, so a table added by a later file (048 "TicketImage" had no RLS until 012 was run again) is closed
--    without anyone having to remember to re-run 012. The Data API stays shut: HeyMey reads and writes only through
--    its own API with the server role, which bypasses RLS. No policy is created here.
-- 3. The two papers coverage views run with the rights of whoever queries them (security_invoker), so a view can
--    never read around RLS if a grant is added by mistake later. Needs Postgres 15 or newer (Supabase has it); on an
--    older server the step is skipped.

BEGIN;

CREATE TABLE IF NOT EXISTS "WebhookEvent" (
    "source" TEXT NOT NULL,
    "eventId" TEXT NOT NULL,
    "receivedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "WebhookEvent_pkey" PRIMARY KEY ("source","eventId")
);

CREATE INDEX IF NOT EXISTS "WebhookEvent_expiresAt_idx" ON "WebhookEvent"("expiresAt");

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', r.tablename);
  END LOOP;
END $$;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM anon, authenticated;
    REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
    REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES    FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
  END IF;
END $$;

DO $$
DECLARE v text;
BEGIN
  FOREACH v IN ARRAY ARRAY['PaperCoverage', 'PaperCoverageSource'] LOOP
    IF to_regclass(format('public.%I', v)) IS NOT NULL THEN
      BEGIN
        EXECUTE format('ALTER VIEW public.%I SET (security_invoker = true)', v);
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'security_invoker not set on %: %', v, SQLERRM;
      END;
    END IF;
  END LOOP;
END $$;

COMMIT;

-- Verify: tables_without_rls must be 0, client_table_grants must be 0 (NULL off Supabase), webhook_event_table true.
SELECT '076_webhook_events_rls_sweep' AS file,
       to_regclass('public."WebhookEvent"') IS NOT NULL AS webhook_event_table,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity) AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants
          WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated')) AS client_table_grants;
