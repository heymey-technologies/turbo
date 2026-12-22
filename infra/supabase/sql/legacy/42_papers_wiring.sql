-- 42_papers_wiring.sql (r23, papers 3): descriptive questions with suggested answers, Tamil and English twins, Ops
-- assignment of unplaced papers, papers added by hand (URL or upload), live links from drafts to questions, and the
-- per-source coverage Desk shows beside each exam. Idempotent: safe to run again.
-- Depends on 22_paper_question_drafts.sql, 36_papers_pipeline.sql and 41_papers_priority.sql.

-- 1. Descriptive drafts (CA and CS). A draft with kind 'descriptive' has no options; it carries its marks, sub-parts
--    and the official suggested answer with that file's address. questionId is set when an approved draft is
--    published to learners as a Question (one draft, one question).
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "kind" TEXT NOT NULL DEFAULT 'single_choice';
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "marks" DOUBLE PRECISION;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "parts" JSONB;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "suggestedAnswer" TEXT;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "suggestedAnswerSource" TEXT;
ALTER TABLE "PaperQuestionDraft" ADD COLUMN IF NOT EXISTS "questionId" UUID;
CREATE UNIQUE INDEX IF NOT EXISTS "PaperQuestionDraft_questionId_key" ON "PaperQuestionDraft"("questionId");

-- 2. Linked files: a paper and its suggested-answer file; an English paper and its Tamil twin.
ALTER TABLE "PaperFile" ADD COLUMN IF NOT EXISTS "answerFileId" UUID;
ALTER TABLE "PaperFile" ADD COLUMN IF NOT EXISTS "languagePairId" UUID;

-- 3. Unplaced rows (tnpsc-other, trb-tn-other): the service suggests an exam from the post name; Ops confirms.
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "suggestedExam" TEXT;
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "suggestedConfidence" REAL;
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "assignedBy" UUID;
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "assignedAt" TIMESTAMPTZ;
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "addedBy" UUID;
CREATE INDEX IF NOT EXISTS "PaperCandidate_exam_idx" ON "PaperCandidate"("examCode", "sourceId");

-- 4. PDFs uploaded in Desk (an official file Ops saved from a site that refuses crawlers). Held here until the
--    download job stores them on Cloudinary like any other file. Capped at 4 MB by the API (Vercel body limit).
CREATE TABLE IF NOT EXISTS "PaperUpload" (
  "sha256" TEXT NOT NULL,
  "data" BYTEA NOT NULL,
  "bytes" INTEGER NOT NULL,
  "sourceId" TEXT NOT NULL REFERENCES "PaperSource"("id") ON DELETE CASCADE,
  "officialUrl" TEXT NOT NULL,
  "uploadedBy" UUID,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperUpload_pkey" PRIMARY KEY ("sha256")
);
ALTER TABLE "PaperUpload" ENABLE ROW LEVEL SECURITY;

-- 5. ICAI BoS: no JSON API behind its lists (checked 2026-12-01); the course pages are the seeds.
UPDATE "PaperSource" SET
  "seedUrls" = ARRAY[
    'https://www.icai.org/post/question-papers',
    'https://boslive.icai.org/education_content.php?p=Suggested%20Answers',
    'https://boslive.icai.org/education_content.php?p=Question%20Papers%20New%20Scheme',
    'https://boslive.icai.org/education_content.php?p=Mock%20Test%20Papers',
    'https://boslive.icai.org/education_content_rtp.php?c=Foundation',
    'https://boslive.icai.org/education_content_rtp.php?c=Intermediate',
    'https://boslive.icai.org/education_content_rtp.php?c=Final']::text[],
  "notes" = 'BoS has no JSON API: course and term are query strings, read as HTML tables. Suggested answers are icai.org posts; PDFs on resource.cdn.icai.org.'
WHERE "id" = 'icai';

-- Views.
-- 6. Which sources feed each exam, for the per-source "Run now" links on the coverage screen.
CREATE OR REPLACE VIEW "PaperCoverageSource" AS
SELECT c."examCode", c."sourceId", count(*)::int AS "candidates", max(c."lastSeenAt") AS "lastSeenAt"
FROM "PaperCandidate" c GROUP BY 1, 2;
DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON "PaperCoverageSource" FROM PUBLIC, anon, authenticated;
  END IF;
END $$;
