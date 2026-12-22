-- r35_publish_everything_now.sql: FOUNDER ACTION. Paste this WHOLE file into the Supabase SQL editor and press Run ONCE.
-- Staging first, then production (docs/ops/GO_LIVE_RUNBOOK.md, "One-click version"). Take a fresh backup before production.
--
-- Decision 2026-12-09: the ops team has checked everything in Desk and the founder wants it all live now. This file really
-- applies: there is no preview switch, no settings block and no temporary settings table. It is safe to run again (a second run
-- finds nothing left to do) and every change is copied to "GoLiveSnapshot" first, so r35_publish_everything_undo.sql can reverse it.
--
-- WHAT IT PUBLISHES (in this order, all in one transaction, so it all happens or nothing does)
--   1. Syllabus topics     held topics (retiredAt set, code like 'rNN-...') go on the Study Map, for every exam.
--   2. Lessons             draft / in_review lessons with a title, a body and a source go to published (one lesson per topic).
--   3. Practice questions  draft / in_review questions (and the current QuestionVersion) go to published.
--   4. Previous-year questions (PYQ)
--        a) Question rows that carry pyqExamCode / pyqYear are published like any other question (same safety rules).
--        b) PaperQuestionDraft rows (official papers read by the papers service) that are pending or approved, have no Question
--           yet and have a topic (PaperDraftMeta.topicId) become live Question rows, the way Desk approval does it (publishAsQuestion
--           in packages/domain/src/modules/content/application/paper-questions.ts): a Source row (kind 'pyq', the paper's address,
--           the answer-key address), a Question (pyqExamCode, pyqYear, pyqNumber), a QuestionVersion 1 with the options, the
--           answer (for a descriptive question the suggested answer as the explanation), the draft becomes 'approved' and points at
--           the new question. Like the automatic publisher (D-2026-12-02-02) it stamps PaperDraftMeta.autoPublishedAt, so the app
--           shows "Auto-checked from the official paper" and two different learners reporting it take it down again.
--           A draft that has no topic is mapped only when its exam has exactly ONE live topic (then that topic is unambiguous).
--           Every other draft without a topic is left alone and counted per exam at the end: SQL cannot place it.
--
-- WHAT IT NEVER DOES (the minimum safety rules; every excluded row is counted by reason in the result table)
--   * a question with no correct option / no answer (single choice must name exactly one answer that is one of the options);
--   * a question with an open learner report (received or triaged), or taken down by the automation (takenDownAt);
--   * rejected, flagged duplicate, retired or superseded rows, and a same-stem copy of something already live;
--   * empty lessons (no title, or a body under 40 characters), lessons with no source citation, a second published lesson on a topic;
--   * a reviewer's "needs changes" note (anything in reviewNote that is not this tooling's own marker);
--   * topics Desk retired on purpose (their code is not rNN-), so lessons and questions on them stay hidden;
--   * the old seed sets whose source says "(sample content, under review)" and the Expo Challenge set (CLAUDE.md section 11: never
--     seed SEED data as real; the Expo set is not a practice set);
--   * an official-paper question without its official source and answer-key address, a PYQ without exam, year and number;
--   * papers the crawler could not place on an exam (exam code ending '-other').
--
-- LABELS: reviewedBy stays empty, so the app keeps "Practice set, not official" on practice questions and "Auto-checked from the
-- official paper" on paper questions. "Report a mistake" keeps working. The optional attestation (PART C, near the end) is OFF.
--
-- The LAST statement is the result table (the SQL editor shows only the last result). Read it before you go on:
--   section "1 run"              what ran and its batch id (keep it: it is how you undo)
--   section "2 per exam"         live counts BEFORE and AFTER for every exam: topics, lessons, practice questions, PYQ questions,
--                                and what is still waiting
--   section "3 changed"          rows this run changed
--   section "4 excluded"         each exclusion reason with its count
--   section "5 paper drafts"     drafts left unconverted per exam and reason (most important: "no_topic")
--   section "6 notes"            facts worth knowing (for example author drafts that went live)
--   section "7 check"            sanity checks: every value must be 0
--
-- Written for PostgreSQL 15 (Supabase). Idempotent. Nothing is deleted.

-- ============================================================================================================================
-- PART A. The snapshot table: ids and old values of every row this file changes, so a batch can be reversed. RLS on, no client rights.
--    (The same table the r34 file made. If it exists, only the allowed table names are widened.)
-- ============================================================================================================================
CREATE TABLE IF NOT EXISTS "GoLiveSnapshot" (
  "id"        BIGSERIAL    NOT NULL,
  "batchId"   UUID         NOT NULL,
  "step"      TEXT         NOT NULL,   -- publish | attest
  "tableName" TEXT         NOT NULL,   -- Topic | Lesson | Question | QuestionVersion | PaperQuestionDraft | PaperDraftMeta
  "rowId"     UUID         NOT NULL,
  "oldValues" JSONB        NOT NULL,   -- the columns this file changed, as they were
  "newValues" JSONB        NOT NULL DEFAULT '{}'::jsonb,
  "changedAt" TIMESTAMPTZ  NOT NULL DEFAULT now(),
  "undoneAt"  TIMESTAMPTZ,
  CONSTRAINT "GoLiveSnapshot_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "GoLiveSnapshot_step_check" CHECK ("step" IN ('publish', 'attest'))
);
ALTER TABLE "GoLiveSnapshot" DROP CONSTRAINT IF EXISTS "GoLiveSnapshot_table_check";
ALTER TABLE "GoLiveSnapshot" ADD CONSTRAINT "GoLiveSnapshot_table_check"
  CHECK ("tableName" IN ('Topic', 'Lesson', 'Question', 'QuestionVersion', 'PaperQuestionDraft', 'PaperDraftMeta'));
