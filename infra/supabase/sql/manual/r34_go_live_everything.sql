-- r34_go_live_everything.sql: FOUNDER ACTION. Run in the Supabase SQL editor, staging first, then production.
-- Decision 2026-12-08: the ops team has checked the content in Desk, and Desk cannot bulk approve all of it from the UI, so this
-- one file puts every eligible held topic, lesson, practice question and previous-year question (PYQ) live for learners.
-- It is 050 + 051 + r33 in one idempotent, undoable run, with an exam filter and a snapshot of everything it changes.
--
-- HOW TO RUN (read docs/ops/GO_LIVE_RUNBOOK.md first; it has the same steps with screenshots of what to expect):
--   0. Backup first (CLAUDE.md section 11; docs/BACKUP.md). Run on STAGING and test the app. Production only after that.
--   1. Section 0 below holds every setting. Leave `apply` = false and run the WHOLE file once: it changes nothing and the
--      last result shows the PREVIEW (per exam: what will change and what is excluded and why).
--   2. Set `apply` = true (and edit `exams` if you go exam by exam) and run the WHOLE file again. Only the final result is
--      shown by the SQL editor; it is the VERIFY report. Always paste the whole file, never a part of it (the settings live in
--      temporary tables that exist for one run only).
--   3. A big database is done in chunks of `batch_limit` rows per kind. When the report still shows `waiting_ok` above 0, run
--      the file again. Each run is its own batch with its own batch id.
--   4. To reverse a batch: r34_go_live_undo.sql (same folder).
--
-- WHAT IT CHANGES (only inside the exam filter, only rows that pass every rule below):
--   Topic            held (retiredAt set, code like 'rNN-...') -> on the Study Map (retiredAt = NULL). Topics Desk retired on purpose
--                    (code not rNN-) stay retired. Needs at least one exam tag.
--   Lesson           draft / in_review -> published, publishedAt = now(), reviewNote = 'r34-go-live'.
--   Question         draft / in_review (and published with a version still waiting) -> published; the current QuestionVersion
--                    -> published. Original practice questions AND official-paper PYQ rows.
--   Nothing else: drafts of the papers pipeline (PaperQuestionDraft), mocks, content packs, past-paper PDFs, exams and books are
--   NOT touched (see the report block `not_touched`, and the runbook for the Desk clicks).
--
-- WHAT IS SKIPPED (kept honest; every skipped row is counted by reason in the report):
--   sample data  the old seed sets whose source says "(sample content, under review)" (aptitude, economy, geography, history, polity,
--               science: SEED data, CLAUDE.md section 11) and the Expo Challenge question set (set in Desk, not a practice set).
--               `include_sample` = true lets them through; do not.
--   all kinds   the topic is missing, or still held after this run (not in the exam filter, or retired by Desk on purpose);
--               a reviewer note that is not one of this tooling's own markers (a reviewer sent it back with "needs changes", or
--               automation took it down); an author's own draft that was never submitted (createdBy set, status draft);
--               any status other than draft / in_review (retired, superseded, rejected, published and so on).
--   lessons     empty title / body (below `min_lesson_chars`), no source citation, the topic already has a published lesson,
--               an older version of a lesson whose newer version is eligible.
--   questions   an open learner report (received or triaged); taken down by the automation (takenDownAt); the linked paper
--               draft is rejected or flagged as a duplicate; the same question already live or earlier in this run
--               (same topic or same exam paper and year, same kind and language, same normalised stem); empty stem; no
--               correct option / no answer (a correct id that is not among the options, a single-choice question that
--               does not name exactly one answer, a descriptive question with neither an explanation nor an official answer
--               source); PYQ facts incomplete (exam code, year and number); a PYQ without an official source (source kind
--               'pyq', its URL, an answer-key source and a retrieved date); an original question with no source row
--               (unless `require_source` is false).
--
-- WHAT STAYS TRUE AFTER THE RUN: reviewedBy is left empty, so the app keeps the label "Practice set, not official" on practice
-- questions and "Auto-checked from the official paper" on official-paper questions. Learners can still use "Report a mistake";
-- two reports take an auto-published official question down. Lessons have no unverified label in the app.
-- Section 4 is an OPTIONAL attestation that sets reviewedBy for this batch only. It is OFF. Read it before enabling it.
--
-- SAFE TO RUN AGAIN: only rows still waiting change. Nothing is deleted. Every change is first copied to "GoLiveSnapshot".

-- ============================================================================================================================
-- 0. SETTINGS (edit only this block)
-- ============================================================================================================================
DROP TABLE IF EXISTS pg_temp._gl_cfg;
CREATE TEMP TABLE _gl_cfg AS
SELECT
  false                                  AS apply,             -- EDIT: false = preview only (changes nothing). true = publish.
  ARRAY['ALL']::text[]                   AS exams,             -- EDIT: exam codes, e.g. ARRAY['ca-foundation','cs-executive'], or ARRAY['ALL'].
  5000                                   AS batch_limit,       -- EDIT only if a run times out: lessons and questions per run, each.
  true                                   AS require_source,    -- original (non-PYQ) questions must have a source row. Leave true.
  false                                  AS include_sample,    -- the old seed sets marked "(sample content, under review)" stay excluded. Leave false.
  40                                     AS min_lesson_chars,  -- a lesson body shorter than this counts as empty.
  false                                  AS attest,            -- EDIT knowingly: section 4. false = leave reviewedBy empty (recommended).
  'reviewer@example.invalid'::text       AS attest_email,      -- EDIT only with attest = true: the staff user the team's review is recorded under.
  NULL::uuid                             AS attest_batch_id,   -- EDIT only with attest = true: attest an EARLIER batch (set batch_limit 0). NULL = this run.
  gen_random_uuid()                      AS batch_id,
  'r34-go-live'::text                    AS marker,
  ('ALL' = ANY(ARRAY['ALL']::text[]))    AS all_exams;         -- recomputed below from `exams`; do not edit.
