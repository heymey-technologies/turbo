-- 027: remove unreadable paper questions (old non-Unicode Indian fonts) from the Desk review queue.
-- They are marked rejected, not deleted. Only waiting drafts are touched. Safe to run again.
UPDATE "PaperQuestionDraft" d
SET "status" = 'rejected', "reviewNote" = 'Unreadable text: the PDF uses an old non-Unicode font.', "updatedAt" = now()
FROM (
  SELECT "id", "stem" || coalesce((SELECT string_agg(o->>'text', '') FROM jsonb_array_elements("options") o), '') AS body
  FROM "PaperQuestionDraft" WHERE "status" = 'pending' AND jsonb_typeof("options") = 'array'
) t
WHERE d."id" = t."id" AND length(t.body) >= 12
  AND length(t.body) - length(regexp_replace(t.body, '[»À-ÖØ-öø-ÿ]', '', 'g')) > 0.08 * length(t.body);

SELECT "status", count(*) FROM "PaperQuestionDraft" GROUP BY 1 ORDER BY 1;
