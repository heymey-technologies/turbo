-- 11: scheduled jobs (plan v2 §8). pg_cron runs on a timetable and pg_net calls the API's signed job endpoints.
-- Run after 10. Safe to run again: it replaces HeyMey's schedules and leaves other cron jobs alone.
--
-- BEFORE running this file (founder step, once per project, never committed to git):
--   1. Pick a random secret of at least 32 characters and set it as JOBS_SECRET in the API's Vercel environment.
--   2. In the Supabase SQL editor, store the same value in Vault:
--        select vault.create_secret('<the same secret>', 'jobs_secret');
--   3. Staging only: point the jobs at the staging API instead of production:
--        select vault.create_secret('https://<staging api host>', 'jobs_base_url');
-- To rotate: select vault.update_secret((select id from vault.secrets where name = 'jobs_secret'), '<new secret>');
--
-- Every job is idempotent and does one bounded chunk per call (well under the 25 s function limit); a call that
-- answers done=false is simply picked up by the next scheduled call. Each run is written to the audit log (job.run).
-- Times are UTC. IST = UTC + 5:30.

CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS pg_net;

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

REVOKE ALL ON FUNCTION public.heymey_run_job(text) FROM PUBLIC, anon, authenticated;

-- Replace HeyMey's schedules (and only those).
SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname LIKE 'heymey-%';

-- Sunday Report: one per active learner per IST week. Sunday 08:30 to 11:20 IST, every 10 minutes, 150 new reports
-- per call; once everyone has one, a call only checks and returns done=true.
SELECT cron.schedule('heymey-sunday-reports', '*/10 3-5 * * 0', $$SELECT public.heymey_run_job('sunday-reports')$$);

-- Cleanup: expired idempotency records, rate-limit windows, one-time token marks, and OTP rows older than 24 hours.
-- Hourly at :17.
SELECT cron.schedule('heymey-cleanup', '17 * * * *', $$SELECT public.heymey_run_job('cleanup')$$);

-- Referral check: pays invite rewards for friends who qualified while nobody opened the invite page. 02:00 IST daily.
SELECT cron.schedule('heymey-referral-qualify', '30 20 * * *', $$SELECT public.heymey_run_job('referral-qualify')$$);

-- Check: SELECT jobname, schedule, active FROM cron.job WHERE jobname LIKE 'heymey-%';
-- Last runs: SELECT * FROM cron.job_run_details ORDER BY start_time DESC LIMIT 20;
-- API answers: SELECT id, status_code, content FROM net._http_response ORDER BY created DESC LIMIT 20;