UPDATE _gl_cfg SET all_exams = ('ALL' = ANY(exams));

-- ============================================================================================================================
-- 1. PREFLIGHT: stop with a clear message if an earlier SQL file is missing. Nothing has changed at this point.
-- ============================================================================================================================
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['Topic','TopicExamTag','Lesson','Question','QuestionVersion','QuestionReport','Source','PaperQuestionDraft','PaperDraftMeta','AuditLog','User','RoleAssignment']
  LOOP
    IF to_regclass(format('public.%I', t)) IS NULL THEN
      RAISE EXCEPTION 'r34: table "%" is missing. Run the earlier SQL files first (010 and 022 for the papers tables).', t;
    END IF;
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'PaperDraftMeta' AND column_name = 'takenDownAt') THEN
    RAISE EXCEPTION 'r34: "PaperDraftMeta"."takenDownAt" is missing. Run 022_papers_auto.sql first.';
  END IF;
  IF (SELECT cardinality(exams) FROM _gl_cfg) = 0 THEN
    RAISE EXCEPTION 'r34: the exam list is empty. Use ARRAY[''ALL''] for every exam.';
  END IF;
END $$;

-- ============================================================================================================================
-- 2. CLASSIFY (read only; temporary tables). Every candidate row gets ONE reason, or NULL when it may go live.
-- ============================================================================================================================
DROP TABLE IF EXISTS pg_temp._gl_t;
DROP TABLE IF EXISTS pg_temp._gl_l;
DROP TABLE IF EXISTS pg_temp._gl_q;

-- 2a. Held syllabus topics that are inside the exam filter (same rule as 050 and Desk "Publish held topics").
CREATE TEMP TABLE _gl_t AS
SELECT t."id", t."code"
FROM "Topic" t
JOIN "TopicExamTag" x ON x."topicId" = t."id"
CROSS JOIN _gl_cfg c
WHERE t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-'
GROUP BY t."id", t."code", c.all_exams, c.exams
HAVING bool_or(c.all_exams OR x."examCode" = ANY (c.exams));

