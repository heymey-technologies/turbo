-- 050: OPTIONAL, FOUNDER OR OPS DECISION. Puts the official-syllabus topics that 049 inserted HELD (retiredAt set) onto the Study Map.
-- Same action as Desk, Ops, Content coverage, "Publish held topics", but for several exams at once.
--
-- WHAT IS NOT VERIFIED: every topic name was written from the exam body's own syllabus file (its source_url is in
-- content/syllabus/r30-*.yaml), and no reviewer has compared each paper line by line yet. Publishing a topic only adds a lamp to the
-- Study Map; it adds no lesson and no question. A topic with no lesson shows as "lesson coming" in the app. Running this is the decision to
-- show the syllabus before review is complete. Exams that are not in "Exam" yet (tnpsc-group-1a, 1b, 1c) have no tags, so their topics
-- publish nothing until the track exists (create it in Desk, Tracks, run 049 again, then run this file again).
--
-- Safe to run again: only topics still held change. Edit the exam list in the three places marked LIST, then run the whole file.

-- 1. Preview (what is held, per exam):
SELECT x."examCode", count(*) AS held_topics
FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id"
WHERE t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-'
GROUP BY 1 ORDER BY 1;

-- 2. Publish. LIST: the exams you have reviewed.
BEGIN;
UPDATE "Topic" SET "retiredAt" = NULL
WHERE "retiredAt" IS NOT NULL AND "code" ~ '^r30-'
  AND "id" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" IN ('cuet-ug', 'ugc-net', 'tnpsc-group-1a', 'tnpsc-group-1b', 'tnpsc-group-1c', 'tnpsc-group-5a')); -- LIST
COMMIT;

-- 3. Verify: held topics left (should be 0 for the exams you listed), and live topics per exam.
SELECT x."examCode",
       count(*) FILTER (WHERE t."retiredAt" IS NULL) AS live_topics,
       count(*) FILTER (WHERE t."retiredAt" IS NOT NULL) AS still_held
FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id"
WHERE t."code" ~ '^r30-' AND x."examCode" IN ('cuet-ug', 'ugc-net', 'tnpsc-group-1a', 'tnpsc-group-1b', 'tnpsc-group-1c', 'tnpsc-group-5a') -- LIST
GROUP BY 1 ORDER BY 1;

-- UNDO (remove the dashes): holds the same topics again. Progress rows are kept; learners lose the lamps until they are published again.
-- It also re-holds any of these topics Desk published earlier, because topics carry no batch marker.
-- UPDATE "Topic" SET "retiredAt" = now()
-- WHERE "retiredAt" IS NULL AND "code" ~ '^r30-'
--   AND "id" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" IN ('cuet-ug', 'ugc-net', 'tnpsc-group-1a', 'tnpsc-group-1b', 'tnpsc-group-1c', 'tnpsc-group-5a')); -- LIST
