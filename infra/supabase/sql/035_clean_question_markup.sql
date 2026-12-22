-- 035: clean stray markup (#, *, **, ##, stray backslashes, page headers and footers) out of question text.
-- Touches QuestionVersion (stem and option text) and waiting PaperQuestionDraft rows (stem and option text). Nothing is
-- deleted and no row changes meaning. Safe to run again: a row is only updated when the cleaned text differs.
-- Text that holds maths (a dollar sign) only loses "#*" residue and heading marks here; the app also cleans text when it
-- is shown (packages/ai-gateway clean-text.ts), which handles the rest. Tamil and Hindi text is never altered.
-- Run the PREVIEW block first and read it; then run the rest. Take a backup before running on production.

CREATE OR REPLACE FUNCTION hm_clean_text(t text) RETURNS text
LANGUAGE sql IMMUTABLE AS $fn$
  SELECT btrim(regexp_replace(regexp_replace(
    CASE WHEN t IS NULL THEN NULL
    WHEN t ~ '\$' THEN
      -- maths present: only the safe steps
      regexp_replace(regexp_replace(t, '#+\*+|\*+#+', '', 'g'), '(^|\n)[ \t]*#{1,6}(?![[:alnum:]_#])[ \t]*', '\1', 'g')
    ELSE
      regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
        t,
        '^[ \t]*(page[ \t]*[0-9]{1,4}([ \t]*(of|/)[ \t]*[0-9]{1,4})?|[-–—]+[ \t]*[0-9]{1,4}[ \t]*[-–—]+|[0-9]{1,4}[ \t]*/[ \t]*[0-9]{1,4})[ \t]*$\n?', '', 'gin'),
        '#+\*+|\*+#+', '', 'g'),
        '(^|\n)[ \t]*#{1,6}(?![[:alnum:]_#])[ \t]*', '\1', 'g'),
        '\*\*([^*]+)\*\*', '\1', 'g'),
        '(^|[[:space:]])\*+([[:alnum:]_])', '\1\2', 'g'),
        '([[:alnum:]_])\*+([[:space:]]|$)', '\1\2', 'g'),
        '\\([*_#\[\]()`>~|{}.!+-])', '\1', 'g'),
        '\\(?![A-Za-z])', '', 'g')
    END,
    '[ \t]+', ' ', 'g'), '[ \t]*\n[ \t]*', E'\n', 'g'));
$fn$;

CREATE OR REPLACE FUNCTION hm_clean_options(o jsonb) RETURNS jsonb
LANGUAGE sql IMMUTABLE AS $fn$
  SELECT CASE WHEN o IS NULL OR jsonb_typeof(o) <> 'array' THEN o ELSE
    COALESCE((SELECT jsonb_agg(
      CASE WHEN jsonb_typeof(e.v) = 'object' AND jsonb_typeof(e.v->'text') = 'string'
           THEN jsonb_set(e.v, '{text}', to_jsonb(hm_clean_text(e.v->>'text'))) ELSE e.v END ORDER BY e.n)
      FROM jsonb_array_elements(o) WITH ORDINALITY AS e(v, n)), o) END;
$fn$;

-- PREVIEW (read-only): how many rows change, and a sample of before and after.
SELECT 'QuestionVersion' AS "table", count(*) AS "rows_to_change"
FROM "QuestionVersion" WHERE hm_clean_text("stem") IS DISTINCT FROM "stem" OR hm_clean_options("options") IS DISTINCT FROM "options"
UNION ALL
SELECT 'PaperQuestionDraft (pending)', count(*)
FROM "PaperQuestionDraft" WHERE "status" = 'pending' AND (hm_clean_text("stem") IS DISTINCT FROM "stem" OR hm_clean_options("options") IS DISTINCT FROM "options");

SELECT "id", left("stem", 120) AS "before", left(hm_clean_text("stem"), 120) AS "after"
FROM "QuestionVersion" WHERE hm_clean_text("stem") IS DISTINCT FROM "stem" ORDER BY "createdAt" DESC LIMIT 20;

SELECT "id", left("stem", 120) AS "before", left(hm_clean_text("stem"), 120) AS "after"
FROM "PaperQuestionDraft" WHERE "status" = 'pending' AND hm_clean_text("stem") IS DISTINCT FROM "stem" ORDER BY "createdAt" DESC LIMIT 20;

-- APPLY
BEGIN;
UPDATE "QuestionVersion"
SET "stem" = hm_clean_text("stem"), "options" = hm_clean_options("options")
WHERE hm_clean_text("stem") IS DISTINCT FROM "stem" OR hm_clean_options("options") IS DISTINCT FROM "options";

UPDATE "PaperQuestionDraft"
SET "stem" = hm_clean_text("stem"), "options" = hm_clean_options("options"), "updatedAt" = now()
WHERE "status" = 'pending' AND (hm_clean_text("stem") IS DISTINCT FROM "stem" OR hm_clean_options("options") IS DISTINCT FROM "options");
COMMIT;

-- Check: both counts should now be 0.
SELECT count(*) AS "versions_still_dirty" FROM "QuestionVersion" WHERE hm_clean_text("stem") IS DISTINCT FROM "stem";
SELECT count(*) AS "drafts_still_dirty" FROM "PaperQuestionDraft" WHERE "status" = 'pending' AND hm_clean_text("stem") IS DISTINCT FROM "stem";
