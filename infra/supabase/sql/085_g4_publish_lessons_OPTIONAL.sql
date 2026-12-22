-- 085: OPTIONAL, FOUNDER APPROVAL. Publishes the new Group 4 lesson (086_g4_content) for the topics you list, and marks the older versions of
-- those topics superseded, so a topic ends with exactly ONE published lesson. Same action as a reviewer verifying the lesson in Desk (Review),
-- plus the clean-up Desk does not do: Desk publishes the new version but leaves the old one 'published'. The app shows the highest published
-- version, so learners would see the new lesson either way; this file keeps the data tidy (no topic with two published rows).
--
-- NOTHING RUNS BY DEFAULT: the list in step 0 is empty, so the file changes nothing until you put topic ids in it. There is no "all topics" form.
-- Only reviewer-approved topics belong in the list. Nobody has fact-checked these lessons line by line unless Desk shows a named reviewer;
-- reviewedBy stays empty here and reviewNote records 'bulk-085'. Running this is your decision to show the new lesson for the listed topics.
--
-- What it touches, per listed topic:
--   * target = the highest version that is published, or in review with reviewNote 'g4' (the rows 086 wrote). A Studio draft or any other
--     in_review row is never picked.
--   * target is published (publishedAt = now()) if it is still in review.
--   * every LOWER version of that topic that is published, in review or draft becomes 'superseded'. Nothing is deleted.
--   * a topic with no target is left alone, so a topic can never end up with no published lesson because of this file.
-- Safe to run again: a second run finds the target already published and the older ones already superseded.
-- Needs 086_g4_content (the new lessons) first. Run it in one go in the SQL editor (the temp table lives for the whole run).

-- 0. LIST: topic ids to publish. Replace the empty list; one quoted id per line. Example, the three gold topics:
--    '6b239eea-b88b-7add-8658-0cb57606a25b', '9b707e95-3152-7621-8d52-ce93048751b2', 'de1019f6-8e16-7948-8022-b9c5b12ec9c9'
DROP TABLE IF EXISTS g4_topics;
CREATE TEMP TABLE g4_topics ("topicId" uuid PRIMARY KEY);
INSERT INTO g4_topics ("topicId")
SELECT DISTINCT t::uuid FROM unnest(ARRAY[]::text[]) AS t; -- LIST (edit here)

-- 1. Preview: every lesson row of the listed topics, oldest first, and what this file would do with it.
SELECT l."topicId", l."version", l."status", l."reviewNote",
       CASE WHEN l."version" = x.v THEN 'TARGET: published' ELSE 'older: superseded' END AS action
FROM "Lesson" l
JOIN g4_topics g ON g."topicId" = l."topicId"
LEFT JOIN (
  SELECT "topicId", max("version") AS v FROM "Lesson"
  WHERE "status" = 'published' OR ("status" = 'in_review' AND "reviewNote" = 'g4')
  GROUP BY 1
) x ON x."topicId" = l."topicId"
WHERE x.v IS NOT NULL
ORDER BY l."topicId", l."version";

-- 2. Publish and supersede, in one transaction.
BEGIN;
CREATE TEMP TABLE g4_target ON COMMIT DROP AS
SELECT l."topicId", max(l."version") AS v FROM "Lesson" l JOIN g4_topics g ON g."topicId" = l."topicId"
WHERE l."status" = 'published' OR (l."status" = 'in_review' AND l."reviewNote" = 'g4')
GROUP BY 1;

UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-085'
FROM g4_target t WHERE l."topicId" = t."topicId" AND l."version" = t.v AND l."status" = 'in_review';

UPDATE "Lesson" l SET "status" = 'superseded', "updatedAt" = now()
FROM g4_target t WHERE l."topicId" = t."topicId" AND l."version" < t.v AND l."status" IN ('published', 'in_review', 'draft');
COMMIT;

-- 3. Verify. published_versions must be 1 for every listed topic (never 0 or 2). Topics you listed that show nothing here had no target.
SELECT g."topicId",
       count(*) FILTER (WHERE l."status" = 'published') AS published_versions,
       max(l."version") FILTER (WHERE l."status" = 'published') AS published_version,
       count(*) FILTER (WHERE l."status" = 'superseded') AS superseded_versions
FROM g4_topics g LEFT JOIN "Lesson" l ON l."topicId" = g."topicId"
GROUP BY 1 ORDER BY 1;
SELECT count(*) AS topics_with_two_published FROM (SELECT "topicId" FROM "Lesson" WHERE "status" = 'published' GROUP BY 1 HAVING count(*) > 1) d; -- must be 0

-- UNDO, one topic at a time (remove the dashes, fill in the topic id and the two versions from the step 1 preview you kept):
-- UPDATE "Lesson" SET "status" = 'in_review', "publishedAt" = NULL, "reviewNote" = 'g4', "updatedAt" = now() WHERE "topicId" = '<topic id>' AND "version" = <new version> AND "reviewNote" = 'bulk-085';
-- UPDATE "Lesson" SET "status" = 'published', "updatedAt" = now() WHERE "topicId" = '<topic id>' AND "version" = <the version that was published before>;
