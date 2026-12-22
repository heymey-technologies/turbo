-- 025_exam_papers_and_patterns: what the Exam Hall mock builder needs. Run after 016 (topics). Safe to run again.
--   1. "PaperSection"."topicPrefixes": which topics may fill each section.
--   2. For the 17 exams of 017: the stage, paper and published marking scheme (version 2), with the same sections,
--      marks and sources as 017. verifiedBy stays NULL until staff check each against the current notification.
--   3. Every other published exam with topics and no published pattern gets a PRACTICE paper (25 questions,
--      30 minutes, 1 mark, no negative marking). It is not an official pattern and every mock from it says so.
--      Mains and other descriptive exams are skipped.
--   4. The daily build-mocks schedule (needs 013).
-- A pattern staff already published (any version) is never overwritten.

BEGIN;

ALTER TABLE "PaperSection" ADD COLUMN IF NOT EXISTS "topicPrefixes" TEXT[] DEFAULT ARRAY[]::TEXT[];

INSERT INTO "Setting" ("key", "value") VALUES
  ('exam_hall.mock_target_full', '10'),
  ('exam_hall.mock_target_sectional', '5'),
  ('exam_hall.mock_free_full', '2')
ON CONFLICT ("key") DO NOTHING;

CREATE OR REPLACE FUNCTION pg_temp.hm_paper(p_exam TEXT, p_stage TEXT, p_stage_name TEXT, p_order INT, p_paper TEXT, p_name TEXT, p_mode "PaperAnswerMode", p_source TEXT)
RETURNS UUID LANGUAGE plpgsql AS $$
DECLARE v_exam UUID; v_stage UUID; v_paper UUID;
BEGIN
  SELECT "id" INTO v_exam FROM "Exam" WHERE "code" = p_exam;
  IF v_exam IS NULL THEN RETURN NULL; END IF;
  INSERT INTO "ExamStage" ("id", "examId", "code", "name", "order")
  VALUES (gen_random_uuid(), v_exam, p_stage, p_stage_name, p_order) ON CONFLICT ("examId", "code") DO NOTHING;
  SELECT "id" INTO v_stage FROM "ExamStage" WHERE "examId" = v_exam AND "code" = p_stage;
  INSERT INTO "Paper" ("id", "stageId", "code", "name", "order", "answerMode", "status", "sourceUrl")
  VALUES (gen_random_uuid(), v_stage, p_paper, p_name, 1, p_mode, 'published', p_source) ON CONFLICT ("stageId", "code") DO NOTHING;
  SELECT "id" INTO v_paper FROM "Paper" WHERE "stageId" = v_stage AND "code" = p_paper;
  RETURN v_paper;
END $$;

CREATE OR REPLACE FUNCTION pg_temp.hm_official(p_exam TEXT, p_name TEXT, p_mode "PaperAnswerMode", p_minutes INT, p_source TEXT, p_sections JSONB)
RETURNS VOID LANGUAGE plpgsql AS $$
DECLARE v_paper UUID; v_scheme UUID; v_total INT; s JSONB; i INT := 0; v_prefixes TEXT[];
BEGIN
  v_paper := pg_temp.hm_paper(p_exam, 'written', 'Written exam', 1, 'paper-1', p_name, p_mode, p_source);
  IF v_paper IS NULL THEN RETURN; END IF;
  SELECT COALESCE(SUM((x->>'questions')::INT), 0) INTO v_total FROM jsonb_array_elements(p_sections) x;
  INSERT INTO "MarkingScheme" ("id", "paperId", "version", "durationMinutes", "totalQuestions", "status", "sourceUrl")
  VALUES (gen_random_uuid(), v_paper, 2, p_minutes, v_total, 'published', p_source)
  ON CONFLICT ("paperId", "version") DO NOTHING;
  SELECT "id" INTO v_scheme FROM "MarkingScheme" WHERE "paperId" = v_paper AND "version" = 2;
  FOR s IN SELECT * FROM jsonb_array_elements(p_sections) LOOP
    i := i + 1;
    v_prefixes := ARRAY(SELECT jsonb_array_elements_text(s->'prefixes'));
    INSERT INTO "PaperSection" ("id", "schemeId", "code", "name", "order", "questionCount",
      "correctMarksNum", "correctMarksDen", "wrongPenaltyNum", "wrongPenaltyDen", "sectionMinutes", "topicPrefixes")
    VALUES (gen_random_uuid(), v_scheme, s->>'code', s->>'name', i, (s->>'questions')::INT,
      (s->>'num')::INT, (s->>'den')::INT, (s->>'pnum')::INT, (s->>'pden')::INT, NULLIF(s->>'minutes', '')::INT, v_prefixes)
    ON CONFLICT ("schemeId", "code") DO NOTHING;
    -- Sections made earlier by 017 get their prefixes; prefixes already set are kept.
    UPDATE "PaperSection" SET "topicPrefixes" = v_prefixes
    WHERE "schemeId" = v_scheme AND "code" = s->>'code' AND COALESCE(cardinality("topicPrefixes"), 0) = 0;
  END LOOP;
