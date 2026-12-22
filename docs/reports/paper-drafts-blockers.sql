-- Why are official paper drafts not auto-checked? READ ONLY (only SELECT, changes nothing).
-- Paste into the Supabase SQL editor of the PRODUCTION project and press Run.
-- Each draft that fails the auto-check keeps the checks it failed in "autoCheckReasons" (SQL 022).
-- This counts drafts per failed check, so you can see which single fix would unblock the most questions.

SELECT reason, count(*) AS drafts
FROM (
  SELECT unnest(CASE WHEN cardinality(m."autoCheckReasons") = 0 THEN ARRAY['(no reason stored)'] ELSE m."autoCheckReasons" END) AS reason
  FROM "PaperDraftMeta" m
  WHERE m."reviewState" = 'manual'
) r
GROUP BY reason
ORDER BY drafts DESC;
