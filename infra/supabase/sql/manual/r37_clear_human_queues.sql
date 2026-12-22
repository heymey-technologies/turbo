-- r37_clear_human_queues.sql: FOUNDER ACTION, run after r36 (staging first, then production). Backup first.
-- Clears what still waits for a human click, using the founder's decision that the team has already checked the content.
--   1. Shows, in one table, everything still waiting and why (read only).
--   2. Queues the papers service to place topics on paper drafts that have none (the only reason r36 holds most drafts). The service
--      does the mapping (never guessed here); then run r36 again to publish what became placeable. Needs services/papers awake.
--   3. Publishes the hidden official PDFs (question papers and answer keys). Ids kept in "R36PdfSnapshot"; r36_..._undo.sql hides them again.
-- Not done here on purpose: Exam Alerts (publishing sends notifications and needs a staff author: use Desk > Exam Alerts > Approve all),
-- and anything with no official answer or an open learner report.

-- 1. WHAT IS STILL WAITING (read only)
SELECT 'paper drafts pending, no topic' AS waiting, count(*) AS n FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE d."status" = 'pending' AND m."topicId" IS NULL
UNION ALL SELECT 'paper drafts pending, no official answer', count(*) FROM "PaperQuestionDraft" WHERE "status" = 'pending' AND ("correctOptionId" IS NULL OR "answerKeySource" IS NULL) AND "kind" <> 'descriptive'
UNION ALL SELECT 'paper drafts pending, other', count(*) FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE d."status" = 'pending' AND m."topicId" IS NOT NULL
UNION ALL SELECT 'descriptive papers (read-only PDFs, no phone mock)', count(*) FROM "PaperQuestionDraft" WHERE "status" = 'pending' AND "kind" = 'descriptive'
UNION ALL SELECT 'hidden official PDFs', count(*) FROM "PastPaper" WHERE "status" = 'hidden'
UNION ALL SELECT 'exam alert drafts waiting', count(*) FROM "ExamAlertDraft" WHERE "status" = 'waiting'
UNION ALL SELECT 'exam watch changes pending', count(*) FROM "ExamWatchChange" WHERE "status" = 'pending'
UNION ALL SELECT 'lessons draft/in_review', count(*) FROM "Lesson" WHERE "status" IN ('draft', 'in_review')
UNION ALL SELECT 'questions draft/in_review', count(*) FROM "Question" WHERE "status" IN ('draft', 'in_review')
UNION ALL SELECT 'questions with open learner report', count(DISTINCT "questionId") FROM "QuestionReport" WHERE "status" IN ('received', 'triaged')
UNION ALL SELECT 'mocks draft', count(*) FROM "Mock" WHERE "status" = 'draft'
ORDER BY 1;

BEGIN;

-- 2. Ask the papers service to (re)map topics for every paper file that still has drafts without a topic.
INSERT INTO "PaperJob" ("kind", "sourceId", "ref", "payload", "priority", "dedupeKey")
SELECT 'map', f."sourceId", f."id"::text, '{}'::jsonb, 6, 'map:' || f."id"::text || ':r37'
FROM "PaperFile" f
WHERE EXISTS (SELECT 1 FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId"
              WHERE m."fileId" = f."id" AND d."status" = 'pending' AND m."topicId" IS NULL)
ON CONFLICT ("dedupeKey") DO NOTHING;

-- 3. Hidden official PDFs go live (catalogue exams only; school-12-* wait until they are in the catalogue).
CREATE TABLE IF NOT EXISTS "R36PdfSnapshot" ("id" UUID PRIMARY KEY, "batchAt" TIMESTAMPTZ NOT NULL DEFAULT now());
INSERT INTO "R36PdfSnapshot" ("id")
SELECT p."id" FROM "PastPaper" p WHERE p."status" = 'hidden' AND p."examCode" IN (SELECT "code" FROM "Exam" WHERE "status" = 'published')
ON CONFLICT DO NOTHING;
UPDATE "PastPaper" SET "status" = 'published', "reviewedAt" = now(), "updatedAt" = now() WHERE "id" IN (SELECT "id" FROM "R36PdfSnapshot");

COMMIT;

SELECT 'map jobs queued' AS what, count(*) AS n FROM "PaperJob" WHERE "dedupeKey" LIKE '%:r37'
UNION ALL SELECT 'official PDFs published by this file', count(*) FROM "R36PdfSnapshot";
