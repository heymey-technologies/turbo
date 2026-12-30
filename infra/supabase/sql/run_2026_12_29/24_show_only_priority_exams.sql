-- 24_show_only_priority_exams.sql: hides EVERY exam that is not a priority exam, also when learners have chosen it.
-- FOUNDER ACTION. Run after 23, and only when the API and the app that show the "not available right now" notice are live.
--
-- What a learner of a hidden exam sees: "Your exam is not available right now", which exams they can study now, and a button to choose one.
-- Their choice, lamps, answers, mocks and plan rows stay in the database. Nothing is deleted.
-- A hidden exam goes to 'draft': its syllabus, questions and papers stay, and Desk > Tracks can publish it again later.
-- Undo: undo/UNDO_23_24_25.sql. Safe to run again.

BEGIN;
CREATE TEMP TABLE _hide ON COMMIT DROP AS
SELECT e."id", e."code", e."status" FROM "Exam" e
WHERE e."status" = 'published'
  AND e."code" NOT IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net'); -- LIST: exams to keep visible
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'focus', 'Exam', "id", jsonb_build_object('status', "status") FROM _hide;
UPDATE "Exam" e SET "status" = 'draft', "updatedAt" = now() FROM _hide h WHERE h."id" = e."id";
COMMIT;

-- Result: exams_visible must be 11. learners_who_see_the_notice = learners whose main exam is now hidden.
SELECT (SELECT count(*) FROM "Exam" WHERE "status" = 'published') AS exams_visible,
       (SELECT string_agg("code", ', ' ORDER BY "code") FROM "Exam" WHERE "status" = 'published') AS visible_codes,
       (SELECT count(*) FROM "UserExamChoice" c JOIN "Exam" e ON e."code" = c."examCode" WHERE c."isMain" AND e."status" <> 'published') AS learners_who_see_the_notice;
