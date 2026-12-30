-- UNDO_02.sql: puts back the old wording that 02_correct_net_wording.sql changed. A question edited in Desk afterwards is left alone.
BEGIN;
UPDATE "QuestionVersion" v SET "stem" = s."oldValues" ->> 'stem', "explanationMarkdown" = s."oldValues" ->> 'explanationMarkdown'
FROM "FocusSnapshot" s
WHERE s."step" = 'wording' AND s."undoneAt" IS NULL AND s."rowId" = v."id"
  AND v."stem" = s."oldValues" ->> 'newStem' AND v."explanationMarkdown" = s."oldValues" ->> 'newExplanation';
UPDATE "FocusSnapshot" SET "undoneAt" = now() WHERE "step" = 'wording' AND "undoneAt" IS NULL;
COMMIT;
SELECT count(*) AS put_back FROM "FocusSnapshot" WHERE "step" = 'wording' AND "undoneAt" IS NOT NULL;
