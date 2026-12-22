-- Run last. Counts what is waiting in review and what is published, per exam.
SELECT x."examCode", count(DISTINCT q."id") FILTER (WHERE q."status" = 'in_review') AS in_review, count(DISTINCT q."id") FILTER (WHERE q."status" = 'published') AS published
FROM "Question" q JOIN "TopicExamTag" x ON x."topicId" = q."topicId" GROUP BY x."examCode" ORDER BY x."examCode";
SELECT count(*) FILTER (WHERE "status" = 'in_review') AS lessons_in_review, count(*) FILTER (WHERE "status" = 'published') AS lessons_published FROM "Lesson";
-- Must be 0 rows: a topic never has two published lessons (085 or Desk supersedes the older one).
SELECT "topicId", count(*) AS published_versions FROM "Lesson" WHERE "status" = 'published' GROUP BY 1 HAVING count(*) > 1;
-- Group 4 lessons written by this batch (reviewNote 'g4'): the version each got and whether the older one is still the one learners see.
SELECT n."topicId", n."version" AS new_version, n."status" AS new_status, (SELECT max(o."version") FROM "Lesson" o WHERE o."topicId" = n."topicId" AND o."status" = 'published') AS version_learners_see FROM "Lesson" n WHERE n."reviewNote" = 'g4' ORDER BY 1;
