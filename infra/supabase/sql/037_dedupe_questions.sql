-- 037: find and soft-merge duplicate questions. Nothing is deleted.
--   * Waiting paper drafts that repeat a question of the same exam and year are rejected, with a note naming the kept copy.
--   * Questions that repeat another question (same topic, or the same exam paper and year) are set to 'retired'.
-- The kept copy is the published one; if none is published, the earliest. Published drafts are never touched.
-- The same question in two different years stays: it is real exam history, and Desk already flags it as a duplicate.
-- A "key" ignores case, punctuation, spacing, question numbers and option order. The key is computed here for matching
-- only; it is not stored. Run the PREVIEW selects first. Safe to run again. Take a backup before running on production.
-- A unique index is deliberately not added: the API inserts drafts in batches of 50 and one conflict would fail the batch.
-- The paper pipeline (services/papers) already skips copies at insert time using the same rule.

CREATE OR REPLACE FUNCTION hm_content_key(stem text, options jsonb) RETURNS text
LANGUAGE sql IMMUTABLE AS $fn$
  SELECT md5(
    regexp_replace(regexp_replace(lower(coalesce(stem, '')), '^[[:space:]]*(q(uestion)?\.?[[:space:]]*)?\(?[0-9]{1,3}[.)][[:space:]]+', ''), '[^[:alnum:]ऀ-ॿ஀-௿]', '', 'g')
    || '|' ||
    coalesce((SELECT string_agg(k, '|' ORDER BY k) FROM (
      SELECT regexp_replace(lower(coalesce(CASE WHEN jsonb_typeof(e) = 'object' THEN e->>'text' ELSE e #>> '{}' END, '')), '[^[:alnum:]ऀ-ॿ஀-௿]', '', 'g') AS k
      FROM jsonb_array_elements(CASE WHEN jsonb_typeof(options) = 'array' THEN options ELSE '[]'::jsonb END) e) x), ''));
$fn$;

-- Draft duplicates: one row per draft that is not the kept copy of its group.
CREATE TEMP TABLE _draft_dups AS
SELECT "id", "keep_id", "examCode", "year" FROM (
  SELECT d."id", d."examCode", d."year",
         first_value(d."id") OVER w AS "keep_id",
         row_number() OVER w AS "rn"
  FROM "PaperQuestionDraft" d
  WHERE d."status" IN ('pending', 'published') AND d."kind" = 'single_choice'
  WINDOW w AS (PARTITION BY d."examCode", COALESCE(d."year", 0), hm_content_key(d."stem", d."options")
               ORDER BY (d."status" = 'published') DESC, d."createdAt", d."id")
) t WHERE "rn" > 1;

-- Question duplicates, comparing each question's current version.
CREATE TEMP TABLE _question_dups AS
SELECT "id", "keep_id" FROM (
  SELECT q."id",
         first_value(q."id") OVER w AS "keep_id",
         row_number() OVER w AS "rn"
  FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  WHERE q."status" IN ('draft', 'review', 'published')
  WINDOW w AS (PARTITION BY COALESCE(q."pyqExamCode" || ':' || q."pyqYear"::text || ':' || COALESCE(q."pyqPaperCode", ''), q."topicId"::text), q."kind", hm_content_key(v."stem", v."options")
               ORDER BY (q."status" = 'published') DESC, q."createdAt", q."id")
) t WHERE "rn" > 1;

-- PREVIEW (read-only)
SELECT 'drafts to reject' AS "what", count(*) AS "n" FROM _draft_dups d JOIN "PaperQuestionDraft" p ON p."id" = d."id" WHERE p."status" = 'pending'
UNION ALL SELECT 'published drafts that repeat another (left alone)', count(*) FROM _draft_dups d JOIN "PaperQuestionDraft" p ON p."id" = d."id" WHERE p."status" = 'published'
UNION ALL SELECT 'questions to retire', count(*) FROM _question_dups;

SELECT d."examCode", d."year", left(p."stem", 90) AS "stem", p."status", d."keep_id"
FROM _draft_dups d JOIN "PaperQuestionDraft" p ON p."id" = d."id" ORDER BY d."examCode", d."year" LIMIT 30;

-- APPLY
BEGIN;
UPDATE "PaperQuestionDraft" p
SET "status" = 'rejected', "reviewNote" = 'Duplicate of draft ' || d."keep_id"::text || ' (037).', "updatedAt" = now()
FROM _draft_dups d WHERE p."id" = d."id" AND p."status" = 'pending';

UPDATE "Question" q
SET "status" = 'retired', "reviewNote" = 'Duplicate of question ' || d."keep_id"::text || ' (037).'
FROM _question_dups d WHERE q."id" = d."id" AND q."status" <> 'retired';
COMMIT;

-- Check: running the preview again shows 0 for both.
SELECT "status", count(*) FROM "PaperQuestionDraft" GROUP BY 1 ORDER BY 1;
SELECT "status", count(*) FROM "Question" GROUP BY 1 ORDER BY 1;
