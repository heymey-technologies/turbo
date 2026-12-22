-- 070: originals of pending paper drafts repaired by the model clean-up (services/papers/app/rewrite.py).
-- Safe to run more than once. One row per draft makes the job idempotent and lets staff undo it:
--   python -m app.cli cleanup-undo [--draft ID] [--exam CODE]
-- status: applied | unchanged | rejected_output | flagged_legacy_font | skipped_personal | undone
-- Only question text is stored; no personal data. correctOptionId is never read or written by the job.
CREATE TABLE IF NOT EXISTS "PaperDraftCleanup" (
  "draftId" UUID PRIMARY KEY REFERENCES "PaperQuestionDraft"("id") ON DELETE CASCADE,
  "status" TEXT NOT NULL,
  "model" TEXT NOT NULL DEFAULT '',
  "note" TEXT NOT NULL DEFAULT '',
  "originalStem" TEXT NOT NULL,
  "originalOptions" JSONB NOT NULL,
  "newStem" TEXT NOT NULL,
  "newOptions" JSONB NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "PaperDraftCleanup_status_idx" ON "PaperDraftCleanup" ("status");
ALTER TABLE "PaperDraftCleanup" ENABLE ROW LEVEL SECURITY;
