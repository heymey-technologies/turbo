-- r34_go_live_undo.sql: FOUNDER ACTION. Reverses one batch of r34_go_live_everything.sql from "GoLiveSnapshot". Run in the Supabase SQL editor.
--
-- HOW TO RUN
--   1. Paste and run the WHOLE file as it is. With `batch_id` left NULL it changes nothing and shows the list of batches
--      (batch id, when, what it changed, whether it was already undone).
--   2. Put the batch id in the settings line below and run the WHOLE file again. The result shows what was restored and what was skipped.
--   3. Several batches: undo the NEWEST first.
-- Take a fresh backup before running on production (CLAUDE.md section 11).
--
-- WHAT IT RESTORES (from the old values saved before the batch ran): topics become held again (retiredAt as it was); lessons and
-- questions go back to their old status, publishedAt, reviewedBy and reviewNote; an attestation (step 'attest') is removed.
-- WHAT IT SKIPS ON PURPOSE: a row somebody changed after the batch (a lesson or question no longer 'published', or whose
-- reviewNote is no longer 'r34-go-live', for example because Desk edited or retired it). Those are counted as `skipped` so you can
-- look at them in Desk. Learner progress rows are never touched; learners lose the content, not their history.
-- Safe to run again: restored rows are marked "undoneAt" and are not restored twice.

DROP TABLE IF EXISTS pg_temp._gu_cfg;
CREATE TEMP TABLE _gu_cfg AS
SELECT NULL::uuid AS batch_id,        -- EDIT: the batch id from the list, for example 'a1b2c3d4-0000-0000-0000-000000000000'::uuid
       'r34-go-live'::text AS marker;

DO $$
BEGIN
  IF to_regclass('public."GoLiveSnapshot"') IS NULL THEN
    RAISE EXCEPTION 'r34 undo: "GoLiveSnapshot" does not exist. Nothing was published by r34_go_live_everything.sql in this database.';
  END IF;
  IF (SELECT batch_id FROM _gu_cfg) IS NOT NULL AND NOT EXISTS (SELECT 1 FROM "GoLiveSnapshot" s, _gu_cfg c WHERE s."batchId" = c.batch_id) THEN
    RAISE EXCEPTION 'r34 undo: no batch with that id. Run this file with batch_id NULL to see the list.';
  END IF;
END $$;

BEGIN;

-- 1. An attestation of this batch (reviewedBy back to what it was), only where nobody changed it since.
WITH r AS (
  UPDATE "QuestionVersion" v SET "reviewedBy" = (s."oldValues" ->> 'reviewedBy')::uuid
  FROM "GoLiveSnapshot" s, _gu_cfg c
  WHERE c.batch_id IS NOT NULL AND s."batchId" = c.batch_id AND s."step" = 'attest' AND s."tableName" = 'QuestionVersion' AND s."undoneAt" IS NULL
    AND s."rowId" = v."id" AND v."reviewedBy" IS NOT DISTINCT FROM (s."newValues" ->> 'reviewedBy')::uuid
  RETURNING s."id" AS sid)
UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

WITH r AS (
  UPDATE "Lesson" l SET "reviewedBy" = (s."oldValues" ->> 'reviewedBy')::uuid, "updatedAt" = now()
  FROM "GoLiveSnapshot" s, _gu_cfg c
  WHERE c.batch_id IS NOT NULL AND s."batchId" = c.batch_id AND s."step" = 'attest' AND s."tableName" = 'Lesson' AND s."undoneAt" IS NULL
    AND s."rowId" = l."id" AND l."reviewedBy" IS NOT DISTINCT FROM (s."newValues" ->> 'reviewedBy')::uuid
  RETURNING s."id" AS sid)
UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

