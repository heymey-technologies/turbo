-- 90_publish.sql: puts the lessons and questions of this folder in front of learners. Run it after the numbered files.
-- They passed the automatic checks (D-2026-12-30-02). No person has read them yet, so "reviewedBy" stays empty and the app marks the
-- questions as not yet verified. Learner progress is not touched and nothing is deleted. Every changed row is copied to "FocusSnapshot"
-- first; undo/UNDO_90.sql puts it back. Safe to run again.

BEGIN;
SET LOCAL statement_timeout = '10min';

CREATE TABLE IF NOT EXISTS "FocusSnapshot" (
  "id" BIGSERIAL PRIMARY KEY, "step" TEXT NOT NULL, "tableName" TEXT NOT NULL, "rowId" UUID NOT NULL, "oldValues" JSONB NOT NULL,
  "changedAt" TIMESTAMPTZ NOT NULL DEFAULT now(), "undoneAt" TIMESTAMPTZ
);
ALTER TABLE "FocusSnapshot" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "FocusSnapshot" FROM PUBLIC;

-- The newest waiting lesson of each topic, when it is newer than the live one. A topic staff retired on purpose stays hidden.
CREATE TEMP TABLE _lessons ON COMMIT DROP AS
SELECT DISTINCT ON (l."topicId") l."id", l."topicId", l."version"
FROM "Lesson" l JOIN "Topic" t ON t."id" = l."topicId"
WHERE l."id" = ANY(ARRAY[]::uuid[]) AND l."status" = 'in_review' AND l."createdBy" IS NULL AND l."reviewNote" = 'g4'
  AND (t."retiredAt" IS NULL OR t."code" ~ '^(r[0-9]+-|g4-tn-|g2-|g2a-)')
  AND l."version" > coalesce((SELECT max(p."version") FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published'), 0)
ORDER BY l."topicId", l."version" DESC;

-- Waiting questions of this batch: a source, an answer among the options, an explanation, no open learner report, and not a repeat of a
-- question already live in the topic. A previous-year question also needs its official paper and official key.
CREATE TEMP TABLE _questions ON COMMIT DROP AS
SELECT q."id", v."id" AS version_id, q."topicId"
FROM "Question" q JOIN "Topic" t ON t."id" = q."topicId"
JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
JOIN "Source" s ON s."id" = v."sourceId"
WHERE s."setName" = ANY(ARRAY['fx-upsc-gs1-2017','fx-upsc-gs1-2018','fx-upsc-gs1-2020','fx-upsc-gs1-2024']::text[]) AND q."status" = 'in_review' AND v."status" = 'in_review'
  AND q."createdBy" IS NULL AND (q."reviewNote" IS NULL OR q."reviewNote" LIKE 'bulk-%')
  AND (t."retiredAt" IS NULL OR t."code" ~ '^(r[0-9]+-|g4-tn-|g2-|g2a-)')
  AND length(btrim(coalesce(v."explanationMarkdown", ''))) > 0
  AND cardinality(v."correctOptionIds") = 1 AND v."correctOptionIds" <@ ARRAY(SELECT o ->> 'id' FROM jsonb_array_elements(v."options") o)
  AND (s."kind" <> 'pyq' OR (s."url" IS NOT NULL AND s."answerKeySource" IS NOT NULL AND q."pyqExamCode" IS NOT NULL AND q."pyqYear" IS NOT NULL))
  AND NOT EXISTS (SELECT 1 FROM "QuestionReport" x WHERE x."questionId" = q."id" AND x."status" IN ('received', 'triaged'))
  AND NOT EXISTS (
    SELECT 1 FROM "Question" q2 JOIN "QuestionVersion" v2 ON v2."questionId" = q2."id" AND v2."version" = q2."currentVersion"
    WHERE q2."topicId" = q."topicId" AND q2."id" <> q."id" AND q2."status" = 'published'
      AND btrim(regexp_replace(lower(v2."stem"), '[^a-z0-9஀-௿]+', ' ', 'g')) = btrim(regexp_replace(lower(v."stem"), '[^a-z0-9஀-௿]+', ' ', 'g')));

-- 1. A held topic goes on the Study Map once it has a lesson or at least 3 questions. Nothing goes live on a topic that stays hidden.
CREATE TEMP TABLE _release ON COMMIT DROP AS
SELECT t."id", t."retiredAt" FROM "Topic" t WHERE t."retiredAt" IS NOT NULL AND (
  EXISTS (SELECT 1 FROM _lessons l WHERE l."topicId" = t."id") OR (SELECT count(*) FROM _questions q WHERE q."topicId" = t."id") >= 3);
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'bulk-run_2026_12_31_upsc_past_questions', 'Topic', "id", jsonb_build_object('retiredAt', "retiredAt") FROM _release;
UPDATE "Topic" t SET "retiredAt" = NULL FROM _release r WHERE r."id" = t."id";
DELETE FROM _questions q USING "Topic" t WHERE t."id" = q."topicId" AND t."retiredAt" IS NOT NULL;

-- 2. Lessons: the new one goes live, older ones step back.
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'bulk-run_2026_12_31_upsc_past_questions', 'Lesson', l."id", jsonb_build_object('status', l."status", 'publishedAt', l."publishedAt", 'reviewNote', l."reviewNote")
FROM "Lesson" l JOIN _lessons n ON n."topicId" = l."topicId"
WHERE l."id" = n."id" OR (l."version" < n."version" AND (l."status" = 'published' OR (l."status" = 'in_review' AND l."createdBy" IS NULL)));
UPDATE "Lesson" l SET "status" = 'superseded', "updatedAt" = now() FROM _lessons n
WHERE l."topicId" = n."topicId" AND l."version" < n."version" AND (l."status" = 'published' OR (l."status" = 'in_review' AND l."createdBy" IS NULL));
UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-run_2026_12_31_upsc_past_questions' FROM _lessons n WHERE n."id" = l."id";

-- 3. Questions
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'bulk-run_2026_12_31_upsc_past_questions', 'QuestionVersion', v."id", jsonb_build_object('status', v."status", 'publishedAt', v."publishedAt") FROM "QuestionVersion" v JOIN _questions n ON n.version_id = v."id"
UNION ALL
SELECT 'bulk-run_2026_12_31_upsc_past_questions', 'Question', q."id", jsonb_build_object('status', q."status", 'reviewNote', q."reviewNote") FROM "Question" q JOIN _questions n ON n."id" = q."id";
UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now() FROM _questions n WHERE n.version_id = v."id";
UPDATE "Question" q SET "status" = 'published', "reviewNote" = 'bulk-run_2026_12_31_upsc_past_questions' FROM _questions n WHERE n."id" = q."id";

-- 4. Waiting machine-read copies of the same official paper step aside, so that a question never goes live twice.
CREATE TEMP TABLE _repeats ON COMMIT DROP AS
SELECT d."id", d."status", d."reviewNote" FROM "PaperQuestionDraft" d
WHERE d."status" = 'pending' AND d."questionId" IS NULL AND EXISTS (
  SELECT 1 FROM "Source" s JOIN "QuestionVersion" v ON v."sourceId" = s."id" JOIN "Question" q ON q."id" = v."questionId"
  WHERE s."setName" = ANY(ARRAY['fx-upsc-gs1-2017','fx-upsc-gs1-2018','fx-upsc-gs1-2020','fx-upsc-gs1-2024']::text[]) AND s."kind" = 'pyq' AND q."status" = 'published' AND q."pyqExamCode" = d."examCode"
    AND regexp_replace(s."url", '^.*/', '') = regexp_replace(d."sourceUrl", '^.*/', ''));
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'bulk-run_2026_12_31_upsc_past_questions', 'PaperQuestionDraft', "id", jsonb_build_object('status', "status", 'reviewNote', "reviewNote") FROM _repeats;
UPDATE "PaperQuestionDraft" d SET "status" = 'rejected', "reviewNote" = 'bulk-run_2026_12_31_upsc_past_questions', "updatedAt" = now() FROM _repeats r WHERE r."id" = d."id";

COMMIT;

-- Result. topics_with_two_live_lessons must be 0.
SELECT (SELECT count(*) FROM "Lesson" WHERE "id" = ANY(ARRAY[]::uuid[]) AND "status" = 'published') AS lessons_live,
       (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
         JOIN "Source" s ON s."id" = v."sourceId" WHERE s."setName" = ANY(ARRAY['fx-upsc-gs1-2017','fx-upsc-gs1-2018','fx-upsc-gs1-2020','fx-upsc-gs1-2024']::text[]) AND q."status" = 'published') AS questions_live,
       (SELECT count(*) FROM (SELECT 1 FROM "Lesson" WHERE "status" = 'published' GROUP BY "topicId" HAVING count(*) > 1) x) AS topics_with_two_live_lessons;
