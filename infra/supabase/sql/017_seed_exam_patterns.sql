-- 017_seed_exam_patterns: official exam patterns (sections, marks, negative marking, time) as marking scheme version 2
-- of each exam's "written / paper-1" paper. Taken from the official notification named in each sourceUrl. verifiedBy
-- stays NULL, so the API reports verified=false and Desk (Tracks) asks staff to check each one against the latest
-- notification. Marks are exact fractions. Safe to run again.
--
-- An exam whose "written / paper-1" paper does not exist yet is skipped. On a freshly rebuilt database no exam has its
-- stages and papers yet: create them in Desk (Tracks), then run this file again. The verification SELECT shows how many
-- of the seventeen patterns are in place.

BEGIN;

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

-- R24 (founder catalogue, 2026-12-02). Question splits for the TNPSC papers are read from the official syllabi
-- (codes 495 and 497, dated 12.12.2024, tnpsc.gov.in/static_pdf/syllabus/, retrieved 2026-12-02). Marks, time and
-- negative marking for every entry below must be checked by staff against the current notification in Desk (Tracks)
-- before verifiedBy is set; until then the API reports verified=false.

-- TNPSC Group 2 and 2A prelims (CCSE-II, code 495): 200 questions, 1.5 marks each, 3 hours, OMR, no negative marking.
SELECT pg_temp.hm_pattern('tnpsc-group-2', 'Combined Civil Services (Preliminary) Examination II, objective paper', 'objective_omr', 180,
  'https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf', '[
    {"code":"general-studies","name":"Part A: General studies (degree standard)","questions":75,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"language","name":"Part C: General Tamil or General English","questions":100,"num":3,"den":2,"pnum":0,"pden":1}
  ]');
SELECT pg_temp.hm_pattern('tnpsc-group-2a', 'Combined Civil Services (Preliminary) Examination II, objective paper', 'objective_omr', 180,
  'https://tnpsc.gov.in/static_pdf/syllabus/495_Group%20II%20and%20IIA%20prelims.pdf', '[
    {"code":"general-studies","name":"Part A: General studies (degree standard)","questions":75,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"language","name":"Part C: General Tamil or General English","questions":100,"num":3,"den":2,"pnum":0,"pden":1}
  ]');

-- TNPSC Group 1 prelims (CCSE-I, code 497): 200 questions, 1.5 marks each, 3 hours, OMR, no negative marking.
SELECT pg_temp.hm_pattern('tnpsc-group-1', 'Combined Civil Services (Preliminary) Examination I, objective paper', 'objective_omr', 180,
  'https://tnpsc.gov.in/static_pdf/syllabus/497_group%201%20preliminary%20syllabus.pdf', '[
    {"code":"general-studies","name":"Part A: General studies (degree standard)","questions":175,"num":3,"den":2,"pnum":0,"pden":1},
    {"code":"aptitude","name":"Part B: Aptitude and mental ability","questions":25,"num":3,"den":2,"pnum":0,"pden":1}
  ]');

-- SSC CHSL Tier 1: 100 questions, 200 marks, 60 minutes, CBT, 0.5 marks off per wrong answer.
SELECT pg_temp.hm_pattern('ssc-chsl', 'Combined Higher Secondary Level Tier 1', 'objective_cbt', 60,
  'https://ssc.gov.in/', '[
    {"code":"english","name":"English language","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"reasoning","name":"General intelligence","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"quant","name":"Quantitative aptitude","questions":25,"num":2,"den":1,"pnum":1,"pden":2},
    {"code":"general-awareness","name":"General awareness","questions":25,"num":2,"den":1,"pnum":1,"pden":2}
  ]');

