-- 013_jobs_cron: scheduled jobs (plan v2 section 8). pg_cron runs on a timetable and pg_net calls signed endpoints:
-- the API's /v1/internal/jobs/* on Vercel (jobs named heymey-*) and the papers service on Render (papersvc-*).
-- Run after 012. Safe to run again: it replaces HeyMey's schedules and leaves every other cron job alone.
--
-- BEFORE the jobs can call anything (founder step, once per project, never committed to git). Vault secrets survive
-- 00_drop_everything.sql, so a reset project keeps them:
--   1. Pick a random secret of at least 32 characters; set it as JOBS_SECRET on the API (Vercel) and on the papers
--      service (Render). Store the same value in Vault:
--        select vault.create_secret('<the same secret>', 'jobs_secret');
--   2. Staging only: point the jobs at the staging API instead of production:
--        select vault.create_secret('https://<staging api host>', 'jobs_base_url');
--   3. The papers service address:
--        select vault.create_secret('https://<the Render papers service host>', 'papers_service_url');
-- To rotate: select vault.update_secret((select id from vault.secrets where name = 'jobs_secret'), '<new secret>');
-- A missing secret is not an error here: the call logs a warning and does nothing until the secret exists.
--
-- Every job is idempotent and does one bounded chunk per call (well under the function time limit); a call that
-- answers done=false is picked up by the next scheduled call. Each API run is written to the audit log (job.run).
-- No pgmq queue is created: the API keeps its queue in the JobQueueItem table. Times are UTC. IST = UTC + 5:30.

BEGIN;

-- Calls one API job. SECURITY DEFINER so pg_cron can read the Vault secret; nobody else may execute it.
CREATE OR REPLACE FUNCTION public.heymey_run_job(job text) RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  secret text;
  base   text;
BEGIN
  SELECT decrypted_secret INTO secret FROM vault.decrypted_secrets WHERE name = 'jobs_secret';
  IF secret IS NULL THEN
    RAISE WARNING 'heymey_run_job: Vault secret "jobs_secret" is missing; job % not called', job;
    RETURN NULL;
  END IF;
  SELECT decrypted_secret INTO base FROM vault.decrypted_secrets WHERE name = 'jobs_base_url';
  RETURN net.http_post(
    url := coalesce(base, 'https://api.heymey.app') || '/v1/internal/jobs/' || job,
    headers := jsonb_build_object('content-type', 'application/json', 'x-heymey-jobs-secret', secret),
    body := '{}'::jsonb,
    timeout_milliseconds := 25000
  );
END $$;

-- Calls the papers service. A sleeping free Render instance takes about 50 s to wake, so a warm-up GET goes first,
-- the POST waits up to 90 s, and every call is logged in "PaperSvcCall" for papersvc_retry below.
CREATE OR REPLACE FUNCTION public.papersvc_call(path text) RETURNS bigint
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions
AS $$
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
END $$;

-- Settles finished calls and re-sends calls that timed out or failed (5xx): backoff 2, 4, 8 minutes, at most 3 tries.
-- The service's jobs are idempotent and resumable, so a repeat is harmless. Call log rows are kept 14 days.
CREATE OR REPLACE FUNCTION public.papersvc_retry() RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions
AS $$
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
END $$;

