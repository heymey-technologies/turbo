-- 033: Pro mock tests need Pro. Until now one Pro mock a week was free (setting 1), so a free account could start one.
-- With 0, free accounts get the mocks marked free (the first two full mocks and every sectional test) and nothing else.
-- The server enforces it: starting a Pro mock without Pro answers "free limit reached".
INSERT INTO "Setting" ("key","value") VALUES ('exam_hall.free_full_mocks_per_week','0')
ON CONFLICT ("key") DO UPDATE SET "value" = '0';
SELECT "key","value" FROM "Setting" WHERE "key" = 'exam_hall.free_full_mocks_per_week';
