-- 01_current_affairs.sql: adds the empty table for current affairs cards. FOUNDER ACTION.
-- It adds one table and nothing else: no card, no learner data and no existing row is touched. Safe to run again.
-- Before or after the release: until it is run, learners see "No cards yet" and the Desk screen says this file is needed.
--
-- "CurrentAffairsCard": one row per card. Staff write it in Desk in their own words, with a link to an official page.
-- status draft | published | withdrawn. Learners only ever get published cards. "examCodes" empty means every exam.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "CurrentAffairsCard" (
    "id" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "sourceName" TEXT NOT NULL,
    "sourceUrl" TEXT NOT NULL,
    "eventDate" DATE NOT NULL,
    "category" TEXT NOT NULL,
    "examCodes" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "status" TEXT NOT NULL DEFAULT 'draft',
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "publishedBy" UUID,
    "publishedAt" TIMESTAMP(3),

    CONSTRAINT "CurrentAffairsCard_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "CurrentAffairsCard_status_eventDate_id_idx" ON "CurrentAffairsCard"("status", "eventDate", "id");

ALTER TABLE public."CurrentAffairsCard" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."CurrentAffairsCard" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: tables 1, indexes 2, tables_without_rls 0, client_grants 0. cards is 0 until staff write the first one.
SELECT '01_current_affairs' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename = 'CurrentAffairsCard') AS tables,
       (SELECT count(*) FROM pg_indexes WHERE schemaname = 'public' AND tablename = 'CurrentAffairsCard') AS indexes,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename = 'CurrentAffairsCard') AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name = 'CurrentAffairsCard') AS client_grants,
       (SELECT count(*) FROM "CurrentAffairsCard") AS cards;