-- 2b. Lessons waiting.
CREATE TEMP TABLE _gl_l AS
WITH tag AS (
  SELECT "topicId", array_agg(DISTINCT "examCode") AS exam_codes FROM "TopicExamTag" GROUP BY 1
), c1 AS (
  SELECT l."id", l."topicId", l."version", l."status", l."createdAt", tag.exam_codes AS tags,
    CASE
      WHEN t."id" IS NULL THEN 'topic_missing'
      WHEN t."retiredAt" IS NOT NULL AND NOT EXISTS (SELECT 1 FROM _gl_t g WHERE g."id" = t."id") THEN 'topic_not_live'
      WHEN l."reviewNote" IS NOT NULL AND l."reviewNote" !~ '^(bulk-|r33-official-pyq$|r34-go-live$)' THEN 'reviewer_note_or_taken_down'
      WHEN l."status" = 'draft' AND l."createdBy" IS NOT NULL THEN 'author_draft_not_submitted'
      WHEN l."sourceCitation" ~* 'sample content' AND NOT (SELECT include_sample FROM _gl_cfg) THEN 'sample_seed_content'
      WHEN length(btrim(l."title")) = 0 OR length(btrim(l."bodyMarkdown")) < (SELECT min_lesson_chars FROM _gl_cfg) THEN 'empty_lesson'
      WHEN length(btrim(l."sourceCitation")) = 0 THEN 'no_source_citation'
      WHEN EXISTS (SELECT 1 FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published') THEN 'topic_already_has_published_lesson'
    END AS reason1
  FROM "Lesson" l
  LEFT JOIN "Topic" t ON t."id" = l."topicId"
  LEFT JOIN tag ON tag."topicId" = l."topicId"
  WHERE l."status" IN ('draft', 'in_review')
), c2 AS (
  SELECT c1.*, row_number() OVER (PARTITION BY c1."topicId" ORDER BY (c1.reason1 IS NULL) DESC, c1."version" DESC, c1."id") AS rn
  FROM c1
)
SELECT c2."id", c2."topicId", c2."status", coalesce(c2.tags, ARRAY[]::text[]) AS exam_codes,
       coalesce(c2.reason1, CASE WHEN c2.rn > 1 THEN 'older_version_of_same_topic' END) AS reason
FROM c2 CROSS JOIN _gl_cfg c
WHERE c.all_exams OR coalesce(c2.tags, ARRAY[]::text[]) && c.exams;

-- 2c. Questions waiting (original practice questions and official-paper PYQ rows).
CREATE TEMP TABLE _gl_q AS
WITH tag AS (
  SELECT "topicId", array_agg(DISTINCT "examCode") AS exam_codes FROM "TopicExamTag" GROUP BY 1
), cur AS (
  SELECT q."id", q."topicId", q."kind"::text AS kind, q."language", q."status" AS q_status, q."reviewNote", q."createdBy", q."createdAt",
         q."pyqExamCode", q."pyqYear", q."pyqNumber", q."pyqPaperCode",
         v."id" AS version_id, v."status" AS v_status, v."stem", v."options", v."correctOptionIds", v."explanationMarkdown", v."sourceId",
         s."kind" AS s_kind, s."url" AS s_url, s."citation" AS s_citation, s."setName" AS s_set, s."answerKeySource", s."retrievedAt",
         btrim(regexp_replace(lower(coalesce(v."stem", '')), '[^a-z0-9஀-௿]+', ' ', 'g')) AS norm
  FROM "Question" q
  JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  LEFT JOIN "Source" s ON s."id" = v."sourceId"
  WHERE q."status" IN ('draft', 'in_review', 'published') AND v."status" IN ('draft', 'in_review', 'published')
), ranked AS (
  SELECT cur.*,
         row_number() OVER (
           PARTITION BY coalesce(cur."pyqExamCode" || ':' || cur."pyqYear"::text || ':' || coalesce(cur."pyqPaperCode", ''), cur."topicId"::text), cur.kind, cur."language", cur.norm
           ORDER BY (cur.q_status = 'published' AND cur.v_status = 'published') DESC, cur."createdAt", cur."id") AS rn
  FROM cur WHERE cur.norm <> ''
), cand AS (
  SELECT cur.*, coalesce(r.rn, 1) AS rn
  FROM cur LEFT JOIN ranked r ON r."id" = cur."id"
  WHERE cur.q_status <> 'published' OR cur.v_status <> 'published'
), c1 AS (
  SELECT cand.*, tag.exam_codes AS tags, t."id" AS topic_row, t."retiredAt" AS topic_retired,
         d."status" AS draft_status, m."takenDownAt", m."duplicateOfId",
         (SELECT coalesce(array_agg(e ->> 'id'), ARRAY[]::text[]) FROM jsonb_array_elements(CASE WHEN jsonb_typeof(cand."options") = 'array' THEN cand."options" ELSE '[]'::jsonb END) e) AS opt_ids,
         CASE WHEN jsonb_typeof(cand."options") = 'array' THEN jsonb_array_length(cand."options") ELSE 0 END AS opt_n
  FROM cand
  LEFT JOIN "Topic" t ON t."id" = cand."topicId"
  LEFT JOIN tag ON tag."topicId" = cand."topicId"
  LEFT JOIN "PaperQuestionDraft" d ON d."questionId" = cand."id"
  LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
)
SELECT c1."id", c1.version_id, c1."topicId", c1.q_status, c1.v_status, c1."pyqExamCode" IS NOT NULL AS is_pyq,
       CASE WHEN c1."pyqExamCode" IS NOT NULL THEN ARRAY[c1."pyqExamCode"] ELSE coalesce(c1.tags, ARRAY[]::text[]) END AS exam_codes,
       CASE
         WHEN c1.topic_row IS NULL THEN 'topic_missing'
         WHEN c1.topic_retired IS NOT NULL AND NOT EXISTS (SELECT 1 FROM _gl_t g WHERE g."id" = c1.topic_row) THEN 'topic_not_live'
         WHEN EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = c1."id" AND r."status" IN ('received', 'triaged')) THEN 'open_learner_report'
         WHEN c1."takenDownAt" IS NOT NULL THEN 'taken_down_by_automation'
         WHEN c1.draft_status = 'rejected' THEN 'paper_draft_rejected'
         WHEN c1."duplicateOfId" IS NOT NULL OR c1.rn > 1 THEN 'flagged_duplicate'
         WHEN c1."reviewNote" IS NOT NULL AND c1."reviewNote" !~ '^(bulk-|r33-official-pyq$|r34-go-live$)' THEN 'reviewer_note_or_taken_down'
         WHEN c1.q_status = 'draft' AND c1."createdBy" IS NOT NULL THEN 'author_draft_not_submitted'
         WHEN (c1.s_citation ~* 'sample content' OR c1.s_set IS NOT NULL) AND NOT (SELECT include_sample FROM _gl_cfg) THEN 'sample_seed_or_expo_set'
         WHEN length(btrim(c1."stem")) = 0 THEN 'empty_stem'
         WHEN c1.kind = 'single_choice' AND (cardinality(c1."correctOptionIds") <> 1 OR c1.opt_n < 2 OR NOT (c1."correctOptionIds" <@ c1.opt_ids)) THEN 'no_correct_option'
         WHEN c1.kind = 'multi_choice' AND (cardinality(c1."correctOptionIds") = 0 OR c1.opt_n < 2 OR NOT (c1."correctOptionIds" <@ c1.opt_ids)) THEN 'no_correct_option'
         WHEN c1.kind = 'numeric' AND cardinality(c1."correctOptionIds") = 0 THEN 'no_answer'
         WHEN c1.kind = 'descriptive' AND length(btrim(c1."explanationMarkdown")) = 0 AND c1."answerKeySource" IS NULL THEN 'no_answer'
         WHEN c1."pyqExamCode" IS NOT NULL AND (c1."pyqYear" IS NULL OR c1."pyqNumber" IS NULL) THEN 'pyq_facts_incomplete'
         WHEN c1."pyqExamCode" IS NOT NULL AND (c1.s_kind IS DISTINCT FROM 'pyq' OR c1.s_url IS NULL OR c1."answerKeySource" IS NULL OR c1."retrievedAt" IS NULL) THEN 'pyq_no_official_source'
         WHEN c1."pyqExamCode" IS NULL AND c1."sourceId" IS NULL AND (SELECT require_source FROM _gl_cfg) THEN 'no_source'
       END AS reason
