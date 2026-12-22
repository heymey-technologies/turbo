-- 023_seed_eligibility_rules.sql: official age and qualification rules for 27 exams, so the eligibility check
-- works in production. Idempotent: safe to run again (each rule is upserted by exam and version).
-- Depends on 003_tracks_content.sql (EligibilityRule) and 015_seed_tracks.sql (the exams).
--
-- Source: each exam's latest official notification or rules (retrieved 2026-12-03), linked in "sourceUrl", with the
-- notification date in the comment above it. Exams whose official text could not be read have no rule here; the app
-- says "Rules not added yet" for them and links their official website.
--
-- How the numbers are stored: the engine treats the maximum as the last age allowed, in completed years on "ageAsOf".
-- TNPSC ("should not have completed"), UPSC and RBI ("must not have attained") and the SSC and IBPS date-of-birth
-- windows all end one year earlier than the headline number, so a stated limit of 32 is stored as 31. SBI's "not above"
-- is inclusive and stored as stated. Where posts in one notification differ, the widest range is stored (the learner
-- can write at least one post), and the result card links the notification to confirm. A null maximum means no upper age limit.
-- TNPSC ex-servicemen and destitute-widow limits are ceilings, stored as the years they add to the widest limit.
--
-- Version 2: the local seed script writes unverified SEED rules as version 1, and the API reads the highest published
-- version, so these official rules always win over a SEED row. A newer rule made in Desk supersedes them.
-- "verifiedBy" and "verifiedAt" stay empty: the numbers were read from the official documents, and a staff check in
-- Desk records who confirmed them.

BEGIN;

-- tnpsc-group-1: notification dated 2026-06-23. Others under 34, reserved under 39 (stored 33 / 38). Ex-servicemen ceiling 50 / 55. Destitute widows to under 39.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 21, '{"OC": 33, "BC": 38, "BCM": 38, "MBC_DNC": 38, "SC": 38, "SCA": 38, "ST": 38}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 16, "DESTITUTE_WIDOW": 5}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to degree for degree-level posts).', 'published', 'https://tnpsc.gov.in/document/english/Group%20I%20Notification%202026_E.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-1'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/document/english/Group%20I%20Notification%202026_E.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-1' AND "notificationUrl" IS NULL;

-- tnpsc-group-2: notification dated 2026-08-11. Widest post (Probation Officer): Others under 42 (stored 41); reserved: no maximum. Ex-servicemen ceiling 50, destitute widows no maximum (under 60).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 18, '{"OC": 41, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 8, "DESTITUTE_WIDOW": 18}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to degree for degree-level posts).', 'published', 'https://tnpsc.gov.in/document/english/07_2026%20Dated_11.08.2026%20English%20version.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-2'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/document/english/07_2026%20Dated_11.08.2026%20English%20version.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-2' AND "notificationUrl" IS NULL;

-- tnpsc-group-2a: notification dated 2026-08-11. Widest post (Executive Officer Gr III): Others under 37 (stored 36); reserved: no maximum. Ex-servicemen ceiling 50, destitute widows under 60.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 18, '{"OC": 36, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 13, "DESTITUTE_WIDOW": 23}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to degree for degree-level posts).', 'published', 'https://tnpsc.gov.in/document/english/07_2026%20Dated_11.08.2026%20English%20version.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-2a'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/document/english/07_2026%20Dated_11.08.2026%20English%20version.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-2a' AND "notificationUrl" IS NULL;

-- tnpsc-group-4: notification dated 2026-10-06. As amended by G.O.(Ms) No.68 (30.10.2026). Widest post: Others under 40 (stored 39), reserved under 45 (stored 44; no maximum with a qualification above SSLC). Ex-servicemen ceiling 48; destitute widows ceiling 40 adds nothing above the widest post.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 18, '{"OC": 39, "BC": 44, "BCM": 44, "MBC_DNC": 44, "SC": 44, "SCA": 44, "ST": 44}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 8}'::jsonb, ARRAY['sslc']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to SSLC for SSLC-level posts).', 'published', 'https://tnpsc.gov.in/Document/english/Amendment%20to%20the%20notification.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-4'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/Document/english/Amendment%20to%20the%20notification.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-4' AND "notificationUrl" IS NULL;

-- tnpsc-group-5a: notification dated 2025-10-07. Serving TN government staff only. Assistant Section Officer: under 35 / under 40 for SC, SC(A), ST (stored 34 / 39). No minimum age, no concessions.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2025-07-01', 0, '{"OC": 34, "BC": 34, "BCM": 34, "MBC_DNC": 34, "SC": 39, "SCA": 39, "ST": 39}'::jsonb, '{}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://tnpsc.gov.in/document/english/16_2025_Group%20VA_English.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-5a'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/document/english/16_2025_Group%20VA_English.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-5a' AND "notificationUrl" IS NULL;

