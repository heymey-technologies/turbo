-- 41_papers_priority.sql (r23): priority exams for the papers pipeline, a per-exam coverage view for Desk, and
-- cold-start-tolerant calls to the papers service on Render's free plan. Idempotent: safe to run again.
-- Depends on 36_papers_pipeline.sql (tables, papersvc_call) and the content tables from Prisma.

-- 1. Priority sources. File 36's seed upsert does not touch seedUrls (staff may edit them), so the r23 seeds, page
--    budgets and notes for the six priority bodies are set here. Adapters: services/papers/app/adapters.py.
ALTER TABLE "PaperSource" ADD COLUMN IF NOT EXISTS "priority" INTEGER NOT NULL DEFAULT 5;

UPDATE "PaperSource" SET "priority" = 1, "maxPages" = 150,
  "seedUrls" = ARRAY[
    'https://www.icai.org/post/question-papers',
    'https://boslive.icai.org/education_content.php?p=Suggested%20Answers',
    'https://boslive.icai.org/education_content.php?p=Question%20Papers%20New%20Scheme',
    'https://boslive.icai.org/education_content.php?p=Mock%20Test%20Papers',
    'https://boslive.icai.org/education_content_rtp.php']::text[]
WHERE "id" = 'icai';

UPDATE "PaperSource" SET "priority" = 1,
  "seedUrls" = ARRAY['https://www.icsi.edu/examination/previous-sessions-qps']::text[]
WHERE "id" = 'icsi';

UPDATE "PaperSource" SET "priority" = 1, "maxPages" = 200 WHERE "id" = 'tnpsc';

UPDATE "PaperSource" SET "priority" = 1,
  "seedUrls" = ARRAY['https://upsc.gov.in/examinations/previous-question-papers', 'https://upsc.gov.in/examinations/answer-keys']::text[]
WHERE "id" = 'upsc';

UPDATE "PaperSource" SET "priority" = 1,
  "seedUrls" = ARRAY['https://ctet.nic.in/previous-year-final-answer-key/', 'https://ctet.nic.in/archive/']::text[]
WHERE "id" = 'ctet';

UPDATE "PaperSource" SET "priority" = 1,
  "seedUrls" = ARRAY[
    'https://www.trb.tn.gov.in/answer-keys.php?language=LG-1&status=Active',
    'https://www.trb.tn.gov.in/tntet.php?language=LG-1&status=Active',
    'https://www.trb.tn.gov.in/model-paper.php?language=LG-1&status=Active']::text[]
WHERE "id" = 'trb-tn';

-- 2. Per-exam coverage for Desk (Ops > Papers): found, downloaded, parsed, drafted, approved, live.
--    "live" counts published questions whose PYQ exam code matches. Read by staff routes only.
CREATE OR REPLACE VIEW "PaperCoverage" AS
WITH c AS (
  SELECT "examCode", count(*) AS found,
         count(*) FILTER (WHERE "kind" IN ('question_paper')) AS papers_found,
         count(*) FILTER (WHERE "kind" IN ('answer_key', 'final_key', 'suggested_answer')) AS keys_found
  FROM "PaperCandidate" GROUP BY 1
), f AS (
  SELECT "examCode", count(*) AS downloaded,
         count(*) FILTER (WHERE "status" IN ('parsed', 'mapped')) AS parsed
  FROM "PaperFile" GROUP BY 1
), d AS (
  SELECT "examCode", count(*) AS drafted,
         count(*) FILTER (WHERE "status" = 'approved') AS approved
  FROM "PaperQuestionDraft" GROUP BY 1
), q AS (
  SELECT "pyqExamCode" AS "examCode", count(*) AS live
  FROM "Question" WHERE "status" = 'published' AND "pyqExamCode" IS NOT NULL GROUP BY 1
), codes AS (
  SELECT "examCode" FROM c UNION SELECT "examCode" FROM f UNION SELECT "examCode" FROM d UNION SELECT "examCode" FROM q
)
SELECT codes."examCode",
       coalesce(c.found, 0)::int AS "found",
       coalesce(c.papers_found, 0)::int AS "papersFound",
       coalesce(c.keys_found, 0)::int AS "keysFound",
       coalesce(f.downloaded, 0)::int AS "downloaded",
       coalesce(f.parsed, 0)::int AS "parsed",
       coalesce(d.drafted, 0)::int AS "drafted",
       coalesce(d.approved, 0)::int AS "approved",
       coalesce(q.live, 0)::int AS "live"
FROM codes
LEFT JOIN c USING ("examCode") LEFT JOIN f USING ("examCode") LEFT JOIN d USING ("examCode") LEFT JOIN q USING ("examCode");

REVOKE ALL ON "PaperCoverage" FROM PUBLIC, anon, authenticated;

