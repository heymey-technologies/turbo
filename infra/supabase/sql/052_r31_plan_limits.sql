-- 052_r31_plan_limits: the Free vs Pro limits as Desk settings (Admin > Settings > Plans and limits).
-- Run after 014. Safe to run again: existing rows are never overwritten, so a value changed in Desk stays.
-- What each key does: docs/r31/pro-policy.md. The same rows are in 014 for a clean rebuild.

BEGIN;

INSERT INTO "Setting" ("key", "value") VALUES
  ('limits.level_gate', '10'),
  ('limits.practice_daily_early', '30'),
  ('limits.practice_daily_later', '15'),
  ('limits.tracks_free', '1'),
  ('limits.tracks_pro', '3'),
  ('limits.free_pyq_years', '2'),
  ('limits.mistakes_free', '20'),
  ('limits.ai_doubt_free', '3'),
  ('limits.ai_doubt_pro', '30'),
  ('limits.squad_size_free', '10'),
  ('limits.squad_size_pro', '50'),
  ('limits.mocks_per_month_free', '1'),
  ('limits.stats_free_weeks', '2')
ON CONFLICT ("key") DO NOTHING;

-- Verification: expect 13.
SELECT count(*) AS limit_settings FROM "Setting" WHERE "key" LIKE 'limits.%';

COMMIT;
