-- 06_publish_ssc_and_net.sql: puts the new SSC CGL and UGC NET content of files 03 to 05 in front of learners.
-- FOUNDER ACTION. Run after 03, 04 and 05. Nothing else that is waiting for review is touched.
--
-- READ THIS FIRST: nobody on staff has checked this content line by line. "reviewedBy" stays empty, so the app labels the questions as
-- not yet verified. Running this file is the founder's decision to show it anyway.
--
-- What it does, for topics tagged with the exams in the list below:
--   1. Held topics that now have a lesson or at least 3 questions go on the Study Map. Empty ones stay hidden.
--   2. The newest waiting lesson of each topic goes live. The lesson it replaces becomes 'superseded' (kept, not shown).
--   3. Waiting practice questions go live when they pass the checks (answer among the options, explanation present, not a repeat of a
--      live question, no open learner report, not written or sent back by a person in Desk).
-- Learner progress, answers, mocks, streaks and plans are not touched. Nothing is deleted.
-- Every changed row is copied to "FocusSnapshot" first, so undo/UNDO_06.sql can put it back. Safe to run again.

BEGIN;
SET LOCAL statement_timeout = '10min';

CREATE TABLE IF NOT EXISTS "FocusSnapshot" (
  "id"        BIGSERIAL PRIMARY KEY,
  "step"      TEXT NOT NULL,        -- publish-1230 here
  "tableName" TEXT NOT NULL,        -- Topic | Lesson | Question | QuestionVersion | Exam
  "rowId"     UUID NOT NULL,
  "oldValues" JSONB NOT NULL,
  "changedAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "undoneAt"  TIMESTAMPTZ
);
ALTER TABLE "FocusSnapshot" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "FocusSnapshot" FROM PUBLIC;

CREATE TEMP TABLE _exams ON COMMIT DROP AS
SELECT unnest(ARRAY['ssc-cgl', 'ugc-net']) AS code;

CREATE TEMP TABLE _topics ON COMMIT DROP AS
SELECT DISTINCT t."id", t."retiredAt", t."code" FROM "Topic" t JOIN "TopicExamTag" x ON x."topicId" = t."id" JOIN _exams e ON e.code = x."examCode"
WHERE t."retiredAt" IS NULL OR t."code" ~ '^(r[0-9]+-|g4-tn-|g2-|g2a-)'; -- a topic Desk retired on purpose has another code and stays retired