FROM c1 CROSS JOIN _gl_cfg c
WHERE c.all_exams
   OR (CASE WHEN c1."pyqExamCode" IS NOT NULL THEN ARRAY[c1."pyqExamCode"] ELSE coalesce(c1.tags, ARRAY[]::text[]) END) && c.exams;

-- ============================================================================================================================
-- 3. PUBLISH, with a snapshot. One transaction. Does nothing unless `apply` is true.
-- ============================================================================================================================
BEGIN;

-- 3a. The snapshot table: the ids and old values of every row this file changes, so a batch can be reversed.
--     RLS on and no rights for the client roles, like every other table (012, 076).
CREATE TABLE IF NOT EXISTS "GoLiveSnapshot" (
  "id"        BIGSERIAL    NOT NULL,
  "batchId"   UUID         NOT NULL,
  "step"      TEXT         NOT NULL,   -- publish | attest
  "tableName" TEXT         NOT NULL,   -- Topic | Lesson | Question | QuestionVersion
  "rowId"     UUID         NOT NULL,
  "oldValues" JSONB        NOT NULL,   -- the columns this file changed, as they were
  "newValues" JSONB        NOT NULL DEFAULT '{}'::jsonb,
  "changedAt" TIMESTAMPTZ  NOT NULL DEFAULT now(),
  "undoneAt"  TIMESTAMPTZ,
  CONSTRAINT "GoLiveSnapshot_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "GoLiveSnapshot_step_check" CHECK ("step" IN ('publish', 'attest')),
  CONSTRAINT "GoLiveSnapshot_table_check" CHECK ("tableName" IN ('Topic', 'Lesson', 'Question', 'QuestionVersion'))
);
CREATE UNIQUE INDEX IF NOT EXISTS "GoLiveSnapshot_row_key" ON "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId");
CREATE INDEX IF NOT EXISTS "GoLiveSnapshot_lookup_idx" ON "GoLiveSnapshot" ("tableName", "rowId");
ALTER TABLE "GoLiveSnapshot" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON TABLE "GoLiveSnapshot" FROM anon;
    REVOKE ALL ON SEQUENCE "GoLiveSnapshot_id_seq" FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "GoLiveSnapshot" FROM authenticated;
    REVOKE ALL ON SEQUENCE "GoLiveSnapshot_id_seq" FROM authenticated;
  END IF;
END $$;

-- 3b. The attestation user (only when attest = true). Resolved before anything changes; a wrong email stops the run.
DO $$
DECLARE c record; u uuid;
BEGIN
  IF to_regclass('pg_temp._gl_cfg') IS NULL OR to_regclass('pg_temp._gl_q') IS NULL THEN
    RAISE EXCEPTION 'r34: the settings are missing. Paste and run the WHOLE file in one go.';
  END IF;
  SELECT * INTO c FROM _gl_cfg;
  IF c.attest THEN
    SELECT us."id" INTO u FROM "User" us WHERE lower(us."email") = lower(btrim(c.attest_email)) AND us."deletedAt" IS NULL;
    IF u IS NULL THEN RAISE EXCEPTION 'r34: attest is true but no user has the email %', c.attest_email; END IF;
    IF NOT EXISTS (SELECT 1 FROM "RoleAssignment" ra WHERE ra."userId" = u AND ra."revokedAt" IS NULL AND ra."role" IN ('ADMIN', 'REVIEWER', 'PUBLISHER')) THEN
      RAISE EXCEPTION 'r34: % is not active Desk staff with the role ADMIN, REVIEWER or PUBLISHER', c.attest_email;
    END IF;
    IF to_regclass('public."StaffAccess"') IS NOT NULL AND EXISTS (SELECT 1 FROM "StaffAccess" sa WHERE sa."userId" = u) THEN
      RAISE EXCEPTION 'r34: % has been switched off in Desk', c.attest_email;
    END IF;
  END IF;
END $$;
DROP TABLE IF EXISTS pg_temp._gl_who;
CREATE TEMP TABLE _gl_who AS
SELECT us."id" AS user_id FROM "User" us, _gl_cfg c WHERE c.attest AND lower(us."email") = lower(btrim(c.attest_email)) AND us."deletedAt" IS NULL;

-- 3c. The rows to change in this run (empty unless apply = true). Topics: all of them. Lessons and questions: up to batch_limit each.
CREATE TEMP TABLE _gl_pt ON COMMIT DROP AS
SELECT g."id" FROM _gl_t g, _gl_cfg c WHERE c.apply;

