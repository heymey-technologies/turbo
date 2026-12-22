-- Run last. Counts what is waiting in review and what is published, per exam.
SELECT x."examCode", count(DISTINCT q."id") FILTER (WHERE q."status" = 'in_review') AS in_review, count(DISTINCT q."id") FILTER (WHERE q."status" = 'published') AS published
FROM "Question" q JOIN "TopicExamTag" x ON x."topicId" = q."topicId" GROUP BY x."examCode" ORDER BY x."examCode";
SELECT count(*) FILTER (WHERE "status" = 'in_review') AS lessons_in_review, count(*) FILTER (WHERE "status" = 'published') AS lessons_published FROM "Lesson";
