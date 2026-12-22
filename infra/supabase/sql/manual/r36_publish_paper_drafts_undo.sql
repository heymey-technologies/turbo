-- r36_publish_paper_drafts_undo.sql: puts back exactly what r36_publish_paper_drafts.sql did. Safe to run again.
-- Questions go to 'retired' (kept for history; learners' past answers stay readable) and drafts go back to 'pending'.
BEGIN;

UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL
FROM "R36Snapshot" s WHERE v."questionId" = s."questionId";
UPDATE "Question" q SET "status" = 'retired', "reviewNote" = 'r36-undone'
FROM "R36Snapshot" s WHERE q."id" = s."questionId";
UPDATE "PaperQuestionDraft" d SET "status" = 'pending', "questionId" = NULL, "reviewedAt" = NULL, "reviewNote" = NULL, "updatedAt" = now()
FROM "R36Snapshot" s WHERE d."id" = s."draftId";
UPDATE "PaperDraftMeta" m SET "autoPublishedAt" = NULL, "reviewState" = 'manual', "updatedAt" = now()
FROM "R36Snapshot" s WHERE m."draftId" = s."draftId";
UPDATE "AutomationLog" SET "undoneAt" = now() WHERE "kind" = 'question_published' AND "payload" ->> 'batch' = 'r36' AND "undoneAt" IS NULL;
DELETE FROM "R36Snapshot";

-- Hidden PDFs published by block 3 of the main file (only if you ran it).
DO $$ BEGIN
  IF to_regclass('"R36PdfSnapshot"') IS NOT NULL THEN
    UPDATE "PastPaper" SET "status" = 'hidden', "updatedAt" = now() WHERE "id" IN (SELECT "id" FROM "R36PdfSnapshot");
    DELETE FROM "R36PdfSnapshot";
  END IF;
END $$;

COMMIT;
