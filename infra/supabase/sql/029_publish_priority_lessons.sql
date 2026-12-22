-- 029: FOUNDER APPROVAL. Publishes the waiting lessons of TNPSC, CA, CS, UPSC, TET and TRB so the Study Map opens them.
-- Nobody has fact-checked these lessons line by line. Running this is your decision to publish them.
-- reviewedBy stays empty and reviewNote records the bulk publish, so they can be found and undone.
UPDATE "Lesson" SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-029'
WHERE "status" = 'in_review' AND "topicId" IN (SELECT t."id" FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id" WHERE x."examCode" ~ '^(tnpsc-|ca-|cs-|upsc-|tn-tet|tn-trb)');

SELECT "status", count(*) FROM "Lesson" GROUP BY 1 ORDER BY 1;

-- To undo (remove the dashes):
-- UPDATE "Lesson" SET "status" = 'in_review', "publishedAt" = NULL WHERE "reviewNote" = 'bulk-029';
