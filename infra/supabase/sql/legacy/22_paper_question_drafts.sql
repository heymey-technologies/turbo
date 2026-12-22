-- r21 bolt D: questions read from official papers, waiting for Desk review. Safe to run again.
CREATE TABLE IF NOT EXISTS "PaperQuestionDraft" (
  "id" UUID NOT NULL,
  "examCode" TEXT NOT NULL,
  "year" INTEGER,
  "questionNo" INTEGER NOT NULL,
  "stem" TEXT NOT NULL,
  "options" JSONB NOT NULL,
  "correctOptionId" TEXT,
  "answerKeySource" TEXT,
  "sourceUrl" TEXT NOT NULL,
  "sourceTitle" TEXT NOT NULL,
  "retrievedAt" TIMESTAMP(3) NOT NULL,
  "imageUrls" TEXT[],
  "status" TEXT NOT NULL DEFAULT 'pending',
  "reviewedBy" UUID,
  "reviewedAt" TIMESTAMP(3),
  "reviewNote" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "PaperQuestionDraft_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "PaperQuestionDraft_sourceUrl_questionNo_key" ON "PaperQuestionDraft"("sourceUrl", "questionNo");
CREATE INDEX IF NOT EXISTS "PaperQuestionDraft_status_examCode_year_idx" ON "PaperQuestionDraft"("status", "examCode", "year");
