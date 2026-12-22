-- Webhook replay table, an RLS sweep over every public table and security_invoker on the papers views. Mirrors infra/supabase/sql/076.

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

