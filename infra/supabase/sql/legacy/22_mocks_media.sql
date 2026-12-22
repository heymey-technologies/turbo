-- Release 2.1 (CLAUDE.md 10a items 4 and 5): mock tests that follow the real exam pattern, pictures on questions and
-- options, Pro time-per-question, stricter Expo Challenge. Idempotent: safe to run again.
-- The same statements are the Prisma migration 20261201120000_mocks_media.

-- 1. Pictures and diagrams on questions. Option pictures live inside QuestionVersion.options JSON ({ id, text, imageUrl, imageAlt }).
ALTER TABLE "QuestionVersion" ADD COLUMN IF NOT EXISTS "imageUrl" TEXT;
ALTER TABLE "QuestionVersion" ADD COLUMN IF NOT EXISTS "imageAlt" TEXT;

-- 2. Pro report: seconds spent per question (client-reported, capped by the server).
ALTER TABLE "MockAnswer" ADD COLUMN IF NOT EXISTS "timeSpentSeconds" INTEGER NOT NULL DEFAULT 0;

-- 3. Expo Challenge: screenshots or recordings reported by the phone during the attempt.
ALTER TABLE "ExpoChallenge" ADD COLUMN IF NOT EXISTS "screenCaptures" INTEGER;

-- 4. Free plan limit, edited in Desk (Admin > Settings). Pro has no limit.
INSERT INTO "Setting" ("key", "value") VALUES
  ('exam_hall.free_full_mocks_per_week', '1')
ON CONFLICT ("key") DO NOTHING;

-- 5. Exam patterns as marking scheme version 2 of each exam's "written / paper-1" paper. Taken from the official
-- notifications named in sourceUrl. verifiedBy stays NULL, so the API reports verified=false and Desk (Tracks) asks
-- staff to check each one against the latest notification. Version 1 (the old placeholder) stays published so mocks
-- already built on it keep working; new mocks use version 2. Marks are exact fractions.
CREATE OR REPLACE FUNCTION pg_temp.hm_pattern(
  p_exam TEXT, p_paper_name TEXT, p_mode "PaperAnswerMode", p_minutes INT, p_source TEXT, p_sections JSONB
) RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE
  v_paper UUID;
  v_scheme UUID;
  v_total INT;
  s JSONB;
  i INT := 0;
BEGIN
  SELECT p."id" INTO v_paper
  FROM "Paper" p JOIN "ExamStage" st ON st."id" = p."stageId" JOIN "Exam" e ON e."id" = st."examId"
  WHERE e."code" = p_exam AND st."code" = 'written' AND p."code" = 'paper-1';
  IF v_paper IS NULL THEN
    RETURN; -- exam not seeded in this database
  END IF;
  UPDATE "Paper" SET "name" = p_paper_name, "answerMode" = p_mode, "sourceUrl" = p_source
  WHERE "id" = v_paper AND "verifiedBy" IS NULL;
  SELECT COALESCE(SUM((x->>'questions')::INT), 0) INTO v_total FROM jsonb_array_elements(p_sections) x;
  INSERT INTO "MarkingScheme" ("id", "paperId", "version", "durationMinutes", "totalQuestions", "status", "sourceUrl")
  VALUES (gen_random_uuid(), v_paper, 2, p_minutes, v_total, 'published', p_source)
  ON CONFLICT ("paperId", "version") DO NOTHING;
  SELECT "id" INTO v_scheme FROM "MarkingScheme" WHERE "paperId" = v_paper AND "version" = 2;
  FOR s IN SELECT * FROM jsonb_array_elements(p_sections) LOOP
    i := i + 1;
    INSERT INTO "PaperSection" (
      "id", "schemeId", "code", "name", "order", "questionCount",
      "correctMarksNum", "correctMarksDen", "wrongPenaltyNum", "wrongPenaltyDen", "sectionMinutes"
    ) VALUES (
      gen_random_uuid(), v_scheme, s->>'code', s->>'name', i, (s->>'questions')::INT,
      (s->>'num')::INT, (s->>'den')::INT, (s->>'pnum')::INT, (s->>'pden')::INT, NULLIF(s->>'minutes', '')::INT
    ) ON CONFLICT ("schemeId", "code") DO NOTHING;
  END LOOP;
END $$;

-- TNPSC Group 4 (CCSE-IV): 200 questions, 300 marks (1.5 each), 3 hours, OMR, no negative marking.
SELECT pg_temp.hm_pattern('tnpsc-group-4', 'Combined Civil Services Examination IV (Group 4), objective paper', 'objective_omr', 180,
  'https://www.tnpsc.gov.in/', '[
    {"code":"tamil","name":"Part A: Tamil eligibility-cum-scoring test","questions":100,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"general-studies","name":"Part B: General studies","questions":75,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1}
  ]');

-- SSC CGL Tier 1: 100 questions, 200 marks, 60 minutes, CBT, 0.5 marks off per wrong answer.
SELECT pg_temp.hm_pattern('ssc-cgl', 'Combined Graduate Level Tier 1', 'objective_cbt', 60,
  'https://ssc.gov.in/', '[
    {"code":"reasoning","name":"General intelligence and reasoning","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"general-awareness","name":"General awareness","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"quant","name":"Quantitative aptitude","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"english","name":"English comprehension","questions":25,"num":2,"den":1,"pnum":1,"pden":2}
  ]');

-- IBPS PO Prelims: 100 questions, 100 marks, 60 minutes with 20 minutes per section, CBT, a quarter mark off per wrong answer.
SELECT pg_temp.hm_pattern('ibps-po', 'Probationary Officer preliminary exam', 'objective_cbt', 60,
  'https://www.ibps.in/', '[
    {"code":"english","name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","name":"Quantitative aptitude","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');

-- UPSC CSE Prelims, General Studies Paper I: 100 questions, 200 marks, 2 hours, OMR, a third of the marks off per wrong answer.
SELECT pg_temp.hm_pattern('upsc-cse', 'Civil Services (Preliminary) General Studies Paper I', 'objective_omr', 120,
  'https://upsc.gov.in/', '[
    {"code":"gs-1","name":"General studies","questions":100,"num":2,"den":1,"pnum":2,"pden":3}
  ]');

-- CTET Paper I (classes 1-5): 150 questions, 150 marks, 150 minutes, OMR, no negative marking.
SELECT pg_temp.hm_pattern('ctet', 'CTET Paper I (classes 1 to 5)', 'objective_omr', 150,
  'https://ctet.nic.in/', '[
    {"code":"cdp","name":"Child development and pedagogy","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-1","name":"Language I","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-2","name":"Language II","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"maths","name":"Mathematics","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"evs","name":"Environmental studies","questions":30,"num":1,"den":1,"pnum":0,"pden":1}
  ]');
