-- 37_learning_ca_cs.sql (R22): CA (Foundation, Intermediate, Final) and CS (Foundation/CSEET, Executive, Professional) as tracks,
-- each with its full syllabus outline, basics to exam practice. Idempotent. Exam patterns stay empty (unverified) until staff
-- copy them from the ICAI / ICSI notification in Desk. Topics are drafts: nothing is shown as verified. Run after 21_syllabus_full.sql.
-- Generated from 08_exam_tracks.sql and 21_syllabus_full.sql (edit tracks.ts and tools/gen-syllabi-v2.mjs, then regenerate).

-- 1. The tracks (professional family, adults).
INSERT INTO "Exam" ("id","code","name","conductingBody","level","minQualification","fullPrep","category","audience","sortOrder","description","stages","patternMode","patternQuestions","patternMinutes","negativeMarking","officialUrl","notificationUrl","status","sourceUrl","createdAt","updatedAt")
VALUES (gen_random_uuid(), 'ca-foundation', 'CA Foundation', 'ICAI', 'central', 'hsc', false, 'professional', 'adult', 35, 'The entry level of Chartered Accountancy: accounting, business laws, quantitative aptitude and business economics. Exam details on HeyMey are being checked against the official notification; always confirm on the official website.', ARRAY[]::text[], 'cbt', NULL, NULL, false, 'https://www.icai.org/', NULL, 'published', 'https://www.icai.org/', now(), now())
ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name", "category" = EXCLUDED."category", "audience" = EXCLUDED."audience", "sortOrder" = EXCLUDED."sortOrder", "conductingBody" = EXCLUDED."conductingBody", "level" = EXCLUDED."level", "minQualification" = EXCLUDED."minQualification", "officialUrl" = EXCLUDED."officialUrl", "updatedAt" = now();

INSERT INTO "Exam" ("id","code","name","conductingBody","level","minQualification","fullPrep","category","audience","sortOrder","description","stages","patternMode","patternQuestions","patternMinutes","negativeMarking","officialUrl","notificationUrl","status","sourceUrl","createdAt","updatedAt")
VALUES (gen_random_uuid(), 'ca-inter', 'CA Intermediate', 'ICAI', 'central', 'hsc', false, 'professional', 'adult', 36, 'The second level of Chartered Accountancy, in two groups of three papers. Exam details on HeyMey are being checked against the official notification; always confirm on the official website.', ARRAY[]::text[], 'cbt', NULL, NULL, false, 'https://www.icai.org/', NULL, 'published', 'https://www.icai.org/', now(), now())
ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name", "category" = EXCLUDED."category", "audience" = EXCLUDED."audience", "sortOrder" = EXCLUDED."sortOrder", "conductingBody" = EXCLUDED."conductingBody", "level" = EXCLUDED."level", "minQualification" = EXCLUDED."minQualification", "officialUrl" = EXCLUDED."officialUrl", "updatedAt" = now();

INSERT INTO "Exam" ("id","code","name","conductingBody","level","minQualification","fullPrep","category","audience","sortOrder","description","stages","patternMode","patternQuestions","patternMinutes","negativeMarking","officialUrl","notificationUrl","status","sourceUrl","createdAt","updatedAt")
VALUES (gen_random_uuid(), 'ca-final', 'CA Final', 'ICAI', 'central', 'degree', false, 'professional', 'adult', 37, 'The last level of Chartered Accountancy, in two groups of papers. Exam details on HeyMey are being checked against the official notification; always confirm on the official website.', ARRAY[]::text[], 'cbt', NULL, NULL, false, 'https://www.icai.org/', NULL, 'published', 'https://www.icai.org/', now(), now())
ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name", "category" = EXCLUDED."category", "audience" = EXCLUDED."audience", "sortOrder" = EXCLUDED."sortOrder", "conductingBody" = EXCLUDED."conductingBody", "level" = EXCLUDED."level", "minQualification" = EXCLUDED."minQualification", "officialUrl" = EXCLUDED."officialUrl", "updatedAt" = now();

INSERT INTO "Exam" ("id","code","name","conductingBody","level","minQualification","fullPrep","category","audience","sortOrder","description","stages","patternMode","patternQuestions","patternMinutes","negativeMarking","officialUrl","notificationUrl","status","sourceUrl","createdAt","updatedAt")
VALUES (gen_random_uuid(), 'cs-foundation', 'CS Foundation (CSEET)', 'ICSI', 'central', 'hsc', false, 'professional', 'adult', 38, 'The Company Secretary Executive Entrance Test, the entry level of the CS course. Exam details on HeyMey are being checked against the official notification; always confirm on the official website.', ARRAY[]::text[], 'cbt', NULL, NULL, false, 'https://www.icsi.edu/', NULL, 'published', 'https://www.icsi.edu/', now(), now())
ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name", "category" = EXCLUDED."category", "audience" = EXCLUDED."audience", "sortOrder" = EXCLUDED."sortOrder", "conductingBody" = EXCLUDED."conductingBody", "level" = EXCLUDED."level", "minQualification" = EXCLUDED."minQualification", "officialUrl" = EXCLUDED."officialUrl", "updatedAt" = now();