CREATE UNIQUE INDEX IF NOT EXISTS "GoLiveSnapshot_row_key" ON "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId");
CREATE INDEX IF NOT EXISTS "GoLiveSnapshot_lookup_idx" ON "GoLiveSnapshot" ("tableName", "rowId");
ALTER TABLE "GoLiveSnapshot" ENABLE ROW LEVEL SECURITY;
DO $r35grants$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN
    REVOKE ALL ON TABLE "GoLiveSnapshot" FROM anon;
    REVOKE ALL ON SEQUENCE "GoLiveSnapshot_id_seq" FROM anon;
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "GoLiveSnapshot" FROM authenticated;
    REVOKE ALL ON SEQUENCE "GoLiveSnapshot_id_seq" FROM authenticated;
  END IF;
END $r35grants$;

-- ============================================================================================================================
-- PART B. THE PUBLISH. One block, one transaction: classify, snapshot, publish, record. Raises a plain message if a table is missing.
-- ============================================================================================================================
DO $r35$
DECLARE
  v_batch    uuid := gen_random_uuid();
  v_sql      text;
  v_before   jsonb;
  v_after    jsonb;
  v_excl     jsonb := '{}'::jsonb;
  v_notes    jsonb := '{}'::jsonb;
  v_left     jsonb;
  v_tbl      text;
  v_topics   bigint := 0;
  v_lessons  bigint := 0;
  v_questions bigint := 0;
  v_pyq      bigint := 0;
  v_conv     bigint := 0;
  v_mapped   bigint := 0;
  v_relinked bigint := 0;
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('heymey-go-live-publish'));

  -- 2.0 Preflight: stop before anything changes when an earlier SQL file is missing.
  FOREACH v_tbl IN ARRAY ARRAY['Topic','TopicExamTag','Lesson','Question','QuestionVersion','QuestionReport','Source','PaperQuestionDraft','PaperDraftMeta','AuditLog']
  LOOP
    IF to_regclass(format('public.%I', v_tbl)) IS NULL THEN
      RAISE EXCEPTION 'r35: table "%" is missing. Run the earlier SQL files first (010 and 022 for the papers tables).', v_tbl;
    END IF;
  END LOOP;
  IF (SELECT count(*) FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'PaperDraftMeta'
        AND column_name IN ('takenDownAt', 'autoPublishedAt', 'verifiedAt')) < 3 THEN
    RAISE EXCEPTION 'r35: "PaperDraftMeta" is missing a column (takenDownAt, autoPublishedAt, verifiedAt). Run 022_papers_auto.sql first.';
  END IF;

  -- 2.1 The per-exam live and waiting counts. The same text runs before and after, so the two columns are comparable.
  v_sql := $q$
    WITH tg AS (SELECT DISTINCT "topicId", "examCode" FROM "TopicExamTag"),
    ex AS (
      SELECT "examCode" AS exam FROM tg
      UNION SELECT "pyqExamCode" FROM "Question" WHERE "pyqExamCode" IS NOT NULL
      UNION SELECT "examCode" FROM "PaperQuestionDraft"
    ),
    tp AS (
      SELECT tg."examCode" AS exam,
             count(*) FILTER (WHERE t."retiredAt" IS NULL) AS live,
             count(*) FILTER (WHERE t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-') AS held
      FROM tg JOIN "Topic" t ON t."id" = tg."topicId" GROUP BY 1
    ),
    ls AS (
      SELECT tg."examCode" AS exam,
             count(*) FILTER (WHERE l."status" = 'published') AS live,
             count(*) FILTER (WHERE l."status" IN ('draft', 'in_review')) AS waiting
      FROM "Lesson" l JOIN tg ON tg."topicId" = l."topicId" GROUP BY 1
    ),
    qv AS (
      SELECT q."id", q."topicId", q."pyqExamCode",
             (q."status" = 'published' AND coalesce(v."status", '') = 'published') AS live,
             (q."status" IN ('draft', 'in_review') OR v."status" IN ('draft', 'in_review')) AS waiting
      FROM "Question" q LEFT JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
      WHERE q."status" IN ('draft', 'in_review', 'published')
    ),
    qn AS (
      SELECT tg."examCode" AS exam, count(*) FILTER (WHERE qv.live) AS live, count(*) FILTER (WHERE qv.waiting AND NOT qv.live) AS waiting
      FROM qv JOIN tg ON tg."topicId" = qv."topicId" WHERE qv."pyqExamCode" IS NULL GROUP BY 1
    ),
    qp AS (
      SELECT qv."pyqExamCode" AS exam, count(*) FILTER (WHERE qv.live) AS live, count(*) FILTER (WHERE qv.waiting AND NOT qv.live) AS waiting
      FROM qv WHERE qv."pyqExamCode" IS NOT NULL GROUP BY 1
    ),
    dr AS (
      SELECT d."examCode" AS exam,
             count(*) FILTER (WHERE m."topicId" IS NOT NULL) AS with_topic,
             count(*) FILTER (WHERE m."topicId" IS NULL) AS no_topic
      FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
      WHERE d."status" IN ('pending', 'approved') AND d."questionId" IS NULL GROUP BY 1
    )
    SELECT coalesce(jsonb_agg(jsonb_build_object(
             'exam', ex.exam,
             'topics', coalesce(tp.live, 0), 'lessons', coalesce(ls.live, 0), 'questions', coalesce(qn.live, 0), 'pyq', coalesce(qp.live, 0),
             'w_topics', coalesce(tp.held, 0), 'w_lessons', coalesce(ls.waiting, 0), 'w_questions', coalesce(qn.waiting, 0), 'w_pyq', coalesce(qp.waiting, 0),
             'w_drafts', coalesce(dr.with_topic, 0), 'w_drafts_no_topic', coalesce(dr.no_topic, 0)) ORDER BY ex.exam), '[]'::jsonb)
    FROM ex LEFT JOIN tp ON tp.exam = ex.exam LEFT JOIN ls ON ls.exam = ex.exam LEFT JOIN qn ON qn.exam = ex.exam
            LEFT JOIN qp ON qp.exam = ex.exam LEFT JOIN dr ON dr.exam = ex.exam
  $q$;
  EXECUTE v_sql INTO v_before;

  -- 2.2 Topics: held syllabus topics (code rNN-) go on the Study Map. Topics Desk retired on purpose (other codes) stay retired.
  DROP TABLE IF EXISTS pg_temp._r35_t;
  CREATE TEMP TABLE _r35_t ON COMMIT DROP AS
  SELECT t."id" FROM "Topic" t WHERE t."retiredAt" IS NOT NULL AND t."code" ~ '^r[0-9]+-';

  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'Topic', t."id", jsonb_build_object('retiredAt', t."retiredAt")
  FROM "Topic" t JOIN _r35_t p ON p."id" = t."id" WHERE t."retiredAt" IS NOT NULL;

  UPDATE "Topic" t SET "retiredAt" = NULL FROM _r35_t p WHERE t."id" = p."id" AND t."retiredAt" IS NOT NULL;
  GET DIAGNOSTICS v_topics = ROW_COUNT;

  -- 2.3 Lessons. One reason per row, or NULL when it may go live. The topic is on the map now (2.2).
  DROP TABLE IF EXISTS pg_temp._r35_l;
  CREATE TEMP TABLE _r35_l ON COMMIT DROP AS
  WITH c1 AS (
    SELECT l."id", l."topicId", l."version",
      CASE
        WHEN t."id" IS NULL THEN 'topic_missing'
        WHEN t."retiredAt" IS NOT NULL THEN 'topic_retired_by_desk'
        WHEN l."reviewNote" IS NOT NULL AND l."reviewNote" !~ '^(bulk-|r33-official-pyq$|r34-go-live$|r35-publish-all$)' THEN 'reviewer_note_or_taken_down'
        WHEN l."sourceCitation" ~* 'sample content' THEN 'sample_seed_content'
        WHEN length(btrim(l."title")) = 0 OR length(btrim(l."bodyMarkdown")) < 40 THEN 'empty_lesson'
        WHEN length(btrim(l."sourceCitation")) = 0 THEN 'no_source_citation'
        WHEN EXISTS (SELECT 1 FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published') THEN 'topic_already_has_published_lesson'
      END AS reason1
    FROM "Lesson" l LEFT JOIN "Topic" t ON t."id" = l."topicId"
    WHERE l."status" IN ('draft', 'in_review')
  ), c2 AS (
    SELECT c1.*, row_number() OVER (PARTITION BY c1."topicId" ORDER BY (c1.reason1 IS NULL) DESC, c1."version" DESC, c1."id") AS rn FROM c1
  )
  SELECT c2."id", coalesce(c2.reason1, CASE WHEN c2.rn > 1 THEN 'older_version_of_same_topic' END) AS reason FROM c2;

  v_excl := v_excl || coalesce((SELECT jsonb_object_agg('lessons: ' || reason, n) FROM (SELECT reason, count(*) AS n FROM _r35_l WHERE reason IS NOT NULL GROUP BY 1) z), '{}'::jsonb);

  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'Lesson', l."id",
         jsonb_build_object('status', l."status", 'publishedAt', l."publishedAt", 'reviewedBy', l."reviewedBy", 'reviewNote', l."reviewNote", 'updatedAt', l."updatedAt")
  FROM "Lesson" l JOIN _r35_l p ON p."id" = l."id" AND p.reason IS NULL WHERE l."status" IN ('draft', 'in_review');

  v_notes := v_notes || jsonb_build_object('lessons_by_author_draft_published',
    (SELECT count(*) FROM "Lesson" l JOIN _r35_l p ON p."id" = l."id" AND p.reason IS NULL WHERE l."status" = 'draft' AND l."createdBy" IS NOT NULL));

  UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = coalesce(l."publishedAt", now()), "updatedAt" = now(), "reviewNote" = 'r35-publish-all'
  FROM _r35_l p WHERE l."id" = p."id" AND p.reason IS NULL AND l."status" IN ('draft', 'in_review');
  GET DIAGNOSTICS v_lessons = ROW_COUNT;

  -- 2.4 Questions that already exist (practice questions and PYQ rows). Current version only.
  DROP TABLE IF EXISTS pg_temp._r35_q;
  CREATE TEMP TABLE _r35_q ON COMMIT DROP AS
  WITH cur AS (
    SELECT q."id", q."topicId", q."kind"::text AS kind, q."language", q."status" AS q_status, q."reviewNote", q."createdBy", q."createdAt",
           q."pyqExamCode", q."pyqYear", q."pyqNumber", q."pyqPaperCode",
           v."id" AS version_id, v."status" AS v_status, v."stem", v."options", coalesce(v."correctOptionIds", ARRAY[]::text[]) AS correct_ids,
           v."explanationMarkdown", v."sourceId",
           s."kind" AS s_kind, s."url" AS s_url, s."citation" AS s_citation, s."setName" AS s_set, s."answerKeySource", s."retrievedAt",
           btrim(regexp_replace(lower(coalesce(v."stem", '')), '[^a-z0-9஀-௿]+', ' ', 'g')) AS norm
    FROM "Question" q
    JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
    LEFT JOIN "Source" s ON s."id" = v."sourceId"
    WHERE q."status" IN ('draft', 'in_review', 'published') AND v."status" IN ('draft', 'in_review', 'published')
  ), c0 AS (
    SELECT cur.*,
           (SELECT coalesce(array_agg(e ->> 'id'), ARRAY[]::text[]) FROM jsonb_array_elements(CASE WHEN jsonb_typeof(cur."options") = 'array' THEN cur."options" ELSE '[]'::jsonb END) e) AS opt_ids,
           CASE WHEN jsonb_typeof(cur."options") = 'array' THEN jsonb_array_length(cur."options") ELSE 0 END AS opt_n
    FROM cur
  ), c00 AS (
    SELECT c0.*,
           (CASE WHEN c0.kind = 'single_choice' THEN cardinality(c0.correct_ids) = 1 AND c0.opt_n >= 2 AND c0.correct_ids <@ c0.opt_ids
                 WHEN c0.kind = 'multi_choice' THEN cardinality(c0.correct_ids) > 0 AND c0.opt_n >= 2 AND c0.correct_ids <@ c0.opt_ids
                 WHEN c0.kind = 'numeric' THEN cardinality(c0.correct_ids) > 0
                 ELSE length(btrim(coalesce(c0."explanationMarkdown", ''))) > 0 OR c0."answerKeySource" IS NOT NULL END) AS has_answer
    FROM c0
  ), ranked AS (
    SELECT c00."id",
           row_number() OVER (
             PARTITION BY coalesce(c00."pyqExamCode" || ':' || c00."pyqYear"::text || ':' || coalesce(c00."pyqPaperCode", ''), c00."topicId"::text), c00.kind, c00."language", c00.norm
             ORDER BY (c00.q_status = 'published' AND c00.v_status = 'published') DESC, c00.has_answer DESC, c00."createdAt", c00."id") AS rn
    FROM c00 WHERE c00.norm <> ''
  ), c1 AS (
    SELECT c00.*, coalesce(r.rn, 1) AS rn, t."id" AS topic_row, t."retiredAt" AS topic_retired,
           d."status" AS draft_status, m."takenDownAt", m."duplicateOfId"
    FROM c00 LEFT JOIN ranked r ON r."id" = c00."id"
    LEFT JOIN "Topic" t ON t."id" = c00."topicId"
    LEFT JOIN "PaperQuestionDraft" d ON d."questionId" = c00."id"
    LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
    WHERE c00.q_status <> 'published' OR c00.v_status <> 'published'
  )
  SELECT c1."id", c1.version_id, c1."pyqExamCode" IS NOT NULL AS is_pyq,
         CASE
           WHEN c1.topic_row IS NULL THEN 'topic_missing'
           WHEN c1.topic_retired IS NOT NULL THEN 'topic_retired_by_desk'
           WHEN EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = c1."id" AND r."status" IN ('received', 'triaged')) THEN 'open_learner_report'
           WHEN c1."takenDownAt" IS NOT NULL THEN 'taken_down_by_automation'
           WHEN c1.draft_status = 'rejected' THEN 'paper_draft_rejected'
           WHEN c1."duplicateOfId" IS NOT NULL OR c1.rn > 1 THEN 'flagged_duplicate'
           WHEN c1."reviewNote" IS NOT NULL AND c1."reviewNote" !~ '^(bulk-|r33-official-pyq$|r34-go-live$|r35-publish-all$)' THEN 'reviewer_note_or_taken_down'
           WHEN c1.s_citation ~* 'sample content' OR c1.s_set IS NOT NULL THEN 'sample_seed_or_expo_set'
           WHEN length(btrim(c1."stem")) = 0 THEN 'empty_stem'
           WHEN NOT c1.has_answer THEN CASE WHEN c1.kind IN ('descriptive', 'numeric') THEN 'no_answer' ELSE 'no_correct_option' END
           WHEN c1."pyqExamCode" LIKE '%-other' THEN 'exam_unplaced'
           WHEN c1."pyqExamCode" IS NOT NULL AND (c1."pyqYear" IS NULL OR c1."pyqNumber" IS NULL) THEN 'pyq_facts_incomplete'
           WHEN c1."pyqExamCode" IS NOT NULL AND (c1.s_kind IS DISTINCT FROM 'pyq' OR c1.s_url IS NULL OR c1."answerKeySource" IS NULL OR c1."retrievedAt" IS NULL) THEN 'pyq_no_official_source'
           WHEN c1."pyqExamCode" IS NULL AND c1."sourceId" IS NULL THEN 'no_source'
         END AS reason
  FROM c1;

  v_excl := v_excl || coalesce((SELECT jsonb_object_agg(CASE WHEN is_pyq THEN 'pyq questions: ' ELSE 'questions: ' END || reason, n)
                                FROM (SELECT is_pyq, reason, count(*) AS n FROM _r35_q WHERE reason IS NOT NULL GROUP BY 1, 2) z), '{}'::jsonb);

  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'QuestionVersion', v."id", jsonb_build_object('status', v."status", 'publishedAt', v."publishedAt", 'reviewedBy', v."reviewedBy")
  FROM "QuestionVersion" v JOIN _r35_q p ON p.version_id = v."id" AND p.reason IS NULL WHERE v."status" IN ('draft', 'in_review');

  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'Question', q."id", jsonb_build_object('status', q."status", 'reviewNote', q."reviewNote")
  FROM "Question" q JOIN _r35_q p ON p."id" = q."id" AND p.reason IS NULL WHERE q."status" IN ('draft', 'in_review');

  v_notes := v_notes || jsonb_build_object('questions_by_author_draft_published',
    (SELECT count(*) FROM "Question" q JOIN _r35_q p ON p."id" = q."id" AND p.reason IS NULL WHERE q."status" = 'draft' AND q."createdBy" IS NOT NULL));

  UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = coalesce(v."publishedAt", now())
  FROM _r35_q p WHERE v."id" = p.version_id AND p.reason IS NULL AND v."status" IN ('draft', 'in_review');

  UPDATE "Question" q SET "status" = 'published', "reviewNote" = 'r35-publish-all'
  FROM _r35_q p WHERE q."id" = p."id" AND p.reason IS NULL AND q."status" IN ('draft', 'in_review');

  SELECT count(*) FILTER (WHERE NOT p.is_pyq), count(*) FILTER (WHERE p.is_pyq)
    INTO v_questions, v_pyq
  FROM "GoLiveSnapshot" s JOIN _r35_q p ON p.version_id = s."rowId"
  WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'QuestionVersion';

  -- 2.5 Official-paper drafts become live Question rows (what Desk approval does). A draft needs a topic: its own, or the only live
  --     topic of its exam. Without one it stays a draft and is counted per exam.
  DROP TABLE IF EXISTS pg_temp._r35_d;
  CREATE TEMP TABLE _r35_d ON COMMIT DROP AS
  WITH base AS (
    SELECT d."id", d."examCode", d."year", d."questionNo", d."stem", d."options", d."correctOptionId", d."answerKeySource", d."sourceUrl", d."sourceTitle",
           d."retrievedAt", d."kind", d."suggestedAnswer", d."suggestedAnswerSource", d."status",
           m."draftId" IS NOT NULL AS has_meta, m."topicId" AS meta_topic, m."takenDownAt", m."duplicateOfId",
           btrim(regexp_replace(lower(coalesce(d."stem", '')), '[^a-z0-9஀-௿]+', ' ', 'g')) AS norm
    FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
    WHERE d."status" IN ('pending', 'approved') AND d."questionId" IS NULL
  ), single AS (
    SELECT x."examCode", (array_agg(t."id"))[1] AS topic_id
    FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" AND t."retiredAt" IS NULL
    GROUP BY x."examCode" HAVING count(DISTINCT t."id") = 1
  ), c1 AS (
    SELECT base.*, coalesce(base.meta_topic, single.topic_id) AS topic_id, (base.meta_topic IS NULL AND single.topic_id IS NOT NULL AND base.has_meta) AS by_single
    FROM base LEFT JOIN single ON single."examCode" = base."examCode"
  ), c2 AS (
    SELECT c1.*, t."id" AS topic_row, t."retiredAt" AS topic_retired,
           (SELECT coalesce(array_agg(e ->> 'id'), ARRAY[]::text[]) FROM jsonb_array_elements(CASE WHEN jsonb_typeof(c1."options") = 'array' THEN c1."options" ELSE '[]'::jsonb END) e) AS opt_ids,
           EXISTS (SELECT 1 FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
                   WHERE q."pyqExamCode" = c1."examCode" AND q."pyqYear" IS NOT DISTINCT FROM c1."year" AND q."status" IN ('draft', 'in_review', 'published')
                     AND btrim(regexp_replace(lower(coalesce(v."stem", '')), '[^a-z0-9஀-௿]+', ' ', 'g')) = c1.norm AND c1.norm <> '') AS dup_existing
    FROM c1 LEFT JOIN "Topic" t ON t."id" = c1.topic_id
  ), c3 AS (
    SELECT c2.*,
      CASE
        WHEN NOT c2.has_meta OR c2.topic_id IS NULL THEN 'no_topic'
        WHEN c2.topic_row IS NULL OR c2.topic_retired IS NOT NULL THEN 'topic_not_live'
        WHEN c2."takenDownAt" IS NOT NULL THEN 'taken_down_by_automation'
        WHEN c2."duplicateOfId" IS NOT NULL THEN 'flagged_duplicate'
        WHEN c2."examCode" LIKE '%-other' THEN 'exam_unplaced'
        WHEN length(btrim(c2."stem")) = 0 THEN 'empty_stem'
        WHEN c2."year" IS NULL THEN 'pyq_facts_incomplete'
        WHEN c2."kind" = 'descriptive' AND length(btrim(coalesce(c2."suggestedAnswer", ''))) = 0 THEN 'no_answer'
        WHEN c2."kind" <> 'descriptive' AND c2."correctOptionId" IS NULL THEN 'no_answer'
        WHEN c2."kind" <> 'descriptive' AND (jsonb_array_length(CASE WHEN jsonb_typeof(c2."options") = 'array' THEN c2."options" ELSE '[]'::jsonb END) < 2 OR NOT (c2."correctOptionId" = ANY (c2.opt_ids))) THEN 'no_correct_option'
        WHEN c2."kind" = 'descriptive' AND c2."suggestedAnswerSource" IS NULL THEN 'no_official_answer_key'
        WHEN c2."kind" <> 'descriptive' AND c2."answerKeySource" IS NULL THEN 'no_official_answer_key'
        WHEN c2.dup_existing THEN 'duplicate_of_existing_question'
      END AS reason1
    FROM c2
  ), c4 AS (
    SELECT c3.*, row_number() OVER (PARTITION BY c3."examCode", c3."year", c3.norm ORDER BY (c3.reason1 IS NULL) DESC, c3.has_meta DESC, c3."id") AS rn
    FROM c3
  )
  SELECT c4."id", c4."examCode", c4.topic_id, c4.by_single, coalesce(c4.reason1, CASE WHEN c4.norm <> '' AND c4.rn > 1 THEN 'duplicate_in_papers' END) AS reason
  FROM c4;

  v_left := coalesce((SELECT jsonb_agg(jsonb_build_object('exam', "examCode", 'reason', reason, 'n', n) ORDER BY "examCode", reason)
                      FROM (SELECT "examCode", reason, count(*) AS n FROM _r35_d WHERE reason IS NOT NULL GROUP BY 1, 2) z), '[]'::jsonb);

  DROP TABLE IF EXISTS pg_temp._r35_dm;
  CREATE TEMP TABLE _r35_dm ON COMMIT DROP AS
  SELECT d."id" AS draft_id, d.topic_id, d.by_single, gen_random_uuid() AS question_id, gen_random_uuid() AS version_id, gen_random_uuid() AS source_id
  FROM _r35_d d WHERE d.reason IS NULL;

  -- snapshot of the drafts and their review facts BEFORE they change
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'PaperQuestionDraft', d."id",
         jsonb_build_object('status', d."status", 'reviewedAt', d."reviewedAt", 'reviewNote', d."reviewNote", 'reviewedBy', d."reviewedBy", 'questionId', d."questionId")
  FROM "PaperQuestionDraft" d JOIN _r35_dm p ON p.draft_id = d."id";
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'PaperDraftMeta', m."draftId",
         jsonb_build_object('topicId', m."topicId", 'mapConfidence', m."mapConfidence", 'mapMethod', m."mapMethod", 'autoPublishedAt', m."autoPublishedAt", 'takenDownAt', m."takenDownAt")
  FROM "PaperDraftMeta" m JOIN _r35_dm p ON p.draft_id = m."draftId";

  -- the learner question, built like publishAsQuestion: Source, Question, QuestionVersion 1
  INSERT INTO "Source" ("id", "citation", "url", "kind", "answerKeySource", "retrievedAt")
  SELECT p.source_id, d."sourceTitle", d."sourceUrl", 'pyq',
         CASE WHEN d."kind" = 'descriptive' THEN d."suggestedAnswerSource" ELSE d."answerKeySource" END, d."retrievedAt"
  FROM "PaperQuestionDraft" d JOIN _r35_dm p ON p.draft_id = d."id";

  INSERT INTO "Question" ("id", "topicId", "kind", "status", "pyqExamCode", "pyqYear", "pyqNumber", "reviewNote")
  SELECT p.question_id, p.topic_id, (CASE WHEN d."kind" = 'descriptive' THEN 'descriptive' ELSE 'single_choice' END)::"QuestionKind", 'published',
         d."examCode", d."year", d."questionNo", 'r35-publish-all'
  FROM "PaperQuestionDraft" d JOIN _r35_dm p ON p.draft_id = d."id";

  INSERT INTO "QuestionVersion" ("id", "questionId", "version", "stem", "options", "correctOptionIds", "explanationMarkdown", "sourceId", "status", "reviewedBy", "publishedAt")
  SELECT p.version_id, p.question_id, 1, d."stem", coalesce(d."options", '[]'::jsonb),
         CASE WHEN d."correctOptionId" IS NOT NULL THEN ARRAY[d."correctOptionId"] ELSE ARRAY[]::text[] END,
         CASE WHEN d."kind" = 'descriptive' THEN coalesce(d."suggestedAnswer", '') ELSE '' END,
         p.source_id, 'published', NULL, now()
  FROM "PaperQuestionDraft" d JOIN _r35_dm p ON p.draft_id = d."id";

  -- Created rows are snapshotted too. Their "old" state is the hidden state (in_review), which is what a take-down leaves, so
  -- the undo file hides them again and a later run can publish them again.
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'Question', p.question_id, jsonb_build_object('status', 'in_review', 'reviewNote', NULL, 'createdByBatch', true)
  FROM _r35_dm p;
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'QuestionVersion', p.version_id, jsonb_build_object('status', 'in_review', 'publishedAt', NULL, 'reviewedBy', NULL, 'createdByBatch', true)
  FROM _r35_dm p;

  UPDATE "PaperQuestionDraft" d
  SET "status" = 'approved', "reviewedAt" = now(), "reviewNote" = 'r35-publish-all', "questionId" = p.question_id, "updatedAt" = now()
  FROM _r35_dm p WHERE d."id" = p.draft_id AND d."questionId" IS NULL;
  GET DIAGNOSTICS v_conv = ROW_COUNT;

  UPDATE "PaperDraftMeta" m
  SET "topicId" = p.topic_id,
      "mapMethod" = CASE WHEN p.by_single THEN 'r35-single-topic' ELSE m."mapMethod" END,
      "autoPublishedAt" = now(), "takenDownAt" = NULL, "updatedAt" = now()
  FROM _r35_dm p WHERE m."draftId" = p.draft_id;
  SELECT count(*) INTO v_mapped FROM _r35_dm WHERE by_single;

  -- 2.6 A draft still "pending" (or approved with no note) whose question is live again and was not taken down (a run after an undo):
  --     mark it approved and carry the batch marker, so the attestation and the undo find it.
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues")
  SELECT v_batch, 'publish', 'PaperQuestionDraft', d."id",
         jsonb_build_object('status', d."status", 'reviewedAt', d."reviewedAt", 'reviewNote', d."reviewNote", 'reviewedBy', d."reviewedBy", 'questionId', d."questionId")
  FROM "PaperQuestionDraft" d JOIN "Question" q ON q."id" = d."questionId" AND q."status" = 'published' AND q."reviewNote" = 'r35-publish-all'
  JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
  WHERE (d."status" = 'pending' OR (d."status" = 'approved' AND d."reviewNote" IS NULL)) AND m."takenDownAt" IS NULL
  ON CONFLICT DO NOTHING;
  UPDATE "PaperQuestionDraft" d SET "status" = 'approved', "reviewedAt" = coalesce(d."reviewedAt", now()), "reviewNote" = 'r35-publish-all', "updatedAt" = now()
  FROM "Question" q, "PaperDraftMeta" m
  WHERE q."id" = d."questionId" AND q."status" = 'published' AND q."reviewNote" = 'r35-publish-all' AND m."draftId" = d."id"
    AND (d."status" = 'pending' OR (d."status" = 'approved' AND d."reviewNote" IS NULL)) AND m."takenDownAt" IS NULL;
  GET DIAGNOSTICS v_relinked = ROW_COUNT;

  -- 2.7 After counts, the record, the audit row.
  EXECUTE v_sql INTO v_after;

  INSERT INTO "AuditLog" ("actorId", "actorRole", "action", "target", "after", "severity")
  VALUES (NULL, 'SYSTEM', 'content.go_live_sql', 'batch:' || v_batch::text,
          jsonb_build_object('marker', 'r35-publish-all', 'batch', v_batch,
            'topics', v_topics, 'lessons', v_lessons, 'questions', v_questions, 'pyq_questions', v_pyq,
            'drafts_converted', v_conv, 'drafts_mapped_by_single_topic', v_mapped, 'drafts_re_approved', v_relinked,
            'before', v_before, 'after', v_after, 'excluded', v_excl, 'notes', v_notes, 'drafts_left', v_left),
          'notice');

  PERFORM set_config('r35.batch', v_batch::text, false);
END
$r35$;

-- ============================================================================================================================
-- PART C. OPTIONAL ATTESTATION. OFF. The whole block below is one block comment; nothing in it runs. To switch it on, delete the
--    opening comment mark at the start of the line that reads ATTEST-START and the closing comment mark at the end of the line
--    that reads ATTEST-END, and put a real staff email in the first line of the block.
--    What it does: sets "reviewedBy" to that staff user on the lessons and question versions that r35 published, and
--    "verifiedAt" / "verifiedBy" on their paper drafts. In the app that means VERIFIED: the labels "Practice set, not official" and
--    "Auto-checked from the official paper" disappear. It records a statement the founder makes ("the team reviewed these in
--    Desk"); it reviews nothing. Use it only if that is true for these rows. The old values go to "GoLiveSnapshot" (step 'attest'),
--    an "AuditLog" row is written, and r35_publish_everything_undo.sql reverses it. The person must be active Desk staff with the
--    role ADMIN, REVIEWER or PUBLISHER; a wrong email stops the block before it changes anything.
--    To attest later, run only this block (uncommented) in its own paste.
-- ============================================================================================================================
/* ATTEST-START
DO $r35attest$
DECLARE
  v_email text := 'reviewer@example.invalid';   -- EDIT: the staff member's email
  v_user  uuid;
  v_batch uuid := gen_random_uuid();
BEGIN
  SELECT us."id" INTO v_user FROM "User" us WHERE lower(us."email") = lower(btrim(v_email)) AND us."deletedAt" IS NULL;
  IF v_user IS NULL THEN RAISE EXCEPTION 'r35 attest: no user has the email %', v_email; END IF;
  IF NOT EXISTS (SELECT 1 FROM "RoleAssignment" ra WHERE ra."userId" = v_user AND ra."revokedAt" IS NULL AND ra."role" IN ('ADMIN', 'REVIEWER', 'PUBLISHER')) THEN
    RAISE EXCEPTION 'r35 attest: % is not active Desk staff with the role ADMIN, REVIEWER or PUBLISHER', v_email;
  END IF;
  IF to_regclass('public."StaffAccess"') IS NOT NULL AND EXISTS (SELECT 1 FROM "StaffAccess" sa WHERE sa."userId" = v_user) THEN
    RAISE EXCEPTION 'r35 attest: % has been switched off in Desk', v_email;
  END IF;

  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues", "newValues")
  SELECT v_batch, 'attest', 'Lesson', l."id", jsonb_build_object('reviewedBy', NULL), jsonb_build_object('reviewedBy', v_user)
  FROM "Lesson" l WHERE l."status" = 'published' AND l."reviewNote" = 'r35-publish-all' AND l."reviewedBy" IS NULL;
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues", "newValues")
  SELECT v_batch, 'attest', 'QuestionVersion', v."id", jsonb_build_object('reviewedBy', NULL), jsonb_build_object('reviewedBy', v_user)
  FROM "QuestionVersion" v JOIN "Question" q ON q."id" = v."questionId" AND q."currentVersion" = v."version"
  WHERE q."status" = 'published' AND q."reviewNote" = 'r35-publish-all' AND v."status" = 'published' AND v."reviewedBy" IS NULL;
  INSERT INTO "GoLiveSnapshot" ("batchId", "step", "tableName", "rowId", "oldValues", "newValues")
  SELECT v_batch, 'attest', 'PaperDraftMeta', m."draftId", jsonb_build_object('verifiedAt', m."verifiedAt", 'verifiedBy', m."verifiedBy"), jsonb_build_object('verifiedBy', v_user)
  FROM "PaperDraftMeta" m JOIN "PaperQuestionDraft" d ON d."id" = m."draftId" AND d."reviewNote" = 'r35-publish-all' AND d."status" = 'approved'
  WHERE m."verifiedAt" IS NULL;

  UPDATE "Lesson" l SET "reviewedBy" = v_user, "updatedAt" = now()
  FROM "GoLiveSnapshot" s WHERE s."batchId" = v_batch AND s."step" = 'attest' AND s."tableName" = 'Lesson' AND s."rowId" = l."id";
  UPDATE "QuestionVersion" v SET "reviewedBy" = v_user
  FROM "GoLiveSnapshot" s WHERE s."batchId" = v_batch AND s."step" = 'attest' AND s."tableName" = 'QuestionVersion' AND s."rowId" = v."id";
  UPDATE "PaperDraftMeta" m SET "verifiedAt" = now(), "verifiedBy" = v_user, "updatedAt" = now()
  FROM "GoLiveSnapshot" s WHERE s."batchId" = v_batch AND s."step" = 'attest' AND s."tableName" = 'PaperDraftMeta' AND s."rowId" = m."draftId";

  INSERT INTO "AuditLog" ("actorId", "actorRole", "action", "target", "after", "severity")
  VALUES (NULL, 'SYSTEM', 'content.go_live_attest', 'batch:' || v_batch::text,
          jsonb_build_object('marker', 'r35-publish-all', 'attestEmail', v_email,
            'rows', (SELECT count(*) FROM "GoLiveSnapshot" WHERE "batchId" = v_batch AND "step" = 'attest')), 'notice');
END
$r35attest$;
ATTEST-END */

-- ============================================================================================================================
-- PART D. THE RESULT TABLE (always the last statement). Columns: section, exam, item, before_n, after_n.
-- ============================================================================================================================
WITH run AS (
  SELECT a."after" AS j, a."target" AS target
  FROM "AuditLog" a
  WHERE a."action" = 'content.go_live_sql' AND a."after" ->> 'marker' = 'r35-publish-all'
    AND (nullif(current_setting('r35.batch', true), '') IS NULL OR a."target" = 'batch:' || current_setting('r35.batch', true))
  ORDER BY a."id" DESC LIMIT 1
),
b AS (
  SELECT * FROM jsonb_to_recordset((SELECT j -> 'before' FROM run))
    AS x(exam text, topics bigint, lessons bigint, questions bigint, pyq bigint, w_topics bigint, w_lessons bigint, w_questions bigint, w_pyq bigint, w_drafts bigint, w_drafts_no_topic bigint)
),
a AS (
  SELECT * FROM jsonb_to_recordset((SELECT j -> 'after' FROM run))
    AS x(exam text, topics bigint, lessons bigint, questions bigint, pyq bigint, w_topics bigint, w_lessons bigint, w_questions bigint, w_pyq bigint, w_drafts bigint, w_drafts_no_topic bigint)
),
pe AS (
  SELECT coalesce(a.exam, b.exam) AS exam,
         b.topics AS b_topics, a.topics AS a_topics, b.lessons AS b_lessons, a.lessons AS a_lessons, b.questions AS b_questions, a.questions AS a_questions, b.pyq AS b_pyq, a.pyq AS a_pyq,
         b.w_topics AS bw_topics, a.w_topics AS aw_topics, b.w_lessons AS bw_lessons, a.w_lessons AS aw_lessons, b.w_questions AS bw_questions, a.w_questions AS aw_questions,
         b.w_pyq AS bw_pyq, a.w_pyq AS aw_pyq, b.w_drafts AS bw_drafts, a.w_drafts AS aw_drafts, b.w_drafts_no_topic AS bw_nt, a.w_drafts_no_topic AS aw_nt
  FROM a FULL JOIN b ON b.exam = a.exam
),
per_exam AS (
  SELECT '2 per exam' AS section, pe.exam, m.item, m.bn, m.an, m.o
  FROM pe CROSS JOIN LATERAL (VALUES
    (1, 'live: topics on the Study Map', pe.b_topics, pe.a_topics),
    (2, 'live: lessons', pe.b_lessons, pe.a_lessons),
    (3, 'live: practice questions', pe.b_questions, pe.a_questions),
    (4, 'live: previous-year (PYQ) questions', pe.b_pyq, pe.a_pyq),
    (5, 'still waiting: held topics', pe.bw_topics, pe.aw_topics),
    (6, 'still waiting: lessons in draft or in review', pe.bw_lessons, pe.aw_lessons),
    (7, 'still waiting: practice questions', pe.bw_questions, pe.aw_questions),
    (8, 'still waiting: PYQ questions', pe.bw_pyq, pe.aw_pyq),
    (9, 'still waiting: paper drafts with a topic', pe.bw_drafts, pe.aw_drafts),
    (10, 'still waiting: paper drafts with NO topic', pe.bw_nt, pe.aw_nt)
  ) AS m(o, item, bn, an)
),
totals AS (
  SELECT '2 per exam' AS section, 'ALL EXAMS (sum; a shared topic counts once per exam)' AS exam, item, sum(bn)::bigint AS bn, sum(an)::bigint AS an, o FROM per_exam GROUP BY item, o
),
parts AS (
  SELECT section, exam, item, bn, an, 0 AS o1, o AS o2 FROM totals
  UNION ALL SELECT section, exam, item, bn, an, 1, o FROM per_exam

  UNION ALL SELECT '1 run', '-', 'APPLIED (nothing is left in preview). batch ' || (SELECT j ->> 'batch' FROM run) || ' | marker r35-publish-all | keep this id for the undo', NULL, NULL, 0, 0
  UNION ALL SELECT '3 changed', '-', 'topics put on the Study Map', NULL, (SELECT (j ->> 'topics')::bigint FROM run), 0, 1
  UNION ALL SELECT '3 changed', '-', 'lessons published', NULL, (SELECT (j ->> 'lessons')::bigint FROM run), 0, 2
  UNION ALL SELECT '3 changed', '-', 'practice questions published', NULL, (SELECT (j ->> 'questions')::bigint FROM run), 0, 3
  UNION ALL SELECT '3 changed', '-', 'existing PYQ questions published', NULL, (SELECT (j ->> 'pyq_questions')::bigint FROM run), 0, 4
  UNION ALL SELECT '3 changed', '-', 'paper drafts turned into live PYQ questions', NULL, (SELECT (j ->> 'drafts_converted')::bigint FROM run), 0, 5
  UNION ALL SELECT '3 changed', '-', '  of which mapped to the only topic of their exam', NULL, (SELECT (j ->> 'drafts_mapped_by_single_topic')::bigint FROM run), 0, 6
  UNION ALL SELECT '3 changed', '-', 'paper drafts marked approved again (question was live already)', NULL, (SELECT (j ->> 'drafts_re_approved')::bigint FROM run), 0, 7

  UNION ALL SELECT '4 excluded', '-', e.key, NULL, e.value::bigint, 0, row_number() OVER (ORDER BY e.key)
    FROM run, LATERAL jsonb_each_text(run.j -> 'excluded') e
  UNION ALL SELECT '5 paper drafts left', d.exam, d.reason, NULL, d.n, 0, row_number() OVER (ORDER BY d.exam, d.reason)
    FROM run, LATERAL jsonb_to_recordset(run.j -> 'drafts_left') AS d(exam text, reason text, n bigint)
  UNION ALL SELECT '6 notes', '-', e.key || ' (published; not an exclusion)', NULL, e.value::bigint, 0, row_number() OVER (ORDER BY e.key)
    FROM run, LATERAL jsonb_each_text(run.j -> 'notes') e

  UNION ALL SELECT '7 check', '-', 'published lessons with an empty body', NULL, (SELECT count(*) FROM "Lesson" WHERE "status" = 'published' AND length(btrim("bodyMarkdown")) = 0), 0, 1
  UNION ALL SELECT '7 check', '-', 'published questions whose current version is not published', NULL,
    (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" WHERE q."status" = 'published' AND v."status" <> 'published'), 0, 2
  UNION ALL SELECT '7 check', '-', 'questions marked r35 that are not live', NULL,
    (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" WHERE q."reviewNote" = 'r35-publish-all' AND (q."status" <> 'published' OR v."status" <> 'published')), 0, 3
  UNION ALL SELECT '7 check', '-', 'lessons marked r35 that are not published', NULL, (SELECT count(*) FROM "Lesson" WHERE "reviewNote" = 'r35-publish-all' AND "status" <> 'published'), 0, 4
  UNION ALL SELECT '7 check', '-', 'live single-choice questions without exactly one answer', NULL,
    (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
      WHERE q."status" = 'published' AND q."kind" = 'single_choice' AND coalesce(cardinality(v."correctOptionIds"), 0) <> 1), 0, 5
  UNION ALL SELECT '7 check', '-', 'topics with two published lessons', NULL,
    (SELECT count(*) FROM (SELECT "topicId" FROM "Lesson" WHERE "status" = 'published' GROUP BY 1 HAVING count(*) > 1) d), 0, 6
  UNION ALL SELECT '7 check', '-', 'marked questions with an open report or an automation take-down', NULL,
    (SELECT count(*) FROM "Question" q WHERE q."reviewNote" = 'r35-publish-all' AND (
       EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id" AND r."status" IN ('received', 'triaged'))
       OR EXISTS (SELECT 1 FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id" WHERE d."questionId" = q."id" AND m."takenDownAt" IS NOT NULL))), 0, 7
  UNION ALL SELECT '7 check', '-', 'live PYQ questions without a source row', NULL,
    (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
      WHERE q."status" = 'published' AND q."pyqExamCode" IS NOT NULL AND v."sourceId" IS NULL), 0, 8
)
SELECT section, exam, item, bn AS before_n, an AS after_n
FROM parts
ORDER BY section, o1, exam, o2, item;