-- tnpsc-group-7: notification dated 2026-08-11. Executive Officer Gr III, now recruited through Group IIA 07/2026: Others 25 to under 37 (stored 36); reserved: no maximum. Hindu religion required (not checked by the app).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 25, '{"OC": 36, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 13, "DESTITUTE_WIDOW": 23}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to degree for degree-level posts).', 'published', 'https://tnpsc.gov.in/document/english/07_2026%20Dated_11.08.2026%20English%20version.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-7'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/document/english/07_2026%20Dated_11.08.2026%20English%20version.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-7' AND "notificationUrl" IS NULL;

-- tnpsc-group-8: notification dated 2026-10-06. Executive Officer Gr IV, now recruited through Group IV 11/2026 as amended by G.O. 68: Others 25 to under 40, BC/MBC under 42, SC/SC(A)/ST under 45 (stored 39 / 41 / 44). BCM is not listed separately; taken as BC (CHECK). Hindu religion required (not checked by the app).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 25, '{"OC": 39, "BC": 41, "BCM": 41, "MBC_DNC": 41, "SC": 44, "SCA": 44, "ST": 44}'::jsonb, '{"PWD": 10}'::jsonb, ARRAY['sslc']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to SSLC for SSLC-level posts).', 'published', 'https://tnpsc.gov.in/Document/english/Amendment%20to%20the%20notification.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-group-8'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/Document/english/Amendment%20to%20the%20notification.pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-group-8' AND "notificationUrl" IS NULL;

-- tnpsc-ctse: notification dated 2026-07-07. Diploma/ITI level 06/2026. Widest post: Others under 37 (stored 36); reserved: no maximum. Ex-servicemen ceiling 50, destitute widows no maximum.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 18, '{"OC": 36, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 13, "DESTITUTE_WIDOW": 23}'::jsonb, ARRAY['iti']::text[], ARRAY[]::text[], 'Posts are reserved for Persons Studied in Tamil Medium (PSTM); to claim it you must have studied in Tamil medium from Class 1 up to the qualification the post asks for (Class 1 to degree for degree-level posts).', 'published', 'https://tnpsc.gov.in/document/english/CTS%20-%20Diploma-(English).pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tnpsc-ctse'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://tnpsc.gov.in/document/english/CTS%20-%20Diploma-(English).pdf', "updatedAt" = now() WHERE "code" = 'tnpsc-ctse' AND "notificationUrl" IS NULL;

-- upsc-cse: notification dated 2026-02-04. CSE Rules 2026 (Gazette): must not have attained 32; OBC 35; SC/ST 37 (stored 31 / 34 / 36).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-08-01', 21, '{"OC": 31, "BC": 34, "BCM": 34, "MBC_DNC": 34, "SC": 36, "SCA": 36, "ST": 36}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 5}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://egazette.gov.in/WriteReadData/2026/269828.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'upsc-cse'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://egazette.gov.in/WriteReadData/2026/269828.pdf', "updatedAt" = now() WHERE "code" = 'upsc-cse' AND "notificationUrl" IS NULL;

-- ssc-cgl: notification dated 2026-05-21. Widest post 18-32: born not before 02-08-1994, so 31 completed years on 01-08-2026 (stored 31; OBC +3, SC/ST +5).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-08-01', 18, '{"OC": 31, "BC": 34, "BCM": 34, "MBC_DNC": 34, "SC": 36, "SCA": 36, "ST": 36}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 3}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_cgl_2026.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ssc-cgl'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_cgl_2026.pdf', "updatedAt" = now() WHERE "code" = 'ssc-cgl' AND "notificationUrl" IS NULL;

-- ssc-chsl: notification dated 2026-09-07. 18-27: born 02-08-1999 to 01-08-2008, so 26 completed years at most on 01-08-2026 (stored 26; OBC +3, SC/ST +5). Widows to 35.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-08-01', 18, '{"OC": 26, "BC": 29, "BCM": 29, "MBC_DNC": 29, "SC": 31, "SCA": 31, "ST": 31}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 3, "DESTITUTE_WIDOW": 8}'::jsonb, ARRAY['hsc']::text[], ARRAY[]::text[], NULL, 'published', 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_chsl_2026.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ssc-chsl'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_chsl_2026.pdf', "updatedAt" = now() WHERE "code" = 'ssc-chsl' AND "notificationUrl" IS NULL;

