-- UNDO_06.sql: takes back what 06_publish_ssc_and_net.sql put live. Nothing is deleted. A row that a person changed in Desk afterwards is left alone.
BEGIN;
SET LOCAL statement_timeout = '10min';
CREATE TEMP TABLE _steps ON COMMIT DROP AS SELECT unnest(ARRAY['publish-1230']) AS step;
-- The oldest snapshot of a row holds its value from before the first run.
CREATE TEMP TABLE _undo ON COMMIT DROP AS
SELECT DISTINCT ON (s."tableName", s."rowId") s."tableName", s."rowId", s."oldValues" AS o FROM "FocusSnapshot" s JOIN _steps x ON x.step = s."step"
WHERE s."undoneAt" IS NULL ORDER BY s."tableName", s."rowId", s."id";

UPDATE "Question" q SET "status" = u.o ->> 'status', "reviewNote" = u.o ->> 'reviewNote' FROM _undo u
WHERE u."tableName" = 'Question' AND u."rowId" = q."id" AND q."reviewNote" = 'bulk-1230';
UPDATE "QuestionVersion" v SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp FROM _undo u
WHERE u."tableName" = 'QuestionVersion' AND u."rowId" = v."id" AND v."status" = 'published' AND v."reviewedBy" IS NULL
  AND EXISTS (SELECT 1 FROM "Question" q WHERE q."id" = v."questionId" AND q."status" <> 'published');
UPDATE "Lesson" l SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp, "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now() FROM _undo u
WHERE u."tableName" = 'Lesson' AND u."rowId" = l."id" AND ((l."status" = 'published' AND l."reviewNote" = 'bulk-1230' AND l."reviewedBy" IS NULL) OR l."status" = 'superseded');
UPDATE "Topic" t SET "retiredAt" = (u.o ->> 'retiredAt')::timestamp FROM _undo u WHERE u."tableName" = 'Topic' AND u."rowId" = t."id" AND t."retiredAt" IS NULL;
UPDATE "FocusSnapshot" s SET "undoneAt" = now() FROM _steps x WHERE x.step = s."step" AND s."undoneAt" IS NULL;
COMMIT;
SELECT "step", "tableName", count(*) AS rows_put_back FROM "FocusSnapshot" WHERE "undoneAt" IS NOT NULL AND "step" = 'publish-1230' GROUP BY 1, 2 ORDER BY 1, 2;
