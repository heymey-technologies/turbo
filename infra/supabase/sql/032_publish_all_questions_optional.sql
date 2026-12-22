-- 032: FOUNDER APPROVAL. Publishes the waiting practice questions of EVERY exam, so every Study Map check can open.
-- Their answer keys have had no independent check; a wrong key teaches a learner the wrong fact.
BEGIN;
UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now()
FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion"
  AND q."status" = 'in_review';
UPDATE "Question" SET "status" = 'published', "reviewNote" = 'bulk-032'
WHERE "status" = 'in_review';
COMMIT;

SELECT "status", count(*) FROM "Question" GROUP BY 1 ORDER BY 1;

-- To undo (remove the dashes):
-- UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."reviewNote" = 'bulk-032';
-- UPDATE "Question" SET "status" = 'in_review' WHERE "reviewNote" = 'bulk-032';
