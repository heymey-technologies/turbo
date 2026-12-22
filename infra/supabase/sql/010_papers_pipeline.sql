-- 010_papers_pipeline: the previous-paper pipeline of the Python papers service (services/papers). Run after 009.
-- Source registry, discovered files, the job queue, OCR text, answer keys, review facts for question drafts, PDFs
-- uploaded in Desk, and the log of calls to the service. Safe to run again.
--
-- These tables have no Prisma model: the papers service reads and writes them with DATABASE_URL (transaction pooler)
-- and the Nest API reads them through the staff routes. PaperQuestionDraft itself is a Prisma table (003); review
-- facts for each draft live here in PaperDraftMeta. The registry rows are seeded by 020_seed_paper_sources.sql and
-- the pg_cron schedules are in 013_jobs_cron.sql.

BEGIN;

CREATE TABLE IF NOT EXISTS "PaperSource" (
  "id" TEXT NOT NULL,                       -- short name, for example 'tnpsc'
  "body" TEXT NOT NULL,                     -- the exam body
  "seedUrls" TEXT[] NOT NULL,
  "hosts" TEXT[] NOT NULL,                  -- only these hosts are ever fetched for this source
  "adapter" TEXT NOT NULL DEFAULT 'generic',
  "config" JSONB NOT NULL DEFAULT '{}'::jsonb,   -- {"exam": code, "examRules": [[regex, code], ...]}
  "maxPages" INTEGER NOT NULL DEFAULT 60,
  "crawlEveryHours" INTEGER NOT NULL DEFAULT 24,
  "enabled" BOOLEAN NOT NULL DEFAULT true,
  "notes" TEXT NOT NULL DEFAULT '',
  "priority" INTEGER NOT NULL DEFAULT 5,       -- lower is crawled first; 1 for the priority exams
  "robotsStatus" JSONB NOT NULL DEFAULT '{}'::jsonb,  -- host -> allowed | no_robots_file | refused_403 | unreachable
  "lastCrawlAt" TIMESTAMPTZ,
  "nextCrawlAt" TIMESTAMPTZ,
  "lastStatus" TEXT,                        -- ok | partial | skipped_by_robots | failed
  "lastError" TEXT,
  "lastFound" INTEGER NOT NULL DEFAULT 0,
  "lastNew" INTEGER NOT NULL DEFAULT 0,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperSource_pkey" PRIMARY KEY ("id")
);

-- Every PDF link the crawler classified, whether or not it was downloaded yet.
CREATE TABLE IF NOT EXISTS "PaperCandidate" (
  "url" TEXT NOT NULL,
  "sourceId" TEXT NOT NULL REFERENCES "PaperSource"("id") ON DELETE CASCADE,
  "page" TEXT NOT NULL,
  "linkText" TEXT NOT NULL DEFAULT '',
  "title" TEXT NOT NULL DEFAULT '',
  "examCode" TEXT NOT NULL,
  "kind" TEXT NOT NULL,                     -- question_paper | answer_key | final_key
  "year" INTEGER,
  "language" TEXT,
  "confidence" REAL NOT NULL DEFAULT 0,
  "state" TEXT NOT NULL DEFAULT 'new',      -- new | queued | downloaded | skipped | failed
  "reason" TEXT,
  "fileId" UUID,
  "suggestedExam" TEXT,                     -- unplaced rows: the exam the service suggests from the post name
  "suggestedConfidence" REAL,
  "assignedBy" UUID,                        -- Ops member who confirmed the exam
  "assignedAt" TIMESTAMPTZ,
  "addedBy" UUID,                           -- Ops member who added the file by hand
  "firstSeenAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "lastSeenAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperCandidate_pkey" PRIMARY KEY ("url")
);
CREATE INDEX IF NOT EXISTS "PaperCandidate_state_idx" ON "PaperCandidate"("state", "sourceId");

-- One row per distinct PDF (by SHA-256). The same file found at two URLs is stored once.
CREATE TABLE IF NOT EXISTS "PaperFile" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "sha256" TEXT NOT NULL,
  "sourceId" TEXT NOT NULL REFERENCES "PaperSource"("id") ON DELETE CASCADE,
  "sourceUrl" TEXT NOT NULL,
  "alsoSeenAt" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "sourcePage" TEXT NOT NULL DEFAULT '',
  "title" TEXT NOT NULL,
  "examCode" TEXT NOT NULL,
  "year" INTEGER,
  "kind" TEXT NOT NULL,
  "language" TEXT,
  "paperKey" TEXT NOT NULL DEFAULT '',      -- normalised name used to pair a paper with its key
  "answerFileId" UUID,                      -- the suggested-answer file for this paper
  "languagePairId" UUID,                    -- the same paper in the other language (Tamil and English twins)
  "bytes" INTEGER NOT NULL,
  "pages" INTEGER,
  "hasTextLayer" BOOLEAN,
  "storageUrl" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'downloaded', -- downloaded | ocr | parsed | mapped | failed | needs_ocr_tool
  "parseConfidence" REAL,
  "questionCount" INTEGER NOT NULL DEFAULT 0,
  "expectedCount" INTEGER NOT NULL DEFAULT 0,
  "flags" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "retrievedAt" TIMESTAMPTZ NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperFile_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "PaperFile_sha256_key" ON "PaperFile"("sha256");
