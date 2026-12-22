-- 073/01: OPTIONAL, your decision. Publishes the UGC NET lessons and questions that are waiting in review, with the label
-- "Practice set, not official" kept on every question (reviewedBy stays empty). Nobody has fact-checked this content line by line;
-- a wrong answer key would teach a wrong fact. "Report a mistake" works on every item. Skip this file to keep it in review and
-- verify in Desk (Review, filter ugc-net, then "Verify all") after sampling. Only UGC NET items change. Safe to run again.

-- 1. Preview
SELECT (SELECT count(*) FROM "Lesson" l WHERE l."status" = 'in_review' AND l."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = 'ugc-net')) AS lessons_waiting,
       (SELECT count(*) FROM "Question" q WHERE q."status" = 'in_review' AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = 'ugc-net')) AS questions_waiting;

-- 2. Publish
BEGIN;
UPDATE "Lesson" SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-073-ugc-net'
WHERE "status" = 'in_review' AND "topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = 'ugc-net');

UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now()
FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."status" = 'in_review'
  AND q."topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = 'ugc-net');

UPDATE "Question" SET "status" = 'published', "reviewNote" = 'bulk-073-ugc-net'
WHERE "status" = 'in_review' AND "topicId" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = 'ugc-net');
COMMIT;

-- 3. Verify
SELECT (SELECT count(*) FROM "Lesson" WHERE "reviewNote" = 'bulk-073-ugc-net') AS lessons_in_batch,
       (SELECT count(*) FROM "Question" WHERE "reviewNote" = 'bulk-073-ugc-net') AS questions_in_batch;

-- UNDO (remove the dashes): puts exactly this batch back in review.
-- UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."reviewNote" = 'bulk-073-ugc-net';
-- UPDATE "Question" SET "status" = 'in_review' WHERE "reviewNote" = 'bulk-073-ugc-net';
-- UPDATE "Lesson" SET "status" = 'in_review', "publishedAt" = NULL, "updatedAt" = now() WHERE "reviewNote" = 'bulk-073-ugc-net';