INSERT INTO "Exam" ("id","code","name","conductingBody","level","minQualification","fullPrep","category","audience","sortOrder","description","stages","patternMode","patternQuestions","patternMinutes","negativeMarking","officialUrl","notificationUrl","status","sourceUrl","createdAt","updatedAt")
VALUES (gen_random_uuid(), 'cs-executive', 'CS Executive', 'ICSI', 'central', 'hsc', false, 'professional', 'adult', 39, 'The Executive programme of the Company Secretary course, in two modules. Exam details on HeyMey are being checked against the official notification; always confirm on the official website.', ARRAY[]::text[], 'cbt', NULL, NULL, false, 'https://www.icsi.edu/', NULL, 'published', 'https://www.icsi.edu/', now(), now())
ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name", "category" = EXCLUDED."category", "audience" = EXCLUDED."audience", "sortOrder" = EXCLUDED."sortOrder", "conductingBody" = EXCLUDED."conductingBody", "level" = EXCLUDED."level", "minQualification" = EXCLUDED."minQualification", "officialUrl" = EXCLUDED."officialUrl", "updatedAt" = now();

INSERT INTO "Exam" ("id","code","name","conductingBody","level","minQualification","fullPrep","category","audience","sortOrder","description","stages","patternMode","patternQuestions","patternMinutes","negativeMarking","officialUrl","notificationUrl","status","sourceUrl","createdAt","updatedAt")
VALUES (gen_random_uuid(), 'cs-professional', 'CS Professional', 'ICSI', 'central', 'degree', false, 'professional', 'adult', 40, 'The Professional programme of the Company Secretary course, in three modules. Exam details on HeyMey are being checked against the official notification; always confirm on the official website.', ARRAY[]::text[], 'cbt', NULL, NULL, false, 'https://www.icsi.edu/', NULL, 'published', 'https://www.icsi.edu/', now(), now())
ON CONFLICT ("code") DO UPDATE SET "name" = EXCLUDED."name", "category" = EXCLUDED."category", "audience" = EXCLUDED."audience", "sortOrder" = EXCLUDED."sortOrder", "conductingBody" = EXCLUDED."conductingBody", "level" = EXCLUDED."level", "minQualification" = EXCLUDED."minQualification", "officialUrl" = EXCLUDED."officialUrl", "updatedAt" = now();

