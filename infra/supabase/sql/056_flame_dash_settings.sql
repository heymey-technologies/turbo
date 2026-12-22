-- 056: Flame Dash settings, editable in Desk (Settings). Safe to run again; existing values are kept.
-- Prizes are Points only. The code clamps finish_points to 0-50 and never awards Sparks or XP.
--   flame_dash.finish_points : Points for finishing a counted scored run (default 10)
--   flame_dash.min_gates     : fewest fitting questions needed to open a course (default 12, never below 12)
BEGIN;
INSERT INTO "Setting" ("key", "value") VALUES
  ('flame_dash.finish_points', '10'),
  ('flame_dash.min_gates',     '12')
ON CONFLICT ("key") DO NOTHING;
COMMIT;

SELECT "key", "value" FROM "Setting" WHERE "key" LIKE 'flame_dash.%' ORDER BY 1; -- expect 2 rows