CREATE INDEX IF NOT EXISTS "PaperFile_exam_year_idx" ON "PaperFile"("examCode", "year", "kind");

-- The job queue: crawl -> download -> ocr -> parse -> map. Idempotent (dedupeKey), resumable and chunked.
CREATE TABLE IF NOT EXISTS "PaperJob" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "kind" TEXT NOT NULL,                     -- crawl | download | ocr | parse | map
  "sourceId" TEXT,
  "ref" TEXT NOT NULL,                      -- source id, candidate URL or file id
  "payload" JSONB NOT NULL DEFAULT '{}'::jsonb,
  "state" TEXT NOT NULL DEFAULT 'queued',   -- queued | running | done | failed | dead
  "priority" INTEGER NOT NULL DEFAULT 5,    -- lower runs first
  "attempts" INTEGER NOT NULL DEFAULT 0,
  "maxAttempts" INTEGER NOT NULL DEFAULT 4,
  "runAfter" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "lockedAt" TIMESTAMPTZ,
  "lockedBy" TEXT,
  "lastError" TEXT,
  "dedupeKey" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "finishedAt" TIMESTAMPTZ,
  CONSTRAINT "PaperJob_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "PaperJob_dedupeKey_key" ON "PaperJob"("dedupeKey");
CREATE INDEX IF NOT EXISTS "PaperJob_pick_idx" ON "PaperJob"("state", "runAfter", "priority");

-- Text of scanned pages (OCR) so a later chunk or a retry never reads the same page twice.
CREATE TABLE IF NOT EXISTS "PaperPageText" (
  "fileId" UUID NOT NULL REFERENCES "PaperFile"("id") ON DELETE CASCADE,
  "page" INTEGER NOT NULL,
  "lines" JSONB NOT NULL,
  "ocr" BOOLEAN NOT NULL DEFAULT true,
  "meanConf" REAL,
  CONSTRAINT "PaperPageText_pkey" PRIMARY KEY ("fileId", "page")
);

-- Answers read from an official key file; matched to papers by the map job.
CREATE TABLE IF NOT EXISTS "PaperKeyEntry" (
  "fileId" UUID NOT NULL REFERENCES "PaperFile"("id") ON DELETE CASCADE,
  "section" INTEGER NOT NULL DEFAULT 0,
  "number" INTEGER NOT NULL,
  "answer" TEXT NOT NULL,
  CONSTRAINT "PaperKeyEntry_pkey" PRIMARY KEY ("fileId", "section", "number")
);

-- Review facts for each draft question. One row per PaperQuestionDraft; the draft table is not changed.
CREATE TABLE IF NOT EXISTS "PaperDraftMeta" (
  "draftId" UUID NOT NULL REFERENCES "PaperQuestionDraft"("id") ON DELETE CASCADE,
  "fileId" UUID REFERENCES "PaperFile"("id") ON DELETE SET NULL,
  "section" INTEGER NOT NULL DEFAULT 0,
  "number" INTEGER NOT NULL DEFAULT 0,      -- the number printed in the paper (restarts in each section)
  "seq" INTEGER NOT NULL DEFAULT 0,         -- order in the paper; the draft's questionNo when a paper has sections
  "confidence" REAL NOT NULL,
  "needsReview" BOOLEAN NOT NULL DEFAULT true,
  "flags" TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  "ocr" BOOLEAN NOT NULL DEFAULT false,
  "altStem" TEXT NOT NULL DEFAULT '',
  "altOptions" JSONB NOT NULL DEFAULT '{}'::jsonb,
  "altScript" TEXT NOT NULL DEFAULT '',
  "stemHash" TEXT NOT NULL,
  "duplicateOfId" UUID,
  "duplicateScore" REAL,
  "topicId" UUID,
  "mapConfidence" REAL,
  "mapMethod" TEXT,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperDraftMeta_pkey" PRIMARY KEY ("draftId")
);
CREATE INDEX IF NOT EXISTS "PaperDraftMeta_stemHash_idx" ON "PaperDraftMeta"("stemHash");
CREATE INDEX IF NOT EXISTS "PaperDraftMeta_file_idx" ON "PaperDraftMeta"("fileId");
CREATE INDEX IF NOT EXISTS "PaperDraftMeta_review_idx" ON "PaperDraftMeta"("needsReview", "confidence");