REVOKE ALL ON FUNCTION public.heymey_run_job(text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.papersvc_call(text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.papersvc_retry() FROM PUBLIC;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON FUNCTION public.heymey_run_job(text), public.papersvc_call(text), public.papersvc_retry()
      FROM anon, authenticated;
  END IF;
END $$;

-- Replace HeyMey's schedules (and only those).
SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname LIKE 'heymey-%' OR jobname LIKE 'papersvc-%';

-- Sunday Report: one per active learner per IST week. Sunday 08:30 to 11:20 IST, every 10 minutes, 150 new reports
-- per call; once everyone has one, a call only checks and returns done=true.
SELECT cron.schedule('heymey-sunday-reports', '*/10 3-5 * * 0', $$SELECT public.heymey_run_job('sunday-reports')$$);

-- Cleanup: expired idempotency records, rate-limit windows, one-time token marks, OTP rows older than 24 hours and
-- raw analytics events older than 30 days. Hourly at :17.
SELECT cron.schedule('heymey-cleanup', '17 * * * *', $$SELECT public.heymey_run_job('cleanup')$$);

-- Referral check: pays invite rewards for friends who qualified while nobody opened the invite page. 02:00 IST daily.
SELECT cron.schedule('heymey-referral-qualify', '30 20 * * *', $$SELECT public.heymey_run_job('referral-qualify')$$);

-- Readiness snapshot: today's meter for every learner active in the last 14 days, 200 per call.
-- 21:30 to 23:20 IST, every 10 minutes (all inside one IST day, so each learner gets one row for that day).
SELECT cron.schedule('heymey-readiness-snapshot', '*/10 16-17 * * *', $$SELECT public.heymey_run_job('readiness-snapshot')$$);

-- Exam Alert fan-out: approved alerts of the last 48 hours reach everyone who follows the exam (alert settings and
-- quiet hours apply; held alerts are released once quiet hours end). Every 10 minutes, all day.
SELECT cron.schedule('heymey-exam-alert-fanout', '*/10 * * * *', $$SELECT public.heymey_run_job('exam-alert-fanout')$$);

-- Payments reconcile: purchases still pending after one hour are checked against Razorpay and settled once.
-- 03:30 IST, and again 10 minutes later in case the first call stopped at its budget.
SELECT cron.schedule('heymey-payments-reconcile', '0,10 22 * * *', $$SELECT public.heymey_run_job('payments-reconcile')$$);

-- Deletion sweep: idle guests enter the deletion path, accounts past the 7-day grace are erased (OTP rows, sessions
-- and push tokens go with them). 03:00 IST, and again 10 minutes later.
SELECT cron.schedule('heymey-deletion-sweep', '30,40 21 * * *', $$SELECT public.heymey_run_job('deletion-sweep')$$);

-- Institutions sweep. 03:20 and 03:25 IST.
SELECT cron.schedule('heymey-institutions-sweep', '50,55 21 * * *', $$SELECT public.heymey_run_job('institutions-sweep')$$);

-- Nudge planner: each call serves the learners whose nudge time falls in the current 10-minute IST window (at most
-- one nudge per learner per IST day; quiet hours apply). Every 10 minutes, all day.
SELECT cron.schedule('heymey-notify-plan', '*/10 * * * *', $$SELECT public.heymey_run_job('notify-plan')$$);

-- Profile signals for learners active in the last day. 02:00 IST, then every 10 minutes until 02:50 (each call skips
-- learners already refreshed, so later calls carry on).
SELECT cron.schedule('heymey-engagement-refresh', '30,40,50 20 * * *', $$SELECT public.heymey_run_job('engagement-refresh')$$);
SELECT cron.schedule('heymey-engagement-refresh-2', '0,10,20 21 * * *', $$SELECT public.heymey_run_job('engagement-refresh')$$);

-- Analytics rollup: yesterday and today (IST). Hourly at :05.
SELECT cron.schedule('heymey-analytics-rollup', '5 * * * *', $$SELECT public.heymey_run_job('analytics-rollup')$$);

-- Papers: plan the crawls (sources that are due get a crawl job; reads the registry only). 01:10 IST, every 6 hours.
SELECT cron.schedule('papersvc-enqueue-crawls', '40 19,1,7,13 * * *', $$SELECT public.papersvc_call('/internal/jobs/enqueue-crawls')$$);

-- Papers: work the queue, one bounded chunk per call. Every 10 minutes from 20:00 to 03:00 IST only, so the free
-- Render instance sleeps in the day and OCR never competes with learners. Move this window on a paid plan.
SELECT cron.schedule('papersvc-tick', '*/10 14-21 * * *', $$SELECT public.papersvc_call('/internal/jobs/tick')$$);

-- Papers: settle and retry calls. Every 2 minutes.
SELECT cron.schedule('papersvc-retry', '*/2 * * * *', $$SELECT public.papersvc_retry()$$);

COMMIT;

-- Verify: jobs must be 15; vault_secrets_present lists the secret NAMES found (never values).
-- Last runs: SELECT * FROM cron.job_run_details ORDER BY start_time DESC LIMIT 20;
-- API answers: SELECT id, status_code, content FROM net._http_response ORDER BY created DESC LIMIT 20;
SELECT
  (SELECT count(*) FROM cron.job WHERE active AND (jobname LIKE 'heymey-%' OR jobname LIKE 'papersvc-%')) AS jobs,
  (SELECT string_agg(name, ', ' ORDER BY name) FROM vault.secrets
     WHERE name IN ('jobs_secret', 'jobs_base_url', 'papers_service_url')) AS vault_secrets_present;
