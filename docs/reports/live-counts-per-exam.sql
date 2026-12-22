-- Live content per exam: READ ONLY (only SELECT, changes nothing).
-- Paste into the Supabase SQL editor of the PRODUCTION project and press Run.
-- One row per exam in the catalogue. Shows where a learner of that exam would find little or nothing.

SELECT
  e."code",
  e."name",
  e."status"                                              AS exam_status,
  count(DISTINCT t."topicId")                             AS topics,
  count(DISTINCT l."id") FILTER (WHERE l."status" = 'published') AS lessons_live,
  count(DISTINCT q."id") FILTER (WHERE q."status" = 'published') AS questions_live,
  count(DISTINCT q."id") FILTER (WHERE q."status" = 'published' AND q."pyqExamCode" IS NOT NULL) AS official_pyqs_live,
  count(DISTINCT q."id") FILTER (WHERE q."status" = 'in_review') AS questions_waiting_review,
  (SELECT count(*) FROM "Mock" m WHERE m."examCode" = e."code" AND m."status" = 'published') AS mocks_live
FROM "Exam" e
LEFT JOIN "TopicExamTag" t ON t."examCode" = e."code"
LEFT JOIN "Lesson"   l ON l."topicId" = t."topicId"
LEFT JOIN "Question" q ON q."topicId" = t."topicId"
GROUP BY e."code", e."name", e."status"
ORDER BY questions_live DESC, e."code";
