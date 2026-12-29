-- 26_stop_papers_schedule.sql: stops the three timed calls to the papers service on Render, which is switched off.
-- They ran every 2 to 10 minutes and could only fail. Past papers now come from the tool on the founder's computer, and exam
-- news from the exam-news GitHub job (D-2026-12-29-04). No table and no learner data is touched. Safe to run again, at any time.

SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname LIKE 'papersvc-%';

-- Must be 0 and 12.
SELECT count(*) FILTER (WHERE jobname LIKE 'papersvc-%') AS papers_jobs_left,
       count(*) FILTER (WHERE jobname LIKE 'heymey-%') AS heymey_jobs
FROM cron.job;