CREATE TEMP TABLE _new_lessons ("id" uuid PRIMARY KEY) ON COMMIT DROP;
INSERT INTO _new_lessons VALUES
  ('0f5c4592-e914-518f-8fbf-04e10fe5ec59'), ('5c4ce2a4-17ed-5d54-9db2-bc54ac8ba6d8'), ('b2c44fdf-f606-5e4d-9bb3-b1aea483eae6'),
  ('8d338a6e-9959-53d4-9fb3-d2356043fd51'), ('a671343a-9d59-510e-ab83-68cabcf86682'), ('52e8133c-a0c4-53a8-aac0-f943c5af60d5'),
  ('f5106aea-7fcb-5d3e-ae37-f25215948a81'), ('605159c2-801e-5d0f-9ffd-0abd5d9a977e'), ('7cda31e1-f000-5955-bea4-f88219c1885a'),
  ('d59970f0-9312-5945-a474-208a1f7a74f0'), ('8e9ed459-fdac-56de-b432-996977328314'), ('40719d6b-01c1-5ad8-92fd-9a72eaa66db0'),
  ('791f5d70-adfb-59ee-907e-43c24e498a94'), ('c273b2ba-d04a-5b4d-a957-e7b96b91c2e9'), ('51a07097-e0bb-5296-af8b-c8f70e796a72'),
  ('82428fdc-b08a-5adb-9fce-95bd519d0595'), ('9358f229-223b-579f-a03d-dac6820d6838'), ('22538d48-ebc5-58ee-966a-1a35bbbda5f7'),
  ('45dfacd3-cd35-558e-b696-f7031e957e88'), ('2ea08e19-2fbd-5d4b-96d1-dfa5d98ebb0d'), ('158504b2-4af4-5a13-a5f5-5939ce556afc'),
  ('09688502-77ee-5f8d-9154-9c34a5a465bd'), ('506aac8d-e4d7-56c9-8685-08cfbd697b93'), ('f9e894d6-12fe-5e62-9a1f-7e99be8d8afa'),
  ('89d8d7f6-712c-55c9-a50c-78f9c79a8243'), ('160a6e09-ca78-59d5-b2f5-29652ad9438f'), ('2ba98926-6c8a-541e-8a64-bbe0b6c366a6'),
  ('bd6f53ab-bef1-503e-87cc-e56a4a0dab15'), ('84e7b9a2-8a59-5612-ac86-a71bbdb7b29a'), ('29e0453a-f463-5cd6-8054-90a03dc444a5'),
  ('dcfb345a-3876-5c25-a3d5-1c4f7f238702'), ('aea98d24-6bd3-5e6a-90bd-d3a9a329362f'), ('aaa49214-9cb9-5487-a997-717c5f722f21'),
  ('c705380b-0978-52d2-b951-07531cf6f748'), ('6b5e9f71-89b8-517e-83ae-d07efa6d026d'), ('1a92e5dc-8098-5b1e-8e94-a25ef36961ad'),
  ('24d32fa1-f13b-52c5-a132-05b7c74bc989'), ('027b14af-2510-5bd4-a3f0-1b4ec13f8e5f'), ('b71456d1-bedc-5b57-9b1c-95374fcb7cc0'),
  ('64194001-cf5c-5799-b929-a9b7cc0d5c45'), ('4bb5d4b1-ff47-5869-aeb4-7a0b850fca57'), ('63fb30e3-fb20-5554-aa18-8afdb680626b'),
  ('5d7ec879-0512-59b8-a634-022ddc48cd5a'), ('5f9d5494-65ba-5388-99de-ccb0270c0ae2'), ('5e76bfba-646f-574b-b776-2a0acd424ea0'),
  ('b129fa2d-3435-5a40-8a33-45b0522cdad6'), ('56a0b527-afaf-5ced-a38c-f3de65f5ffef'), ('2e780634-9385-55b6-a40d-3ec241e18f97'),
  ('c299c67b-9d75-5b8c-9847-049f79f60314'), ('869ac504-ca43-59f0-b8bd-1ad01683e131'), ('af7a8f0c-cb03-5509-9214-f87d1e7a860f'),
  ('3e3adbda-53aa-5712-9a52-1962a5e50374'), ('57c8687b-c3a8-52de-8b2a-fca38437afd6'), ('7a34184a-df97-563e-ab86-fd913a0d22eb'),
  ('778c4e3b-5b28-5696-b89d-2eac42387b6a'), ('e01a8c18-6506-5751-afe1-7727e98a3756'), ('e3ea6c52-9da6-5ef6-81b8-1c5a3c1e6f7d'),
  ('18fc31ce-0993-5b7d-9d23-a9bc7b75821f'), ('60f83ef5-92ca-5aba-a4d0-cc6027e721e3'), ('a7d0f0e5-9506-5cc5-b0fa-5c54e59fbd0c'),
  ('ab012a07-a4f4-5474-84c2-a94964b3c2a2'), ('0767f8e9-0be5-5e11-b09e-b4e1dde24ad6'), ('c39711a5-c271-543f-a141-e477ee773a06'),
  ('a10b66c4-1e65-5e52-927a-bde14b4ea08b'), ('cb4a86c0-a9c0-51d9-bca0-76f1939653f2'), ('1c191c60-8a77-54f7-8cda-c91bd378285d'),
  ('e8ca5827-de31-58df-8461-a4d8b4322f41'), ('29678b46-261e-52b5-ac1a-d87febdab7ae'), ('a42a7f2f-166d-53cd-82fe-b6434feba6d6'),
  ('c7c25689-1d6e-584a-98c6-9e3acc5c2f04'), ('14cdc18f-7373-5dce-ad1f-5664eb713d44'), ('9cbdb290-6a36-5136-a6a3-bdf6d90d42e3'),
  ('c929da89-e5e6-533c-92e3-baf8175f7b44'), ('1fd13638-dd64-5e71-b83a-e42ff2235aba'), ('afba4a44-0092-552b-8045-2fb2a2bd2b0a'),
  ('0b9ca00e-2a60-542e-bbd8-92f60477209a'), ('dcdd1e9c-7efc-590f-b5e6-761210a6a141'), ('a2984008-e82a-5f00-b931-18e3aca77ed7'),
  ('e7d68051-532f-5bfb-8049-a1ce9f41b128'), ('68d528f2-b7ef-5670-a330-7db14bb7cf8c'), ('fb95e430-8639-56a5-94be-def0e68e74ee'),
  ('8ba8feb9-35f8-5ea9-9ec5-14e974f7bad9'), ('bf612e8d-9fe2-5406-9520-da5fcd3c2ebc'), ('bd3bff33-e176-5064-9849-f977ead7e727'),
  ('89ab447e-db4d-5cb2-a20c-f165004d92e5'), ('ce8ea122-90cf-5fa6-8ca0-9ee339716fd6'), ('a30630cd-4c61-5d17-aeb0-5f7dc4c8b8c6'),
  ('33cee04c-c1cf-54d0-9b24-a4e5c20c10f9'), ('1b464661-70c0-5547-8b36-383afd523800'), ('71d73801-d536-5995-93e7-c1c0dbc50bb4'),
  ('0efef24e-0327-5b72-b914-42f25c49f5cf'), ('f4360e7e-6fa6-5abb-9caa-27f09ad6b430'), ('b64f6da0-3efc-59c0-873f-8b2464d9a2bf'),
  ('7b2dac85-d8ed-5079-9dfa-af9f6bcbf33a'), ('7c88e2c6-245c-526d-9d17-1d6c21569125'), ('450388c4-7584-5294-a6c7-bc7797fff0f4'),
  ('781654d9-73be-5a04-9f8b-5d225dd6ae5f'), ('721fe43e-9a16-512f-9974-57fbcef4aed6'), ('4ccd7941-dad3-592b-82b1-17a75e539315'),
  ('718ee6d4-80bd-5ebc-ac69-c669fe40bf5b'), ('7d62bee8-8adb-5a91-9f19-5122b9da0bc6'), ('5b40077d-b91d-55c7-afd0-002a59111fa2'),
  ('d688c6ce-fc77-52a4-ad99-7df53c66e15d'), ('f3da8a38-bdf3-593b-a0f5-b85a72a1e4a6'), ('7d8c52b4-ba82-5ae3-9c3c-6c5d5b4f9549'),
  ('d2b5a96a-09ff-5ceb-90f6-93e3839d9c04'), ('29b52361-5876-582d-99ec-83dcb47c84ab'), ('06478dd7-75d7-5729-8214-1cc2422b3e8e'),
  ('4c492479-1b7a-5153-94a6-34bbc791cb36'), ('2010a3da-a771-5e6f-87cf-7eb998c30df7'), ('cf2d2b17-d3da-5352-ac2e-a650f1acb165'),
  ('edeea8c4-7e0b-576a-9530-1acfbc7d643c'), ('9f9f3411-7e6f-5bb0-ab40-627bd026c3af'), ('3ec59146-3380-56ee-8dab-c61fe1845aa1'),
  ('59effd44-26bf-5eb4-8b7e-16aa60ae5f52'), ('f748073c-79a4-503f-bd18-409ef6f26075'), ('5bc56d45-33a1-5b3e-b17f-52e994bc949b'),
  ('9d3a0ee8-dcc1-59dc-912a-8cf943298689'), ('bb5e0513-b777-59e2-95cb-5dc5b92b9558'), ('5cb79345-3daa-5180-9c6c-795bf47a24ef'),
  ('9dbfe21a-d685-59d6-9031-c9fcab1397fa'), ('b88ad768-e803-53cf-ae06-2aade2e2985d'), ('b1458123-79be-5a97-a80a-bd4492065399'),
  ('b8f85c88-059d-57d0-9b1d-d342da4ce410'), ('66cd4a90-ca16-512b-8a2e-2d2ee7453bc0'), ('2aa88e86-4af1-585b-8547-f7a851db10b1'),
  ('2c959523-0ccd-563e-97c9-5a0aeae41488'), ('70073471-41a4-575e-a6fb-929bccba2e54'), ('42971a7a-01ac-56df-9e7e-493fb83931aa'),
  ('2d09e4e1-ef0d-5af0-9c43-f7acaa818f0a'), ('3e4e66db-8c11-585a-b39b-461cf7258305'), ('6ba0ea41-5f79-510f-b5fc-44dc91689014'),
  ('422b9604-e2c6-5454-a298-1aca4eee9c36'), ('ee6213e8-ab58-5c31-a7dc-3ae113158ad9'), ('463238ab-ccf4-5090-80cf-74385b6b818a'),
  ('a3a00269-0c75-5cf0-9102-bfd7ec4bf78a'), ('90ae0333-a78b-5fe4-8ae8-c423ef6a77b1'), ('027d464d-1107-5717-9070-569be77de4dd'),
  ('5139bc1e-f5ca-56d7-b8f4-676a53aa1582'), ('dce4def6-fce0-568f-ae64-12cc9dc0ab51'), ('fc603306-e783-5de7-8273-bc83d4a7824d'),
  ('f411e031-2cb0-5818-8fe9-74f77692e783'), ('78ab4f99-6c72-5b00-a983-b21306198a57'), ('46582426-0075-5de8-8bf8-8392e83278db'),
  ('967f8f57-86f7-513b-a0c7-840979180a8a'), ('c09679f2-63b2-5957-b35f-b094f11c8b90'), ('4572301b-3170-578b-b07b-bc100dc2b5db'),
  ('eed7fb9f-afdb-5c20-be08-8b80ba623f4b'), ('f9e9dafa-96bf-5b18-a6d1-c31cfb4a1d22'), ('11851efb-810a-5c86-94aa-e46a9cbe1082'),
  ('c7b75223-61c1-5d0f-a5ab-f52a35a36517'), ('1fbc0665-d9fa-59e6-8932-a79c3e3119f7'), ('c0885040-f387-5763-b8da-e43b4398c632'),
  ('aa663d1b-f8f5-535c-8f8a-514ed969366f'), ('6ae5e7c7-cc3f-599b-af51-12de8f8e8901'), ('3d172153-6cbc-53af-8849-7c9d4356aa07'),
  ('c9f65217-c0e7-5644-98da-0d004e72f210'), ('08ee6aa6-addd-58e9-ae49-808b4cf61e83'), ('066c80aa-ce0e-50a3-a204-f4cee649f69c'),
  ('2b865a32-424a-566c-83ae-a4da12f3f7c5'), ('9b10044f-0ede-5a56-81c1-a4aa21656167'), ('925bc080-cbb9-53d9-ba07-8088eecadc93'),
  ('4fc7c59d-6593-5d06-b20a-44eff0e081af'), ('1c7f3a37-80cd-5f32-a312-53777df4cb7c'), ('75872b83-0465-570c-b225-0a46c93603aa'),
  ('5ecd1905-5133-5497-9fbc-b25c1054adfb'), ('ec0e0aae-ad28-5f83-bc0d-b3a7bc82c9e6'), ('50af55dd-d9ff-511b-9d7f-e7fd9d5d3bc1'),
  ('8fd0880d-9efc-552f-8e59-b66951f9e959'), ('1c82ae5f-34a0-5faf-b4ab-1aa7a7325eb2'), ('b78e07f7-e324-5c58-b556-18e75e8de38b'),
  ('7f746ead-8385-599e-9b65-caabd28833c3'), ('854cbb15-5b49-55dd-8bbb-2e32fc20c1b6'), ('e296c027-3320-5a6d-9ca8-a39266be227c'),
  ('a18f6a27-7a76-5e0d-b709-3025861f1659'), ('7cef5107-637e-5c3e-8d5f-96156bcd9889'), ('c75ec89a-93da-5bfe-a1c1-5e2180dc6c35'),
  ('b7234cf5-0758-52e9-9dd4-d3d601701589'), ('2c7d78bd-38e8-5556-82d5-ce7c01e56f3b'), ('5ea3d7b8-ab24-54c3-ba3e-6b59c27be664'),
  ('cd99f26c-94da-579d-a878-191117ee5017'), ('3cd3554d-8621-5ac9-b508-73e7b7b45ea2'), ('1c86ee4a-edeb-5e3c-94a5-26b88e1192a1'),
  ('2d52af97-e4a0-5a29-ab9e-978e8a3d7245'), ('c7882620-f5eb-506d-adc3-55fd275b5c25'), ('52df781f-3909-5c52-b240-0ffc82404bfc'),
  ('e9cf5bd8-888b-5ad6-8ad0-e17387fc0e0a'), ('c08c3fd3-78af-5574-9ef7-8ee502bcd4a1'), ('cde0da3c-6123-51cb-bbdb-f42ceb6356e4'),
  ('86becdae-e3e1-5591-993c-ff961ab37384'), ('7a2d0706-674e-59bc-9d97-fbe889cef364'), ('0e420fa5-a421-5eed-930b-7781d5483610'),
  ('7c57eb88-12db-5910-8e79-3101a951a7da'), ('0a1b22d7-3756-5e9f-a883-9ad2bd6bfab6'), ('e27c0430-d80d-57f1-bf4a-9a497b6d387a'),
  ('329a7cb1-a9a5-5e84-b940-7a5e3033ec6d'), ('16e14c3b-8c4d-509d-8732-fd0d64208642'), ('9c752671-90fb-5c58-afa2-6bd360426444'),
  ('2f493632-aec5-5d06-bc7f-c0fb6b58c891'), ('fc6cdb1a-6591-5fbb-b31e-7800123b76cb'), ('9cb68b98-95ff-5ed8-8403-c714db75ab7e'),
  ('f8836cdb-ba73-5ff5-943c-75dd1be88050'), ('2cf4bdc5-c6c4-594d-913a-b767d63f66b0');

