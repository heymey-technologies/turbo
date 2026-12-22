-- r35_publish_everything_undo.sql: FOUNDER ACTION. Reverses one batch of r35_publish_everything_now.sql from "GoLiveSnapshot".
-- Paste the WHOLE file into the Supabase SQL editor and run it. Take a fresh backup before running on production (CLAUDE.md section 11).
--
-- With no edit it undoes the LATEST r35 batch that still has rows to restore (an attestation batch counts as a batch, so run this
-- file once to remove the attestation, and again to undo the publish). To undo a different batch (several batches: undo the
-- NEWEST first), put its id in the first line of the block below, for example
--     v_override uuid := 'a1b2c3d4-0000-0000-0000-000000000000';
-- The batch id is in the first row of the result table of the publish file, and in "AuditLog" (action content.go_live_sql).
-- A batch of the older r34 file can be undone here the same way by giving its id (r34 rows carry the marker 'r34-go-live').
--
-- WHAT IT RESTORES (from the old values saved before the batch ran)
--   * topics become held again (retiredAt as it was); lessons and questions go back to their old status, publishedAt, reviewedBy
--     and reviewNote; an attestation (step 'attest') is removed;
--   * question rows that r35 CREATED from paper drafts go back to in_review (hidden, as after a take-down; nothing is deleted, so
--     learner history stays intact) and their drafts go back to their old status (pending) and review facts. The draft keeps its
--     link to that hidden question, so a later run publishes the same question again instead of making a second one.
-- WHAT IT SKIPS ON PURPOSE: a row somebody changed after the batch (no longer 'published', or whose reviewNote is no longer the
-- batch marker, for example because Desk edited or retired it). Those stay as they are and are counted as "skipped" in the result.
-- Safe to run again: restored rows are marked "undoneAt" and are not restored twice.

DO $r35undo$
DECLARE
  v_override uuid := NULL;      -- EDIT only to undo a specific batch. NULL = the latest r35 batch that still has rows to restore.
  v_batch    uuid;
