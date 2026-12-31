-- 07_publish_official_papers.sql: puts every official past-paper question and paper that passes the automatic checks in front of learners,
-- and lets new ones go live by themselves from now on (D-2026-12-30-02). FOUNDER ACTION. Only the 11 offered exams.
--
-- A question goes live only with an answer from the official key, 4 or 5 readable options, a picture when it mentions one, and a topic.
-- One with a picture waits (has_a_picture) while the Desk switch papers.publish_figures is 0. One without an official answer is never published: we do not guess what the exam body's answer was. Learners see
-- "Auto-checked from the official paper", and two learner reports take a question down again.
-- Nothing is deleted. Undo: undo/UNDO_07.sql. Safe to run again. The result shows, per exam, what is live and what was held and why.

BEGIN;
SET LOCAL statement_timeout = '10min';

CREATE TABLE IF NOT EXISTS "FocusSnapshot" (
  "id" BIGSERIAL PRIMARY KEY, "step" TEXT NOT NULL, "tableName" TEXT NOT NULL, "rowId" UUID NOT NULL, "oldValues" JSONB NOT NULL,
  "changedAt" TIMESTAMPTZ NOT NULL DEFAULT now(), "undoneAt" TIMESTAMPTZ
);
ALTER TABLE "FocusSnapshot" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "FocusSnapshot" FROM PUBLIC;

-- 1. From now on: content and official papers go live when they pass the checks. Change back in Desk (Flags and switches, value 0).
INSERT INTO "Setting" ("key", "value") VALUES ('content.auto_publish', '1'), ('papers.auto_publish', '1'), ('exam_alerts.auto_publish', '1')
ON CONFLICT ("key") DO UPDATE SET "value" = EXCLUDED."value", "updatedAt" = now();

-- 2. Questions read from official papers. The same checks as services/papers/app/autocheck.py; the first one that fails is the reason.
CREATE TEMP TABLE _ok ON COMMIT DROP AS
SELECT x.*, coalesce(x.old_question, gen_random_uuid()) AS question_id, gen_random_uuid() AS source_id, gen_random_uuid() AS version_id FROM (
  SELECT d."id" AS draft_id, d."questionId" AS old_question, m."topicId" AS topic_id, d."examCode" AS exam, d."year" AS yr, d."questionNo" AS num, d."stem" AS stem,
    d."options" AS options, d."correctOptionId" AS correct, d."answerKeySource" AS key_url, d."sourceUrl" AS url, d."sourceTitle" AS title, d."retrievedAt" AS retrieved, d."imageUrls"[1] AS picture,
    CASE
      WHEN d."kind" = 'descriptive' THEN 'read_only_paper'
      WHEN d."correctOptionId" IS NULL OR d."answerKeySource" IS NULL
        OR NOT EXISTS (SELECT 1 FROM jsonb_array_elements(d."options") o WHERE o ->> 'id' = d."correctOptionId") THEN 'no_official_answer'
      WHEN jsonb_array_length(d."options") NOT BETWEEN 4 AND 5
        OR EXISTS (SELECT 1 FROM jsonb_array_elements(d."options") o WHERE btrim(coalesce(o ->> 'text', '')) = '')
        OR d."stem" LIKE '%' || chr(65533) || '%' OR d."options"::text LIKE '%' || chr(65533) || '%'
        OR coalesce(m."confidence", 0) < 0.85
        OR coalesce(m."flags", ARRAY[]::text[]) && ARRAY['few_options','short_stem','empty_option','garbled','number_gap','figure_guess','low_confidence','descriptive','ocr_low']
        OR EXISTS (SELECT 1 FROM "PaperFile" f WHERE f."id" = m."fileId" AND f."flags" && ARRAY['ambiguous_key','no_key','low_confidence']) THEN 'badly_read'
      WHEN d."stem" ~* '(\mfigure\M|\mfig\.|\mdiagram\M|\mgraph\M|\mchart\M|\mpicture\M|\mimage\M|\mvenn\M|shown (below|above|in the)|படம்|வரைபடம்)'
        AND coalesce(cardinality(d."imageUrls"), 0) = 0 THEN 'picture_missing'
      WHEN coalesce(cardinality(d."imageUrls"), 0) > 1 OR (cardinality(d."imageUrls") = 1 AND NOT EXISTS (SELECT 1 FROM "Setting" s WHERE s."key" = 'papers.publish_figures' AND btrim(s."value"::text, '"') = '1')) THEN 'has_a_picture'
      WHEN m."duplicateOfId" IS NOT NULL OR m."takenDownAt" IS NOT NULL OR d."year" IS NULL THEN 'repeat_or_reported_or_no_year'
      WHEN NOT EXISTS (SELECT 1 FROM "Topic" t WHERE t."id" = m."topicId" AND t."retiredAt" IS NULL) THEN 'needs_a_topic'
      ELSE 'ok'
    END AS verdict
  FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
  WHERE (d."status" = 'pending' OR (d."status" = 'approved' AND d."questionId" IS NULL)) AND d."examCode" IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net')
) x WHERE x.verdict = 'ok'
  AND NOT EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = x.old_question AND r."status" IN ('received', 'triaged'));