-- Lessons: the newest waiting one per topic, when it is newer than the live one.
CREATE TEMP TABLE _lessons ON COMMIT DROP AS
SELECT DISTINCT ON (l."topicId") l."id", l."topicId", l."version"
FROM "Lesson" l JOIN _topics t ON t."id" = l."topicId"
WHERE l."status" = 'in_review' AND l."createdBy" IS NULL
  AND l."reviewNote" = 'g4' AND l."id" IN (SELECT "id" FROM _new_lessons)
  AND length(btrim(l."title")) > 0 AND length(btrim(l."bodyMarkdown")) >= 200 AND length(btrim(l."sourceCitation")) > 0
  AND l."sourceCitation" !~* 'sample content'
  AND l."version" > coalesce((SELECT max(p."version") FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published'), 0)
ORDER BY l."topicId", l."version" DESC;

-- Questions.
CREATE TEMP TABLE _questions ON COMMIT DROP AS
WITH cur AS (
  SELECT q."id", v."id" AS version_id, q."topicId", q."status", q."kind"::text AS kind, q."language", q."reviewNote", q."createdBy", q."pyqExamCode", q."createdAt",
         v."status" AS v_status, v."options", v."correctOptionIds" AS correct, v."explanationMarkdown" AS expl, s."citation", s."setName",
         btrim(regexp_replace(lower(v."stem"), '[^a-z0-9஀-௿]+', ' ', 'g')) AS norm
  FROM "Question" q JOIN _topics t ON t."id" = q."topicId"
  JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
  LEFT JOIN "Source" s ON s."id" = v."sourceId"
  WHERE q."status" IN ('in_review', 'published')
), ranked AS (
  SELECT cur.*, row_number() OVER (PARTITION BY "topicId", kind, "language", norm ORDER BY ("status" = 'published') DESC, "createdAt", "id") AS rn FROM cur
)
SELECT r."id", r.version_id, r."topicId" FROM ranked r
WHERE r."status" = 'in_review' AND r.v_status = 'in_review' AND r.rn = 1 AND r.norm <> ''
  AND r.kind IN ('single_choice', 'multi_choice') AND r."pyqExamCode" IS NULL AND r."createdBy" IS NULL
  AND (r."reviewNote" IS NULL OR r."reviewNote" LIKE 'bulk-%')
  AND r."citation" IS NOT NULL AND r."citation" !~* 'sample content' AND coalesce(r."setName", '') LIKE 'fx-ssc-%'
  AND length(btrim(coalesce(r.expl, ''))) > 0
  AND jsonb_typeof(r."options") = 'array' AND jsonb_array_length(r."options") >= 2
  AND cardinality(r.correct) > 0 AND (r.kind <> 'single_choice' OR cardinality(r.correct) = 1)
  AND r.correct <@ ARRAY(SELECT o ->> 'id' FROM jsonb_array_elements(r."options") o)
  AND NOT EXISTS (SELECT 1 FROM "QuestionReport" x WHERE x."questionId" = r."id" AND x."status" IN ('received', 'triaged'));

-- 1. Topics
CREATE TEMP TABLE _release ON COMMIT DROP AS
SELECT t."id", t."retiredAt" FROM _topics t WHERE t."retiredAt" IS NOT NULL AND (
  EXISTS (SELECT 1 FROM _lessons l WHERE l."topicId" = t."id") OR EXISTS (SELECT 1 FROM "Lesson" l WHERE l."topicId" = t."id" AND l."status" = 'published')
  OR (SELECT count(*) FROM _questions q WHERE q."topicId" = t."id") >= 3);
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'publish-1230', 'Topic', "id", jsonb_build_object('retiredAt', "retiredAt") FROM _release;
UPDATE "Topic" t SET "retiredAt" = NULL FROM _release r WHERE r."id" = t."id";
-- Nothing goes live on a topic that is still hidden.
DELETE FROM _lessons l USING "Topic" t WHERE t."id" = l."topicId" AND t."retiredAt" IS NOT NULL;
DELETE FROM _questions q USING "Topic" t WHERE t."id" = q."topicId" AND t."retiredAt" IS NOT NULL;

-- 2. Lessons: the new one goes live and older live or waiting versions step back.
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'publish-1230', 'Lesson', l."id", jsonb_build_object('status', l."status", 'publishedAt', l."publishedAt", 'reviewNote', l."reviewNote")
FROM "Lesson" l JOIN _lessons n ON n."topicId" = l."topicId"
WHERE l."id" = n."id" OR (l."version" < n."version" AND l."createdBy" IS NULL AND l."status" IN ('published', 'in_review')) OR (l."version" < n."version" AND l."status" = 'published');
UPDATE "Lesson" l SET "status" = 'superseded', "updatedAt" = now() FROM _lessons n
WHERE l."topicId" = n."topicId" AND l."version" < n."version" AND (l."status" = 'published' OR (l."status" = 'in_review' AND l."createdBy" IS NULL));
UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = 'bulk-1230' FROM _lessons n WHERE n."id" = l."id";

-- 3. Questions
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT 'publish-1230', 'QuestionVersion', v."id", jsonb_build_object('status', v."status", 'publishedAt', v."publishedAt") FROM "QuestionVersion" v JOIN _questions n ON n.version_id = v."id"
UNION ALL
SELECT 'publish-1230', 'Question', q."id", jsonb_build_object('status', q."status", 'reviewNote', q."reviewNote") FROM "Question" q JOIN _questions n ON n."id" = q."id";
UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now() FROM _questions n WHERE n.version_id = v."id";
UPDATE "Question" q SET "status" = 'published', "reviewNote" = 'bulk-1230' FROM _questions n WHERE n."id" = q."id";

COMMIT;

-- Result: what learners of each priority exam now have. topics_with_two_live_lessons must be 0.
SELECT x."examCode" AS exam, count(*) AS topics,
       count(*) FILTER (WHERE l.n > 0) AS topics_with_lesson,
       count(*) FILTER (WHERE coalesce(q.n, 0) >= 3) AS topics_with_a_lit_check,
       coalesce(sum(q.n), 0) AS live_questions,
       count(*) FILTER (WHERE l.n > 1) AS topics_with_two_live_lessons
FROM "TopicExamTag" x JOIN "Topic" t ON t."id" = x."topicId" AND t."retiredAt" IS NULL
LEFT JOIN (SELECT "topicId", count(*) AS n FROM "Lesson" WHERE "status" = 'published' GROUP BY 1) l ON l."topicId" = t."id"
LEFT JOIN (SELECT "topicId", count(*) AS n FROM "Question" WHERE "status" = 'published' GROUP BY 1) q ON q."topicId" = t."id"
WHERE x."examCode" IN ('ssc-cgl', 'ugc-net')
GROUP BY 1 ORDER BY 1;
