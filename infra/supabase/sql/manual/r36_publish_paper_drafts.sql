-- r36_publish_paper_drafts.sql: FOUNDER ACTION. Run in the Supabase SQL editor, staging first, then production. Take a backup first.
--
-- WHY: r34 showed pyq_live = 0 for every exam while ~16,300 official-paper drafts sit in PaperQuestionDraft as 'pending',
-- none marked auto_checked. r35 cannot help because it publishes Question rows, and a draft only becomes a Question when it is approved.
-- This file does what Desk "Approve all auto-checked" does (domain: paper-questions.ts decide + publishAsQuestion), for every draft
-- that passes the SAME rules as services/papers/app/autocheck.py, as one transaction. Nothing without an official-key answer goes live.
--
-- A draft is published only when ALL of these hold:
--   pending, not descriptive; answer present, from an official key (answerKeySource set) and one of the options; 4-5 options, none empty;
--   no replacement characters in text; if the stem mentions a figure/diagram/graph a picture is attached; no duplicate of an earlier
--   question; parse confidence >= 0.85; none of the parser's warning flags; the paper file's key match not ambiguous; not taken down;
--   and a topic is set (PaperDraftMeta.topicId, live topic). No topic = counted in the result as "needs a topic", never guessed.
-- Learners see "Auto-checked from the official paper" until staff verify (PaperDraftMeta.autoPublishedAt set, verifiedAt empty).
-- Each publish is written to AutomationLog (kind question_published) so Desk > Automation log can undo in bulk. Two learner reports
-- take a question down again by themselves.
--
-- Safe to run again: drafts already approved are skipped. Undo: r36_publish_paper_drafts_undo.sql (same folder).
-- Marker on every Question this file creates: reviewNote = 'r36-official-pyq'.

-- 1. PREVIEW (read only): what will be published and why the rest is held, per exam.
WITH c AS (
  SELECT d."id", d."examCode", d."year", d."status", d."kind", d."correctOptionId", d."answerKeySource", d."stem", d."options", d."imageUrls",
         m."topicId", m."confidence", m."flags", m."duplicateOfId", m."takenDownAt", m."fileId",
         (SELECT array_agg(o.value ->> 'id') FROM jsonb_array_elements(d."options") o) AS ids,
         jsonb_array_length(d."options") AS n_opt,
         (SELECT count(*) FROM jsonb_array_elements(d."options") o WHERE btrim(coalesce(o.value ->> 'text', '')) = '') AS empty_opts
  FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
  WHERE d."status" = 'pending'
),
r AS (
  SELECT c.*,
    (c."kind" <> 'descriptive') AS ok_kind,
    (c."correctOptionId" IS NOT NULL AND c."answerKeySource" IS NOT NULL AND c."correctOptionId" = ANY (c.ids)) AS ok_answer,
    (c.n_opt BETWEEN 4 AND 5 AND c.empty_opts = 0) AS ok_options,
    (c."stem" NOT LIKE '%' || chr(65533) || '%' AND c."options"::text NOT LIKE '%' || chr(65533) || '%') AS ok_text,
    (NOT (c."stem" ~* '(\mfigure\M|\mfig\.|\mdiagram\M|\mgraph\M|\mchart\M|\mpicture\M|\mimage\M|\mvenn\M|shown (below|above|in the)|படம்|வரைபடம்)')
       OR coalesce(cardinality(c."imageUrls"), 0) > 0) AS ok_figure,
    (c."duplicateOfId" IS NULL) AS ok_dup,
    (coalesce(c."confidence", 0) >= 0.85) AS ok_conf,
    (NOT (coalesce(c."flags", ARRAY[]::text[]) && ARRAY['few_options','short_stem','empty_option','garbled','number_gap','figure_guess','low_confidence','descriptive','ocr_low'])) AS ok_flags,
    (c."takenDownAt" IS NULL) AS ok_notdown,
    (NOT EXISTS (SELECT 1 FROM "PaperFile" f WHERE f."id" = c."fileId" AND f."flags" && ARRAY['ambiguous_key','no_key','low_confidence'])) AS ok_file,
    (c."topicId" IS NOT NULL AND EXISTS (SELECT 1 FROM "Topic" t WHERE t."id" = c."topicId" AND t."retiredAt" IS NULL)) AS ok_topic
  FROM c
)
SELECT "examCode",
       count(*) AS pending,
       count(*) FILTER (WHERE ok_kind AND ok_answer AND ok_options AND ok_text AND ok_figure AND ok_dup AND ok_conf AND ok_flags AND ok_notdown AND ok_file AND ok_topic) AS will_publish,
       count(*) FILTER (WHERE ok_kind AND ok_answer AND ok_options AND ok_text AND ok_figure AND ok_dup AND ok_conf AND ok_flags AND ok_notdown AND ok_file AND NOT ok_topic) AS needs_a_topic,
       count(*) FILTER (WHERE NOT ok_answer) AS held_no_official_answer,
       count(*) FILTER (WHERE NOT ok_options OR NOT ok_text) AS held_bad_options_or_text,
       count(*) FILTER (WHERE NOT ok_figure) AS held_figure_missing,
       count(*) FILTER (WHERE NOT ok_dup) AS held_duplicate,
       count(*) FILTER (WHERE NOT ok_conf OR NOT ok_flags OR NOT ok_file) AS held_low_confidence_or_flags,
       count(*) FILTER (WHERE NOT ok_kind) AS held_descriptive
FROM r GROUP BY 1 ORDER BY 1;

-- Which official sites the three school-12 drafts came from (they have no catalogue exam, so they cannot be shown until you add one):
SELECT d."examCode", split_part(split_part(d."sourceUrl", '://', 2), '/', 1) AS host, count(*) AS drafts
FROM "PaperQuestionDraft" d WHERE d."examCode" LIKE 'school-12-%' GROUP BY 1, 2 ORDER BY 1, 3 DESC;

