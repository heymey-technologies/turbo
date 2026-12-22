-- 001_extensions: Postgres extensions HeyMey uses. Run first. Safe to run again.
--   pgcrypto  gen_random_uuid() and digests
--   pg_trgm   fuzzy text search
--   pg_cron   the job timetable (013_jobs_cron.sql)
--   pg_net    HTTP calls from pg_cron to the API's signed /internal/jobs/* endpoints
-- On Supabase, pg_cron and pg_net may need enabling once in Dashboard > Database > Extensions if this file reports
-- them missing (some projects allow it only there).

BEGIN;

CREATE SCHEMA IF NOT EXISTS extensions;
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS pg_net;

COMMIT;

-- Verify: four rows.
SELECT extname, extversion FROM pg_extension WHERE extname IN ('pgcrypto', 'pg_trgm', 'pg_cron', 'pg_net') ORDER BY 1;