-- IBPS Clerk, SBI PO and SBI Clerk prelims: 100 questions, 100 marks, 60 minutes with 20 minutes per section, CBT,
-- a quarter mark off per wrong answer.
SELECT pg_temp.hm_pattern('ibps-clerk', 'Clerk preliminary exam', 'objective_cbt', 60,
  'https://www.ibps.in/', '[
    {"code":"english","name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","name":"Numerical ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');
SELECT pg_temp.hm_pattern('sbi-po', 'Probationary Officer preliminary exam', 'objective_cbt', 60,
  'https://sbi.co.in/web/careers', '[
    {"code":"english","name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","name":"Quantitative aptitude","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');
SELECT pg_temp.hm_pattern('sbi-clerk', 'Junior Associate preliminary exam', 'objective_cbt', 60,
  'https://sbi.co.in/web/careers', '[
    {"code":"english","name":"English language","questions":30,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"quant","name":"Numerical ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20},
    {"code":"reasoning","name":"Reasoning ability","questions":35,"num":1,"den":1,"pnum":1,"pden":4,"minutes":20}
  ]');

-- RRB NTPC first stage CBT: 100 questions, 90 minutes, a third of a mark off per wrong answer.
SELECT pg_temp.hm_pattern('rrb-ntpc', 'NTPC first stage CBT', 'objective_cbt', 90,
  'https://indianrailways.gov.in/', '[
    {"code":"general-awareness","name":"General awareness","questions":40,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"quant","name":"Mathematics","questions":30,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"reasoning","name":"General intelligence and reasoning","questions":30,"num":1,"den":1,"pnum":1,"pden":3}
  ]');

-- RRB Group D CBT: 100 questions, 90 minutes, a third of a mark off per wrong answer.
SELECT pg_temp.hm_pattern('rrb-group-d', 'Group D CBT', 'objective_cbt', 90,
  'https://indianrailways.gov.in/', '[
    {"code":"general-science","name":"General science","questions":25,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"quant","name":"Mathematics","questions":25,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"reasoning","name":"General intelligence and reasoning","questions":30,"num":1,"den":1,"pnum":1,"pden":3},
    {"code":"general-awareness","name":"General awareness and current affairs","questions":20,"num":1,"den":1,"pnum":1,"pden":3}
  ]');

-- AFCAT: 100 questions, 300 marks, 2 hours, 1 mark off per wrong answer.
SELECT pg_temp.hm_pattern('afcat', 'AFCAT online test', 'objective_cbt', 120,
  'https://afcat.cdac.in/', '[
    {"code":"general-awareness","name":"General awareness","questions":25,"num":3,"den":1,"pnum":1,"pden":1},
    {"code":"english","name":"Verbal ability in English","questions":30,"num":3,"den":1,"pnum":1,"pden":1},
    {"code":"quant","name":"Numerical ability","questions":15,"num":3,"den":1,"pnum":1,"pden":1},
    {"code":"reasoning","name":"Reasoning and military aptitude","questions":30,"num":3,"den":1,"pnum":1,"pden":1}
  ]');

-- TN TET Paper I: 150 questions, 150 marks, 3 hours, OMR, no negative marking.
SELECT pg_temp.hm_pattern('tn-tet', 'TN TET Paper I', 'objective_omr', 180,
  'https://www.trb.tn.gov.in/', '[
    {"code":"cdp","name":"Child development and pedagogy","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-1","name":"Language I","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"language-2","name":"Language II (English)","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"maths","name":"Mathematics","questions":30,"num":1,"den":1,"pnum":0,"pden":1},
    {"code":"evs","name":"Environmental studies","questions":30,"num":1,"den":1,"pnum":0,"pden":1}
  ]');

-- CSEET: 140 questions, 200 marks (50 per part), 120 minutes, no negative marking.
SELECT pg_temp.hm_pattern('cs-foundation', 'Company Secretary Executive Entrance Test', 'objective_cbt', 120,
  'https://www.icsi.edu/', '[
    {"code":"business-communication","name":"Business communication","questions":35,"num":10,"den":7,"pnum":0,"pden":1},
    {"code":"legal-aptitude","name":"Legal aptitude and logical reasoning","questions":35,"num":10,"den":7,"pnum":0,"pden":1},
    {"code":"economic-environment","name":"Economic and business environment","questions":35,"num":10,"den":7,"pnum":0,"pden":1},
    {"code":"current-affairs","name":"Current affairs","questions":35,"num":10,"den":7,"pnum":0,"pden":1}
  ]');

COMMIT;

-- Verify: patterns_in_place goes from 0 (no papers yet) to 17 once the papers exist and this file is run again.
SELECT count(DISTINCT ms."paperId") AS patterns_in_place, 17 AS patterns_in_file
FROM "MarkingScheme" ms WHERE ms."version" = 2 AND ms."status" = 'published';
