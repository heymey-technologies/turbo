-- 36: previous-paper pipeline (r22). Source registry, discovered files, job queue, OCR text, answer keys and review
-- metadata for question drafts. Run after 22_paper_question_drafts.sql and 11_cron_jobs.sql. Safe to run again.
--
-- These tables belong to the Python papers service (services/papers), which connects with DATABASE_URL (transaction
-- pooler). The Nest API does not read them, so there is no Prisma model. PaperQuestionDraft itself is unchanged: review
-- facts (confidence, duplicate, topic) live in PaperDraftMeta, one row per draft.
--
-- BEFORE the cron section works (founder step, once per project, never committed to git):
--   select vault.create_secret('https://<the Render papers service host>', 'papers_service_url');
-- It reuses the Vault secret 'jobs_secret' from file 11. The same value must be set as JOBS_SECRET on Render.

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

-- Server-side only: no policies, so the Supabase anon and authenticated roles see nothing.
ALTER TABLE "PaperSource" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperCandidate" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperFile" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperJob" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperPageText" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperKeyEntry" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperDraftMeta" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "PaperCrawlEvent" ENABLE ROW LEVEL SECURITY;

-- BEGIN SEED (generated by `python -m app.cli seed-sql`; a test fails if it drifts from app/registry.py)
-- Staff may switch sources on or off and edit seeds, schedule and notes in the table; a re-run keeps those edits.
INSERT INTO "PaperSource" ("id", "body", "seedUrls", "hosts", "adapter", "config", "maxPages", "crawlEveryHours", "enabled", "notes") VALUES
  ('tnpsc', 'Tamil Nadu Public Service Commission', ARRAY['https://www.tnpsc.gov.in/English/previous-questions.html', 'https://www.tnpsc.gov.in/english/answerkeys.aspx']::text[], ARRAY['tnpsc.gov.in', 'www.tnpsc.gov.in']::text[], 'tnpsc', '{"adapter": "tnpsc", "exam": null, "examRules": []}'::jsonb, 200, 24, true, ''),
  ('ssc', 'Staff Selection Commission', ARRAY['https://ssc.gov.in/']::text[], ARRAY['ssc.gov.in', 'www.ssc.gov.in']::text[], 'ssc', '{"adapter": "ssc", "exam": null, "examRules": []}'::jsonb, 60, 24, true, ''),
  ('ibps', 'IBPS', ARRAY['https://www.ibps.in/']::text[], ARRAY['ibps.in', 'www.ibps.in']::text[], 'ibps', '{"adapter": "ibps", "exam": null, "examRules": []}'::jsonb, 60, 24, true, ''),
  ('ctet', 'CBSE', ARRAY['https://ctet.nic.in/previous-year-final-answer-key/', 'https://ctet.nic.in/archive/']::text[], ARRAY['cdnbbsr.s3waas.gov.in', 'ctet.nic.in', 'www.cdnbbsr.s3waas.gov.in', 'www.ctet.nic.in']::text[], 'ctet', '{"adapter": "ctet", "exam": "ctet", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('ugcnet', 'NTA', ARRAY['https://ugcnet.nta.ac.in/']::text[], ARRAY['ugcnet.nta.ac.in', 'www.ugcnet.nta.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "ugc-net", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('csirnet', 'NTA', ARRAY['https://csirnet.nta.ac.in/']::text[], ARRAY['csirnet.nta.ac.in', 'www.csirnet.nta.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "ugc-net", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('cuet', 'NTA', ARRAY['https://cuet.nta.nic.in/']::text[], ARRAY['cuet.nta.nic.in', 'www.cuet.nta.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": "cuet-ug", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('icai', 'ICAI', ARRAY['https://www.icai.org/post/question-papers', 'https://boslive.icai.org/education_content.php?p=Suggested%20Answers', 'https://boslive.icai.org/education_content.php?p=Question%20Papers%20New%20Scheme', 'https://boslive.icai.org/education_content.php?p=Mock%20Test%20Papers', 'https://boslive.icai.org/education_content_rtp.php?c=Foundation', 'https://boslive.icai.org/education_content_rtp.php?c=Intermediate', 'https://boslive.icai.org/education_content_rtp.php?c=Final']::text[], ARRAY['boslive.icai.org', 'icai.org', 'resource.cdn.icai.org', 'www.boslive.icai.org', 'www.icai.org', 'www.resource.cdn.icai.org']::text[], 'icai', '{"adapter": "icai", "exam": "ca", "examRules": []}'::jsonb, 150, 24, true, 'BoS has no JSON API: course and term are query strings (education_content_rtp.php?c=Final, then _list.php?c=..&content_year=..), read as HTML tables. Suggested answers are icai.org posts; PDFs on resource.cdn.icai.org.'),
  ('jee-main', 'NTA', ARRAY['https://jeemain.nta.nic.in/']::text[], ARRAY['jeemain.nta.nic.in', 'www.jeemain.nta.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": "jee", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('jee-advanced', 'IITs', ARRAY['https://jeeadv.ac.in/']::text[], ARRAY['jeeadv.ac.in', 'www.jeeadv.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "jee", "examRules": []}'::jsonb, 60, 24, true, 'Past papers page is published yearly.'),
  ('neet-ug', 'NTA', ARRAY['https://neet.nta.nic.in/']::text[], ARRAY['neet.nta.nic.in', 'www.neet.nta.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": "neet-ug", "examRules": []}'::jsonb, 60, 24, true, 'NTA hosts often refuse bots.'),
  ('clat', 'Consortium of NLUs', ARRAY['https://consortiumofnlus.ac.in/']::text[], ARRAY['consortiumofnlus.ac.in', 'www.consortiumofnlus.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "clat", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('gate', 'IISc and IITs', ARRAY['https://gate2026.iitg.ac.in/']::text[], ARRAY['gate2026.iitg.ac.in', 'www.gate2026.iitg.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "gate", "examRules": []}'::jsonb, 60, 24, true, 'Site moves each year; update the seed.'),
  ('cat', 'IIMs', ARRAY['https://iimcat.ac.in/']::text[], ARRAY['iimcat.ac.in', 'www.iimcat.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "cat", "examRules": []}'::jsonb, 60, 24, true, 'IIMs publish sample questions, rarely full papers.'),
  ('upsc', 'UPSC', ARRAY['https://upsc.gov.in/examinations/previous-question-papers', 'https://upsc.gov.in/examinations/answer-keys']::text[], ARRAY['upsc.gov.in', 'www.upsc.gov.in']::text[], 'upsc', '{"adapter": "upsc", "exam": null, "examRules": [["national defence academy|\\bnda\\b|naval academy", "nda"], ["combined defence|\\bcds\\b", "cds"], ["civil services|\\bcse\\b|prelim", "upsc-cse"]]}'::jsonb, 60, 24, true, 'Often refuses bots (403 on robots.txt); recorded as skipped, Ops adds papers by hand.'),
  ('afcat', 'Indian Air Force', ARRAY['https://afcat.cdac.in/']::text[], ARRAY['afcat.cdac.in', 'www.afcat.cdac.in']::text[], 'generic', '{"adapter": "generic", "exam": "cds", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('sbi', 'State Bank of India', ARRAY['https://bank.sbi/web/careers', 'https://sbi.co.in/web/careers']::text[], ARRAY['bank.sbi', 'sbi.co.in', 'www.bank.sbi', 'www.sbi.co.in']::text[], 'generic', '{"adapter": "generic", "exam": "sbi-po", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('rbi', 'Reserve Bank of India', ARRAY['https://opportunities.rbi.org.in/Scripts/Recruitments.aspx']::text[], ARRAY['opportunities.rbi.org.in', 'www.opportunities.rbi.org.in']::text[], 'generic', '{"adapter": "generic", "exam": "rbi-grade-b", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('rrb', 'Railway Recruitment Boards', ARRAY['https://www.rrbcdg.gov.in/', 'https://www.rrbchennai.gov.in/', 'https://indianrailways.gov.in/']::text[], ARRAY['indianrailways.gov.in', 'rrbcdg.gov.in', 'rrbchennai.gov.in', 'www.indianrailways.gov.in', 'www.rrbcdg.gov.in', 'www.rrbchennai.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": null, "examRules": [["ntpc|non[\\s-]*technical", "rrb-ntpc"], ["group[\\s-]*d|level[\\s-]*1", "rrb-group-d"], ["\\balp\\b|assistant loco|technician", "rrb-alp"]]}'::jsonb, 60, 24, true, ''),
  ('trb-tn', 'Teachers Recruitment Board, Tamil Nadu', ARRAY['https://www.trb.tn.gov.in/answer-keys.php?language=LG-1&status=Active', 'https://www.trb.tn.gov.in/tntet.php?language=LG-1&status=Active', 'https://www.trb.tn.gov.in/model-paper.php?language=LG-1&status=Active']::text[], ARRAY['trb.tn.gov.in', 'www.trb.tn.gov.in']::text[], 'trb-tn', '{"adapter": "trb-tn", "exam": "trb-tn-other", "examRules": []}'::jsonb, 60, 24, true, 'Answer-key table: exam carried across rows of one notification number; TN TET lives here too.'),
  ('madras-hc', 'Madras High Court', ARRAY['https://www.mhc.tn.gov.in/']::text[], ARRAY['mhc.tn.gov.in', 'www.mhc.tn.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "judicial-services", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('kpsc', 'Karnataka PSC', ARRAY['https://kpsc.kar.nic.in/']::text[], ARRAY['kpsc.kar.nic.in', 'www.kpsc.kar.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": "kpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('mpsc', 'Maharashtra PSC', ARRAY['https://mpsc.gov.in/']::text[], ARRAY['mpsc.gov.in', 'www.mpsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "mpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('keralapsc', 'Kerala PSC', ARRAY['https://www.keralapsc.gov.in/']::text[], ARRAY['keralapsc.gov.in', 'www.keralapsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "keralapsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('tspsc', 'Telangana PSC', ARRAY['https://www.tspsc.gov.in/']::text[], ARRAY['tspsc.gov.in', 'www.tspsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "tspsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('appsc', 'Andhra Pradesh PSC', ARRAY['https://psc.ap.gov.in/']::text[], ARRAY['psc.ap.gov.in', 'www.psc.ap.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "appsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('uppsc', 'Uttar Pradesh PSC', ARRAY['https://uppsc.up.nic.in/']::text[], ARRAY['uppsc.up.nic.in', 'www.uppsc.up.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": "uppsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('bpsc', 'Bihar PSC', ARRAY['https://www.bpsc.bih.nic.in/']::text[], ARRAY['bpsc.bih.nic.in', 'www.bpsc.bih.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": "bpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('rpsc', 'Rajasthan PSC', ARRAY['https://rpsc.rajasthan.gov.in/']::text[], ARRAY['rpsc.rajasthan.gov.in', 'www.rpsc.rajasthan.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "rpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('gpsc', 'Gujarat PSC', ARRAY['https://gpsc.gujarat.gov.in/']::text[], ARRAY['gpsc.gujarat.gov.in', 'www.gpsc.gujarat.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "gpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('mppsc', 'Madhya Pradesh PSC', ARRAY['https://mppsc.mp.gov.in/']::text[], ARRAY['mppsc.mp.gov.in', 'www.mppsc.mp.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "mppsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('wbpsc', 'West Bengal PSC', ARRAY['https://wbpsc.gov.in/']::text[], ARRAY['wbpsc.gov.in', 'www.wbpsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "wbpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('hpsc', 'Haryana PSC', ARRAY['https://hpsc.gov.in/']::text[], ARRAY['hpsc.gov.in', 'www.hpsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "hpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('ppsc', 'Punjab PSC', ARRAY['https://ppsc.gov.in/']::text[], ARRAY['ppsc.gov.in', 'www.ppsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "ppsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('opsc', 'Odisha PSC', ARRAY['https://www.opsc.gov.in/']::text[], ARRAY['opsc.gov.in', 'www.opsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "opsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('jpsc', 'Jharkhand PSC', ARRAY['https://www.jpsc.gov.in/']::text[], ARRAY['jpsc.gov.in', 'www.jpsc.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": "jpsc", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('icsi', 'ICSI', ARRAY['https://www.icsi.edu/examination/previous-sessions-qps']::text[], ARRAY['icsi.edu', 'icsis3-console.icsi.edu:9002', 'www.icsi.edu', 'www.icsis3-console.icsi.edu:9002']::text[], 'icsi', '{"adapter": "icsi", "exam": "cs", "examRules": []}'::jsonb, 60, 24, true, 'Single-page app; papers come from the site''s own JSON (/api/question-papers/). PDFs on icsis3-console.icsi.edu:9002.'),
  ('icmai', 'ICMAI', ARRAY['https://icmai.in/']::text[], ARRAY['icmai.in', 'www.icmai.in']::text[], 'generic', '{"adapter": "generic", "exam": "cma", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('natboard', 'NBEMS', ARRAY['https://natboard.edu.in/']::text[], ARRAY['natboard.edu.in', 'www.natboard.edu.in']::text[], 'generic', '{"adapter": "generic", "exam": "neet-pg", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('aiims', 'AIIMS', ARRAY['https://aiimsexams.ac.in/']::text[], ARRAY['aiimsexams.ac.in', 'www.aiimsexams.ac.in']::text[], 'generic', '{"adapter": "generic", "exam": "neet-pg", "examRules": []}'::jsonb, 60, 24, true, ''),
  ('cbse-academic', 'CBSE', ARRAY['https://cbseacademic.nic.in/']::text[], ARRAY['cbse.gov.in', 'cbseacademic.nic.in', 'www.cbse.gov.in', 'www.cbseacademic.nic.in']::text[], 'generic', '{"adapter": "generic", "exam": null, "examRules": [["physics|chemistry|biology|mathematics|maths|computer science|botany|zoology", "school-12-science"], ["accountancy|business studies|economics|commerce", "school-12-commerce"], ["history|political science|geography|sociology|psychology", "school-12-arts"], ["\\bclass[\\s-]*(x|10)\\b|\\b(x|10)(th)?\\s*(std|standard|class)\\b|sslc|secondary", "school-board-10"], ["\\bclass[\\s-]*(viii|8|vii|7|vi|6)\\b", "school-middle"]]}'::jsonb, 60, 24, true, 'Previous-year papers and marking schemes.'),
  ('dge-tn', 'Directorate of Government Examinations, Tamil Nadu', ARRAY['https://dge.tn.gov.in/']::text[], ARRAY['dge.tn.gov.in', 'www.dge.tn.gov.in']::text[], 'generic', '{"adapter": "generic", "exam": null, "examRules": [["physics|chemistry|biology|mathematics|maths|computer science|botany|zoology", "school-12-science"], ["accountancy|business studies|economics|commerce", "school-12-commerce"], ["history|political science|geography|sociology|psychology", "school-12-arts"], ["\\bclass[\\s-]*(x|10)\\b|\\b(x|10)(th)?\\s*(std|standard|class)\\b|sslc|secondary", "school-board-10"], ["\\bclass[\\s-]*(viii|8|vii|7|vi|6)\\b", "school-middle"]]}'::jsonb, 60, 24, true, ''),
  ('ets', 'ETS', ARRAY['https://www.ets.org/']::text[], ARRAY['ets.org', 'www.ets.org']::text[], 'generic', '{"adapter": "generic", "exam": "ielts", "examRules": []}'::jsonb, 60, 24, false, 'GRE and TOEFL official samples; off until terms reviewed.'),
  ('ielts', 'IELTS owners', ARRAY['https://ielts.org/']::text[], ARRAY['ielts.org', 'www.ielts.org']::text[], 'generic', '{"adapter": "generic", "exam": "ielts", "examRules": []}'::jsonb, 60, 24, false, 'Off until terms reviewed.'),
  ('gmac', 'GMAC', ARRAY['https://www.mba.com/']::text[], ARRAY['mba.com', 'www.mba.com']::text[], 'generic', '{"adapter": "generic", "exam": "ielts", "examRules": []}'::jsonb, 60, 24, false, 'Off until terms reviewed.'),
  ('acca', 'ACCA', ARRAY['https://www.accaglobal.com/']::text[], ARRAY['accaglobal.com', 'www.accaglobal.com']::text[], 'generic', '{"adapter": "generic", "exam": "acca", "examRules": []}'::jsonb, 60, 24, false, 'Off until terms reviewed.')
ON CONFLICT ("id") DO UPDATE SET "body" = EXCLUDED."body", "hosts" = EXCLUDED."hosts", "adapter" = EXCLUDED."adapter", "config" = EXCLUDED."config";
-- END SEED

-- Schedules. The prefix 'papersvc-' keeps these out of file 11's cleanup of 'heymey-%' jobs.
CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS pg_net;

CREATE OR REPLACE FUNCTION public.papersvc_call(path text) RETURNS bigint
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, extensions
AS $$
DECLARE
  secret text;
  base   text;
BEGIN
  SELECT decrypted_secret INTO secret FROM vault.decrypted_secrets WHERE name = 'jobs_secret';
  SELECT decrypted_secret INTO base FROM vault.decrypted_secrets WHERE name = 'papers_service_url';
  IF secret IS NULL OR base IS NULL THEN
    RAISE WARNING 'papersvc_call: Vault secret jobs_secret or papers_service_url is missing; % not called', path;
    RETURN NULL;
  END IF;
  RETURN net.http_post(
    url := rtrim(base, '/') || path,
    headers := jsonb_build_object('content-type', 'application/json', 'x-heymey-jobs-secret', secret),
    body := '{}'::jsonb,
    timeout_milliseconds := 55000
  );
END $$;

REVOKE ALL ON FUNCTION public.papersvc_call(text) FROM PUBLIC, anon, authenticated;

SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname LIKE 'papersvc-%';

-- Plan the crawls: sources that are due get a crawl job. Cheap (reads the registry only). 01:10 IST and every 6 hours.
SELECT cron.schedule('papersvc-enqueue-crawls', '40 19,1,7,13 * * *', $$SELECT public.papersvc_call('/internal/jobs/enqueue-crawls')$$);

-- Work the queue: one bounded chunk per call (the service stops itself after PAPERS_TICK_SECONDS). Every 10 minutes
-- from 20:00 to 03:00 IST (14:30-21:30 UTC) only, so the free Render instance sleeps in the day and OCR never competes
-- with learners. Move this window if the service moves to a paid plan.
SELECT cron.schedule('papersvc-tick', '*/10 14-21 * * *', $$SELECT public.papersvc_call('/internal/jobs/tick')$$);

-- Check: SELECT jobname, schedule, active FROM cron.job WHERE jobname LIKE 'papersvc-%';
-- Queue: SELECT kind, state, count(*) FROM "PaperJob" GROUP BY 1, 2 ORDER BY 1, 2;
