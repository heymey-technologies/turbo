-- 24_show_only_priority_exams.sql: hides the other exams from the exam list, but ONLY exams that no learner is using.
-- FOUNDER ACTION. Run after 23. Look at 00b_learners_per_exam.sql first.
--
-- An exam that even one learner has chosen stays exactly as it is, because hiding it would remove their exam from the app.
-- A hidden exam goes to 'draft': its syllabus, questions and papers stay in the database and Desk can publish it again.
-- Undo: undo/UNDO_23_24_25.sql. Safe to run again.

BEGIN;
CREATE TEMP TABLE _hide ON COMMIT DROP AS
SELECT e."id", e."code", e."status" FROM "Exam" e
WHERE e."status" = 'published'
  AND e."code" NOT IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'ca-foundation', 'cs-executive', 'tn-tet') -- LIST: exams to keep visible
  AND NOT EXISTS (SELECT 1 FROM "UserExamChoice" c WHERE c."examCode" = e."code")
  AND NOT EXISTS (SELECT 1 FROM "PlanExam" p WHERE p."examCode" = e."code")
  AND NOT EXISTS (SELECT 1 FROM "Squad" s WHERE s."examCode" = e."code")
  AND NOT EXISTS (SELECT 1 FROM "Batch" b WHERE b."examCode" = e."code");
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'focus', 'Exam', "id", jsonb_build_object('status', "status") FROM _hide;
UPDATE "Exam" e SET "status" = 'draft', "updatedAt" = now() FROM _hide h WHERE h."id" = e."id";
COMMIT;

-- Result: the exams learners can still see. Any that is not a priority exam is there because learners use it.
SELECT e."code", e."name", (SELECT count(*) FROM "UserExamChoice" c WHERE c."examCode" = e."code") AS learners
FROM "Exam" e WHERE e."status" = 'published' ORDER BY learners DESC, e."code";
