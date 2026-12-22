-- 077: retire duplicate questions that earlier generated SQL (024, 067, 072, 074 and others) inserted into a live database.
-- The question YAML no longer holds these duplicates (about 377 stems were removed, PR #195), but rows already inserted stay.
-- Nothing is deleted. A duplicate is set to status 'retired' with a note naming the kept copy and its old status.
--
-- Match rule: same topic, same kind, same language, same normalised stem. The normalisation is the one in
--   content/pipeline/validate.mjs:  lower(stem), every run of characters outside a-z, 0-9 and Tamil (U+0B80-U+0BFF)
--   becomes one space, then trim.
-- Kept copy: a protected row if the group has one, otherwise the earliest "createdAt", then the smallest id.
-- A row is PROTECTED, never retired, when any of these hold:
--   * it is not in status draft, in_review or published (so 'verified', 'retired' and anything else is untouched);
--   * its current version is reviewed by a person ("reviewedBy" set) or its status is 'verified';
--   * learners or reports hang off it: PracticeAnswer, MockAnswer, QuestionReport, Correction;
--   * a mock or paper refers to it: its id appears in "Mock"."sections", or a PaperQuestionDraft links to it.
-- Protected duplicates are listed in the report SELECT so staff can decide in Desk.
-- Safe to run again: retired rows leave the candidate set, so a second run changes 0 rows.
-- Take a fresh backup before running on production. To only look, change the last COMMIT to ROLLBACK.

BEGIN;

CREATE TEMP TABLE _q077 ON COMMIT DROP AS
WITH cur AS (
  SELECT q."id", q."topicId", q."kind", q."language", q."status", q."createdAt",
         btrim(regexp_replace(lower(coalesce(v."stem", '')), '[^a-z0-9஀-௿]+', ' ', 'g')) AS "norm",
         (q."status" NOT IN ('draft', 'in_review', 'published')
          OR v."reviewedBy" IS NOT NULL OR v."status" = 'verified'
          OR EXISTS (SELECT 1 FROM "PracticeAnswer" a WHERE a."questionId" = q."id")
          OR EXISTS (SELECT 1 FROM "MockAnswer" a WHERE a."questionId" = q."id")
          OR EXISTS (SELECT 1 FROM "QuestionReport" r WHERE r."questionId" = q."id")
          OR EXISTS (SELECT 1 FROM "Correction" c WHERE c."questionId" = q."id")
          OR EXISTS (SELECT 1 FROM "PaperQuestionDraft" d WHERE d."questionId" = q."id")
          OR EXISTS (SELECT 1 FROM "Mock" m WHERE m."sections"::text LIKE '%' || q."id"::text || '%')
         ) AS "protected"
  FROM "Question" q
  JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  WHERE q."status" <> 'retired'
), ranked AS (
  SELECT cur.*,
         first_value("id") OVER w AS "keep_id",
         row_number() OVER w AS "rn"
  FROM cur
  WHERE "norm" <> ''
  WINDOW w AS (PARTITION BY "topicId", "kind", "language", "norm" ORDER BY "protected" DESC, "createdAt", "id")
)
SELECT "id", "keep_id", "status", "protected" FROM ranked WHERE "rn" > 1;

-- PREVIEW (read-only): duplicates per exam. A topic tagged for several exams counts under each, so rows can add up to more than the total.
SELECT coalesce(t."examCode", '(topic has no exam tag)') AS "exam",
       count(*) FILTER (WHERE NOT d."protected") AS "to_retire",
       count(*) FILTER (WHERE d."protected") AS "kept_has_learner_or_mock_links_or_verified"
FROM _q077 d
JOIN "Question" q ON q."id" = d."id"
LEFT JOIN "TopicExamTag" t ON t."topicId" = q."topicId"
GROUP BY 1 ORDER BY 2 DESC, 1;
SELECT count(*) FILTER (WHERE NOT "protected") AS "total_to_retire",
       count(*) FILTER (WHERE "protected") AS "total_protected_duplicates" FROM _q077;

-- APPLY
UPDATE "Question" q
SET "status" = 'retired',
    "reviewNote" = 'dedupe-077 was=' || d."status" || ' keep=' || d."keep_id"::text
                   || coalesce(' | ' || q."reviewNote", '')
FROM _q077 d
WHERE q."id" = d."id" AND NOT d."protected" AND q."status" IN ('draft', 'in_review', 'published');

-- REPORT: duplicates left alone because they are protected (verified, answered, reported, or in a mock).
SELECT d."id", d."keep_id", d."status", left(v."stem", 80) AS "stem"
FROM _q077 d
JOIN "Question" q ON q."id" = d."id"
JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
WHERE d."protected" ORDER BY q."topicId", d."keep_id" LIMIT 200;

-- VERIFY: retired by this file, and status counts. Run the file again: the preview then shows total_to_retire = 0.
SELECT count(*) AS "retired_by_077" FROM "Question" WHERE "reviewNote" LIKE 'dedupe-077 %';
SELECT "status", count(*) FROM "Question" GROUP BY 1 ORDER BY 1;

COMMIT;

-- UNDO (remove the dashes; restores the old status and note of exactly this batch):
-- UPDATE "Question"
-- SET "status" = substring("reviewNote" from 'was=([a-z_]+)'),
--     "reviewNote" = nullif(regexp_replace("reviewNote", '^dedupe-077 was=[a-z_]+ keep=[0-9a-f-]+( \| )?', ''), '')
-- WHERE "reviewNote" LIKE 'dedupe-077 %' AND "status" = 'retired';
