-- UNDO_07.sql: hides again what 07_publish_official_papers.sql put live. Nothing is deleted. The three automatic settings stay on;
-- switch them off in Desk (Flags and switches, value 0) if you want new content to wait.
BEGIN;
SET LOCAL statement_timeout = '10min';
CREATE TEMP TABLE _undo ON COMMIT DROP AS
SELECT DISTINCT ON ("tableName", "rowId") "tableName", "rowId", "oldValues" AS o FROM "FocusSnapshot"
WHERE "step" = 'papers-1230' AND "undoneAt" IS NULL ORDER BY "tableName", "rowId", "id";
-- A question a person verified afterwards stays live.
CREATE TEMP TABLE _q ON COMMIT DROP AS
SELECT u."rowId" AS draft_id, q."id" AS question_id FROM _undo u JOIN "Question" q ON q."id" = (u.o ->> 'questionId')::uuid
JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
WHERE u."tableName" = 'PaperQuestionDraft' AND q."status" = 'published' AND q."reviewNote" = 'bulk-1230-pyq' AND v."reviewedBy" IS NULL;
UPDATE "Question" q SET "status" = 'in_review' FROM _q x WHERE x.question_id = q."id";
UPDATE "PaperQuestionDraft" d SET "status" = 'pending', "reviewedAt" = NULL, "reviewNote" = NULL, "updatedAt" = now() FROM _q x WHERE x.draft_id = d."id";
UPDATE "PaperDraftMeta" m SET "reviewState" = 'manual', "autoPublishedAt" = NULL, "updatedAt" = now() FROM _q x WHERE x.draft_id = m."draftId";
UPDATE "PastPaper" p SET "status" = 'hidden', "reviewedAt" = NULL, "updatedAt" = now() FROM _undo u WHERE u."tableName" = 'PastPaper' AND u."rowId" = p."id" AND p."status" = 'published' AND p."reviewedBy" IS NULL;
UPDATE "FocusSnapshot" SET "undoneAt" = now() WHERE "step" = 'papers-1230' AND "undoneAt" IS NULL;
COMMIT;
SELECT "tableName", count(DISTINCT "rowId") AS rows_handled FROM "FocusSnapshot" WHERE "step" = 'papers-1230' AND "undoneAt" IS NOT NULL GROUP BY 1 ORDER BY 1;