-- 3. Cold starts. A sleeping free Render instance takes about 50 s to wake. Every call now records itself; a warm-up
--    GET goes first, the POST waits up to 90 s, and a retry job re-sends calls that timed out or failed (5xx), with
--    backoff 2, 4, 8 minutes and at most 3 attempts. The service's jobs are idempotent and resumable, so a repeat
--    is harmless.
CREATE TABLE IF NOT EXISTS "PaperSvcCall" (
  "id" BIGSERIAL NOT NULL,
  "path" TEXT NOT NULL,
  "requestId" BIGINT,
  "attempt" INTEGER NOT NULL DEFAULT 1,
  "state" TEXT NOT NULL DEFAULT 'sent',     -- sent | ok | retry | resent | gave_up
  "status" INTEGER,
  "nextAt" TIMESTAMPTZ,
  "at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperSvcCall_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PaperSvcCall_state_idx" ON "PaperSvcCall"("state", "at");
ALTER TABLE "PaperSvcCall" ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_net') AND EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
    EXECUTE $f$
      CREATE OR REPLACE FUNCTION public.papersvc_call(path text) RETURNS bigint
      LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions
      AS $body$
      DECLARE secret text; base text; req bigint;
      BEGIN
        SELECT decrypted_secret INTO secret FROM vault.decrypted_secrets WHERE name = 'jobs_secret';
        SELECT decrypted_secret INTO base FROM vault.decrypted_secrets WHERE name = 'papers_service_url';
        IF secret IS NULL OR base IS NULL THEN
          RAISE WARNING 'papersvc_call: Vault secret jobs_secret or papers_service_url is missing; % not called', path;
          RETURN NULL;
        END IF;
        -- Warm-up: wakes the instance; its result is not needed.
        PERFORM net.http_get(url := rtrim(base, '/') || '/', timeout_milliseconds := 90000);
        req := net.http_post(
          url := rtrim(base, '/') || path,
          headers := jsonb_build_object('content-type', 'application/json', 'x-heymey-jobs-secret', secret),
          body := '{}'::jsonb,
          timeout_milliseconds := 90000);
        INSERT INTO "PaperSvcCall" ("path", "requestId") VALUES (path, req);
        RETURN req;
      END $body$;
    $f$;

    EXECUTE $f$
      CREATE OR REPLACE FUNCTION public.papersvc_retry() RETURNS integer
      LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions
      AS $body$
      DECLARE r record; resp record; n integer := 0; req bigint;
      BEGIN
        -- Settle calls whose response has arrived.
        FOR r IN SELECT * FROM "PaperSvcCall" WHERE "state" = 'sent' AND "at" < now() - interval '100 seconds' FOR UPDATE SKIP LOCKED LOOP
          SELECT status_code, timed_out, error_msg INTO resp FROM net._http_response WHERE id = r."requestId";
          IF FOUND AND resp.status_code BETWEEN 200 AND 499 AND NOT coalesce(resp.timed_out, false) THEN
            UPDATE "PaperSvcCall" SET "state" = 'ok', "status" = resp.status_code WHERE "id" = r."id";
          ELSIF r."attempt" >= 3 THEN
            UPDATE "PaperSvcCall" SET "state" = 'gave_up', "status" = resp.status_code WHERE "id" = r."id";
          ELSE
            UPDATE "PaperSvcCall" SET "state" = 'retry', "status" = resp.status_code,
              "nextAt" = now() + make_interval(mins => power(2, r."attempt")::int) WHERE "id" = r."id";
          END IF;
        END LOOP;
        -- Re-send due retries.
        FOR r IN SELECT * FROM "PaperSvcCall" WHERE "state" = 'retry' AND "nextAt" <= now() FOR UPDATE SKIP LOCKED LOOP
          req := public.papersvc_call(r."path");
          UPDATE "PaperSvcCall" SET "state" = 'resent' WHERE "id" = r."id";
          UPDATE "PaperSvcCall" SET "attempt" = r."attempt" + 1 WHERE "requestId" = req;
          n := n + 1;
        END LOOP;
        DELETE FROM "PaperSvcCall" WHERE "at" < now() - interval '14 days';
        RETURN n;
      END $body$;
    $f$;

    EXECUTE 'REVOKE ALL ON FUNCTION public.papersvc_call(text) FROM PUBLIC, anon, authenticated';
    EXECUTE 'REVOKE ALL ON FUNCTION public.papersvc_retry() FROM PUBLIC, anon, authenticated';
    PERFORM cron.unschedule(jobname) FROM cron.job WHERE jobname = 'papersvc-retry';
    PERFORM cron.schedule('papersvc-retry', '*/2 * * * *', 'SELECT public.papersvc_retry()');
  END IF;
END $$;

-- Check: SELECT * FROM "PaperCoverage" ORDER BY "found" DESC;
--        SELECT "path", "state", count(*) FROM "PaperSvcCall" GROUP BY 1, 2;
