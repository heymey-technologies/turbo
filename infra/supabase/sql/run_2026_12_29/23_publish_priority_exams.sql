-- 23_publish_priority_exams.sql: puts the new lessons and questions of the priority exams in front of learners.
-- FOUNDER ACTION. Run after 02 to 22.
--
-- READ THIS FIRST: nobody on staff has checked this content line by line. "reviewedBy" stays empty, so the app labels the questions as
-- not yet verified. Running this file is the founder's decision to show it anyway.
--
-- What it does, for topics tagged with the exams in the list below:
--   1. Held topics that now have a lesson or at least 3 questions go on the Study Map. Empty ones stay hidden.
--   2. The newest waiting lesson of each topic goes live. The lesson it replaces becomes 'superseded' (kept, not shown).
--   3. Waiting practice questions go live when they pass the checks (answer among the options, explanation present, not a repeat of a
--      live question, no open learner report, not written or sent back by a person in Desk).
-- Learner progress, answers, mocks, streaks and plans are not touched. Nothing is deleted.
-- Every changed row is copied to "FocusSnapshot" first, so undo/UNDO_23_24_25.sql can put it back. Safe to run again.

BEGIN;
SET LOCAL statement_timeout = '10min';

CREATE TABLE IF NOT EXISTS "FocusSnapshot" (
  "id"        BIGSERIAL PRIMARY KEY,
  "step"      TEXT NOT NULL,        -- publish | focus | retire
  "tableName" TEXT NOT NULL,        -- Topic | Lesson | Question | QuestionVersion | Exam
  "rowId"     UUID NOT NULL,
  "oldValues" JSONB NOT NULL,
  "changedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "undoneAt"  TIMESTAMPTZ
);
ALTER TABLE "FocusSnapshot" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "FocusSnapshot" FROM PUBLIC;

CREATE TEMP TABLE _exams ON COMMIT DROP AS
SELECT unnest(ARRAY['tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net']) AS code; -- LIST

CREATE TEMP TABLE _topics ON COMMIT DROP AS
SELECT DISTINCT t."id", t."retiredAt", t."code" FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id" JOIN _exams e ON e.code = x."examCode"
WHERE t."retiredAt" IS NULL OR t."code" ~ '^(r[0-9]+-|g4-tn-|g2-|g2a-)'; -- a topic Desk retired on purpose has another code and stays retired

