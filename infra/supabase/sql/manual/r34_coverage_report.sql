-- r34_coverage_report.sql: READ ONLY. Changes nothing. Run in the Supabase SQL editor (staging, then production) and paste the result
-- back into the chat or into docs/content/EXAM_STATUS.md. One row per exam, same exam codes as the catalogue ("Exam").
--
-- Why it exists: the repository shows what we wrote (content/ YAML) but not what is in the database. This shows the database.
-- Columns:
--   exam, name, exam_status          the catalogue row (draft / published / archived)
--   topics_live, topics_held         syllabus topics on the Study Map / still held (retiredAt set)
--   topics_with_live_lesson          live topics that have a published lesson
--   lessons_published/_waiting       lessons by state ("waiting" = draft or in_review)
--   q_published, q_published_unverified, q_waiting
--                                    original practice questions: live / live without a named reviewer (label "Practice set, not official") / draft or in_review
--   topics_with_3_live_questions     live topics with at least three live questions (what a Lit check needs)
--   pyq_live, pyq_years_live, pyq_stuck
--                                    official previous-year questions live (a question counts only when both the question and its current version
--                                    are published), the years that have at least one, and PYQ rows not live yet
--   drafts_pending, drafts_auto_checked, drafts_auto_checked_no_topic, drafts_approved_no_question
--                                    paper drafts waiting in Desk > Paper questions; approved but with no Question row (no topic yet)
--   mocks_published, mocks_full_published, mocks_draft
--                                    Exam Hall mocks (a track goes live only with one full verified mock, CLAUDE.md section 6)
--   past_paper_pdfs_published/_hidden
--                                    official question-paper and answer-key PDFs shown read-only
-- Questions on a topic shared by several exams count under every exam that tests it, so rows overlap; do not add them up.