-- ssc-mts: notification dated 2025-06-26. MTS and Havaldar 2025 (latest notice). Widest posts 18-27, read the same way as other SSC notices (stored 26).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2025-08-01', 18, '{"OC": 26, "BC": 29, "BCM": 29, "MBC_DNC": 29, "SC": 31, "SCA": 31, "ST": 31}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 3, "DESTITUTE_WIDOW": 8}'::jsonb, ARRAY['sslc']::text[], ARRAY[]::text[], NULL, 'published', 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_mts_2025.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ssc-mts'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_adv_mts_2025.pdf', "updatedAt" = now() WHERE "code" = 'ssc-mts' AND "notificationUrl" IS NULL;

-- ssc-gd: notification dated 2025-12-01. Constable GD 2026: 18-23 on 01-01-2026, read the same way as other SSC notices (stored 22). Not open to persons with disability.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-01-01', 18, '{"OC": 22, "BC": 25, "BCM": 25, "MBC_DNC": 25, "SC": 27, "SCA": 27, "ST": 27}'::jsonb, '{"EX_SERVICEMAN": 3}'::jsonb, ARRAY['sslc']::text[], ARRAY[]::text[], NULL, 'published', 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_CTGD_2026.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ssc-gd'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://ssc.gov.in/api/attachment/uploads/masterData/NoticeBoards/Notice_of_CTGD_2026.pdf', "updatedAt" = now() WHERE "code" = 'ssc-gd' AND "notificationUrl" IS NULL;

-- ibps-po: notification dated not stated on the page. CRP PO/MT-XVI: born 02.07.1996 to 01.07.2006, so 20 to 29 completed years on 01.07.2026 (stored 29; OBC +3, SC/ST +5).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-07-01', 20, '{"OC": 29, "BC": 32, "BCM": 32, "MBC_DNC": 32, "SC": 34, "SCA": 34, "ST": 34}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 5}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://www.ibps.in/wp-content/uploads/Detailed-Notification_CRP-PO-XVI_Final_V1_30.06.2026.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ibps-po'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://www.ibps.in/wp-content/uploads/Detailed-Notification_CRP-PO-XVI_Final_V1_30.06.2026.pdf', "updatedAt" = now() WHERE "code" = 'ibps-po' AND "notificationUrl" IS NULL;

-- ibps-clerk: notification dated not stated on the page. CRP CSA-XVI: born 02.08.1998 to 01.08.2006, so 20 to 27 completed years on 01.08.2026 (stored 27).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-08-01', 20, '{"OC": 27, "BC": 30, "BCM": 30, "MBC_DNC": 30, "SC": 32, "SCA": 32, "ST": 32}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 3, "DESTITUTE_WIDOW": 7}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://www.ibps.in/wp-content/uploads/Notification_CRP_CSA_XVI-Final.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ibps-clerk'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://www.ibps.in/wp-content/uploads/Notification_CRP_CSA_XVI-Final.pdf', "updatedAt" = now() WHERE "code" = 'ibps-clerk' AND "notificationUrl" IS NULL;

-- sbi-po: notification dated not stated on the page. CRPD/PO/2026-27/09: not below 21 and not above 30 on 01.04.2026 (inclusive, stored as stated).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-04-01', 21, '{"OC": 30, "BC": 33, "BCM": 33, "MBC_DNC": 33, "SC": 35, "SCA": 35, "ST": 35}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 5}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://sbi.bank.in/csfile/18062026_1_Detailed_Adv.2026.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'sbi-po'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://sbi.bank.in/csfile/18062026_1_Detailed_Adv.2026.pdf', "updatedAt" = now() WHERE "code" = 'sbi-po' AND "notificationUrl" IS NULL;

-- sbi-clerk: notification dated not stated on the page. CRPD/CR/2026-27/17: not below 20 and not above 28 on 01.04.2026 (inclusive, stored as stated).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-04-01', 20, '{"OC": 28, "BC": 31, "BCM": 31, "MBC_DNC": 31, "SC": 33, "SCA": 33, "ST": 33}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 3, "DESTITUTE_WIDOW": 7}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://sbi.bank.in/webfiles/uploads/files_2627/08/JA_2026_Detailed_Advt_Eng.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'sbi-clerk'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://sbi.bank.in/webfiles/uploads/files_2627/08/JA_2026_Detailed_Advt_Eng.pdf', "updatedAt" = now() WHERE "code" = 'sbi-clerk' AND "notificationUrl" IS NULL;