-- Lessons: the newest waiting one per topic, when it is newer than the live one.
CREATE TEMP TABLE _lessons ON COMMIT DROP AS
SELECT DISTINCT ON (l."topicId") l."id", l."topicId", l."version"
FROM "Lesson" l JOIN _topics t ON t."id" = l."topicId"
WHERE l."status" = 'in_review' AND l."createdBy" IS NULL
  AND (l."reviewNote" IS NULL OR l."reviewNote" = 'g4' OR l."reviewNote" LIKE 'bulk-%')
  AND length(btrim(l."title")) > 0 AND length(btrim(l."bodyMarkdown")) >= 200 AND length(btrim(l."sourceCitation")) > 0
  AND l."sourceCitation" !~* 'sample content'
  AND l."version" > coalesce((SELECT max(p."version") FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published'), 0)
ORDER BY l."topicId", l."version" DESC;

-- Questions.
CREATE TEMP TABLE _questions ON COMMIT DROP AS
WITH cur AS (
  SELECT q."id", v."id" AS version_id, q."topicId", q."status", q."kind"::text AS kind, q."language", q."reviewNote", q."createdBy", q."pyqExamCode", q."createdAt",
         v."status" AS v_status, v."options", v."correctOptionIds" AS correct, v."explanationMarkdown" AS expl, s."citation", s."setName",
         btrim(regexp_replace(lower(v."stem"), '[^a-z0-9஀-௿]+', ' ', 'g')) AS norm
  FROM "Question" q JOIN _topics t ON t."id" = q."topicId"
  JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  LEFT JOIN "Source" s ON s."id" = v."sourceId"
  WHERE q."status" IN ('in_review', 'published')
), ranked AS (
  SELECT cur.*, row_number() OVER (PARTITION BY "topicId", kind, "language", norm ORDER BY ("status" = 'published') DESC, "createdAt", "id") AS rn FROM cur
)
SELECT r."id", r.version_id, r."topicId" FROM ranked r
WHERE r."status" = 'in_review' AND r.v_status = 'in_review' AND r.rn = 1 AND r.norm <> ''
  AND r.kind IN ('single_choice', 'multi_choice') AND r."pyqExamCode" IS NULL AND r."createdBy" IS NULL
  AND (r."reviewNote" IS NULL OR r."reviewNote" LIKE 'bulk-%')
  AND r."citation" IS NOT NULL AND r."citation" !~* 'sample content' AND coalesce(r."setName", '') NOT LIKE 'expo%'
  AND length(btrim(coalesce(r.expl, ''))) > 0
  AND jsonb_typeof(r."options") = 'array' AND jsonb_array_length(r."options") >= 2
  AND cardinality(r.correct) > 0 AND (r.kind <> 'single_choice' OR cardinality(r.correct) = 1)
  AND r.correct <@ ARRAY(SELECT o ->> 'id' FROM jsonb_array_elements(r."options") o)
  AND NOT EXISTS (SELECT 1 FROM "QuestionReport" x WHERE x."questionId" = r."id" AND x."status" IN ('received', 'triaged'));

-- 1. Topics
CREATE TEMP TABLE _release ON COMMIT DROP AS
SELECT t."id", t."retiredAt" FROM _topics t WHERE t."retiredAt" IS NOT NULL AND (
  EXISTS (SELECT 1 FROM _lessons l WHERE l."topicId" = t."id") OR EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id" AND l."status" = 'published')
  OR (SELECT count(*) FROM _questions q WHERE q."topicId" = t."id") >= 3);
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'publish', 'Topic', "id", jsonb_build_object('retiredAt', "retiredAt") FROM _release;
UPDATE "Topic" t SET "retiredAt" = NULL FROM _release r WHERE r."id" = t."id";
-- Nothing goes live on a topic that is still hidden.
DELETE FROM _lessons l USING "Topic" t WHERE t."id" = l."topicId" AND t."retiredAt" IS NOT NULL;
DELETE FROM _questions q USING "Topic" t WHERE t."id" = q."topicId" AND t."retiredAt" IS NOT NULL;

-- 2. Lessons: the new one goes live and older live or waiting versions step back.
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'publish', 'Lesson', l."id", jsonb_build_object('status', l."status", 'publishedAt', l."publishedAt", 'reviewNote', l."reviewNote")
FROM "Lesson" l JOIN _lessons n ON n."topicId" = l."topicId"
WHERE l."id" = n."id" OR (l."version" < n."version" AND l."createdBy" IS NULL AND l."status" IN ('published', 'in_review')) OR (l."version" < n."version" AND l."status" = 'published');
UPDATE "Lesson" l SET "status" = 'superseded', "updatedAt" = now() FROM _lessons n
WHERE l."topicId" = n."topicId" AND l."version" < n."version" AND (l."status" = 'published' OR (l."status" = 'in_review' AND l."createdBy" IS NULL));
UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-focus' FROM _lessons n WHERE n."id" = l."id";

-- 3. Questions
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'publish', 'QuestionVersion', v."id", jsonb_build_object('status', v."status", 'publishedAt', v."publishedAt") FROM "QuestionVersion" v JOIN _questions n ON n.version_id = v."id"
UNION ALL
SELECT 'publish', 'Question', q."id", jsonb_build_object('status', q."status", 'reviewNote', q."reviewNote") FROM "Question" q JOIN _questions n ON n."id" = q."id";
UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now() FROM _questions n WHERE n.version_id = v."id";
UPDATE "Question" q SET "status" = 'published', "reviewNote" = 'bulk-focus' FROM _questions n WHERE n."id" = q."id";

COMMIT;

-- Result: what learners of each priority exam now have. topics_with_two_live_lessons must be 0.
SELECT x."examCode" AS exam, count(*) AS topics,
       count(*) FILTER (WHERE l.n > 0) AS topics_with_lesson,
       count(*) FILTER (WHERE coalesce(q.n, 0) >= 3) AS topics_with_a_lit_check,
       coalesce(sum(q.n), 0) AS live_questions,
       count(*) FILTER (WHERE l.n > 1) AS topics_with_two_live_lessons
FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" AND t."retiredAt" IS NULL
LEFT JOIN (SELECT "topicId", count(*) AS n FROM "Lesson" WHERE "status" = 'published' GROUP BY 1) l ON l."topicId" = t."id"
LEFT JOIN (SELECT "topicId", count(*) AS n FROM "Question" WHERE "status" = 'published' GROUP BY 1) q ON q."topicId" = t."id"
WHERE x."examCode" IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net') -- LIST
GROUP BY 1 ORDER BY 1;
