-- r33_publish_official_pyq.sql: FOUNDER ACTION, safe to run again. Run in Supabase SQL editor (staging first, then production).
--
-- WHY THE PYQ VAULT IS EMPTY: the vault lists a question only when ALL of these hold (PrismaPracticeContentStore.pyqPage):
--   Question.status = 'published', at least one QuestionVersion.status = 'published', Question.pyqExamCode = the learner's exam
--   and Question.pyqYear is set. Official papers do not arrive as Question rows. They arrive as PaperQuestionDraft rows
--   (status 'pending'). A Question row is only created when a draft is approved (Desk > Paper questions > "Approve all
--   auto-checked", or one by one) AND the draft has a topic (PaperDraftMeta.topicId). An approved draft with no topic stays
--   "approved but not live". Block 1 shows which of these is your case.
--
-- WHAT THIS FILE DOES (block 2): publishes only Question rows that already carry official-paper facts and are stuck in draft /
-- in_review: exam code, year and question number set; a source of kind 'pyq' with its URL and an answer-key source; a single-choice
-- style question with a correct option. It skips anything a learner report took down (open reports, or taken down by the
-- automation) and anything with no official answer. reviewedBy stays empty, so the app keeps the label "Auto-checked from the
-- official paper" / unverified; staff verify later in Desk (Automation log, bulk undo). Marker: reviewNote = 'r33-official-pyq'.
--
-- WHAT IT CANNOT DO: create Question rows from drafts that are still 'pending' (a person must approve them in Desk) or that have
-- no topic (Desk > Ops > Content coverage / Unplaced, or let the daily map job tag the topic). Block 1 counts them.

-- 1. DIAGNOSTICS (read only).
SELECT 'question' AS what, coalesce("status", '-') AS status, count(*) AS n
FROM "Question" WHERE "pyqExamCode" IS NOT NULL GROUP BY 2
UNION ALL
SELECT 'question_current_version', v."status", count(*)
FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
WHERE q."pyqExamCode" IS NOT NULL GROUP BY 2
UNION ALL
SELECT 'paper_draft', "status", count(*) FROM "PaperQuestionDraft" GROUP BY 2
UNION ALL
SELECT 'paper_draft_pending_auto_checked', 'pending', count(*)
FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked'
UNION ALL
SELECT 'paper_draft_approved_without_topic', 'approved', count(*)
FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
WHERE d."status" = 'approved' AND d."questionId" IS NULL AND m."topicId" IS NULL
UNION ALL
SELECT 'paper_draft_approved_with_topic_but_no_question', 'approved', count(*)
FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
WHERE d."status" = 'approved' AND d."questionId" IS NULL AND m."topicId" IS NOT NULL
ORDER BY 1, 2;

-- Live PYQ per exam and year, as a learner sees it (published question AND published version).
SELECT q."pyqExamCode", q."pyqYear", count(*) AS live
FROM "Question" q
WHERE q."status" = 'published' AND q."pyqYear" IS NOT NULL AND q."pyqExamCode" IS NOT NULL
  AND EXISTS (SELECT 1 FROM "QuestionVersion" v WHERE v."questionId" = q."id" AND v."status" = 'published')
GROUP BY 1, 2 ORDER BY 1, 2 DESC;

-- Setting that lets the daily job publish on its own (1 = on). Switching it on is your call (D-2026-12-02-02).
SELECT "key", "value" FROM "Setting" WHERE "key" IN ('papers.auto_publish', 'papers.publish_figures');

-- 2. PUBLISH (only official-paper questions that pass every rule above). Idempotent: rows already live are not touched.
BEGIN;

CREATE TEMP TABLE r33_ok ON COMMIT DROP AS
SELECT q."id" AS "questionId", q."currentVersion" AS "version"
FROM "Question" q
JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
JOIN "Source" s ON s."id" = v."sourceId"
WHERE q."status" IN ('draft', 'in_review', 'published')
  AND (q."status" <> 'published' OR v."status" <> 'published')                -- only what is not fully live yet
  AND v."status" IN ('draft', 'in_review', 'published')                        -- never a superseded version
  AND q."pyqExamCode" IS NOT NULL AND q."pyqYear" IS NOT NULL AND q."pyqNumber" IS NOT NULL
  AND q."kind" IN ('single_choice', 'multi_choice', 'numeric', 'descriptive')
  AND s."kind" = 'pyq' AND s."url" IS NOT NULL AND s."answerKeySource" IS NOT NULL AND s."retrievedAt" IS NOT NULL
  AND (q."kind" = 'descriptive' OR (cardinality(v."correctOptionIds") > 0 AND jsonb_array_length(v."options") >= 2))
  AND length(btrim(v."stem")) > 0
  -- not taken down by two learner reports or by the automation, and no open report
  AND NOT EXISTS (SELECT 1 FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
                  WHERE d."questionId" = q."id" AND m."takenDownAt" IS NOT NULL)
  AND NOT EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id" AND r."status" IN ('received', 'triaged'));

UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = coalesce(v."publishedAt", now())
FROM r33_ok o WHERE v."questionId" = o."questionId" AND v."version" = o."version" AND v."status" <> 'published';

UPDATE "Question" q SET "status" = 'published', "reviewNote" = coalesce(q."reviewNote", 'r33-official-pyq')
FROM r33_ok o WHERE q."id" = o."questionId" AND q."status" <> 'published';

COMMIT;

-- 3. VERIFY: how many are live now, and how many this run touched.
SELECT q."pyqExamCode", count(*) AS live_now,
       count(*) FILTER (WHERE q."reviewNote" = 'r33-official-pyq') AS published_by_this_file
FROM "Question" q
WHERE q."status" = 'published' AND q."pyqYear" IS NOT NULL AND q."pyqExamCode" IS NOT NULL
  AND EXISTS (SELECT 1 FROM "QuestionVersion" v WHERE v."questionId" = q."id" AND v."status" = 'published')
GROUP BY 1 ORDER BY 1;

-- UNDO (remove the dashes): puts exactly this file's batch back in review.
-- UPDATE "QuestionVersion" v SET "status" = 'in_review', "publishedAt" = NULL FROM "Question" q WHERE v."questionId" = q."id" AND v."version" = q."currentVersion" AND q."reviewNote" = 'r33-official-pyq';
-- UPDATE "Question" SET "status" = 'in_review' WHERE "reviewNote" = 'r33-official-pyq';
