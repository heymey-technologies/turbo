-- 053_r31_mock_month_allowance: the free full mock allowance is now per exam per IST month (R31).
-- New allowance rows are keyed "M<YYYY-MM-01>:<examCode>#<n>". Old weekly rows ("W<Monday>#<n>") are left alone: they
-- never match a month key, so nothing is lost and nothing is double counted. The weekly setting is replaced by
-- limits.mocks_per_month_free. Safe to run again.

BEGIN;

INSERT INTO "Setting" ("key", "value") VALUES ('limits.mocks_per_month_free', '1')
ON CONFLICT ("key") DO NOTHING;
DELETE FROM "Setting" WHERE "key" = 'exam_hall.free_full_mocks_per_week';

-- Verification: expect 1 and 0.
SELECT
  (SELECT count(*) FROM "Setting" WHERE "key" = 'limits.mocks_per_month_free') AS monthly_setting,
  (SELECT count(*) FROM "Setting" WHERE "key" = 'exam_hall.free_full_mocks_per_week') AS old_weekly_setting;

COMMIT;
