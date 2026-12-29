-- 25_retire_replaced_questions.sql: takes the OLD practice questions of the priority exams out of circulation where the new set covers the topic.
-- FOUNDER ACTION. Run after 23. This is the safe form of "delete all old": the rows stay, learners stop getting them.
--
-- A question is retired only when its topic has at least 25 live questions from the new sets (g4-*, fx-*) and the question itself
--   * is an older HeyMey original (never a previous-year question),
--   * was never answered, reported, corrected or verified by a person, and
--   * is not in a mock, a drill, an open practice session or check, or linked to an official paper.
-- Questions learners have answered stay, because their mistakes list and history open them.
-- Undo: undo/UNDO_23_24_25.sql. Safe to run again.

BEGIN;
SET LOCAL statement_timeout = '10min';
CREATE TEMP TABLE _used ("id" uuid PRIMARY KEY) ON COMMIT DROP;
INSERT INTO _used
SELECT "questionId" FROM "PracticeAnswer" UNION SELECT "questionId" FROM "MockAnswer" UNION SELECT "questionId" FROM "QuestionReport"
UNION SELECT "questionId" FROM "Correction" UNION SELECT "questionId" FROM "PaperQuestionDraft" WHERE "questionId" IS NOT NULL
UNION SELECT unnest("questionIds") FROM "ConceptDrill" UNION SELECT unnest("questionIds") FROM "TopicCheck"
UNION SELECT unnest("questionIds") FROM "PracticeSession" WHERE "closedAt" IS NULL
UNION SELECT (m[1])::uuid FROM "Mock", regexp_matches("sections"::text, '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', 'g') AS m;

CREATE TEMP TABLE _q ON COMMIT DROP AS
SELECT q."id", q."topicId", q."status", q."reviewNote", q."pyqExamCode", q."createdBy", v."reviewedBy", coalesce(s."setName", '') ~ '^(g4|fx)-' AS is_new
FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
LEFT JOIN "Source" s ON s."id" = v."sourceId"
WHERE q."status" = 'published' AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag"
  WHERE "examCode" IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net')); -- LIST

CREATE TEMP TABLE _retire ON COMMIT DROP AS
SELECT q."id", q."status", q."reviewNote" FROM _q q
WHERE NOT q.is_new AND q."pyqExamCode" IS NULL AND q."createdBy" IS NULL AND q."reviewedBy" IS NULL
  AND q."topicId" IN (SELECT "topicId" FROM _q WHERE is_new GROUP BY 1 HAVING count(*) >= 25)
  AND NOT EXISTS (SELECT 1 FROM _used u WHERE u."id" = q."id");

INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'retire', 'Question', "id", jsonb_build_object('status', "status", 'reviewNote', "reviewNote") FROM _retire;
UPDATE "Question" q SET "status" = 'retired', "reviewNote" = 'replaced-by-focus-set' FROM _retire r WHERE r."id" = q."id";
COMMIT;

SELECT count(*) FILTER (WHERE "status" = 'retired' AND "reviewNote" = 'replaced-by-focus-set') AS old_questions_retired,
       count(*) FILTER (WHERE "status" = 'published') AS questions_live FROM "Question";
