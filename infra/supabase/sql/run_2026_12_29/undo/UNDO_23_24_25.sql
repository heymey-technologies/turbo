-- UNDO_23_24_25.sql: puts back what 23, 24 and 25 changed, newest change first. Nothing is deleted.
-- To undo only one step, change the list on the line marked STEP. A row that a person changed in Desk afterwards is left alone.
BEGIN;
SET LOCAL statement_timeout = '10min';
CREATE TEMP TABLE _steps ON COMMIT DROP AS SELECT unnest(ARRAY['publish', 'focus', 'retire']) AS step; -- STEP
-- The oldest snapshot of a row holds its value from before the first run.
CREATE TEMP TABLE _undo ON COMMIT DROP AS
SELECT DISTINCT ON (s."tableName", s."rowId") s."tableName", s."rowId", s."oldValues" AS o FROM "FocusSnapshot" s JOIN _steps x ON x.step = s."step"
WHERE s."undoneAt" IS NULL ORDER BY s."tableName", s."rowId", s."id";

UPDATE "Question" q SET "status" = u.o ->> 'status', "reviewNote" = u.o ->> 'reviewNote' FROM _undo u
WHERE u."tableName" = 'Question' AND u."rowId" = q."id" AND q."reviewNote" IN ('bulk-focus', 'replaced-by-focus-set');
UPDATE "QuestionVersion" v SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp FROM _undo u
WHERE u."tableName" = 'QuestionVersion' AND u."rowId" = v."id" AND v."status" = 'published' AND v."reviewedBy" IS NULL
  AND EXISTS (SELECT 1 FROM "Question" q WHERE q."id" = v."questionId" AND q."status" <> 'published');
UPDATE "Lesson" l SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp, "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now() FROM _undo u
WHERE u."tableName" = 'Lesson' AND u."rowId" = l."id" AND ((l."status" = 'published' AND l."reviewNote" = 'bulk-focus' AND l."reviewedBy" IS NULL) OR l."status" = 'superseded');
UPDATE "Topic" t SET "retiredAt" = (u.o ->> 'retiredAt')::timestamp FROM _undo u WHERE u."tableName" = 'Topic' AND u."rowId" = t."id" AND t."retiredAt" IS NULL;
UPDATE "Exam" e SET "status" = u.o ->> 'status', "updatedAt" = now() FROM _undo u WHERE u."tableName" = 'Exam' AND u."rowId" = e."id" AND e."status" = 'draft';
UPDATE "FocusSnapshot" s SET "undoneAt" = now() FROM _steps x WHERE x.step = s."step" AND s."undoneAt" IS NULL;
COMMIT;
SELECT "step", "tableName", count(*) AS rows_put_back FROM "FocusSnapshot" WHERE "undoneAt" IS NOT NULL GROUP BY 1, 2 ORDER BY 1, 2;
