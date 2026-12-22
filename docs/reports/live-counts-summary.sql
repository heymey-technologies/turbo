-- Live content and business counts: READ ONLY (only SELECT, changes nothing).
-- Paste into the Supabase SQL editor of the PRODUCTION project and press Run. One table comes back.
-- It returns counts only, never names, emails or any other personal data.
-- Per-exam breakdown: docs/reports/live-counts-per-exam.sql

SELECT * FROM (
  -- Exams (tracks)
  SELECT 1 AS ord, 'exams' AS area, 'exams in catalogue' AS metric, count(*)::bigint AS value FROM "Exam"
  UNION ALL SELECT 2, 'exams', 'exams published (learners can pick)', count(*) FROM "Exam" WHERE "status" = 'published'
  UNION ALL SELECT 3, 'exams', 'exams marked full prep', count(*) FROM "Exam" WHERE "fullPrep" AND "status" = 'published'
  UNION ALL SELECT 4, 'exams', 'published exams with at least 1 published question',
    count(DISTINCT e."code") FROM "Exam" e
    JOIN "TopicExamTag" t ON t."examCode" = e."code"
    JOIN "Question" q ON q."topicId" = t."topicId" AND q."status" = 'published'
    WHERE e."status" = 'published'
  UNION ALL SELECT 5, 'exams', 'exam papers with a marking scheme (mock builder can use them)', count(DISTINCT m."paperId")
    FROM "MarkingScheme" m
  UNION ALL SELECT 6, 'exams', 'eligibility rules', count(*) FROM "EligibilityRule"

  -- Syllabus
  UNION ALL SELECT 10, 'syllabus', 'subjects', count(*) FROM "Subject"
  UNION ALL SELECT 11, 'syllabus', 'topics (lamps), not retired', count(*) FROM "Topic" WHERE "retiredAt" IS NULL
  UNION ALL SELECT 12, 'syllabus', 'topic-to-exam links', count(*) FROM "TopicExamTag"

  -- Lessons
  UNION ALL SELECT 20, 'lessons', 'lessons: ' || "status", count(*) FROM "Lesson" GROUP BY "status"
  UNION ALL SELECT 25, 'lessons', 'published lessons checked by a named reviewer', count(*) FROM "Lesson" WHERE "status" = 'published' AND "reviewedBy" IS NOT NULL
  UNION ALL SELECT 26, 'lessons', 'published lessons: median words',
    (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY array_length(regexp_split_to_array(trim("bodyMarkdown"), '\s+'), 1))::bigint
     FROM "Lesson" WHERE "status" = 'published')
  UNION ALL SELECT 27, 'lessons', 'published topics with no published lesson',
    (SELECT count(*) FROM "Topic" tp WHERE tp."retiredAt" IS NULL
       AND NOT EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = tp."id" AND l."status" = 'published'))

  -- Questions
  UNION ALL SELECT 30, 'questions', 'questions: ' || "status", count(*) FROM "Question" GROUP BY "status"
  UNION ALL SELECT 35, 'questions', 'published official PYQs (from real papers)', count(*) FROM "Question" WHERE "status" = 'published' AND "pyqExamCode" IS NOT NULL
  UNION ALL SELECT 36, 'questions', 'published original practice questions', count(*) FROM "Question" WHERE "status" = 'published' AND "pyqExamCode" IS NULL
  UNION ALL SELECT 37, 'questions', 'published, bulk-published without review (label: practice set, not official)', count(*) FROM "Question" WHERE "status" = 'published' AND "reviewNote" LIKE 'bulk-%'
  UNION ALL SELECT 38, 'questions', 'published versions checked by a named reviewer', count(*)
    FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
    WHERE q."status" = 'published' AND v."reviewedBy" IS NOT NULL
  UNION ALL SELECT 39, 'questions', 'published questions with an image', count(*)
    FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
    WHERE q."status" = 'published' AND (v."imageUrl" IS NOT NULL OR v."options"::text LIKE '%imageUrl%')

  -- Mocks and papers
  UNION ALL SELECT 40, 'mocks', 'mocks: ' || "status" || ' / ' || "kind"::text, count(*) FROM "Mock" GROUP BY "status", "kind"
  UNION ALL SELECT 45, 'papers', 'official papers downloaded (PDF files)', count(*) FROM "PaperFile"
  UNION ALL SELECT 46, 'papers', 'paper drafts: ' || coalesce("reviewState", 'none'), count(*) FROM "PaperDraftMeta" GROUP BY "reviewState"

  -- Users and money (counts only)
  UNION ALL SELECT 60, 'users', 'accounts (not deleted)', count(*) FROM "User" WHERE "deletedAt" IS NULL
  UNION ALL SELECT 61, 'users', 'accounts created in the last 30 days', count(*) FROM "User" WHERE "deletedAt" IS NULL AND "createdAt" > now() - interval '30 days'
  UNION ALL SELECT 62, 'money', 'active Pro entitlements', count(*) FROM "Entitlement"
    WHERE "kind" = 'pro' AND "revokedAt" IS NULL AND "startsAt" <= now() AND ("endsAt" IS NULL OR "endsAt" > now())
  UNION ALL SELECT 63, 'money', 'subscriptions: ' || "status", count(*) FROM "Subscription" GROUP BY "status"
) s
ORDER BY ord, metric;