-- 2. Syllabus outlines.
INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), 'ca-foundation', 'CA Foundation', 50)
ON CONFLICT ("code") DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b236745a-bb2e-7d75-8159-d1893789585c', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-accounting-basics-and-the-accounting-equation', 'Paper 1: Accounting basics and the accounting equation', 1, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b236745a-bb2e-7d75-8159-d1893789585c', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('869e5b03-463c-7a70-86fd-415956a72dd6', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-journal-ledger-and-trial-balance', 'Paper 1: Journal, ledger and trial balance', 2, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '869e5b03-463c-7a70-86fd-415956a72dd6', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ec701b6e-a8ae-7673-8aba-0f634f166ec0', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-2-law-of-contract', 'Paper 2: Law of contract', 3, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ec701b6e-a8ae-7673-8aba-0f634f166ec0', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('d3468a69-bf3a-75f9-8dfc-d1b71e835c75', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-ratio-proportion-indices-and-logarithms', 'Paper 3: Ratio, proportion, indices and logarithms', 4, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'd3468a69-bf3a-75f9-8dfc-d1b71e835c75', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('1c839941-b912-7c2f-8f81-74d59b6fd075', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-4-nature-and-scope-of-business-economics', 'Paper 4: Nature and scope of business economics', 5, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '1c839941-b912-7c2f-8f81-74d59b6fd075', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a325be07-d4ca-71fc-8d8f-dcfcbe203a4b', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-final-accounts-of-sole-proprietors', 'Paper 1: Final accounts of sole proprietors', 6, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a325be07-d4ca-71fc-8d8f-dcfcbe203a4b', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('3d2f8720-ab3c-78e4-8994-a4a59a614a34', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-bank-reconciliation-statement', 'Paper 1: Bank reconciliation statement', 7, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '3d2f8720-ab3c-78e4-8994-a4a59a614a34', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('76a13068-d248-7892-88af-859c99e4c3c8', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-depreciation-and-inventories', 'Paper 1: Depreciation and inventories', 8, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '76a13068-d248-7892-88af-859c99e4c3c8', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('0bb77b29-e94f-740a-8c4f-afc29d5c1d62', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-partnership-accounts', 'Paper 1: Partnership accounts', 9, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '0bb77b29-e94f-740a-8c4f-afc29d5c1d62', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('8031c487-dc55-7b18-8401-284af68c1ffc', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-company-accounts', 'Paper 1: Company accounts', 10, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '8031c487-dc55-7b18-8401-284af68c1ffc', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('8777797a-2b88-76b3-83d7-59b56b857dc6', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-2-sale-of-goods-act', 'Paper 2: Sale of goods act', 11, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '8777797a-2b88-76b3-83d7-59b56b857dc6', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('5f5d0cbf-95f8-71a3-807a-29c10dcbc5e5', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-2-indian-partnership-act', 'Paper 2: Indian partnership act', 12, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '5f5d0cbf-95f8-71a3-807a-29c10dcbc5e5', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('e97ac7b6-eb51-7ea4-8cd7-dad5a7b3ce1b', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-2-limited-liability-partnership-act', 'Paper 2: Limited liability partnership act', 13, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'e97ac7b6-eb51-7ea4-8cd7-dad5a7b3ce1b', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('d315e7c6-9325-76e4-80a1-e267b18ca465', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-2-companies-act', 'Paper 2: Companies act', 14, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'd315e7c6-9325-76e4-80a1-e267b18ca465', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('35c35da6-0fee-7997-88c3-f3d65ac20a23', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-equations-inequalities-sequences-and-series', 'Paper 3: Equations, inequalities, sequences and series', 15, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '35c35da6-0fee-7997-88c3-f3d65ac20a23', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('84ea8e2b-1850-798f-8732-4ae66717c867', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-permutations-combinations-and-sets', 'Paper 3: Permutations, combinations and sets', 16, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '84ea8e2b-1850-798f-8732-4ae66717c867', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('5d5c0108-5299-7e16-8dfd-188aff18335d', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-statistical-description-of-data', 'Paper 3: Statistical description of data', 17, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '5d5c0108-5299-7e16-8dfd-188aff18335d', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a8b333c2-de8f-769c-8cd6-8ba4fbed8b91', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-measures-of-central-tendency-and-dispersion', 'Paper 3: Measures of central tendency and dispersion', 18, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a8b333c2-de8f-769c-8cd6-8ba4fbed8b91', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('e766e0fa-753f-7ac8-812b-a1cadfd9da42', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-probability-and-theoretical-distributions', 'Paper 3: Probability and theoretical distributions', 19, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'e766e0fa-753f-7ac8-812b-a1cadfd9da42', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('19441d07-668e-7c5c-8693-af43ffcb86ea', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-correlation-and-regression', 'Paper 3: Correlation and regression', 20, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '19441d07-668e-7c5c-8693-af43ffcb86ea', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a0f2d6fb-312e-712a-8372-98043376313e', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-index-numbers', 'Paper 3: Index numbers', 21, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a0f2d6fb-312e-712a-8372-98043376313e', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('1e92148e-9fee-7178-8a1a-4c55aadeef43', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-4-demand-and-supply', 'Paper 4: Demand and supply', 22, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '1e92148e-9fee-7178-8a1a-4c55aadeef43', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('7b6b9b4e-b0fb-737e-8fe7-544e1cd0a1a7', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-4-theory-of-production-and-cost', 'Paper 4: Theory of production and cost', 23, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '7b6b9b4e-b0fb-737e-8fe7-544e1cd0a1a7', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('65b2c709-1217-7f65-8c50-16fac10a25b6', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-4-price-determination-in-markets', 'Paper 4: Price determination in markets', 24, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '65b2c709-1217-7f65-8c50-16fac10a25b6', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b5051b8d-db9d-780c-8de0-e5a8162598c7', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-4-business-cycles', 'Paper 4: Business cycles', 25, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b5051b8d-db9d-780c-8de0-e5a8162598c7', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('eab0247c-7c23-7e31-8dff-9132bd99d423', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-4-business-and-commercial-knowledge', 'Paper 4: Business and commercial knowledge', 26, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'eab0247c-7c23-7e31-8dff-9132bd99d423', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('2ec78297-91ae-7db0-8ffe-abaaead50080', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-logical-reasoning-verbal-and-non-verbal', 'Paper 3: Logical reasoning, verbal and non-verbal', 27, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '2ec78297-91ae-7db0-8ffe-abaaead50080', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('1a0cd985-5483-752d-840f-2985898394de', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-3-mathematics-of-finance', 'Paper 3: Mathematics of finance', 28, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '1a0cd985-5483-752d-840f-2985898394de', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ac281cf5-ea7b-7595-84e4-63364e1e5ba5', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.paper-1-accounting-for-special-transactions', 'Paper 1: Accounting for special transactions', 29, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ac281cf5-ea7b-7595-84e4-63364e1e5ba5', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('23f5f0cc-3a81-768b-81f4-231a2d756cdc', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-foundation'), 'ca-foundation.ca-foundation-mock-test-practice', 'CA Foundation mock test practice', 30, 'practice')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '23f5f0cc-3a81-768b-81f4-231a2d756cdc', e, 0 FROM unnest(ARRAY['ca-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), 'ca-inter', 'CA Intermediate', 50)
ON CONFLICT ("code") DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('efed5cc1-8952-7085-8735-5b73180ecdf8', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-advanced-accounting-accounting-standards-basics', 'Group 1, Advanced accounting: accounting standards basics', 1, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'efed5cc1-8952-7085-8735-5b73180ecdf8', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('8409eb4b-e5c7-7239-8494-5890bdaaf975', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-corporate-and-other-laws-the-companies-act-2013-basics', 'Group 1, Corporate and other laws: the Companies Act, 2013 basics', 2, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '8409eb4b-e5c7-7239-8494-5890bdaaf975', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('22b89d90-f0af-75e2-8164-b2c2af43f262', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-taxation-basis-of-charge-and-residential-status', 'Group 1, Taxation: basis of charge and residential status', 3, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '22b89d90-f0af-75e2-8164-b2c2af43f262', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('de95c599-afb6-74c2-8aad-fe3086f5bee6', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-cost-and-management-accounting-cost-concepts-and-classification', 'Group 2, Cost and management accounting: cost concepts and classification', 4, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'de95c599-afb6-74c2-8aad-fe3086f5bee6', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('4b59886b-b8e0-7bbb-8fb4-c32d5e5b1e6a', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-auditing-and-ethics-nature-objective-and-scope-of-audit', 'Group 2, Auditing and ethics: nature, objective and scope of audit', 5, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '4b59886b-b8e0-7bbb-8fb4-c32d5e5b1e6a', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('2ba37e2e-9cc6-78e4-86f8-098b909d28ab', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-financial-and-strategic-management-time-value-of-money', 'Group 2, Financial and strategic management: time value of money', 6, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '2ba37e2e-9cc6-78e4-86f8-098b909d28ab', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('83db2570-4113-75d0-8581-cc8852c77341', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-advanced-accounting-share-capital-and-debentures', 'Group 1, Advanced accounting: share capital and debentures', 7, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '83db2570-4113-75d0-8581-cc8852c77341', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('d2d54c38-d138-71e4-81b6-daa71eb3c5fc', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-advanced-accounting-accounts-from-incomplete-records-and-partnership', 'Group 1, Advanced accounting: accounts from incomplete records and partnership', 8, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'd2d54c38-d138-71e4-81b6-daa71eb3c5fc', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('1f811dad-7361-7c9d-846a-170ab4fff6ad', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-advanced-accounting-amalgamation-and-reconstruction', 'Group 1, Advanced accounting: amalgamation and reconstruction', 9, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '1f811dad-7361-7c9d-846a-170ab4fff6ad', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('28172cbe-a67f-7f48-8104-df2f3467375d', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-corporate-and-other-laws-the-indian-contract-act-1872', 'Group 1, Corporate and other laws: the Indian Contract Act, 1872', 10, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '28172cbe-a67f-7f48-8104-df2f3467375d', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ad67e12a-c04e-7618-8daf-229843b8644a', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-corporate-and-other-laws-the-negotiable-instruments-act-1881', 'Group 1, Corporate and other laws: the Negotiable Instruments Act, 1881', 11, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ad67e12a-c04e-7618-8daf-229843b8644a', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('c7734a40-1804-71a5-8a8d-e2df825427e9', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-taxation-heads-of-income', 'Group 1, Taxation: heads of income', 12, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'c7734a40-1804-71a5-8a8d-e2df825427e9', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('8a3c59d7-20ea-7fcf-8447-47acb942d5ea', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-taxation-gst-in-india-supply-and-levy', 'Group 1, Taxation: GST in India, supply and levy', 13, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '8a3c59d7-20ea-7fcf-8447-47acb942d5ea', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ca580716-dbb8-7237-8f2b-1af53539d773', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-taxation-gst-input-tax-credit-and-returns', 'Group 1, Taxation: GST input tax credit and returns', 14, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ca580716-dbb8-7237-8f2b-1af53539d773', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('7e6d3ddc-9513-770c-8e62-84294a7a51f3', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-cost-and-management-accounting-material-labour-and-overheads', 'Group 2, Cost and management accounting: material, labour and overheads', 15, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '7e6d3ddc-9513-770c-8e62-84294a7a51f3', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('95ed624c-d36e-7c99-8924-b713faf626d3', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-cost-and-management-accounting-costing-methods-and-techniques', 'Group 2, Cost and management accounting: costing methods and techniques', 16, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '95ed624c-d36e-7c99-8924-b713faf626d3', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('4d13f797-ae6f-7fb1-81c2-f2ffc5c7fccd', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-auditing-and-ethics-audit-planning-evidence-and-documentation', 'Group 2, Auditing and ethics: audit planning, evidence and documentation', 17, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '4d13f797-ae6f-7fb1-81c2-f2ffc5c7fccd', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('1b278f6f-588e-789b-8a84-1f349486833a', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-auditing-and-ethics-internal-control-company-audit-and-professional-ethics', 'Group 2, Auditing and ethics: internal control, company audit and professional ethics', 18, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '1b278f6f-588e-789b-8a84-1f349486833a', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('334cf5b6-84be-766e-8f4c-80e1cec1c6e8', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-financial-and-strategic-management-financial-ratios-and-leverage', 'Group 2, Financial and strategic management: financial ratios and leverage', 19, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '334cf5b6-84be-766e-8f4c-80e1cec1c6e8', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('5ba45613-7ee3-7c63-8027-b5da3f514102', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-financial-and-strategic-management-capital-budgeting-and-cost-of-capital', 'Group 2, Financial and strategic management: capital budgeting and cost of capital', 20, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '5ba45613-7ee3-7c63-8027-b5da3f514102', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('69e2a72e-9673-73ab-85b2-17899fa33e62', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-advanced-accounting-consolidated-financial-statements', 'Group 1, Advanced accounting: consolidated financial statements', 21, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '69e2a72e-9673-73ab-85b2-17899fa33e62', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('9ca8118f-13f4-7331-863e-5b147cdd1f43', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-1-taxation-clubbing-set-off-and-deductions', 'Group 1, Taxation: clubbing, set-off and deductions', 22, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '9ca8118f-13f4-7331-863e-5b147cdd1f43', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('91c21238-232e-7fa9-86d3-2589e635897d', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-cost-and-management-accounting-standard-costing-and-budgetary-control', 'Group 2, Cost and management accounting: standard costing and budgetary control', 23, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '91c21238-232e-7fa9-86d3-2589e635897d', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('76dcce3b-8231-7998-83b3-12826daf1a72', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.group-2-financial-and-strategic-management-strategic-management', 'Group 2, Financial and strategic management: strategic management', 24, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '76dcce3b-8231-7998-83b3-12826daf1a72', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('f314128e-56d9-76ea-8a1a-34ab3caec598', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-inter'), 'ca-inter.ca-intermediate-mock-test-practice', 'CA Intermediate mock test practice', 25, 'practice')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'f314128e-56d9-76ea-8a1a-34ab3caec598', e, 0 FROM unnest(ARRAY['ca-inter']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), 'ca-final', 'CA Final', 50)
ON CONFLICT ("code") DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('65d5402d-c564-7c44-8a63-f5b8290d33a0', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-financial-reporting-indian-accounting-standards-overview', 'Group 1, Financial reporting: Indian Accounting Standards overview', 1, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '65d5402d-c564-7c44-8a63-f5b8290d33a0', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('5af7dd12-88dd-76ab-8b53-1cca14cc8ada', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-advanced-auditing-and-professional-ethics-the-auditor-duties-and-independence', 'Group 1, Advanced auditing and professional ethics: the auditor duties and independence', 2, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '5af7dd12-88dd-76ab-8b53-1cca14cc8ada', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('7fe307ac-9756-7204-8251-104ddc39500b', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-indirect-tax-laws-gst-law-basics', 'Group 2, Indirect tax laws: GST law basics', 3, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '7fe307ac-9756-7204-8251-104ddc39500b', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('bdae85c6-64b5-7955-852f-34272faa163c', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-direct-tax-laws-income-tax-basics-for-advanced-study', 'Group 2, Direct tax laws: income-tax basics for advanced study', 4, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'bdae85c6-64b5-7955-852f-34272faa163c', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('134417d5-bd45-7e75-8fa3-b50bb5baec5e', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-financial-reporting-group-accounting-and-consolidation', 'Group 1, Financial reporting: group accounting and consolidation', 5, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '134417d5-bd45-7e75-8fa3-b50bb5baec5e', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('cdca2995-3f2b-7ab5-8393-0c7694273f2f', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-financial-reporting-ind-as-on-assets-revenue-and-leases', 'Group 1, Financial reporting: Ind AS on assets, revenue and leases', 6, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'cdca2995-3f2b-7ab5-8393-0c7694273f2f', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a34d2180-3eec-7e40-8325-5cea4ea0b853', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-advanced-financial-management-derivatives-and-risk-management', 'Group 1, Advanced financial management: derivatives and risk management', 7, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a34d2180-3eec-7e40-8325-5cea4ea0b853', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('2657ac83-e940-7f95-897f-045b371651c9', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-advanced-financial-management-portfolio-management-and-mergers', 'Group 1, Advanced financial management: portfolio management and mergers', 8, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '2657ac83-e940-7f95-897f-045b371651c9', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ca54baee-b74b-78e1-811d-784d6c17835f', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-advanced-auditing-and-professional-ethics-audit-of-banks-and-public-sector', 'Group 1, Advanced auditing and professional ethics: audit of banks and public sector', 9, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ca54baee-b74b-78e1-811d-784d6c17835f', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('0a469b97-49e6-723c-84ad-af31d46fec9a', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-advanced-auditing-and-professional-ethics-standards-on-auditing', 'Group 1, Advanced auditing and professional ethics: standards on auditing', 10, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '0a469b97-49e6-723c-84ad-af31d46fec9a', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('bba8d07f-f2f3-7b6c-8d96-d225aee59a40', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-direct-tax-laws-and-international-taxation-assessment-of-companies-and-firms', 'Group 2, Direct tax laws and international taxation: assessment of companies and firms', 11, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'bba8d07f-f2f3-7b6c-8d96-d225aee59a40', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('51cc4984-fb2a-7305-8b6d-b72930435128', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-direct-tax-laws-and-international-taxation-transfer-pricing-and-international-taxation', 'Group 2, Direct tax laws and international taxation: transfer pricing and international taxation', 12, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '51cc4984-fb2a-7305-8b6d-b72930435128', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('2fab0bd6-534f-7a61-877e-19a8af8bc174', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-indirect-tax-laws-gst-valuation-place-of-supply-and-refunds', 'Group 2, Indirect tax laws: GST valuation, place of supply and refunds', 13, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '2fab0bd6-534f-7a61-877e-19a8af8bc174', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a8b1d642-7f62-7b2f-8cc8-2ea1a3cbc029', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-indirect-tax-laws-customs-and-foreign-trade-policy', 'Group 2, Indirect tax laws: customs and foreign trade policy', 14, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a8b1d642-7f62-7b2f-8cc8-2ea1a3cbc029', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('21025f8c-7291-7dc7-8800-bdec8ae43292', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-integrated-business-solutions-case-study-approach', 'Group 2, Integrated business solutions: case study approach', 15, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '21025f8c-7291-7dc7-8800-bdec8ae43292', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('0bf0ad9b-661b-73da-86c0-692e51367ae1', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-2-integrated-business-solutions-strategic-and-financial-integration', 'Group 2, Integrated business solutions: strategic and financial integration', 16, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '0bf0ad9b-661b-73da-86c0-692e51367ae1', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('865881a8-990b-7453-83f2-928f3ee45161', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.group-1-financial-reporting-ind-as-for-banks-and-insurance', 'Group 1, Financial reporting: Ind AS for banks and insurance', 17, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '865881a8-990b-7453-83f2-928f3ee45161', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('995ff848-c885-7223-8a89-497cffe1bf91', (SELECT "id" FROM "Subject" WHERE "code" = 'ca-final'), 'ca-final.ca-final-mock-test-practice', 'CA Final mock test practice', 18, 'practice')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '995ff848-c885-7223-8a89-497cffe1bf91', e, 0 FROM unnest(ARRAY['ca-final']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), 'cs-foundation', 'CS Foundation (CSEET)', 50)
ON CONFLICT ("code") DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('583de014-54d7-7eb9-82af-4480ced731d4', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.business-communication-communication-basics', 'Business communication: communication basics', 1, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '583de014-54d7-7eb9-82af-4480ced731d4', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('588b4d80-aab4-7cb2-8480-fa689d023edb', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.legal-aptitude-sources-of-law-and-the-indian-legal-system', 'Legal aptitude: sources of law and the Indian legal system', 2, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '588b4d80-aab4-7cb2-8480-fa689d023edb', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('6067d27a-a251-75e1-83d9-a49aba829377', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.economic-and-business-environment-basic-economic-concepts', 'Economic and business environment: basic economic concepts', 3, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '6067d27a-a251-75e1-83d9-a49aba829377', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('984290d9-c0fd-7297-8256-8a11b17b9987', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.current-affairs-staying-updated-with-business-news', 'Current affairs: staying updated with business news', 4, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '984290d9-c0fd-7297-8256-8a11b17b9987', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('090f5b2d-72de-73f4-86fe-40d63c280f2c', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.business-communication-grammar-vocabulary-and-comprehension', 'Business communication: grammar, vocabulary and comprehension', 5, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '090f5b2d-72de-73f4-86fe-40d63c280f2c', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('6c6dcf14-a996-79e4-80fb-f548667d206d', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.business-communication-business-letters-and-writing', 'Business communication: business letters and writing', 6, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '6c6dcf14-a996-79e4-80fb-f548667d206d', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('237563d4-0591-7f34-85d7-b5a63b410154', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.legal-aptitude-the-indian-contract-act-basics', 'Legal aptitude: the Indian Contract Act basics', 7, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '237563d4-0591-7f34-85d7-b5a63b410154', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('c706ca67-64c3-7b18-8efb-ec15e931a1ab', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.legal-aptitude-law-of-torts-crimes-and-company-basics', 'Legal aptitude: law of torts, crimes and company basics', 8, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'c706ca67-64c3-7b18-8efb-ec15e931a1ab', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('1299ddf7-3875-7c7a-889f-5d2bfe736a02', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.logical-reasoning-series-analogies-and-puzzles', 'Logical reasoning: series, analogies and puzzles', 9, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '1299ddf7-3875-7c7a-889f-5d2bfe736a02', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b4bce3a0-d06b-76dd-8d6f-1523cb4dccd2', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.logical-reasoning-arguments-and-inferences', 'Logical reasoning: arguments and inferences', 10, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b4bce3a0-d06b-76dd-8d6f-1523cb4dccd2', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('78b6dcf8-4e6c-79e4-8c5a-58aba67f539d', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.economic-and-business-environment-demand-supply-and-market-structure', 'Economic and business environment: demand, supply and market structure', 11, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '78b6dcf8-4e6c-79e4-8c5a-58aba67f539d', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('96d3da9c-d53d-77df-89cd-2edc18111aff', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.economic-and-business-environment-the-indian-economy-and-policy', 'Economic and business environment: the Indian economy and policy', 12, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '96d3da9c-d53d-77df-89cd-2edc18111aff', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('cbcdb3f7-56d3-746e-8992-19a10d921849', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.economic-and-business-environment-business-forms-and-regulation', 'Economic and business environment: business forms and regulation', 13, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'cbcdb3f7-56d3-746e-8992-19a10d921849', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b4e9e5c0-067e-7bb1-8593-d59086c145d6', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.presentation-and-communication-skills', 'Presentation and communication skills', 14, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b4e9e5c0-067e-7bb1-8593-d59086c145d6', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('3687a010-b4a1-7e7f-858d-4f9d87dae194', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.legal-and-logical-reasoning-in-business-cases', 'Legal and logical reasoning in business cases', 15, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '3687a010-b4a1-7e7f-858d-4f9d87dae194', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b9cfbd4d-9a57-78a5-8293-388c07de89ff', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-foundation'), 'cs-foundation.cseet-mock-test-practice', 'CSEET mock test practice', 16, 'practice')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b9cfbd4d-9a57-78a5-8293-388c07de89ff', e, 0 FROM unnest(ARRAY['cs-foundation']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), 'cs-executive', 'CS Executive', 50)
ON CONFLICT ("code") DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('58cc9358-568f-72b6-8916-547d3afc6338', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-jurisprudence-interpretation-and-general-laws-introduction-to-law', 'Module 1, Jurisprudence, interpretation and general laws: introduction to law', 1, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '58cc9358-568f-72b6-8916-547d3afc6338', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('7d67129a-e7b5-76ad-802b-263ba52331a5', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-company-law-the-companies-act-2013-introduction', 'Module 1, Company law: the Companies Act, 2013 introduction', 2, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '7d67129a-e7b5-76ad-802b-263ba52331a5', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('33087c69-4e30-7d3d-88ab-703cafea2b57', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-tax-laws-introduction-to-income-tax-and-gst', 'Module 1, Tax laws: introduction to income-tax and GST', 3, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '33087c69-4e30-7d3d-88ab-703cafea2b57', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('dfbd7312-3791-7606-838a-e5eb81bdbd8f', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-2-corporate-and-management-accounting-accounting-basics', 'Module 2, Corporate and management accounting: accounting basics', 4, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'dfbd7312-3791-7606-838a-e5eb81bdbd8f', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a8e571bd-a26c-77c8-8e9e-9c1881123161', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-jurisprudence-interpretation-and-general-laws-interpretation-of-statutes', 'Module 1, Jurisprudence, interpretation and general laws: interpretation of statutes', 5, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a8e571bd-a26c-77c8-8e9e-9c1881123161', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b623d8c0-2d32-7222-80ad-a01f12509016', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-jurisprudence-interpretation-and-general-laws-general-laws-including-contract-and-sale-of-goods', 'Module 1, Jurisprudence, interpretation and general laws: general laws including contract and sale of goods', 6, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b623d8c0-2d32-7222-80ad-a01f12509016', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ee7681f7-8ece-70a4-89c6-a61ae89619a8', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-company-law-share-capital-directors-and-meetings', 'Module 1, Company law: share capital, directors and meetings', 7, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ee7681f7-8ece-70a4-89c6-a61ae89619a8', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('4e646a0c-7289-7b52-880d-bb8a68c19c89', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-company-law-accounts-audit-and-winding-up', 'Module 1, Company law: accounts, audit, and winding up', 8, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '4e646a0c-7289-7b52-880d-bb8a68c19c89', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('7507c080-5ae0-742b-87a6-5b60838f2447', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-setting-up-of-business-entities-and-closure-entity-types-and-registrations', 'Module 1, Setting up of business entities and closure: entity types and registrations', 9, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '7507c080-5ae0-742b-87a6-5b60838f2447', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('6cb8c760-fa69-73fa-8571-7c4dbaeb55cd', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-tax-laws-income-tax-computation', 'Module 1, Tax laws: income-tax computation', 10, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '6cb8c760-fa69-73fa-8571-7c4dbaeb55cd', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('31fb062b-fbd6-7a0f-8f8c-23ff480e3072', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-tax-laws-gst-registration-returns-and-compliance', 'Module 1, Tax laws: GST registration, returns and compliance', 11, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '31fb062b-fbd6-7a0f-8f8c-23ff480e3072', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('72892da9-c8f6-7026-87d5-fcbf2b8ca819', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-2-corporate-and-management-accounting-company-accounts-and-cost-accounting', 'Module 2, Corporate and management accounting: company accounts and cost accounting', 12, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '72892da9-c8f6-7026-87d5-fcbf2b8ca819', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a1929d1b-7ea9-7382-8f2b-8c36d7e293c4', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-2-securities-laws-and-capital-markets-sebi-act-and-securities-contracts', 'Module 2, Securities laws and capital markets: SEBI Act and securities contracts', 13, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a1929d1b-7ea9-7382-8f2b-8c36d7e293c4', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('dd6e2aa9-1686-72bf-8030-ed22fbdd1710', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-2-economic-business-and-commercial-laws-fema-competition-and-consumer-laws', 'Module 2, Economic, business and commercial laws: FEMA, competition and consumer laws', 14, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'dd6e2aa9-1686-72bf-8030-ed22fbdd1710', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('57596d08-574d-77ef-8eed-7275dcab89d4', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-2-financial-and-strategic-management-financial-management-and-ratio-analysis', 'Module 2, Financial and strategic management: financial management and ratio analysis', 15, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '57596d08-574d-77ef-8eed-7275dcab89d4', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b7eb7862-004d-7f8f-8ca0-b1f117b4e9f5', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-2-financial-and-strategic-management-capital-structure-and-strategy', 'Module 2, Financial and strategic management: capital structure and strategy', 16, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b7eb7862-004d-7f8f-8ca0-b1f117b4e9f5', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('08f75bf7-54bd-7876-89b1-4ccbcd244920', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.module-1-tax-laws-tax-planning-and-assessment-procedures', 'Module 1, Tax laws: tax planning and assessment procedures', 17, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '08f75bf7-54bd-7876-89b1-4ccbcd244920', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('be9908bc-d2d3-7a3a-8f49-11b9f1a270a5', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-executive'), 'cs-executive.cs-executive-test-paper-practice', 'CS Executive test paper practice', 18, 'practice')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'be9908bc-d2d3-7a3a-8f49-11b9f1a270a5', e, 0 FROM unnest(ARRAY['cs-executive']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), 'cs-professional', 'CS Professional', 50)
ON CONFLICT ("code") DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('3a17dc38-7d0c-7523-8080-b8a67ecfa12c', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-governance-risk-management-compliances-and-ethics-corporate-governance-basics', 'Module 1, Governance, risk management, compliances and ethics: corporate governance basics', 1, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '3a17dc38-7d0c-7523-8080-b8a67ecfa12c', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ef16e8c5-fb06-731e-8aaf-995df1762197', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-advanced-tax-laws-introduction-to-direct-and-indirect-tax-planning', 'Module 1, Advanced tax laws: introduction to direct and indirect tax planning', 2, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ef16e8c5-fb06-731e-8aaf-995df1762197', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('8cb3f1c5-9182-75a5-847c-0c1f525cd6f8', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-drafting-pleadings-and-appearances-legal-drafting-basics', 'Module 1, Drafting, pleadings and appearances: legal drafting basics', 3, 'basics')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '8cb3f1c5-9182-75a5-847c-0c1f525cd6f8', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('a30354f6-5ba2-79d1-8d08-2eebde2a9f12', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-governance-risk-management-compliances-and-ethics-risk-management-and-compliance', 'Module 1, Governance, risk management, compliances and ethics: risk management and compliance', 4, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'a30354f6-5ba2-79d1-8d08-2eebde2a9f12', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('29a4bb4c-ddbc-74e7-88e3-54bc6b63fcea', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-advanced-tax-laws-corporate-tax-and-gst-advanced', 'Module 1, Advanced tax laws: corporate tax and GST advanced', 5, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '29a4bb4c-ddbc-74e7-88e3-54bc6b63fcea', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('0da446e9-b9ac-74a3-899d-8f4c5f5a97b2', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-drafting-pleadings-and-appearances-drafting-of-agreements-and-deeds', 'Module 1, Drafting, pleadings and appearances: drafting of agreements and deeds', 6, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '0da446e9-b9ac-74a3-899d-8f4c5f5a97b2', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('f198e877-9cfc-7dbd-874f-57bf423e6be7', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-1-drafting-pleadings-and-appearances-pleadings-and-appearances-before-authorities', 'Module 1, Drafting, pleadings and appearances: pleadings and appearances before authorities', 7, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'f198e877-9cfc-7dbd-874f-57bf423e6be7', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('5c0528af-794e-7546-89c8-d8c0abf189fb', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-2-secretarial-audit-compliance-management-and-due-diligence-secretarial-audit', 'Module 2, Secretarial audit, compliance management and due diligence: secretarial audit', 8, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '5c0528af-794e-7546-89c8-d8c0abf189fb', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('09ab81e0-0289-7d07-8449-0b391d46261f', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-2-secretarial-audit-compliance-management-and-due-diligence-due-diligence-and-compliance-management', 'Module 2, Secretarial audit, compliance management and due diligence: due diligence and compliance management', 9, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '09ab81e0-0289-7d07-8449-0b391d46261f', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('0dbd3a07-f832-7b9a-8f60-c109255af939', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-2-corporate-restructuring-valuation-and-insolvency-mergers-demergers-and-takeovers', 'Module 2, Corporate restructuring, valuation and insolvency: mergers, demergers and takeovers', 10, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '0dbd3a07-f832-7b9a-8f60-c109255af939', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('da2ebae3-7f50-76e1-8d0b-21cd7e52e090', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-2-corporate-restructuring-valuation-and-insolvency-valuation', 'Module 2, Corporate restructuring, valuation and insolvency: valuation', 11, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'da2ebae3-7f50-76e1-8d0b-21cd7e52e090', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('84d32ddb-c6dd-773c-8659-9daae25a9564', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-2-corporate-restructuring-valuation-and-insolvency-insolvency-and-bankruptcy-code', 'Module 2, Corporate restructuring, valuation and insolvency: insolvency and bankruptcy code', 12, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '84d32ddb-c6dd-773c-8659-9daae25a9564', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('b0eefbe2-932a-759c-86b5-32def1c1f16c', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-3-elective-one-subject-chosen-from-the-icsi-list', 'Module 3, Elective: one subject chosen from the ICSI list', 13, 'core')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'b0eefbe2-932a-759c-86b5-32def1c1f16c', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('ee0275e4-be5e-7d40-81fa-90feb890907f', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-3-elective-advanced-subject-practice', 'Module 3, Elective: advanced subject practice', 14, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'ee0275e4-be5e-7d40-81fa-90feb890907f', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('11853021-eee6-7213-8cc3-1eba99b465cc', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.module-2-corporate-restructuring-valuation-and-insolvency-cross-border-restructuring', 'Module 2, Corporate restructuring, valuation and insolvency: cross-border restructuring', 15, 'advanced')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT '11853021-eee6-7213-8cc3-1eba99b465cc', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES ('dc81a6d1-4afe-770d-85a2-d64bfeb2f7a8', (SELECT "id" FROM "Subject" WHERE "code" = 'cs-professional'), 'cs-professional.cs-professional-test-paper-practice', 'CS Professional test paper practice', 16, 'practice')
ON CONFLICT ("id") DO NOTHING;
INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT 'dc81a6d1-4afe-770d-85a2-d64bfeb2f7a8', e, 0 FROM unnest(ARRAY['cs-professional']) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;