CREATE TEMP TABLE _gl_pl ON COMMIT DROP AS
SELECT l."id" FROM _gl_l l, _gl_cfg c WHERE c.apply AND l.reason IS NULL ORDER BY l."id" LIMIT (SELECT batch_limit FROM _gl_cfg);

CREATE TEMP TABLE _gl_pq ON COMMIT DROP AS
SELECT q."id", q.version_id FROM _gl_q q, _gl_cfg c WHERE c.apply AND q.reason IS NULL ORDER BY q."id" LIMIT (SELECT batch_limit FROM _gl_cfg);

-- 3d. Snapshot BEFORE the update (old values of exactly the rows that will change).
INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
SELECT c.batch_id, 'publish', 'Topic', t."id", jsonb_build_object('retiredAt', t."retiredAt")
FROM "Topic" t JOIN _gl_pt p ON p."id" = t."id" CROSS JOIN _gl_cfg c
WHERE t."retiredAt" IS NOT NULL;

INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
SELECT c.batch_id, 'publish', 'Lesson', l."id",
       jsonb_build_object('status', l."status", 'publishedAt', l."publishedAt", 'reviewedBy', l."reviewedBy", 'reviewNote', l."reviewNote", 'updatedAt', l."updatedAt")
FROM "Lesson" l JOIN _gl_pl p ON p."id" = l."id" CROSS JOIN _gl_cfg c
WHERE l."status" IN ('draft', 'in_review');

INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
SELECT c.batch_id, 'publish', 'QuestionVersion', v."id",
       jsonb_build_object('status', v."status", 'publishedAt', v."publishedAt", 'reviewedBy', v."reviewedBy")
FROM "QuestionVersion" v JOIN _gl_pq p ON p.version_id = v."id" CROSS JOIN _gl_cfg c
WHERE v."status" IN ('draft', 'in_review');

INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
SELECT c.batch_id, 'publish', 'Question', q."id", jsonb_build_object('status', q."status", 'reviewNote', q."reviewNote")
FROM "Question" q JOIN _gl_pq p ON p."id" = q."id" CROSS JOIN _gl_cfg c
WHERE q."status" IN ('draft', 'in_review');

-- 3e. Publish. Each statement is guarded by the old status, so a second run changes nothing.
UPDATE "Topic" t SET "retiredAt" = NULL
FROM _gl_pt p WHERE t."id" = p."id" AND t."retiredAt" IS NOT NULL;

UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = coalesce(l."publishedAt", now()), "updatedAt" = now(), "reviewNote" = (SELECT marker FROM _gl_cfg)
FROM _gl_pl p WHERE l."id" = p."id" AND l."status" IN ('draft', 'in_review');

UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = coalesce(v."publishedAt", now())
FROM _gl_pq p WHERE v."id" = p.version_id AND v."status" IN ('draft', 'in_review');

UPDATE "Question" q SET "status" = 'published', "reviewNote" = (SELECT marker FROM _gl_cfg)
FROM _gl_pq p WHERE q."id" = p."id" AND q."status" IN ('draft', 'in_review');

-- ============================================================================================================================
-- 4. OPTIONAL ATTESTATION (default OFF: `attest` = false in section 0). READ BEFORE ENABLING.
--    With attest = true this sets "reviewedBy" to the staff user named in `attest_email` on the lessons and the current question
--    versions of THIS batch (or of the earlier batch named in `attest_batch_id`), which in the app means "verified": the label
--    "Practice set, not official" / "Auto-checked from the official paper" disappears for those rows.
--    It records a statement the founder makes: "the team reviewed these in Desk". It does not review anything. Use it only if
--    that is true for the rows of the batch, and keep the batch id with the Desk review record. The old values are in
--    "GoLiveSnapshot" (step 'attest'), the run is written to "AuditLog", and r34_go_live_undo.sql reverses it.
--    (The database has no separate review_status column: "verified" = status 'published' + reviewedBy set.)
-- ============================================================================================================================
CREATE TEMP TABLE _gl_at_l ON COMMIT DROP AS
SELECT l."id" FROM "Lesson" l, _gl_cfg c, _gl_who w
WHERE c.attest AND l."status" = 'published' AND l."reviewNote" = c.marker AND l."reviewedBy" IS NULL
  AND l."id" IN (SELECT s."rowId" FROM "GoLiveSnapshot" s WHERE s."batchId" = coalesce(c.attest_batch_id, c.batch_id) AND s."step" = 'publish' AND s."tableName" = 'Lesson');

CREATE TEMP TABLE _gl_at_v ON COMMIT DROP AS
SELECT v."id" FROM "QuestionVersion" v JOIN "Question" q ON q."id" = v."questionId" AND v."version" = q."currentVersion", _gl_cfg c, _gl_who w
WHERE c.attest AND v."status" = 'published' AND v."reviewedBy" IS NULL AND q."status" = 'published'
  AND q."id" IN (
    SELECT s."rowId" FROM "GoLiveSnapshot" s WHERE s."batchId" = coalesce(c.attest_batch_id, c.batch_id) AND s."step" = 'publish' AND s."tableName" = 'Question'
    UNION
    SELECT v2."questionId" FROM "QuestionVersion" v2 JOIN "GoLiveSnapshot" s ON s."rowId" = v2."id" AND s."tableName" = 'QuestionVersion'
    WHERE s."batchId" = coalesce(c.attest_batch_id, c.batch_id) AND s."step" = 'publish');

INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues", "newValues")
SELECT c.batch_id, 'attest', 'Lesson', a."id", jsonb_build_object('reviewedBy', NULL), jsonb_build_object('reviewedBy', w.user_id)
FROM _gl_at_l a, _gl_cfg c, _gl_who w;
INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues", "newValues")
SELECT c.batch_id, 'attest', 'QuestionVersion', a."id", jsonb_build_object('reviewedBy', NULL), jsonb_build_object('reviewedBy', w.user_id)
FROM _gl_at_v a, _gl_cfg c, _gl_who w;

UPDATE "Lesson" l SET "reviewedBy" = w.user_id, "updatedAt" = now() FROM _gl_at_l a, _gl_who w WHERE l."id" = a."id" AND l."reviewedBy" IS NULL;
UPDATE "QuestionVersion" v SET "reviewedBy" = w.user_id FROM _gl_at_v a, _gl_who w WHERE v."id" = a."id" AND v."reviewedBy" IS NULL;

-- 3f. Audit row (append-only AuditLog): what ran, with which filter, and how many rows changed.
INSERT INTO "AuditLog" ("actorId", "actorRole", "action", "target", "after", "severity")
SELECT NULL, 'SYSTEM', 'content.go_live_sql', 'batch:' || c.batch_id::text,
       jsonb_build_object('exams', c.exams, 'attest', c.attest, 'attestEmail', CASE WHEN c.attest THEN c.attest_email END,
         'topics', (SELECT count(*) FROM "GoLiveSnapshot" WHERE "batchId" = c.batch_id AND "step" = 'publish' AND "tableName" = 'Topic'),
         'lessons', (SELECT count(*) FROM "GoLiveSnapshot" WHERE "batchId" = c.batch_id AND "step" = 'publish' AND "tableName" = 'Lesson'),
         'questions', (SELECT count(*) FROM "GoLiveSnapshot" WHERE "batchId" = c.batch_id AND "step" = 'publish' AND "tableName" = 'QuestionVersion'),
         'attested', (SELECT count(*) FROM "GoLiveSnapshot" WHERE "batchId" = c.batch_id AND "step" = 'attest')),
       'notice'
FROM _gl_cfg c
WHERE c.apply AND EXISTS (SELECT 1 FROM "GoLiveSnapshot" s WHERE s."batchId" = c.batch_id);

COMMIT;