-- 2. PUBLISH. One transaction: any error rolls back everything.
BEGIN;
SET LOCAL statement_timeout = '600s';

CREATE TABLE IF NOT EXISTS "R36Snapshot" (
  "draftId" UUID PRIMARY KEY, "questionId" UUID NOT NULL, "sourceId" UUID NOT NULL, "batchAt" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TEMP TABLE r36_ok ON COMMIT DROP AS
SELECT d."id" AS "draftId", gen_random_uuid() AS "questionId", gen_random_uuid() AS "sourceId", gen_random_uuid() AS "versionId",
       m."topicId", d."examCode", d."year", d."questionNo", d."kind", d."stem", d."options", d."correctOptionId", d."answerKeySource",
       d."sourceUrl", d."sourceTitle", d."retrievedAt"
FROM "PaperQuestionDraft" d
JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
JOIN "Topic" t ON t."id" = m."topicId" AND t."retiredAt" IS NULL
WHERE d."status" = 'pending' AND d."questionId" IS NULL AND d."kind" <> 'descriptive'
  AND d."correctOptionId" IS NOT NULL AND d."answerKeySource" IS NOT NULL
  AND d."correctOptionId" IN (SELECT o.value ->> 'id' FROM jsonb_array_elements(d."options") o)
  AND jsonb_array_length(d."options") BETWEEN 4 AND 5
  AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(d."options") o WHERE btrim(coalesce(o.value ->> 'text', '')) = '')
  AND d."stem" NOT LIKE '%' || chr(65533) || '%' AND d."options"::text NOT LIKE '%' || chr(65533) || '%'
  AND (NOT (d."stem" ~* '(\mfigure\M|\mfig\.|\mdiagram\M|\mgraph\M|\mchart\M|\mpicture\M|\mimage\M|\mvenn\M|shown (below|above|in the)|படம்|வரைபடம்)')
       OR coalesce(cardinality(d."imageUrls"), 0) > 0)
  AND m."duplicateOfId" IS NULL AND coalesce(m."confidence", 0) >= 0.85
  AND NOT (coalesce(m."flags", ARRAY[]::text[]) && ARRAY['few_options','short_stem','empty_option','garbled','number_gap','figure_guess','low_confidence','descriptive','ocr_low'])
  AND m."takenDownAt" IS NULL
  AND NOT EXISTS (SELECT 1 FROM "PaperFile" f WHERE f."id" = m."fileId" AND f."flags" && ARRAY['ambiguous_key','no_key','low_confidence'])
  AND d."year" IS NOT NULL;

INSERT INTO "Source" ("id", "citation", "url", "kind", "answerKeySource", "retrievedAt")
SELECT "sourceId", "sourceTitle", "sourceUrl", 'pyq', "answerKeySource", "retrievedAt" FROM r36_ok;

INSERT INTO "Question" ("id", "topicId", "kind", "status", "pyqExamCode", "pyqYear", "pyqNumber", "reviewNote")
SELECT "questionId", "topicId", 'single_choice', 'published', "examCode", "year", "questionNo", 'r36-official-pyq' FROM r36_ok;

INSERT INTO "QuestionVersion" ("id", "questionId", "version", "stem", "options", "correctOptionIds", "explanationMarkdown", "sourceId", "status", "reviewedBy", "publishedAt")
SELECT "versionId", "questionId", 1, "stem", "options", ARRAY["correctOptionId"], '', "sourceId", 'published', NULL, now() FROM r36_ok;

UPDATE "PaperQuestionDraft" d SET "status" = 'approved', "questionId" = o."questionId", "reviewedAt" = now(), "reviewNote" = 'r36 auto-checked publish', "updatedAt" = now()
FROM r36_ok o WHERE d."id" = o."draftId";

UPDATE "PaperDraftMeta" m SET "reviewState" = 'auto_checked', "autoPublishedAt" = now(), "updatedAt" = now()
FROM r36_ok o WHERE m."draftId" = o."draftId";

INSERT INTO "AutomationLog" ("kind", "ref", "examCode", "summary", "payload")
SELECT 'question_published', "draftId"::text, "examCode", 'Published from the official paper by r36 (auto-checked)', jsonb_build_object('questionId', "questionId", 'batch', 'r36')
FROM r36_ok;

INSERT INTO "R36Snapshot" ("draftId", "questionId", "sourceId") SELECT "draftId", "questionId", "sourceId" FROM r36_ok;

-- Result: published now, per exam and year.
SELECT "examCode", "year", count(*) AS published_now FROM r36_ok GROUP BY 1, 2 ORDER BY 1, 2 DESC;

COMMIT;

-- 3. HIDDEN OFFICIAL PDFs (question papers and answer keys fetched from official sites, shown read-only). OFF by default because nobody has
--    looked at them in Desk. Your team said everything was checked; if so, remove the two dashes at the start of each line below and run
--    this block. Their ids are stored so r36_publish_paper_drafts_undo.sql can hide exactly these again.
-- CREATE TABLE IF NOT EXISTS "R36PdfSnapshot" ("id" UUID PRIMARY KEY, "batchAt" TIMESTAMPTZ NOT NULL DEFAULT now());
-- INSERT INTO "R36PdfSnapshot" ("id") SELECT "id" FROM "PastPaper" WHERE "status" = 'hidden' AND "examCode" IN (SELECT "code" FROM "Exam" WHERE "status" = 'published') ON CONFLICT DO NOTHING;
-- UPDATE "PastPaper" SET "status" = 'published', "reviewedAt" = now(), "updatedAt" = now() WHERE "id" IN (SELECT "id" FROM "R36PdfSnapshot");
