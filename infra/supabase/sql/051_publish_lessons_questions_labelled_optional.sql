-- 051: OPTIONAL, FOUNDER APPROVAL. Publishes the lessons and practice questions that are waiting in review, for the exams that have an
-- official syllabus in the app (CA, CS, TNPSC, SSC, IBPS, CTET, TN TET, CUET UG, UGC NET). It is 029 and 032 with a list of exams and a
-- marker you can find again. Same action as Desk, Ops, Content coverage, "Publish lessons" and "Publish questions" (ADMIN only).
--
-- WHAT IS NOT VERIFIED, plainly:
--   * Lessons: nobody has fact-checked these line by line. reviewedBy stays empty and reviewNote records 'bulk-051'.
--   * Questions: their answer keys had no independent check; a wrong key teaches a learner a wrong fact. reviewedBy stays empty, so the
--     app keeps the label "Practice set, not official" on each one, and "Report a mistake" works on every question. Two different learners
--     reporting an auto-published official question take it down at once; other questions go to the Correction Log.
--   * Previous-year questions from official papers are NOT touched here: they publish through the paper drafts (Desk, Paper questions,
--     "Approve all auto-checked"), each with its official key.
-- Running this is your decision to show unverified content with that label. Safe to run again: only items still in review change.
--
-- LIST: the exams to publish for. Edit the list in the five places marked LIST, then run the whole file.

-- 1. Preview: what is waiting, per exam.
SELECT x."examCode",
       (SELECT count(*) FROM "Lesson" l WHERE l."status" = 'in_review' AND l."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = x."examCode")) AS lessons_waiting,
       (SELECT count(*) FROM "Question" q WHERE q."status" = 'in_review' AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = x."examCode")) AS questions_waiting
FROM (SELECT DISTINCT "examCode" FROM "TopicExamTag") x
WHERE x."examCode" ~ '^(ca-|cs-|tnpsc-|ssc-|ibps-|ctet|tn-tet|cuet-ug|ugc-net)' -- LIST
ORDER BY 1;

-- 2. Publish.
BEGIN;
UPDATE "Lesson" SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-051'
WHERE "status" = 'in_review'
  AND "topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" ~ '^(ca-|cs-|tnpsc-|ssc-|ibps-|ctet|tn-tet|cuet-ug|ugc-net)'); -- LIST

UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now()
FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."status" = 'in_review'
  AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" ~ '^(ca-|cs-|tnpsc-|ssc-|ibps-|ctet|tn-tet|cuet-ug|ugc-net)'); -- LIST

UPDATE "Question" SET "status" = 'published', "reviewNote" = 'bulk-051'
WHERE "status" = 'in_review'
  AND "topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" ~ '^(ca-|cs-|tnpsc-|ssc-|ibps-|ctet|tn-tet|cuet-ug|ugc-net)'); -- LIST
COMMIT;

-- 3. Verify: status counts, and how many carry this batch's marker (all of them show the unverified label).
SELECT 'lessons' AS what, "status", count(*) FROM "Lesson" GROUP BY 2
UNION ALL SELECT 'questions', "status", count(*) FROM "Question" GROUP BY 2 ORDER BY 1, 2;
SELECT (SELECT count(*) FROM "Lesson" WHERE "reviewNote" = 'bulk-051') AS lessons_in_batch,
       (SELECT count(*) FROM "Question" WHERE "reviewNote" = 'bulk-051') AS questions_in_batch,
       (SELECT count(*) FROM "QuestionVersion" v JOIN "Question" q ON q."id" = v."questionId" AND v."version" = q."currentVersion"
         WHERE q."reviewNote" = 'bulk-051' AND v."reviewedBy" IS NOT NULL) AS questions_already_reviewed_by_a_person;

-- UNDO (remove the dashes): puts exactly this batch back in review.
-- UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."reviewNote" = 'bulk-051';
-- UPDATE "Question" SET "status" = 'in_review' WHERE "reviewNote" = 'bulk-051';
-- UPDATE "Lesson" SET "status" = 'in_review', "publishedAt" = NULL, "updatedAt" = now() WHERE "reviewNote" = 'bulk-051';
