-- 12: more scheduled jobs (plan v2 §8 item 4). Run after 11: it reuses public.heymey_run_job and the same Vault secrets
-- (jobs_secret, jobs_base_url). No secret is written in this file. Safe to run again: it replaces only the schedules below.
-- Note: file 11 removes every "heymey-%" schedule when it is run, so after re-running 11, run this file again.
--
-- Every job is idempotent and does one bounded chunk per call (under 15 s, the function limit is 25 s). A call that
-- answers done=false is picked up by the next scheduled call. Each run is written to the audit log (job.run, counts only).
-- Times are UTC. IST = UTC + 5:30.
--
-- Not scheduled here: the content watcher. Official-page change detection already runs outside this API (changedetection.io
-- posts to the exams webhook, and every change waits for staff approval in Desk), so there is nothing for pg_cron to call.

DO $$
BEGIN
  IF to_regprocedure('public.heymey_run_job(text)') IS NULL THEN
    RAISE EXCEPTION 'Run 11_cron_jobs.sql first: public.heymey_run_job is missing';
  END IF;
END $$;

SELECT cron.unschedule(jobname) FROM cron.job
WHERE jobname IN (
  'heymey-readiness-snapshot',
  'heymey-exam-alert-fanout',
  'heymey-study-reminders',
  'heymey-payments-reconcile',
  'heymey-deletion-sweep'
);

-- Readiness snapshot: today's meter for every learner active in the last 14 days, 200 per call.
-- 21:30 to 23:20 IST, every 10 minutes (all inside one IST day, so each learner gets one row for that day).
SELECT cron.schedule('heymey-readiness-snapshot', '*/10 16-17 * * *', $$SELECT public.heymey_run_job('readiness-snapshot')$$);

-- Exam Alert fan-out: approved alerts of the last 48 hours reach everyone who follows the exam (alert settings and quiet
-- hours apply; held alerts are released once quiet hours end). Every 10 minutes, all day.
SELECT cron.schedule('heymey-exam-alert-fanout', '*/10 * * * *', $$SELECT public.heymey_run_job('exam-alert-fanout')$$);

-- Study reminders: each call serves the 10-minute IST window the current time falls in, so a learner's chosen morning
-- time is met to within 10 minutes. One reminder per learner per IST day. Every 10 minutes, all day.
SELECT cron.schedule('heymey-study-reminders', '*/10 * * * *', $$SELECT public.heymey_run_job('study-reminders')$$);

-- Payments reconcile: purchases still pending after one hour are checked against Razorpay and settled once.
-- 03:30 IST, and again 10 minutes later in case the first call stopped at its budget.
SELECT cron.schedule('heymey-payments-reconcile', '0,10 22 * * *', $$SELECT public.heymey_run_job('payments-reconcile')$$);

-- Deletion sweep: idle guests enter the deletion path, accounts past the 7-day grace are erased (OTP rows, sessions and
-- push tokens go with them). 03:00 IST, and again 10 minutes later.
SELECT cron.schedule('heymey-deletion-sweep', '30,40 21 * * *', $$SELECT public.heymey_run_job('deletion-sweep')$$);

-- Check: SELECT jobname, schedule, active FROM cron.job WHERE jobname LIKE 'heymey-%';
-- Last runs: SELECT * FROM cron.job_run_details ORDER BY start_time DESC LIMIT 20;
-- Last answer per job (audit log): SELECT target, max(at) FROM "AuditLog" WHERE action = 'job.run' GROUP BY target;