BEGIN
  IF to_regclass('public."GoLiveSnapshot"') IS NULL THEN
    RAISE EXCEPTION 'r35 undo: "GoLiveSnapshot" does not exist. Nothing was published by the r34 or r35 file in this database.';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtext('heymey-go-live-publish'));

  IF v_override IS NOT NULL THEN
    IF NOT EXISTS (SELECT 1 FROM "GoLiveSnapshot" s WHERE s."batchId" = v_override) THEN
      RAISE EXCEPTION 'r35 undo: no batch with the id %.', v_override;
    END IF;
    v_batch := v_override;
  ELSE
    SELECT s."batchId" INTO v_batch
    FROM "GoLiveSnapshot" s
    JOIN "AuditLog" a ON a."action" IN ('content.go_live_sql', 'content.go_live_attest') AND a."after" ->> 'marker' = 'r35-publish-all' AND a."target" = 'batch:' || s."batchId"::text
    WHERE s."undoneAt" IS NULL
    GROUP BY s."batchId" ORDER BY max(s."changedAt") DESC LIMIT 1;
    IF v_batch IS NULL THEN
      PERFORM set_config('r35undo.batch', '', false);
      RETURN;   -- nothing to undo; the report below says so
    END IF;
  END IF;
  PERFORM set_config('r35undo.batch', v_batch::text, false);

  -- 1. Attestations of this batch (reviewedBy / verified back to what it was), only where nobody changed them since.
  WITH r AS (
    UPDATE "QuestionVersion" v SET "reviewedBy" = (s."oldValues" ->> 'reviewedBy')::uuid
    FROM "GoLiveSnapshot" s
    WHERE s."batchId" = v_batch AND s."step" = 'attest' AND s."tableName" = 'QuestionVersion' AND s."undoneAt" IS NULL
      AND s."rowId" = v."id" AND v."reviewedBy" IS NOT DISTINCT FROM (s."newValues" ->> 'reviewedBy')::uuid
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  WITH r AS (
    UPDATE "Lesson" l SET "reviewedBy" = (s."oldValues" ->> 'reviewedBy')::uuid, "updatedAt" = now()
    FROM "GoLiveSnapshot" s
    WHERE s."batchId" = v_batch AND s."step" = 'attest' AND s."tableName" = 'Lesson' AND s."undoneAt" IS NULL
      AND s."rowId" = l."id" AND l."reviewedBy" IS NOT DISTINCT FROM (s."newValues" ->> 'reviewedBy')::uuid
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  WITH r AS (
    UPDATE "PaperDraftMeta" m
    SET "verifiedAt" = (s."oldValues" ->> 'verifiedAt')::timestamptz, "verifiedBy" = (s."oldValues" ->> 'verifiedBy')::uuid, "updatedAt" = now()
    FROM "GoLiveSnapshot" s
    WHERE s."batchId" = v_batch AND s."step" = 'attest' AND s."tableName" = 'PaperDraftMeta' AND s."undoneAt" IS NULL
      AND s."rowId" = m."draftId" AND m."verifiedBy" IS NOT DISTINCT FROM (s."newValues" ->> 'verifiedBy')::uuid
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 2. Question versions first (the guard below looks at the question's marker, which step 3 removes).
  WITH r AS (
    UPDATE "QuestionVersion" v
    SET "status" = o."status", "publishedAt" = o."publishedAt", "reviewedBy" = o."reviewedBy"
    FROM "GoLiveSnapshot" s
    CROSS JOIN LATERAL jsonb_populate_record(NULL::"QuestionVersion", s."oldValues") o
    JOIN "Question" q ON q."id" = (SELECT v2."questionId" FROM "QuestionVersion" v2 WHERE v2."id" = s."rowId")
    WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'QuestionVersion' AND s."undoneAt" IS NULL
      AND s."rowId" = v."id" AND v."status" = 'published'
      AND (q."reviewNote" IN ('r35-publish-all', 'r34-go-live')
           OR NOT EXISTS (SELECT 1 FROM "GoLiveSnapshot" sq WHERE sq."batchId" = v_batch AND sq."step" = 'publish' AND sq."tableName" = 'Question' AND sq."rowId" = q."id"))
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 3. Questions (including those created from paper drafts: they go back to in_review, nothing is deleted).
  WITH r AS (
    UPDATE "Question" q SET "status" = o."status", "reviewNote" = o."reviewNote"
    FROM "GoLiveSnapshot" s
    CROSS JOIN LATERAL jsonb_populate_record(NULL::"Question", s."oldValues") o
    WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'Question' AND s."undoneAt" IS NULL
      AND s."rowId" = q."id" AND q."status" = 'published' AND q."reviewNote" IN ('r35-publish-all', 'r34-go-live')
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 4. Paper drafts back to their old status and review facts (only those still carrying the batch marker).
  WITH r AS (
    UPDATE "PaperQuestionDraft" d
    SET "status" = o."status", "reviewedAt" = o."reviewedAt", "reviewNote" = o."reviewNote", "reviewedBy" = o."reviewedBy", "updatedAt" = now()
    FROM "GoLiveSnapshot" s
    CROSS JOIN LATERAL jsonb_populate_record(NULL::"PaperQuestionDraft", s."oldValues") o
    WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'PaperQuestionDraft' AND s."undoneAt" IS NULL
      AND s."rowId" = d."id" AND d."status" = 'approved' AND d."reviewNote" = 'r35-publish-all'
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 5. Draft review facts (topic mapping, auto-published stamp), only for drafts restored in step 4.
  WITH r AS (
    UPDATE "PaperDraftMeta" m
    SET "topicId" = (s."oldValues" ->> 'topicId')::uuid, "mapConfidence" = (s."oldValues" ->> 'mapConfidence')::real, "mapMethod" = s."oldValues" ->> 'mapMethod',
        "autoPublishedAt" = (s."oldValues" ->> 'autoPublishedAt')::timestamptz, "takenDownAt" = (s."oldValues" ->> 'takenDownAt')::timestamptz, "updatedAt" = now()
    FROM "GoLiveSnapshot" s
    WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'PaperDraftMeta' AND s."undoneAt" IS NULL AND s."rowId" = m."draftId"
      AND EXISTS (SELECT 1 FROM "GoLiveSnapshot" sd WHERE sd."batchId" = v_batch AND sd."step" = 'publish' AND sd."tableName" = 'PaperQuestionDraft'
                    AND sd."rowId" = m."draftId" AND sd."undoneAt" IS NOT NULL)
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 6. Lessons.
  WITH r AS (
    UPDATE "Lesson" l SET "status" = o."status", "publishedAt" = o."publishedAt", "reviewedBy" = o."reviewedBy", "reviewNote" = o."reviewNote", "updatedAt" = now()
    FROM "GoLiveSnapshot" s
    CROSS JOIN LATERAL jsonb_populate_record(NULL::"Lesson", s."oldValues") o
    WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'Lesson' AND s."undoneAt" IS NULL
      AND s."rowId" = l."id" AND l."status" = 'published' AND l."reviewNote" IN ('r35-publish-all', 'r34-go-live')
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 7. Topics: held again, with the retiredAt they had.
  WITH r AS (
    UPDATE "Topic" t SET "retiredAt" = o."retiredAt"
    FROM "GoLiveSnapshot" s
    CROSS JOIN LATERAL jsonb_populate_record(NULL::"Topic", s."oldValues") o
    WHERE s."batchId" = v_batch AND s."step" = 'publish' AND s."tableName" = 'Topic' AND s."undoneAt" IS NULL
      AND s."rowId" = t."id" AND t."retiredAt" IS NULL
    RETURNING s."id" AS sid)
  UPDATE "GoLiveSnapshot" g SET "undoneAt" = now() FROM r WHERE g."id" = r.sid;

  -- 8. Audit row.
  INSERT INTO "AuditLog" ("actorId", "actorRole", "action", "target", "after", "severity")
  VALUES (NULL, 'SYSTEM', 'content.go_live_undo', 'batch:' || v_batch::text,
          jsonb_build_object('marker', 'r35-publish-all',
            'restored', (SELECT count(*) FROM "GoLiveSnapshot" s WHERE s."batchId" = v_batch AND s."undoneAt" IS NOT NULL),
            'skipped', (SELECT count(*) FROM "GoLiveSnapshot" s WHERE s."batchId" = v_batch AND s."undoneAt" IS NULL)),
          'notice');
END
$r35undo$;

-- Report (the editor shows this last result): what the batch changed, what was restored, what was skipped.
SELECT CASE WHEN nullif(current_setting('r35undo.batch', true), '') IS NULL THEN 'nothing to undo: no r35 batch has rows left to restore' ELSE 'batch ' || current_setting('r35undo.batch', true) END AS batch,
       s."step", s."tableName", count(*) AS "rows",
       count(*) FILTER (WHERE s."undoneAt" IS NOT NULL) AS "restored",
       count(*) FILTER (WHERE s."undoneAt" IS NULL) AS "skipped_or_not_undone"
FROM "GoLiveSnapshot" s
WHERE s."batchId"::text = nullif(current_setting('r35undo.batch', true), '')
GROUP BY s."step", s."tableName"
UNION ALL
SELECT 'nothing to undo: no r35 batch has rows left to restore', '-', '-', 0, 0, 0
WHERE nullif(current_setting('r35undo.batch', true), '') IS NULL
ORDER BY 2, 3;
