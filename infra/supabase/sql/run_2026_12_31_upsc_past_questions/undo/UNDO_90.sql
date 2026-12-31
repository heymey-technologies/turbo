-- UNDO_90.sql: takes back what 90_publish.sql put live. Nothing is deleted. A row a person changed in Desk afterwards is left alone.
BEGIN;
SET LOCAL statement_timeout = '10min';
-- The oldest snapshot of a row holds its value from before the first run.
CREATE TEMP TABLE _undo ON COMMIT DROP AS
SELECT DISTINCT ON ("tableName", "rowId") "tableName", "rowId", "oldValues" AS o FROM "FocusSnapshot"
WHERE "step" = 'bulk-run_2026_12_31_upsc_past_questions' AND "undoneAt" IS NULL ORDER BY "tableName", "rowId", "id";

UPDATE "Question" q SET "status" = u.o ->> 'status', "reviewNote" = u.o ->> 'reviewNote' FROM _undo u
WHERE u."tableName" = 'Question' AND u."rowId" = q."id" AND q."reviewNote" = 'bulk-run_2026_12_31_upsc_past_questions';
UPDATE "QuestionVersion" v SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp FROM _undo u
WHERE u."tableName" = 'QuestionVersion' AND u."rowId" = v."id" AND v."status" = 'published' AND v."reviewedBy" IS NULL
  AND EXISTS (SELECT 1 FROM "Question" q WHERE q."id" = v."questionId" AND q."status" <> 'published');
-- An older lesson comes back only when the new one of its topic really stepped back.
UPDATE "Lesson" l SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp, "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now()
FROM _undo u WHERE u."tableName" = 'Lesson' AND u."rowId" = l."id" AND l."status" = 'published' AND l."reviewNote" = 'bulk-run_2026_12_31_upsc_past_questions' AND l."reviewedBy" IS NULL;
UPDATE "Lesson" l SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp, "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now()
FROM _undo u WHERE u."tableName" = 'Lesson' AND u."rowId" = l."id" AND l."status" = 'superseded'
  AND NOT EXISTS (SELECT 1 FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published');
UPDATE "PaperQuestionDraft" d SET "status" = u.o ->> 'status', "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now() FROM _undo u
WHERE u."tableName" = 'PaperQuestionDraft' AND u."rowId" = d."id" AND d."status" = 'rejected' AND d."reviewNote" = 'bulk-run_2026_12_31_upsc_past_questions';
UPDATE "Topic" t SET "retiredAt" = (u.o ->> 'retiredAt')::timestamp FROM _undo u WHERE u."tableName" = 'Topic' AND u."rowId" = t."id" AND t."retiredAt" IS NULL;
UPDATE "FocusSnapshot" SET "undoneAt" = now() WHERE "step" = 'bulk-run_2026_12_31_upsc_past_questions' AND "undoneAt" IS NULL;
COMMIT;
SELECT "tableName", count(DISTINCT "rowId") AS rows_put_back FROM "FocusSnapshot" WHERE "step" = 'bulk-run_2026_12_31_upsc_past_questions' AND "undoneAt" IS NOT NULL GROUP BY 1 ORDER BY 1;