-- 2. Question versions first (the guard below looks at the question's marker, which step 3 removes).
WITH r AS (
  UPDATE "QuestionVersion" v
  SET "status" = o."status", "publishedAt" = o."publishedAt", "reviewedBy" = o."reviewedBy"
  FROM "GoLiveSnapshot" s
  CROSS JOIN _gu_cfg c
  CROSS JOIN LATERAL jsonb_populate_record(NULL::"QuestionVersion", s."oldValues") o
  JOIN "Question" q ON q."id" = (SELECT v2."questionId" FROM "QuestionVersion" v2 WHERE v2."id" = s."rowId")
  WHERE c.batch_id IS NOT NULL AND s."batchId" = c.batch_id AND s."step" = 'publish' AND s."tableName" = 'QuestionVersion' AND s."undoneAt" IS NULL
    AND s."rowId" = v."id" AND v."status" = 'published'
    AND (q."reviewNote" = c.marker OR NOT EXISTS (SELECT 1 FROM "GoLiveSnapshot" sq WHERE sq."batchId" = c.batch_id AND sq."step" = 'publish' AND sq."tableName" = 'Question' AND sq."rowId" = q."id"))
  RETURNING s."id" AS sid)
UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

-- 3. Questions.
WITH r AS (
  UPDATE "Question" q SET "status" = o."status", "reviewNote" = o."reviewNote"
  FROM "GoLiveSnapshot" s
  CROSS JOIN _gu_cfg c
  CROSS JOIN LATERAL jsonb_populate_record(NULL::"Question", s."oldValues") o
  WHERE c.batch_id IS NOT NULL AND s."batchId" = c.batch_id AND s."step" = 'publish' AND s."tableName" = 'Question' AND s."undoneAt" IS NULL
    AND s."rowId" = q."id" AND q."status" = 'published' AND q."reviewNote" = c.marker
  RETURNING s."id" AS sid)
UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

-- 4. Lessons.
WITH r AS (
  UPDATE "Lesson" l SET "status" = o."status", "publishedAt" = o."publishedAt", "reviewedBy" = o."reviewedBy", "reviewNote" = o."reviewNote", "updatedAt" = now()
  FROM "GoLiveSnapshot" s
  CROSS JOIN _gu_cfg c
  CROSS JOIN LATERAL jsonb_populate_record(NULL::"Lesson", s."oldValues") o
  WHERE c.batch_id IS NOT NULL AND s."batchId" = c.batch_id AND s."step" = 'publish' AND s."tableName" = 'Lesson' AND s."undoneAt" IS NULL
    AND s."rowId" = l."id" AND l."status" = 'published' AND l."reviewNote" = c.marker
  RETURNING s."id" AS sid)
UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

-- 5. Topics: held again, with the retiredAt they had.
WITH r AS (
  UPDATE "Topic" t SET "retiredAt" = o."retiredAt"
  FROM "GoLiveSnapshot" s
  CROSS JOIN _gu_cfg c
  CROSS JOIN LATERAL jsonb_populate_record(NULL::"Topic", s."oldValues") o
  WHERE c.batch_id IS NOT NULL AND s."batchId" = c.batch_id AND s."step" = 'publish' AND s."tableName" = 'Topic' AND s."undoneAt" IS NULL
    AND s."rowId" = t."id" AND t."retiredAt" IS NULL
  RETURNING s."id" AS sid)
UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

-- 6. Audit row.
INSERT INTO "AuditLog" ("actorId", "actorRole", "action", "target", "after", "severity")
SELECT NULL, 'SYSTEM', 'content.go_live_undo', 'batch:' || c.batch_id::text,
       jsonb_build_object('restored', (SELECT count(*) FROM "GoLiveSnapshot" s WHERE s."batchId" = c.batch_id AND s."undoneAt" IS NOT NULL),
                          'skipped', (SELECT count(*) FROM "GoLiveSnapshot" s WHERE s."batchId" = c.batch_id AND s."undoneAt" IS NULL)),
       'notice'
FROM _gu_cfg c WHERE c.batch_id IS NOT NULL;

COMMIT;

-- 7. Report (the editor shows this last result). With batch_id NULL it is the list of batches.
SELECT s."batchId", min(s."changedAt") AS "ranAt", s."step", s."tableName",
       count(*) AS "rows", count(*) FILTER (WHERE s."undoneAt" IS NOT NULL) AS "restored", count(*) FILTER (WHERE s."undoneAt" IS NULL) AS "skipped_or_not_undone"
FROM "GoLiveSnapshot" s, _gu_cfg c
WHERE c.batch_id IS NULL OR s."batchId" = c.batch_id
GROUP BY s."batchId", s."step", s."tableName"
ORDER BY min(s."changedAt") DESC, s."step", s."tableName";