-- rbi-grade-b: notification dated not stated on the page. Grade B (DR) 2026: must not have attained 30 on 01.04.2026 (stored 29; OBC +3, SC/ST +5). M.Phil 32 and Ph.D 34 are not modelled.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-04-01', 21, '{"OC": 29, "BC": 32, "BCM": 32, "MBC_DNC": 32, "SC": 34, "SCA": 34, "ST": 34}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 5}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://www.rbi.org.in/scripts/BS_ViewContent.aspx?Id=4997', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'rbi-grade-b'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://www.rbi.org.in/scripts/BS_ViewContent.aspx?Id=4997', "updatedAt" = now() WHERE "code" = 'rbi-grade-b' AND "notificationUrl" IS NULL;

-- rbi-assistant: notification dated not stated on the page. Assistant 2025: between 20 and 28 on 01.02.2026 (no date-of-birth window found; stored as stated, CHECK).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-02-01', 20, '{"OC": 28, "BC": 31, "BCM": 31, "MBC_DNC": 31, "SC": 33, "SCA": 33, "ST": 33}'::jsonb, '{"PWD": 10, "EX_SERVICEMAN": 3, "DESTITUTE_WIDOW": 7}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://www.rbi.org.in/Scripts/BS_ViewContent.aspx?Id=4912', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'rbi-assistant'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://www.rbi.org.in/Scripts/BS_ViewContent.aspx?Id=4912', "updatedAt" = now() WHERE "code" = 'rbi-assistant' AND "notificationUrl" IS NULL;