-- ============================================================================================================================
-- 5. VERIFY: one result set (the SQL editor shows only the last result, so this is the report for both modes).
--    block         meaning
--    run           the mode and the batch id of this run
--    before        what was waiting when this run started, per exam (topics_held, lessons_*, questions_*, pyq_*)
--    excluded      rows this run will not publish, by reason (kind in `what`, reason after the colon)
--    paper_drafts  drafts of the papers pipeline per exam: this file does not touch them (runbook: Desk clicks). Look at
--                  pending_auto_checked_without_topic: approving a draft that has no topic leaves it approved but NOT live, and Desk
--                  cannot approve it again, so place those topics first
--    changed       rows changed by THIS run, per exam
--    waiting_ok    rows that pass every rule and are still not live (run the file again while above 0; 0 when apply is false
--                  means nothing passes)
--    live_now      live counts per exam right now
--    not_touched   other content with a publish status that this file leaves alone
--    check         unexpected states: every value must be 0
-- ============================================================================================================================
WITH cfg AS (SELECT * FROM _gl_cfg),
ex AS (
  SELECT DISTINCT e."examCode" FROM (
    SELECT "examCode" FROM "TopicExamTag"
    UNION SELECT "pyqExamCode" FROM "Question" WHERE "pyqExamCode" IS NOT NULL
    UNION SELECT "examCode" FROM "PaperQuestionDraft"
  ) e, cfg c WHERE c.all_exams OR e."examCode" = ANY (c.exams)
),
tag AS (SELECT "topicId", array_agg(DISTINCT "examCode") AS exam_codes FROM "TopicExamTag" GROUP BY 1),
lx AS (  -- every lesson with its exam codes
  SELECT l."id", l."status", l."reviewNote", l."reviewedBy", l."topicId", unnest(CASE WHEN tag.exam_codes IS NULL THEN ARRAY['(no exam tag)'] ELSE tag.exam_codes END) AS exam
  FROM "Lesson" l LEFT JOIN tag ON tag."topicId" = l."topicId"
),
qx AS (  -- every question with its exam codes and whether a learner can see it
  SELECT q."id", q."status", q."reviewNote", q."pyqYear", q."pyqExamCode",
         (q."status" = 'published' AND EXISTS (SELECT 1 FROM "QuestionVersion" v WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND v."status" = 'published')) AS live,
         unnest(CASE WHEN q."pyqExamCode" IS NOT NULL THEN ARRAY[q."pyqExamCode"] WHEN tag.exam_codes IS NULL THEN ARRAY['(no exam tag)'] ELSE tag.exam_codes END) AS exam
  FROM "Question" q LEFT JOIN tag ON tag."topicId" = q."topicId"
),
snap AS (SELECT s.* FROM "GoLiveSnapshot" s, cfg c WHERE s."batchId" = c.batch_id)
SELECT * FROM (
  SELECT 'run' AS block, '-' AS exam, CASE WHEN c.apply THEN 'APPLIED' ELSE 'PREVIEW ONLY: apply is false, nothing was changed' END || ' | exams: ' || array_to_string(c.exams, ',')
         || CASE WHEN c.attest THEN ' | ATTEST ON' ELSE ' | attest off' END || ' | batch ' || c.batch_id::text AS what,
         (SELECT count(*) FROM snap WHERE "step" = 'publish')::bigint AS n
  FROM cfg c

  UNION ALL SELECT 'before', x."examCode", 'topics_held', count(DISTINCT g."id")
    FROM _gl_t g JOIN "TopicExamTag" x ON x."topicId" = g."id" JOIN ex ON ex."examCode" = x."examCode" GROUP BY 2
  UNION ALL SELECT 'before', e, 'lessons_waiting', count(*) FROM _gl_l, unnest(CASE WHEN cardinality(exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE exam_codes END) e GROUP BY 2
  UNION ALL SELECT 'before', e, 'lessons_publishable', count(*) FROM _gl_l, unnest(CASE WHEN cardinality(exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE exam_codes END) e WHERE reason IS NULL GROUP BY 2
  UNION ALL SELECT 'before', e, 'questions_waiting', count(*) FROM _gl_q, unnest(CASE WHEN cardinality(exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE exam_codes END) e WHERE NOT is_pyq GROUP BY 2
  UNION ALL SELECT 'before', e, 'questions_publishable', count(*) FROM _gl_q, unnest(CASE WHEN cardinality(exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE exam_codes END) e WHERE NOT is_pyq AND reason IS NULL GROUP BY 2
  UNION ALL SELECT 'before', e, 'pyq_stuck', count(*) FROM _gl_q, unnest(exam_codes) e WHERE is_pyq GROUP BY 2
  UNION ALL SELECT 'before', e, 'pyq_publishable', count(*) FROM _gl_q, unnest(exam_codes) e WHERE is_pyq AND reason IS NULL GROUP BY 2

  UNION ALL SELECT 'excluded', e, 'lessons: ' || reason, count(*) FROM _gl_l, unnest(CASE WHEN cardinality(exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE exam_codes END) e WHERE reason IS NOT NULL GROUP BY 2, 3
  UNION ALL SELECT 'excluded', e, CASE WHEN is_pyq THEN 'pyq: ' ELSE 'questions: ' END || reason, count(*) FROM _gl_q, unnest(CASE WHEN cardinality(exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE exam_codes END) e WHERE reason IS NOT NULL GROUP BY 2, 3

  UNION ALL SELECT 'paper_drafts', d."examCode", 'pending', count(*) FROM "PaperQuestionDraft" d JOIN ex ON ex."examCode" = d."examCode" WHERE d."status" = 'pending' GROUP BY 2
  UNION ALL SELECT 'paper_drafts', d."examCode", 'pending_auto_checked', count(*) FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" JOIN ex ON ex."examCode" = d."examCode" WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked' GROUP BY 2
  UNION ALL SELECT 'paper_drafts', d."examCode", 'pending_auto_checked_without_topic', count(*) FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" JOIN ex ON ex."examCode" = d."examCode" WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked' AND m."topicId" IS NULL GROUP BY 2
  UNION ALL SELECT 'paper_drafts', d."examCode", 'approved_without_topic', count(*) FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" JOIN ex ON ex."examCode" = d."examCode" WHERE d."status" = 'approved' AND d."questionId" IS NULL AND m."topicId" IS NULL GROUP BY 2
  UNION ALL SELECT 'paper_drafts', d."examCode", 'approved_with_topic_no_question', count(*) FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" JOIN ex ON ex."examCode" = d."examCode" WHERE d."status" = 'approved' AND d."questionId" IS NULL AND m."topicId" IS NOT NULL GROUP BY 2

  UNION ALL SELECT 'changed', x."examCode", 'topics_unheld', count(*) FROM snap s JOIN "TopicExamTag" x ON x."topicId" = s."rowId" WHERE s."step" = 'publish' AND s."tableName" = 'Topic' GROUP BY 2
  UNION ALL SELECT 'changed', e, 'lessons_published', count(*) FROM snap s JOIN _gl_l l ON l."id" = s."rowId", unnest(CASE WHEN cardinality(l.exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE l.exam_codes END) e WHERE s."step" = 'publish' AND s."tableName" = 'Lesson' GROUP BY 2
  UNION ALL SELECT 'changed', e, 'questions_published', count(*) FROM snap s JOIN _gl_q q ON q.version_id = s."rowId", unnest(CASE WHEN cardinality(q.exam_codes) = 0 THEN ARRAY['(no exam tag)'] ELSE q.exam_codes END) e WHERE s."step" = 'publish' AND s."tableName" = 'QuestionVersion' GROUP BY 2
  UNION ALL SELECT 'changed', '-', 'attested_rows', count(*) FROM snap WHERE "step" = 'attest'

  UNION ALL SELECT 'waiting_ok', '-', 'topics', (SELECT count(*) FROM _gl_t g JOIN "Topic" t ON t."id" = g."id" WHERE t."retiredAt" IS NOT NULL)
  UNION ALL SELECT 'waiting_ok', '-', 'lessons', (SELECT count(*) FROM _gl_l l JOIN "Lesson" x ON x."id" = l."id" WHERE l.reason IS NULL AND x."status" IN ('draft', 'in_review'))
  UNION ALL SELECT 'waiting_ok', '-', 'questions', (SELECT count(*) FROM _gl_q q JOIN "Question" x ON x."id" = q."id" JOIN "QuestionVersion" v ON v."id" = q.version_id WHERE q.reason IS NULL AND (x."status" IN ('draft', 'in_review') OR v."status" IN ('draft', 'in_review')))

  UNION ALL SELECT 'live_now', x."examCode", 'topics_on_map', count(*) FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" AND t."retiredAt" IS NULL JOIN ex ON ex."examCode" = x."examCode" GROUP BY 2
  UNION ALL SELECT 'live_now', lx.exam, 'lessons_published', count(*) FROM lx JOIN ex ON ex."examCode" = lx.exam WHERE lx."status" = 'published' GROUP BY 2
  UNION ALL SELECT 'live_now', qx.exam, 'questions_published', count(*) FROM qx JOIN ex ON ex."examCode" = qx.exam WHERE qx.live AND qx."pyqExamCode" IS NULL GROUP BY 2
  UNION ALL SELECT 'live_now', qx.exam, 'pyq_published', count(*) FROM qx JOIN ex ON ex."examCode" = qx.exam WHERE qx.live AND qx."pyqExamCode" IS NOT NULL AND qx."pyqYear" IS NOT NULL GROUP BY 2
  UNION ALL SELECT 'live_now', qx.exam, 'questions_published_with_reviewer', count(*) FROM qx JOIN ex ON ex."examCode" = qx.exam
    WHERE qx.live AND EXISTS (SELECT 1 FROM "QuestionVersion" v JOIN "Question" qq ON qq."id" = qx."id" AND v."questionId" = qq."id" AND v."version" = qq."currentVersion" WHERE v."reviewedBy" IS NOT NULL) GROUP BY 2

  UNION ALL SELECT 'not_touched', m."examCode", 'mocks_in_draft', count(*) FROM "Mock" m JOIN ex ON ex."examCode" = m."examCode" WHERE m."status" = 'draft' GROUP BY 2
  UNION ALL SELECT 'not_touched', p."examCode", 'past_paper_pdfs_hidden', count(*) FROM "PastPaper" p JOIN ex ON ex."examCode" = p."examCode" WHERE p."status" = 'hidden' GROUP BY 2
  UNION ALL SELECT 'not_touched', k."examCode", 'content_packs_in_draft', count(*) FROM "ContentPack" k JOIN ex ON ex."examCode" = k."examCode" WHERE k."status" = 'draft' GROUP BY 2
  UNION ALL SELECT 'not_touched', '-', 'exams_still_draft', count(*) FROM "Exam" e WHERE e."status" = 'draft'
  UNION ALL SELECT 'not_touched', '-', 'textbook_refs_and_glossary_have_no_publish_status', (SELECT count(*) FROM "TextbookRef") + (SELECT count(*) FROM "GlossaryTerm")

  UNION ALL SELECT 'check', '-', 'published_lessons_with_empty_body', count(*) FROM "Lesson" WHERE "status" = 'published' AND length(btrim("bodyMarkdown")) = 0
  UNION ALL SELECT 'check', '-', 'published_questions_with_unpublished_current_version', count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" WHERE q."status" = 'published' AND v."status" <> 'published'
  UNION ALL SELECT 'check', '-', 'marked_questions_not_live', count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" WHERE q."reviewNote" = (SELECT marker FROM cfg) AND (q."status" <> 'published' OR v."status" <> 'published')
  UNION ALL SELECT 'check', '-', 'marked_lessons_not_published', count(*) FROM "Lesson" WHERE "reviewNote" = (SELECT marker FROM cfg) AND "status" <> 'published'
  UNION ALL SELECT 'check', '-', 'live_single_choice_without_exactly_one_answer', count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" WHERE q."status" = 'published' AND q."kind" = 'single_choice' AND cardinality(v."correctOptionIds") <> 1
  UNION ALL SELECT 'check', '-', 'topics_with_two_published_lessons', count(*) FROM (SELECT "topicId" FROM "Lesson" WHERE "status" = 'published' GROUP BY 1 HAVING count(*) > 1) d
  UNION ALL SELECT 'check', '-', 'marked_rows_taken_down_or_reported', count(*) FROM "Question" q WHERE q."reviewNote" = (SELECT marker FROM cfg) AND (
    EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id" AND r."status" IN ('received', 'triaged'))
    OR EXISTS (SELECT 1 FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE d."questionId" = q."id" AND m."takenDownAt" IS NOT NULL))
) report
ORDER BY CASE block WHEN 'run' THEN 0 WHEN 'before' THEN 1 WHEN 'excluded' THEN 2 WHEN 'paper_drafts' THEN 3 WHEN 'changed' THEN 4 WHEN 'waiting_ok' THEN 5
                    WHEN 'live_now' THEN 6 WHEN 'not_touched' THEN 7 ELSE 8 END, exam, what;
