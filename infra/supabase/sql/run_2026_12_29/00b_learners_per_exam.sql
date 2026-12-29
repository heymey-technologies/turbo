-- 00b_learners_per_exam.sql: READ ONLY. How many learners have chosen each exam. Look at this before running 24.
SELECT e."code", e."name", e."status",
       (e."code" IN ('tnpsc-group-4', 'tnpsc-group-2', 'tnpsc-group-2a', 'ca-foundation', 'cs-executive', 'tn-tet')) AS priority_exam,
       count(c."userId") AS learners, count(c."userId") FILTER (WHERE c."isMain") AS as_main_exam
FROM "Exam" e LEFT JOIN "UserExamChoice" c ON c."examCode" = e."code"
GROUP BY 1, 2, 3 ORDER BY learners DESC, e."code";