-- What happened on each crawl: pages blocked by robots.txt, failed fetches, files too large, and so on.
CREATE TABLE IF NOT EXISTS "PaperCrawlEvent" (
  "id" BIGSERIAL NOT NULL,
  "sourceId" TEXT NOT NULL,
  "url" TEXT,
  "event" TEXT NOT NULL,                    -- robots_skip | fetch_failed | not_pdf | too_large | crawl_done | blocked_host
  "detail" TEXT,
  "at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperCrawlEvent_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PaperCrawlEvent_source_idx" ON "PaperCrawlEvent"("sourceId", "at" DESC);

CREATE INDEX IF NOT EXISTS "PaperCandidate_exam_idx" ON "PaperCandidate"("examCode", "sourceId");

-- PDFs uploaded in Desk (an official file Ops saved from a site that refuses crawlers). Held here until the download
-- job stores them on Cloudinary like any other file. Capped at 4 MB by the API (Vercel body limit).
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

-- Every call pg_cron makes to the papers service, so calls that time out on a cold start are re-sent (013).
CREATE TABLE IF NOT EXISTS "PaperSvcCall" (
  "id" BIGSERIAL NOT NULL,
  "path" TEXT NOT NULL,
  "requestId" BIGINT,
  "attempt" INTEGER NOT NULL DEFAULT 1,
  "state" TEXT NOT NULL DEFAULT 'sent',     -- sent | ok | retry | resent | gave_up
  "status" INTEGER,
  "nextAt" TIMESTAMPTZ,
  "at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "PaperSvcCall_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "PaperSvcCall_state_idx" ON "PaperSvcCall"("state", "at");

-- Views. Read by staff routes only (012 removes client access).
-- Per-exam coverage for Desk (Ops > Papers): found, downloaded, parsed, drafted, approved, live.
CREATE OR REPLACE VIEW "PaperCoverage" AS
WITH c AS (
  SELECT "examCode", count(*) AS found,
         count(*) FILTER (WHERE "kind" IN ('question_paper')) AS papers_found,
         count(*) FILTER (WHERE "kind" IN ('answer_key', 'final_key', 'suggested_answer')) AS keys_found
  FROM "PaperCandidate" GROUP BY 1
), f AS (
  SELECT "examCode", count(*) AS downloaded,
         count(*) FILTER (WHERE "status" IN ('parsed', 'mapped')) AS parsed
  FROM "PaperFile" GROUP BY 1
), d AS (
  SELECT "examCode", count(*) AS drafted,
         count(*) FILTER (WHERE "status" = 'approved') AS approved
  FROM "PaperQuestionDraft" GROUP BY 1
), q AS (
  SELECT "pyqExamCode" AS "examCode", count(*) AS live
  FROM "Question" WHERE "status" = 'published' AND "pyqExamCode" IS NOT NULL GROUP BY 1
), codes AS (
  SELECT "examCode" FROM c UNION SELECT "examCode" FROM f UNION SELECT "examCode" FROM d UNION SELECT "examCode" FROM q
)
SELECT codes."examCode",
       coalesce(c.found, 0)::int AS "found",
       coalesce(c.papers_found, 0)::int AS "papersFound",
       coalesce(c.keys_found, 0)::int AS "keysFound",
       coalesce(f.downloaded, 0)::int AS "downloaded",
       coalesce(f.parsed, 0)::int AS "parsed",
       coalesce(d.drafted, 0)::int AS "drafted",
       coalesce(d.approved, 0)::int AS "approved",
       coalesce(q.live, 0)::int AS "live"
FROM codes
LEFT JOIN c USING ("examCode") LEFT JOIN f USING ("examCode") LEFT JOIN d USING ("examCode") LEFT JOIN q USING ("examCode");

-- Which sources feed each exam, for the per-source "Run now" links on the coverage screen.
CREATE OR REPLACE VIEW "PaperCoverageSource" AS
SELECT c."examCode", c."sourceId", count(*)::int AS "candidates", max(c."lastSeenAt") AS "lastSeenAt"
FROM "PaperCandidate" c GROUP BY 1, 2;

COMMIT;

-- Verify: missing must be 0.
SELECT '010_papers_pipeline' AS file, 12 AS expected, 12 - count(to_regclass(format('public.%I', t))) AS missing
FROM unnest(ARRAY['PaperSource', 'PaperCandidate', 'PaperFile', 'PaperJob', 'PaperPageText', 'PaperKeyEntry',
  'PaperDraftMeta', 'PaperCrawlEvent', 'PaperUpload', 'PaperSvcCall', 'PaperCoverage', 'PaperCoverageSource']::text[]) AS t;
