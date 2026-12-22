-- 073/00: makes the held UGC NET topics visible on the Study Map (R30: Paper 1, Commerce, Computer Science, Education, Economics;
-- R35: the 55 Paper 2 subjects from 071). Same action as Desk, Ops, Content coverage, "Publish held topics" for ugc-net.
-- A topic is only a lamp. Lessons and questions show once they are published (see 01). Safe to run again.
-- To keep some subjects hidden, delete them from the topic list with a code filter, e.g. add: AND "code" NOT LIKE 'r35-ugc-net-tamil%'

-- 1. Preview
SELECT left(t."code", 3) AS batch, count(*) AS held_topics
FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id"
WHERE t."retiredAt" IS NOT NULL AND x."examCode" = 'ugc-net' AND (t."code" LIKE 'r30-%' OR t."code" LIKE 'r35-%')
GROUP BY 1 ORDER BY 1;

-- 2. Publish
BEGIN;
UPDATE "Topic" SET "retiredAt" = NULL
WHERE "retiredAt" IS NOT NULL AND ("code" LIKE 'r30-%' OR "code" LIKE 'r35-%')
  AND "id" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" = 'ugc-net');
COMMIT;

-- 3. Verify (still_held should be 0)
SELECT count(*) FILTER (WHERE t."retiredAt" IS NULL) AS live_topics, count(*) FILTER (WHERE t."retiredAt" IS NOT NULL) AS still_held
FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id"
WHERE x."examCode" = 'ugc-net' AND (t."code" LIKE 'r30-%' OR t."code" LIKE 'r35-%');