END $$;

-- Official patterns (same numbers and sources as 017).
SELECT pg_temp.hm_official('tnpsc-group-4', 'Combined Civil Services Examination IV (Group 4), objective paper', 'objective_omr', 180,
  'https://www.tnpsc.gov.in/', '[
    {"code":"tamil","prefixes":["tamil-language."],"name":"Part A: Tamil eligibility-cum-scoring test","questions":100,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"general-studies","prefixes":["tnpsc-gs.","tamil-nadu.","current-affairs."],"name":"Part B: General studies","questions":75,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","prefixes":["quant.","reasoning."],"name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_official('ssc-cgl', 'Combined Graduate Level Tier 1', 'objective_cbt', 60,
  'https://ssc.gov.in/', '[
    {"code":"reasoning","prefixes":["reasoning."],"name":"General intelligence and reasoning","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"general-awareness","prefixes":["general-studies.","current-affairs.","banking-awareness.","computer-awareness.","defence."],"name":"General awareness","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"quant","prefixes":["quant."],"name":"Quantitative aptitude","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"english","prefixes":["english."],"name":"English comprehension","questions":25,"num":2,"den":1,"pnum":1,"pden":2}
  ]');
SELECT pg_temp.hm_official('ibps-po', 'Probationary Officer preliminary exam', 'objective_cbt', 60,
  'https://www.ibps.in/', '[
    {"code":"english","prefixes":["english."],"name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","prefixes":["quant."],"name":"Quantitative aptitude","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","prefixes":["reasoning."],"name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');
SELECT pg_temp.hm_official('upsc-cse', 'Civil Services (Preliminary) General Studies Paper I', 'objective_omr', 120,
  'https://upsc.gov.in/', '[
    {"code":"gs-1","prefixes":["general-studies.","environment.","current-affairs."],"name":"General studies","questions":100,"num":2,"den":1,"pnum":2,"pden":3}
  ]');
SELECT pg_temp.hm_official('ctet', 'CTET Paper I (classes 1 to 5)', 'objective_omr', 150,
  'https://ctet.nic.in/', '[
    {"code":"cdp","prefixes":["pedagogy."],"name":"Child development and pedagogy","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-1","prefixes":["ctet-content.language-i-"],"name":"Language I","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-2","prefixes":["ctet-content.language-ii-"],"name":"Language II","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"maths","prefixes":["ctet-content.mathematics-"],"name":"Mathematics","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"evs","prefixes":["ctet-content.environmental-"],"name":"Environmental studies","questions":30,"num":1,"den":1,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_official('tnpsc-group-2', 'Combined Civil Services (Preliminary) Examination II, objective paper', 'objective_omr', 180,
  'https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf', '[
    {"code":"general-studies","prefixes":["tnpsc-gs.","tamil-nadu.","current-affairs."],"name":"Part A: General studies (degree standard)","questions":75,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","prefixes":["quant.","reasoning."],"name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"language","prefixes":["tnpsc-english."],"name":"Part C: General Tamil or General English","questions":100,"num":3,"den":2,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_official('tnpsc-group-2a', 'Combined Civil Services (Preliminary) Examination II, objective paper', 'objective_omr', 180,
  'https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf', '[
    {"code":"general-studies","prefixes":["tnpsc-gs.","tamil-nadu.","current-affairs."],"name":"Part A: General studies (degree standard)","questions":75,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","prefixes":["quant.","reasoning."],"name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"language","prefixes":["tnpsc-english."],"name":"Part C: General Tamil or General English","questions":100,"num":3,"den":2,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_official('tnpsc-group-1', 'Combined Civil Services (Preliminary) Examination I, objective paper', 'objective_omr', 180,
  'https://tnpsc.gov.in/static_pdf/syllabus/497_group%201%20preliminary%20syllabus.pdf', '[
    {"code":"general-studies","prefixes":["tnpsc-gs.","tamil-nadu.","general-studies.","current-affairs.","environment."],"name":"Part A: General studies (degree standard)","questions":175,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","prefixes":["quant.","reasoning."],"name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_official('ssc-chsl', 'Combined Higher Secondary Level Tier 1', 'objective_cbt', 60,
  'https://ssc.gov.in/', '[
    {"code":"english","prefixes":["english."],"name":"English language","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"reasoning","prefixes":["reasoning."],"name":"General intelligence","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"quant","prefixes":["quant."],"name":"Quantitative aptitude","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"general-awareness","prefixes":["general-studies.","current-affairs.","banking-awareness.","computer-awareness.","defence."],"name":"General awareness","questions":25,"num":2,"den":1,"pnum":1,"pden":2}
  ]');
SELECT pg_temp.hm_official('ibps-clerk', 'Clerk preliminary exam', 'objective_cbt', 60,
  'https://www.ibps.in/', '[
    {"code":"english","prefixes":["english."],"name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","prefixes":["quant."],"name":"Numerical ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","prefixes":["reasoning."],"name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');
SELECT pg_temp.hm_official('sbi-po', 'Probationary Officer preliminary exam', 'objective_cbt', 60,
  'https://sbi.co.in/web/careers', '[
    {"code":"english","prefixes":["english."],"name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","prefixes":["quant."],"name":"Quantitative aptitude","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","prefixes":["reasoning."],"name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');
SELECT pg_temp.hm_official('sbi-clerk', 'Junior Associate preliminary exam', 'objective_cbt', 60,
  'https://sbi.co.in/web/careers', '[
    {"code":"english","prefixes":["english."],"name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","prefixes":["quant."],"name":"Numerical ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","prefixes":["reasoning."],"name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');
SELECT pg_temp.hm_official('rrb-ntpc', 'NTPC first stage CBT', 'objective_cbt', 90,
  'https://indianrailways.gov.in/', '[
    {"code":"general-awareness","prefixes":["general-studies.","current-affairs.","banking-awareness.","computer-awareness.","defence."],"name":"General awareness","questions":40,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"quant","prefixes":["quant."],"name":"Mathematics","questions":30,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"reasoning","prefixes":["reasoning."],"name":"General intelligence and reasoning","questions":30,"num":1,"den":1,"pnum":1,"pden":3}
  ]');
SELECT pg_temp.hm_official('rrb-group-d', 'Group D CBT', 'objective_cbt', 90,
  'https://indianrailways.gov.in/', '[
    {"code":"general-science","prefixes":["general-studies.physics-in-daily-life","general-studies.chemistry-in-daily-life","general-studies.biology-and-health"],"name":"General science","questions":25,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"quant","prefixes":["quant."],"name":"Mathematics","questions":25,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"reasoning","prefixes":["reasoning."],"name":"General intelligence and reasoning","questions":30,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"general-awareness","prefixes":["general-studies.","current-affairs.","banking-awareness.","computer-awareness.","defence."],"name":"General awareness and current affairs","questions":20,"num":1,"den":1,"pnum":1,"pden":3}
  ]');
SELECT pg_temp.hm_official('afcat', 'AFCAT online test', 'objective_cbt', 120,
  'https://afcat.cdac.in/', '[
    {"code":"general-awareness","prefixes":["general-studies.","current-affairs.","banking-awareness.","computer-awareness.","defence."],"name":"General awareness","questions":25,"num":3,"den":1,"pnum":1,"pden":1},
    {"code":"english","prefixes":["english."],"name":"Verbal ability in English","questions":30,"num":3,"den":1,"pnum":1,"pden":1},
    {"code":"quant","prefixes":["quant."],"name":"Numerical ability","questions":15,"num":3,"den":1,"pnum":1,"pden":1},
    {"code":"reasoning","prefixes":["reasoning."],"name":"Reasoning and military aptitude","questions":30,"num":3,"den":1,"pnum":1,"pden":1}
  ]');
SELECT pg_temp.hm_official('tn-tet', 'TN TET Paper I', 'objective_omr', 180,
  'https://www.trb.tn.gov.in/', '[
    {"code":"cdp","prefixes":["pedagogy."],"name":"Child development and pedagogy","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-1","prefixes":["tamil-language."],"name":"Language I","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-2","prefixes":["ctet-content.language-ii-"],"name":"Language II (English)","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"maths","prefixes":["ctet-content.mathematics-"],"name":"Mathematics","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"evs","prefixes":["ctet-content.environmental-"],"name":"Environmental studies","questions":30,"num":1,"den":1,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_official('cs-foundation', 'Company Secretary Executive Entrance Test', 'objective_cbt', 120,
  'https://www.icsi.edu/', '[
    {"code":"business-communication","prefixes":["cs-foundation.business-communication"],"name":"Business communication","questions":35,"num":10,"den":7,"pnum":0,"pden":1},
    {"code":"legal-aptitude","prefixes":["cs-foundation.legal-","cs-foundation.logical-reasoning"],"name":"Legal aptitude and logical reasoning","questions":35,"num":10,"den":7,"pnum":0,"pden":1},
    {"code":"economic-environment","prefixes":["cs-foundation.economic-"],"name":"Economic and business environment","questions":35,"num":10,"den":7,"pnum":0,"pden":1},
    {"code":"current-affairs","prefixes":["current-affairs.","cs-foundation.current-affairs"],"name":"Current affairs","questions":35,"num":10,"den":7,"pnum":0,"pden":1}
  ]');

-- Practice patterns for the rest.
DO $$
DECLARE r RECORD; v_paper UUID; v_scheme UUID;
BEGIN
  FOR r IN
    SELECT e."code", e."officialUrl", array_agg(DISTINCT split_part(t."code", '.', 1) || '.') AS prefixes
    FROM "Exam" e
    JOIN "TopicExamTag" g ON g."examCode" = e."code"
    JOIN "Topic" t ON t."id" = g."topicId"
    WHERE e."status" = 'published' AND e."code" NOT LIKE '%mains%'
      AND NOT EXISTS (
        SELECT 1 FROM "ExamStage" st JOIN "Paper" p ON p."stageId" = st."id"
        JOIN "MarkingScheme" ms ON ms."paperId" = p."id" AND ms."status" = 'published'
        WHERE st."examId" = e."id")
    GROUP BY e."code", e."officialUrl"
  LOOP
    v_paper := pg_temp.hm_paper(r."code", 'practice', 'Practice', 99, 'practice', 'Practice test (not the official pattern)', 'objective_cbt', r."officialUrl");
    INSERT INTO "MarkingScheme" ("id", "paperId", "version", "durationMinutes", "totalQuestions", "status", "sourceUrl")
    VALUES (gen_random_uuid(), v_paper, 1, 30, 25, 'published', r."officialUrl") ON CONFLICT ("paperId", "version") DO NOTHING;
    SELECT "id" INTO v_scheme FROM "MarkingScheme" WHERE "paperId" = v_paper AND "version" = 1;
    INSERT INTO "PaperSection" ("id", "schemeId", "code", "name", "order", "questionCount", "correctMarksNum", "wrongPenaltyNum", "topicPrefixes")
    VALUES (gen_random_uuid(), v_scheme, 'practice', 'Practice questions', 1, 25, 1, 0, r.prefixes)
    ON CONFLICT ("schemeId", "code") DO NOTHING;
  END LOOP;
END $$;

-- Daily at 03:30 to 03:50 IST (three calls: the job is chunked and idempotent). Skipped where 013 or pg_cron is absent.
DO $$
BEGIN
  IF to_regprocedure('public.heymey_run_job(text)') IS NOT NULL AND to_regnamespace('cron') IS NOT NULL THEN
    PERFORM cron.schedule('heymey-build-mocks', '0,10,20 22 * * *', $cron$SELECT public.heymey_run_job('build-mocks')$cron$);
  END IF;
END $$;

COMMIT;

-- Verify: official = 17 on a database with the full catalogue; practice > 0; sections_without_topics counts only
-- sections staff made by hand.
SELECT
  count(DISTINCT p."id") FILTER (WHERE p."code" <> 'practice') AS official,
  count(DISTINCT p."id") FILTER (WHERE p."code" = 'practice') AS practice,
  count(*) FILTER (WHERE COALESCE(cardinality(s."topicPrefixes"), 0) = 0) AS sections_without_topics
FROM "Paper" p
JOIN "MarkingScheme" ms ON ms."paperId" = p."id" AND ms."status" = 'published'
JOIN "PaperSection" s ON s."schemeId" = ms."id";
