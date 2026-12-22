-- 030: OPTIONAL, FOUNDER APPROVAL. Publishes the waiting practice questions of the same exams.
-- Their answer keys have had no independent check; a wrong key teaches a learner the wrong fact.
BEGIN;
UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now()
FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion"
  AND q."status" = 'in_review' AND q."topicId" IN (SELECT t."id" FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id" WHERE x."examCode" ~ '^(tnpsc-|ca-|cs-|upsc-|tn-tet|tn-trb)');
UPDATE "Question" SET "status" = 'published', "reviewNote" = 'bulk-030'
WHERE "status" = 'in_review' AND "topicId" IN (SELECT t."id" FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id" WHERE x."examCode" ~ '^(tnpsc-|ca-|cs-|upsc-|tn-tet|tn-trb)');
COMMIT;

SELECT "status", count(*) FROM "Question" GROUP BY 1 ORDER BY 1;

-- To undo (remove the dashes):
-- UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."reviewNote" = 'bulk-030';
-- UPDATE "Question" SET "status" = 'in_review' WHERE "reviewNote" = 'bulk-030';