INSERT INTO "Source" ("id", "citation", "url", "kind", "answerKeySource", "retrievedAt")
SELECT source_id, title, url, 'pyq', key_url, retrieved FROM _ok WHERE old_question IS NULL;
INSERT INTO "Question" ("id", "topicId", "kind", "status", "pyqExamCode", "pyqYear", "pyqNumber", "reviewNote")
SELECT question_id, topic_id, 'single_choice', 'published', exam, yr, num, 'bulk-1230-pyq' FROM _ok WHERE old_question IS NULL;
INSERT INTO "QuestionVersion" ("id", "questionId", "version", "stem", "imageUrl", "imageAlt", "options", "correctOptionIds", "explanationMarkdown", "sourceId", "status", "publishedAt")
SELECT version_id, question_id, 1, stem, picture, CASE WHEN picture IS NOT NULL THEN 'Picture printed with question ' || num || ' in the official paper' END, options, ARRAY[correct], '', source_id, 'published', now() FROM _ok WHERE old_question IS NULL;
-- A question that was live before (undone, then run again) comes back as it was.
UPDATE "Question" q SET "status" = 'published', "reviewNote" = 'bulk-1230-pyq' FROM _ok o WHERE q."id" = o.old_question AND q."status" = 'in_review';

UPDATE "PaperQuestionDraft" d SET "status" = 'approved', "questionId" = o.question_id, "reviewedAt" = now(), "reviewNote" = 'Auto-checked from the official paper (07)', "updatedAt" = now()
FROM _ok o WHERE d."id" = o.draft_id;
UPDATE "PaperDraftMeta" m SET "reviewState" = 'auto_checked', "autoPublishedAt" = now(), "updatedAt" = now() FROM _ok o WHERE m."draftId" = o.draft_id;
INSERT INTO "AutomationLog" ("kind", "ref", "examCode", "summary", "payload")
SELECT 'question_published', draft_id::text, exam, 'Published an auto-checked question from an official ' || exam || ' paper (07).', jsonb_build_object('questionId', question_id) FROM _ok;
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'papers-1230', 'PaperQuestionDraft', draft_id, jsonb_build_object('questionId', question_id) FROM _ok;

-- 3. The official papers themselves, to read in the app: stored copy, year and title known.
CREATE TEMP TABLE _pdf ON COMMIT DROP AS
SELECT "id" FROM "PastPaper" WHERE "status" = 'hidden' AND "kind" = 'question_paper' AND "year" IS NOT NULL AND length(btrim("title")) > 0
  AND "fileUrl" LIKE 'https://res.cloudinary.com/%' AND "examCode" IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net');
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'papers-1230', 'PastPaper', "id", jsonb_build_object('status', 'hidden') FROM _pdf;
UPDATE "PastPaper" p SET "status" = 'published', "reviewedAt" = now(), "updatedAt" = now() FROM _pdf x WHERE x."id" = p."id";

COMMIT;