WITH tag AS (SELECT "topicId", array_agg(DISTINCT "examCode") AS exam_codes FROM "TopicExamTag" GROUP BY 1),
ex AS (
  SELECT e."code" AS exam, e."name", e."status" AS exam_status FROM "Exam" e
  UNION
  SELECT x."examCode", NULL, 'not in catalogue' FROM (
    SELECT "examCode" FROM "TopicExamTag" UNION SELECT "pyqExamCode" FROM "Question" WHERE "pyqExamCode" IS NOT NULL UNION SELECT "examCode" FROM "PaperQuestionDraft") x
  WHERE NOT EXISTS (SELECT 1 FROM "Exam" e2 WHERE e2."code" = x."examCode")
),
topics AS (
  SELECT x."examCode" AS exam,
         count(*) FILTER (WHERE t."retiredAt" IS NULL) AS topics_live,
         count(*) FILTER (WHERE t."retiredAt" IS NOT NULL) AS topics_held,
         count(*) FILTER (WHERE t."retiredAt" IS NULL AND EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id" AND l."status" = 'published')) AS topics_with_live_lesson,
         count(*) FILTER (WHERE t."retiredAt" IS NULL AND (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
                                                           WHERE q."topicId" = t."id" AND q."status" = 'published' AND v."status" = 'published') >= 3) AS topics_with_3_live_questions
  FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" GROUP BY 1
),
lessons AS (
  SELECT x."examCode" AS exam, count(*) FILTER (WHERE l."status" = 'published') AS lessons_published, count(*) FILTER (WHERE l."status" IN ('draft', 'in_review')) AS lessons_waiting
  FROM "TopicExamTag" x JOIN "Lesson" l ON l."topicId" = x."topicId" GROUP BY 1
),
qx AS (
  SELECT q."id", q."status", q."pyqYear", q."pyqExamCode", v."status" AS v_status, v."reviewedBy",
         unnest(CASE WHEN q."pyqExamCode" IS NOT NULL THEN ARRAY[q."pyqExamCode"] ELSE coalesce(tag.exam_codes, ARRAY[]::text[]) END) AS exam
  FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion" LEFT JOIN tag ON tag."topicId" = q."topicId"
),
qs AS (
  SELECT exam,
         count(*) FILTER (WHERE "pyqExamCode" IS NULL AND "status" = 'published' AND v_status = 'published') AS q_published,
         count(*) FILTER (WHERE "pyqExamCode" IS NULL AND "status" = 'published' AND v_status = 'published' AND "reviewedBy" IS NULL) AS q_published_unverified,
         count(*) FILTER (WHERE "pyqExamCode" IS NULL AND ("status" IN ('draft', 'in_review') OR v_status IN ('draft', 'in_review')) AND "status" <> 'retired') AS q_waiting,
         count(*) FILTER (WHERE "pyqExamCode" IS NOT NULL AND "pyqYear" IS NOT NULL AND "status" = 'published' AND v_status = 'published') AS pyq_live,
         string_agg(DISTINCT "pyqYear"::text, ', ' ORDER BY "pyqYear"::text) FILTER (WHERE "pyqExamCode" IS NOT NULL AND "status" = 'published' AND v_status = 'published') AS pyq_years_live,
         count(*) FILTER (WHERE "pyqExamCode" IS NOT NULL AND "status" IN ('draft', 'in_review')) AS pyq_stuck
  FROM qx GROUP BY 1
),
drafts AS (
  SELECT d."examCode" AS exam,
         count(*) FILTER (WHERE d."status" = 'pending') AS drafts_pending,
         count(*) FILTER (WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked') AS drafts_auto_checked,
         count(*) FILTER (WHERE d."status" = 'pending' AND m."reviewState" = 'auto_checked' AND m."topicId" IS NULL) AS drafts_auto_checked_no_topic,
         count(*) FILTER (WHERE d."status" = 'approved' AND d."questionId" IS NULL) AS drafts_approved_no_question
  FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id" GROUP BY 1
),
mocks AS (
  SELECT "examCode" AS exam, count(*) FILTER (WHERE "status" = 'published') AS mocks_published,
         count(*) FILTER (WHERE "status" = 'published' AND "kind" = 'full') AS mocks_full_published, count(*) FILTER (WHERE "status" = 'draft') AS mocks_draft
  FROM "Mock" GROUP BY 1
),
pdfs AS (
  SELECT "examCode" AS exam, count(*) FILTER (WHERE "status" = 'published') AS past_paper_pdfs_published, count(*) FILTER (WHERE "status" = 'hidden') AS past_paper_pdfs_hidden
  FROM "PastPaper" GROUP BY 1
)
SELECT ex.exam, ex.name, ex.exam_status,
       coalesce(t.topics_live, 0) AS topics_live, coalesce(t.topics_held, 0) AS topics_held, coalesce(t.topics_with_live_lesson, 0) AS topics_with_live_lesson,
       coalesce(l.lessons_published, 0) AS lessons_published, coalesce(l.lessons_waiting, 0) AS lessons_waiting,
       coalesce(qs.q_published, 0) AS q_published, coalesce(qs.q_published_unverified, 0) AS q_published_unverified, coalesce(qs.q_waiting, 0) AS q_waiting,
       coalesce(t.topics_with_3_live_questions, 0) AS topics_with_3_live_questions,
       coalesce(qs.pyq_live, 0) AS pyq_live, coalesce(qs.pyq_years_live, '-') AS pyq_years_live, coalesce(qs.pyq_stuck, 0) AS pyq_stuck,
       coalesce(d.drafts_pending, 0) AS drafts_pending, coalesce(d.drafts_auto_checked, 0) AS drafts_auto_checked, coalesce(d.drafts_auto_checked_no_topic, 0) AS drafts_auto_checked_no_topic, coalesce(d.drafts_approved_no_question, 0) AS drafts_approved_no_question,
       coalesce(m.mocks_published, 0) AS mocks_published, coalesce(m.mocks_full_published, 0) AS mocks_full_published, coalesce(m.mocks_draft, 0) AS mocks_draft,
       coalesce(p.past_paper_pdfs_published, 0) AS past_paper_pdfs_published, coalesce(p.past_paper_pdfs_hidden, 0) AS past_paper_pdfs_hidden
FROM ex
LEFT JOIN topics t ON t.exam = ex.exam
LEFT JOIN lessons l ON l.exam = ex.exam
LEFT JOIN qs ON qs.exam = ex.exam
LEFT JOIN drafts d ON d.exam = ex.exam
LEFT JOIN mocks m ON m.exam = ex.exam
LEFT JOIN pdfs p ON p.exam = ex.exam
ORDER BY ex.exam;
