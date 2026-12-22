-- 022_papers_auto.sql (r24, papers automation): the daily GitHub Actions run, its run log, and the auto-check that
-- sorts drafts into a one-click batch and a manual queue. Idempotent: safe to run again.
-- Depends on 003_tracks_content.sql (PaperQuestionDraft), 008_engagement.sql (DeskNotification) and 010_papers_pipeline.sql.
--
-- Nothing here publishes anything. "auto_checked" is a review hint on PaperDraftMeta: the draft itself stays
-- status 'pending' in PaperQuestionDraft until a person approves it in Desk (one click for the whole batch, or one by one).

-- 1. Review state per draft, set by the map job.
--    manual       a person must read it (the default, and the state of every draft the checks did not pass)
--    auto_checked every automatic check passed (official key answer, 4 or 5 options, no OCR damage, figure present
--                 when the stem mentions one, no duplicate, confidence at or above the bar)
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "reviewState" TEXT NOT NULL DEFAULT 'manual';
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "autoCheckReasons" TEXT[] NOT NULL DEFAULT ARRAY[]::text[];
DO $$ BEGIN
  ALTER TABLE "PaperDraftMeta" ADD CONSTRAINT "PaperDraftMeta_reviewState_check" CHECK ("reviewState" IN ('manual', 'auto_checked'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE INDEX IF NOT EXISTS "PaperDraftMeta_reviewState_idx" ON "PaperDraftMeta"("reviewState");

-- 2. One row per pipeline run (the daily workflow, Desk's "Fetch new papers", a manual CLI run).
CREATE TABLE IF NOT EXISTS "PaperRun" (
  "id" BIGSERIAL NOT NULL,
  "trigger" TEXT NOT NULL,                       -- schedule | workflow_dispatch | desk | cli
  "examFilter" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "sources" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "status" TEXT NOT NULL DEFAULT 'running',      -- running | ok | partial | failed
  "startedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "finishedAt" TIMESTAMPTZ,
  "summary" JSONB NOT NULL DEFAULT '{}'::jsonb,
  "error" TEXT,
  CONSTRAINT "PaperRun_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PaperRun_startedAt_idx" ON "PaperRun"("startedAt" DESC);
ALTER TABLE "PaperRun" ENABLE ROW LEVEL SECURITY;

-- 3. Sources re-pointed after the live check of 2026-12-02 (020 keeps staff-edited seeds on a re-run, so existing
--    databases get the new seed pages here). Hosts and adapters are refreshed by 020 itself.
UPDATE "PaperSource" SET "seedUrls" = ARRAY['https://www.keralapsc.gov.in/index.php/answerkey_omrexams', 'https://www.keralapsc.gov.in/previous-question-papers']::text[], "updatedAt" = now() WHERE "id" = 'keralapsc';
UPDATE "PaperSource" SET "seedUrls" = ARRAY['https://www.tgpsc.gov.in/']::text[], "updatedAt" = now() WHERE "id" = 'tspsc';
UPDATE "PaperSource" SET "seedUrls" = ARRAY['https://uppsc.up.nic.in/OuterPages/PreQuesPapers.aspx?ID=PrevQues']::text[], "updatedAt" = now() WHERE "id" = 'uppsc';
UPDATE "PaperSource" SET "seedUrls" = ARRAY['https://bpsc.bihar.gov.in/question-booklets/']::text[], "updatedAt" = now() WHERE "id" = 'bpsc';
UPDATE "PaperSource" SET "seedUrls" = ARRAY['https://rpsc.rajasthan.gov.in/viewcommon?Slice=QP', 'https://rpsc.rajasthan.gov.in/viewcommon?Slice=AK']::text[], "updatedAt" = now() WHERE "id" = 'rpsc';
UPDATE "PaperSource" SET "seedUrls" = ARRAY['https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=1', 'https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=2', 'https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=3', 'https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=4', 'https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=5', 'https://icmai.in/ClntStudents/ClntQuestionPaperList?menuId=6']::text[], "updatedAt" = now() WHERE "id" = 'icmai';

-- 4. Files read from an Internet Archive copy of an official address (bodies that refuse crawlers, such as UPSC).
--    "url" / "sourceUrl" stay the OFFICIAL address; these columns record the copy the bytes were read from.
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "fetchUrl" TEXT;
ALTER TABLE "PaperCandidate" ADD COLUMN IF NOT EXISTS "fetchSha1" TEXT;  -- the archive's SHA-1 (base32); a download must match
ALTER TABLE "PaperFile" ADD COLUMN IF NOT EXISTS "fetchedFrom" TEXT;

-- 5. Automatic publishing (D-2026-12-02-02, behind settings that default to OFF until the founder switches them on:
--    papers.auto_publish and exam_alerts.auto_publish). An auto-checked draft with an official key answer may be
--    published without a click; learners see "Auto-checked from the official paper" until staff verify it. Two learner
--    reports take it down again automatically.
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "autoPublishedAt" TIMESTAMPTZ;
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "verifiedAt" TIMESTAMPTZ;
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "verifiedBy" UUID;
ALTER TABLE "PaperDraftMeta" ADD COLUMN IF NOT EXISTS "takenDownAt" TIMESTAMPTZ;
CREATE INDEX IF NOT EXISTS "PaperDraftMeta_auto_idx" ON "PaperDraftMeta"("autoPublishedAt") WHERE "autoPublishedAt" IS NOT NULL;

-- 6. Everything the automation did, for Desk's Automation log and its bulk undo. One row per action.
CREATE TABLE IF NOT EXISTS "AutomationLog" (
  "id" BIGSERIAL NOT NULL,
  "kind" TEXT NOT NULL,          -- question_published | question_taken_down | alert_published | topic_tagged | paper_published
  "ref" TEXT NOT NULL,           -- the draft id, exam change id, ...
  "examCode" TEXT,
  "summary" TEXT NOT NULL,
  "payload" JSONB NOT NULL DEFAULT '{}'::jsonb,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "undoneAt" TIMESTAMPTZ,
  "undoneBy" UUID,
  CONSTRAINT "AutomationLog_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "AutomationLog_kind_createdAt_idx" ON "AutomationLog"("kind", "createdAt" DESC);
CREATE INDEX IF NOT EXISTS "AutomationLog_ref_idx" ON "AutomationLog"("ref");
ALTER TABLE "AutomationLog" ENABLE ROW LEVEL SECURITY;