-- Result. live = what learners can open now. The other columns are waiting questions, by the first check they fail.
WITH w AS (
  SELECT d."examCode" AS exam,
    CASE
      WHEN d."kind" = 'descriptive' THEN 'read_only_paper'
      WHEN d."correctOptionId" IS NULL OR d."answerKeySource" IS NULL
        OR NOT EXISTS (SELECT 1 FROM jsonb_array_elements(d."options") o WHERE o ->> 'id' = d."correctOptionId") THEN 'no_official_answer'
      WHEN jsonb_array_length(d."options") NOT BETWEEN 4 AND 5
        OR EXISTS (SELECT 1 FROM jsonb_array_elements(d."options") o WHERE btrim(coalesce(o ->> 'text', '')) = '')
        OR d."stem" LIKE '%' || chr(65533) || '%' OR d."options"::text LIKE '%' || chr(65533) || '%'
        OR coalesce(m."confidence", 0) < 0.85
        OR coalesce(m."flags", ARRAY[]::text[]) && ARRAY['few_options','short_stem','empty_option','garbled','number_gap','figure_guess','low_confidence','descriptive','ocr_low']
        OR EXISTS (SELECT 1 FROM "PaperFile" f WHERE f."id" = m."fileId" AND f."flags" && ARRAY['ambiguous_key','no_key','low_confidence']) THEN 'badly_read'
      WHEN d."stem" ~* '(\mfigure\M|\mfig\.|\mdiagram\M|\mgraph\M|\mchart\M|\mpicture\M|\mimage\M|\mvenn\M|shown (below|above|in the)|படம்|வரைபடம்)'
        AND coalesce(cardinality(d."imageUrls"), 0) = 0 THEN 'picture_missing'
      WHEN coalesce(cardinality(d."imageUrls"), 0) > 1 OR (cardinality(d."imageUrls") = 1 AND NOT EXISTS (SELECT 1 FROM "Setting" s WHERE s."key" = 'papers.publish_figures' AND btrim(s."value"::text, '"') = '1')) THEN 'has_a_picture'
      WHEN m."duplicateOfId" IS NOT NULL OR m."takenDownAt" IS NOT NULL OR d."year" IS NULL THEN 'repeat_or_reported_or_no_year'
      WHEN NOT EXISTS (SELECT 1 FROM "Topic" t WHERE t."id" = m."topicId" AND t."retiredAt" IS NULL) THEN 'needs_a_topic'
      ELSE 'ok'
    END AS verdict
  FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId" = d."id"
  WHERE d."status" = 'pending' OR (d."status" = 'approved' AND d."questionId" IS NULL)
)
SELECT e."code" AS exam,
  (SELECT count(*) FROM "Question" q WHERE q."pyqExamCode" = e."code" AND q."pyqYear" IS NOT NULL AND q."status" = 'published') AS past_questions_live,
  (SELECT count(*) FROM "PastPaper" p WHERE p."examCode" = e."code" AND p."status" = 'published' AND p."kind" = 'question_paper') AS papers_live,
  count(w.verdict) AS questions_held,
  count(*) FILTER (WHERE w.verdict = 'needs_a_topic') AS needs_a_topic,
  count(*) FILTER (WHERE w.verdict = 'no_official_answer') AS no_official_answer,
  count(*) FILTER (WHERE w.verdict = 'badly_read') AS badly_read,
  count(*) FILTER (WHERE w.verdict = 'picture_missing') AS picture_missing,
  count(*) FILTER (WHERE w.verdict = 'has_a_picture') AS has_a_picture,
  count(*) FILTER (WHERE w.verdict IN ('read_only_paper', 'repeat_or_reported_or_no_year')) AS other,
  (SELECT count(*) FROM "Question" q JOIN "TopicExamTag" x ON x."topicId" = q."topicId" WHERE x."examCode" = e."code" AND q."status" = 'in_review') AS practice_questions_waiting
FROM "Exam" e LEFT JOIN w ON w.exam = e."code"
WHERE e."code" IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'tn-tet', 'tnpsc-group-1', 'ssc-cgl', 'rrb-ntpc', 'tn-trb-bt', 'tn-trb-pg', 'upsc-cse', 'ugc-net')
GROUP BY e."code" ORDER BY e."code";
