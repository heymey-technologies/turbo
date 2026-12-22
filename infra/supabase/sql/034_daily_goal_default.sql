-- 034: raise the default daily study goal from 2 hours to 10 hours and lift users still on the old default.
-- Learners who chose their own goal keep it. Safe to run again.
ALTER TABLE "FocusSettings" ALTER COLUMN "dailyGoalMinutes" SET DEFAULT 600;
UPDATE "FocusSettings" SET "dailyGoalMinutes" = 600 WHERE "dailyGoalMinutes" = 120;
SELECT "dailyGoalMinutes", count(*) FROM "FocusSettings" GROUP BY 1 ORDER BY 1;