-- tn-tet: notification dated 2025-08-11. TNTET 2025 (03/2025): minimum 18, no upper age limit. Paper I: Class 12 + D.El.Ed; Paper II: degree + B.Ed.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2025-07-01', 18, '{"OC": null, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{}'::jsonb, ARRAY['hsc']::text[], ARRAY[]::text[], NULL, 'published', 'https://trb.tn.gov.in/admin/pdf/8170588055notific.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tn-tet'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://trb.tn.gov.in/admin/pdf/8170588055notific.pdf', "updatedAt" = now() WHERE "code" = 'tn-tet' AND "notificationUrl" IS NULL;

-- tn-trb-pg: notification dated 2025-07-10. 02/2025 (G.O.(Ms) No.185): 53 General, 58 reserved and destitute widows (stored as stated, CHECK wording). No minimum age.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2025-07-01', 0, '{"OC": 53, "BC": 58, "BCM": 58, "MBC_DNC": 58, "SC": 58, "SCA": 58, "ST": 58}'::jsonb, '{"DESTITUTE_WIDOW": 5}'::jsonb, ARRAY['pg']::text[], ARRAY[]::text[], NULL, 'published', 'https://trb.tn.gov.in/admin/pdf/8726218794PG%20Notification%20final%2009.07.2025.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tn-trb-pg'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://trb.tn.gov.in/admin/pdf/8726218794PG%20Notification%20final%2009.07.2025.pdf', "updatedAt" = now() WHERE "code" = 'tn-trb-pg' AND "notificationUrl" IS NULL;

-- tn-trb-bt: notification dated 2023-10-25. 03/2023, the latest BT notice: 53 General, 58 reserved and destitute widows (stored as stated). No minimum age.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2023-07-01', 0, '{"OC": 53, "BC": 58, "BCM": 58, "MBC_DNC": 58, "SC": 58, "SCA": 58, "ST": 58}'::jsonb, '{"DESTITUTE_WIDOW": 5}'::jsonb, ARRAY['degree']::text[], ARRAY[]::text[], NULL, 'published', 'https://trb.tn.gov.in/admin/pdf/7298664704BT%20FINAL_25.10.2023.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'tn-trb-bt'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://trb.tn.gov.in/admin/pdf/7298664704BT%20FINAL_25.10.2023.pdf', "updatedAt" = now() WHERE "code" = 'tn-trb-bt' AND "notificationUrl" IS NULL;

-- ca-foundation: notification dated 2024-09-27. ICAI: no age limit; Class 12 exam must be taken before Foundation. ageAsOf is the research date (the column needs one; it is not shown when there is no age limit).
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-12-03', 0, '{"OC": null, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{}'::jsonb, ARRAY['hsc']::text[], ARRAY[]::text[], NULL, 'published', 'https://icai-call-sahayata.icai.org/wp-content/uploads/2025/03/About-CA-Course-Oro-FAQ.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ca-foundation'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://icai-call-sahayata.icai.org/wp-content/uploads/2025/03/About-CA-Course-Oro-FAQ.pdf', "updatedAt" = now() WHERE "code" = 'ca-foundation' AND "notificationUrl" IS NULL;

-- ca-inter: notification dated 2024-09-27. ICAI: no age limit; Foundation + Class 12, or direct entry for graduates.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-12-03', 0, '{"OC": null, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{}'::jsonb, ARRAY['hsc']::text[], ARRAY[]::text[], NULL, 'published', 'https://icai-call-sahayata.icai.org/wp-content/uploads/2025/03/About-CA-Course-Oro-FAQ.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ca-inter'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://icai-call-sahayata.icai.org/wp-content/uploads/2025/03/About-CA-Course-Oro-FAQ.pdf', "updatedAt" = now() WHERE "code" = 'ca-inter' AND "notificationUrl" IS NULL;

-- ca-final: notification dated 2024-09-27. ICAI: no age limit; after both groups of CA Intermediate.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-12-03', 0, '{"OC": null, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{}'::jsonb, ARRAY['hsc']::text[], ARRAY[]::text[], NULL, 'published', 'https://icai-call-sahayata.icai.org/wp-content/uploads/2025/03/About-CA-Course-Oro-FAQ.pdf', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'ca-final'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://icai-call-sahayata.icai.org/wp-content/uploads/2025/03/About-CA-Course-Oro-FAQ.pdf', "updatedAt" = now() WHERE "code" = 'ca-final' AND "notificationUrl" IS NULL;

-- cma-foundation: notification dated not stated on the page. ICMAI: no age limit; Class 10 for admission.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-12-03', 0, '{"OC": null, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{}'::jsonb, ARRAY['sslc']::text[], ARRAY[]::text[], NULL, 'published', 'https://icmai.in/ClntStudents/CourseEligibility', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'cma-foundation'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://icmai.in/ClntStudents/CourseEligibility', "updatedAt" = now() WHERE "code" = 'cma-foundation' AND "notificationUrl" IS NULL;

-- cma-inter: notification dated not stated on the page. ICMAI: no age limit; Class 12 + Foundation, or a graduate route.
INSERT INTO "EligibilityRule" ("id","examId","version","ageAsOf","minAge","maxAgeByCommunity","relaxationYears","qualifications","degreeSubjects","pstmNote","status","sourceUrl","verifiedBy","verifiedAt","createdAt")
SELECT gen_random_uuid(), e."id", 2, DATE '2026-12-03', 0, '{"OC": null, "BC": null, "BCM": null, "MBC_DNC": null, "SC": null, "SCA": null, "ST": null}'::jsonb, '{}'::jsonb, ARRAY['hsc']::text[], ARRAY[]::text[], NULL, 'published', 'https://icmai.in/ClntStudents/CourseEligibility', NULL, NULL, now()
FROM "Exam" e WHERE e."code" = 'cma-inter'
ON CONFLICT ("examId", "version") DO UPDATE SET "ageAsOf" = EXCLUDED."ageAsOf", "minAge" = EXCLUDED."minAge", "maxAgeByCommunity" = EXCLUDED."maxAgeByCommunity", "relaxationYears" = EXCLUDED."relaxationYears", "qualifications" = EXCLUDED."qualifications", "degreeSubjects" = EXCLUDED."degreeSubjects", "pstmNote" = EXCLUDED."pstmNote", "status" = 'published', "sourceUrl" = EXCLUDED."sourceUrl", "verifiedBy" = NULL, "verifiedAt" = NULL;
UPDATE "Exam" SET "notificationUrl" = 'https://icmai.in/ClntStudents/CourseEligibility', "updatedAt" = now() WHERE "code" = 'cma-inter' AND "notificationUrl" IS NULL;

COMMIT;

-- Verify: missing must be 0 (27 rules).
SELECT 27 AS expected, 27 - count(*) AS missing
FROM "EligibilityRule" r JOIN "Exam" e ON e."id" = r."examId"
WHERE r."version" = 2 AND r."status" = 'published' AND e."code" IN ('tnpsc-group-1', 'tnpsc-group-2', 'tnpsc-group-2a', 'tnpsc-group-4', 'tnpsc-group-5a', 'tnpsc-group-7', 'tnpsc-group-8', 'tnpsc-ctse', 'upsc-cse', 'ssc-cgl', 'ssc-chsl', 'ssc-mts', 'ssc-gd', 'ibps-po', 'ibps-clerk', 'sbi-po', 'sbi-clerk', 'rbi-grade-b', 'rbi-assistant', 'tn-tet', 'tn-trb-pg', 'tn-trb-bt', 'ca-foundation', 'ca-inter', 'ca-final', 'cma-foundation', 'cma-inter');
