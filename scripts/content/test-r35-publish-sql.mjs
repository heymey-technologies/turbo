// Local test of infra/supabase/sql/manual/r35_publish_everything_now.sql and r35_publish_everything_undo.sql.
// Builds an in-memory PostgreSQL (PGlite) from the Prisma baseline migration plus 010 and 022, loads INVENTED rows, runs the files
// and asserts the outcome. It never connects to a real database.
//
//   node scripts/content/test-r35-publish-sql.mjs
//
// PGlite is not a dependency of this repo (it arrives with Prisma's tooling). If it cannot be found, set PGLITE_DIR to the folder
// that holds @electric-sql/pglite, for example node_modules/.pnpm/@electric-sql+pglite@0.4.3/node_modules/@electric-sql/pglite.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");

function findPglite() {
  if (process.env.PGLITE_DIR) return process.env.PGLITE_DIR;
  let dir = ROOT;
  for (let i = 0; i < 6; i++) {
    const pnpm = path.join(dir, "node_modules", ".pnpm");
    if (fs.existsSync(pnpm)) {
      const hit = fs.readdirSync(pnpm).find((d) => d.startsWith("@electric-sql+pglite@"));
      if (hit) return path.join(pnpm, hit, "node_modules", "@electric-sql", "pglite");
    }
    dir = path.dirname(dir);
  }
  throw new Error("PGlite not found. Set PGLITE_DIR (see the header of this file).");
}
const pg = findPglite();
const { PGlite } = await import(pathToFileURL(path.join(pg, "dist", "index.js")).href);
const { pg_trgm } = await import(pathToFileURL(path.join(pg, "dist", "contrib", "pg_trgm.js")).href);

const read = (p) => fs.readFileSync(path.join(ROOT, p), "utf8");
const PUBLISH = read("infra/supabase/sql/manual/r35_publish_everything_now.sql");
const UNDO = read("infra/supabase/sql/manual/r35_publish_everything_undo.sql");

let failures = 0;
const ok = (cond, msg) => { if (!cond) { failures++; console.log("  FAIL: " + msg); } else console.log("  ok:   " + msg); };

async function fresh() {
  const db = new PGlite({ extensions: { pg_trgm } });
  const base = read("packages/db/prisma/migrations/20261205000000_baseline/migration.sql").replace(/CREATE EXTENSION IF NOT EXISTS pgcrypto;?/g, "");
  await db.exec(base);
  for (const f of ["010_papers_pipeline.sql", "022_papers_auto.sql"]) await db.exec(read("infra/supabase/sql/" + f));
  return db;
}
const q = async (db, sql) => (await db.query(sql)).rows;
const lastRows = async (db, sql) => { const r = await db.exec(sql); return r[r.length - 1].rows; };
const U = (a, n) => `${a}0000000-0000-0000-0000-${String(n).padStart(12, "0")}`;
const T = (n) => U(1, n), L = (n) => U(2, n), S = (n) => U(3, n), Q = (n) => U(4, n), V = (n) => U(5, n), D = (n) => U(7, n);

const SEED = `
INSERT INTO "Subject"("id","code","name","order") VALUES ('${U(0, 1)}','s1','S1',1);
INSERT INTO "Topic"("id","subjectId","code","name","order","level","retiredAt") VALUES
 ('${T(1)}','${U(0, 1)}','r30-a.t1','T1 held',1,'core',now()),
 ('${T(2)}','${U(0, 1)}','r30-b.t2','T2 held',2,'core',now()),
 ('${T(3)}','${U(0, 1)}','plain.t3','T3 desk retired',3,'core',now()),
 ('${T(4)}','${U(0, 1)}','live.t4','T4 live',4,'core',NULL),
 ('${T(5)}','${U(0, 1)}','r30-a.t5','T5 held',5,'core',now()),
 ('${T(6)}','${U(0, 1)}','live.t6','T6 solo',6,'core',NULL),
 ('${T(7)}','${U(0, 1)}','r30-c.t7','T7 untagged',7,'core',now());
INSERT INTO "TopicExamTag"("topicId","examCode") VALUES
 ('${T(1)}','ex-a'),('${T(2)}','ex-b'),('${T(3)}','ex-a'),('${T(4)}','ex-a'),('${T(5)}','ex-a'),('${T(6)}','ex-solo');
INSERT INTO "Lesson"("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","updatedAt","reviewNote","createdBy") VALUES
 ('${L(1)}','${T(1)}',1,'L1',repeat('body ',30),3,'src','in_review',now(),NULL,NULL),
 ('${L(2)}','${T(1)}',2,'L2',repeat('body2 ',30),3,'src','draft',now(),NULL,NULL),
 ('${L(3)}','${T(4)}',1,'L3','',3,'src','in_review',now(),NULL,NULL),
 ('${L(5)}','${T(4)}',2,'L5',repeat('pub ',30),3,'src','published',now(),NULL,NULL),
 ('${L(6)}','${T(2)}',1,'L6',repeat('x ',60),3,'src','in_review',now(),'needs fix',NULL),
 ('${L(7)}','${T(3)}',1,'L7',repeat('x ',60),3,'src','in_review',now(),NULL,NULL),
 ('${L(8)}','${T(2)}',2,'L8',repeat('y ',60),3,'src','in_review',now(),NULL,NULL),
 ('${L(9)}','${T(5)}',1,'L9',repeat('y ',60),3,'src','draft',now(),NULL,'${U(8, 2)}'),
 ('${L(10)}','${T(6)}',1,'L10',repeat('z ',60),3,'',  'in_review',now(),NULL,NULL),
 ('${L(11)}','${T(7)}',1,'L11',repeat('z ',60),3,'src','in_review',now(),NULL,NULL);
INSERT INTO "Source"("id","citation","kind","url","answerKeySource","retrievedAt") VALUES
 ('${S(1)}','HeyMey original','original',NULL,NULL,NULL),
 ('${S(2)}','Paper','pyq','https://x/p.pdf','https://x/k.pdf',now()),
 ('${S(3)}','PaperNoKey','pyq','https://x/p.pdf',NULL,now()),
 ('${S(9)}','HeyMey original practice question (sample content, under review). x','original',NULL,NULL,NULL);
INSERT INTO "Source"("id","citation","kind","setName") VALUES ('${S(10)}','Expo','original','expo-1');
CREATE OR REPLACE FUNCTION pg_temp.mkq(n int, topic text, kind text, st text, vst text, stem text, correct text[], opts jsonb, src text, pyqex text, pyqyr int, createdby uuid DEFAULT NULL, note text DEFAULT NULL, expl text DEFAULT 'because') RETURNS void LANGUAGE sql AS $f$
 INSERT INTO "Question"("id","topicId","kind","status","pyqExamCode","pyqYear","pyqNumber","createdBy","reviewNote","difficulty","currentVersion")
 VALUES (('40000000-0000-0000-0000-'||lpad(n::text,12,'0'))::uuid, topic::uuid, kind::"QuestionKind", st, pyqex, pyqyr, CASE WHEN pyqex IS NULL THEN NULL ELSE n END, createdby, note, 3, 1);
 INSERT INTO "QuestionVersion"("id","questionId","version","stem","options","correctOptionIds","explanationMarkdown","sourceId","status")
 VALUES (('50000000-0000-0000-0000-'||lpad(n::text,12,'0'))::uuid, ('40000000-0000-0000-0000-'||lpad(n::text,12,'0'))::uuid, 1, stem, opts, correct, expl, src::uuid, vst);
$f$;
SELECT pg_temp.mkq(1,'${T(4)}','single_choice','in_review','in_review','What is the capital of France?',ARRAY['A'],'[{"id":"A","text":"Paris"},{"id":"B","text":"Rome"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(2,'${T(4)}','single_choice','in_review','in_review','No key question one',ARRAY[]::text[],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(3,'${T(4)}','single_choice','in_review','in_review','Reported question here',ARRAY['A'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(4,'${T(4)}','single_choice','draft','draft','what is the capital of france',ARRAY['A'],'[{"id":"A","text":"Paris"},{"id":"B","text":"Rome"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(5,'${T(4)}','single_choice','in_review','in_review','Official question five',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(2)}','ex-a',2023);
SELECT pg_temp.mkq(6,'${T(4)}','single_choice','in_review','in_review','Official question six no key',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(3)}','ex-a',2023);
SELECT pg_temp.mkq(7,'${T(4)}','single_choice','in_review','in_review','Taken down seven',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(2)}','ex-a',2022);
SELECT pg_temp.mkq(8,'${T(4)}','single_choice','draft','draft','Author draft eight',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL,'${U(8, 2)}');
SELECT pg_temp.mkq(9,'${T(2)}','single_choice','draft','draft','Held topic question nine',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(10,'${T(4)}','single_choice','retired','superseded','Retired ten',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(11,'${T(4)}','single_choice','published','published','Already live eleven',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(12,'${T(4)}','single_choice','in_review','in_review','No source twelve',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]',NULL,NULL,NULL);
SELECT pg_temp.mkq(13,'${T(4)}','descriptive','in_review','in_review','Describe the thirteen',ARRAY[]::text[],'[]','${S(1)}',NULL,NULL,NULL,NULL,'');
SELECT pg_temp.mkq(14,'${T(4)}','single_choice','in_review','in_review','Correct id missing fourteen',ARRAY['Z'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(15,'${T(4)}','single_choice','in_review','in_review','Reviewer sent back fifteen',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL,NULL,'fix the key');
SELECT pg_temp.mkq(16,'${T(4)}','single_choice','in_review','in_review','Official live sixteen live already',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(2)}','ex-a',2021);
UPDATE "Question" SET "status"='published' WHERE "id"='${Q(16)}'; UPDATE "QuestionVersion" SET "status"='published' WHERE "id"='${V(16)}';
SELECT pg_temp.mkq(17,'${T(4)}','single_choice','in_review','in_review','Null correct list seventeen',NULL,'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(20,'${T(4)}','single_choice','in_review','in_review','Sample seed twenty',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(9)}',NULL,NULL);
SELECT pg_temp.mkq(21,'${T(4)}','single_choice','published','in_review','Published with waiting version',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
SELECT pg_temp.mkq(22,'${T(4)}','single_choice','in_review','in_review','Expo set twenty two',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(10)}',NULL,NULL);
SELECT pg_temp.mkq(23,'${T(3)}','single_choice','in_review','in_review','Desk retired topic question',ARRAY['B'],'[{"id":"A","text":"x"},{"id":"B","text":"y"}]','${S(1)}',NULL,NULL);
INSERT INTO "QuestionReport"("id","userId","questionId","questionVersion","reason") VALUES (gen_random_uuid(),gen_random_uuid(),'${Q(3)}',1,'wrong_answer');
-- an existing PYQ question linked to a taken-down draft
INSERT INTO "PaperQuestionDraft"("id","examCode","year","questionNo","stem","options","sourceUrl","sourceTitle","retrievedAt","imageUrls","status","questionId","updatedAt")
 VALUES ('${D(7)}','ex-a',2022,7,'Taken down seven','[]','https://x/p.pdf#7','t',now(),ARRAY[]::text[],'pending','${Q(7)}',now());
INSERT INTO "PaperDraftMeta"("draftId","confidence","stemHash","takenDownAt") VALUES ('${D(7)}',0.9,'h7',now());

-- paper drafts
CREATE OR REPLACE FUNCTION pg_temp.mkd(n int, exam text, yr int, stem text, st text, correct text, keysrc text, meta boolean, topic text, kind text DEFAULT 'single_choice', sugg text DEFAULT NULL, suggsrc text DEFAULT NULL, dupof text DEFAULT NULL, down boolean DEFAULT false) RETURNS void LANGUAGE sql AS $f$
 INSERT INTO "PaperQuestionDraft"("id","examCode","year","questionNo","stem","options","correctOptionId","answerKeySource","sourceUrl","sourceTitle","retrievedAt","imageUrls","status","kind","suggestedAnswer","suggestedAnswerSource","updatedAt")
 VALUES (('70000000-0000-0000-0000-'||lpad((100+n)::text,12,'0'))::uuid, exam, yr, n, stem,
   CASE WHEN kind='descriptive' THEN '[]'::jsonb ELSE '[{"id":"A","text":"one"},{"id":"B","text":"two"},{"id":"C","text":"three"},{"id":"D","text":"four"}]'::jsonb END,
   correct, keysrc, 'https://x/paper-'||exam||'-'||coalesce(yr::text,'none')||'.pdf', 'Paper '||exam||' '||coalesce(yr::text,'none'), now(), ARRAY[]::text[], st, kind, sugg, suggsrc, now());
 INSERT INTO "PaperDraftMeta"("draftId","confidence","stemHash","topicId","duplicateOfId","takenDownAt")
 SELECT ('70000000-0000-0000-0000-'||lpad((100+n)::text,12,'0'))::uuid, 0.9, 'hh'||n, topic::uuid, dupof::uuid, CASE WHEN down THEN now() END WHERE meta;
$f$;
SELECT pg_temp.mkd(1,'ex-a',2024,'Draft one converted','pending','B','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(2,'ex-a',2024,'Draft two no topic','pending','B','https://x/key.pdf',true,NULL);
SELECT pg_temp.mkd(3,'ex-solo',2024,'Draft three single topic exam','pending','C','https://x/key.pdf',true,NULL);
SELECT pg_temp.mkd(4,'ex-a',2024,'Draft four stuck approved','approved','A','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(5,'ex-a',2024,'Draft five no answer','pending',NULL,NULL,true,'${T(4)}');
SELECT pg_temp.mkd(6,'ex-a',2024,'Draft six no key source','pending','B',NULL,true,'${T(4)}');
SELECT pg_temp.mkd(7,'ex-a',2024,'Draft seven taken down','pending','B','https://x/key.pdf',true,'${T(4)}',down=>true);
SELECT pg_temp.mkd(8,'ex-a',2024,'Draft eight rejected','rejected','B','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(9,'ex-a',2024,'draft one converted','pending','B','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(10,'ex-a-other',2024,'Draft ten unplaced exam','pending','B','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(11,'ex-a',2024,'Draft eleven descriptive','pending',NULL,NULL,true,'${T(4)}','descriptive','Model answer text','https://x/suggested.pdf');
SELECT pg_temp.mkd(12,'ex-a',2024,'Draft twelve no meta row','pending','B','https://x/key.pdf',false,NULL);
SELECT pg_temp.mkd(13,'ex-a',2024,'Draft thirteen flagged duplicate','pending','B','https://x/key.pdf',true,'${T(4)}',dupof=>'${D(101)}');
SELECT pg_temp.mkd(14,'ex-a',2021,'Official live sixteen live already','pending','B','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(15,'ex-a',2024,'Draft fifteen answer not in options','pending','Z','https://x/key.pdf',true,'${T(4)}');
SELECT pg_temp.mkd(16,'ex-a',NULL,'Draft sixteen no year','pending','B','https://x/key.pdf',true,'${T(4)}');
UPDATE "PaperDraftMeta" SET "reviewState"='auto_checked' WHERE "draftId"='${D(101)}';
INSERT INTO "User"("id","email","updatedAt") VALUES ('${U(8, 1)}','rev@x.test',now());
INSERT INTO "RoleAssignment"("id","userId","role","grantedBy") VALUES (gen_random_uuid(),'${U(8, 1)}','REVIEWER','${U(8, 1)}');
`;

const state = async (db) => ({
  topics: await q(db, `SELECT "code", "retiredAt" IS NULL AS live FROM "Topic" ORDER BY "code"`),
  lessons: await q(db, `SELECT "title", "status", "reviewNote" FROM "Lesson" ORDER BY "title"`),
  questions: await q(db, `SELECT q."id", q."status" qs, v."status" vs, q."reviewNote" FROM "Question" q JOIN "QuestionVersion" v ON v."questionId"=q."id" ORDER BY q."id"`),
  drafts: await q(db, `SELECT d."id", d."status", d."questionId" IS NOT NULL AS linked, m."autoPublishedAt" IS NOT NULL AS auto FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId"=d."id" ORDER BY d."id"`),
});
const live = (db, id) => q(db, `SELECT q."status" qs, v."status" vs FROM "Question" q JOIN "QuestionVersion" v ON v."questionId"=q."id" AND v."version"=q."currentVersion" WHERE q."id"='${id}'`).then((r) => r[0]);
const stat = async (db, tbl, id) => (await q(db, `SELECT "status" FROM "${tbl}" WHERE "id"='${id}'`))[0]?.status;
const item = (rows, section, text, exam) => rows.find((r) => r.section === section && String(r.item).startsWith(text) && (exam === undefined || r.exam === exam));

console.log("== r35 publish: first run");
const db = await fresh();
await db.exec(SEED);
const before = await state(db);

const rows1 = await lastRows(db, PUBLISH);
console.log(rows1.map((r) => `${r.section} | ${r.exam} | ${r.item} | ${r.before_n} -> ${r.after_n}`).join("\n"));
const after1 = await state(db);

console.log("-- topics");
const topicLive = Object.fromEntries(after1.topics.map((t) => [t.code, t.live]));
ok(topicLive["r30-a.t1"] && topicLive["r30-b.t2"] && topicLive["r30-a.t5"] && topicLive["r30-c.t7"], "held rNN- topics are on the map (also the untagged one)");
ok(topicLive["plain.t3"] === false, "a topic Desk retired on purpose (code not rNN-) stays retired");

console.log("-- lessons");
ok((await stat(db, "Lesson", L(2))) === "published", "L2 is the newer version of the same topic and publishes instead of L1");
console.log("   (L1 / L2: only one of them may go live)");
const l12 = (await q(db, `SELECT count(*) n FROM "Lesson" WHERE "id" IN ('${L(1)}','${L(2)}') AND "status"='published'`))[0].n;
ok(Number(l12) === 1, "exactly one lesson is published on topic T1");
ok((await stat(db, "Lesson", L(3))) === "in_review", "empty body lesson stays");
ok((await stat(db, "Lesson", L(6))) === "in_review", "reviewer's 'needs fix' note keeps the lesson back");
ok((await stat(db, "Lesson", L(7))) === "in_review", "lesson on a topic Desk retired stays hidden");
ok((await stat(db, "Lesson", L(8))) === "published", "lesson on a formerly held topic published");
ok((await stat(db, "Lesson", L(9))) === "published", "an author's draft with body publishes (counted in notes)");
ok((await stat(db, "Lesson", L(10))) === "in_review", "lesson with no source citation stays");
ok((await stat(db, "Lesson", L(11))) === "published", "lesson on a held topic with no exam tag publishes");

console.log("-- questions");
const lv = async (n) => live(db, Q(n));
const isLive = async (n) => { const r = await lv(n); return r.qs === "published" && r.vs === "published"; };
ok(await isLive(1), "Q1 published with its version");
ok(!(await isLive(2)), "Q2 no answer stays");
ok(!(await isLive(3)), "Q3 open learner report stays");
ok(!(await isLive(4)), "Q4 same stem as Q1 is a duplicate and stays");
ok(await isLive(5), "Q5 official PYQ published");
ok(!(await isLive(6)), "Q6 PYQ with no answer-key source stays");
ok(!(await isLive(7)), "Q7 taken down by the automation stays");
ok(await isLive(8), "Q8 author draft with answer publishes (counted in notes)");
ok(await isLive(9), "Q9 on a formerly held topic publishes");
ok((await lv(10)).qs === "retired", "Q10 retired stays retired");
ok(!(await isLive(12)), "Q12 original with no source row stays");
ok(!(await isLive(13)), "Q13 descriptive with no answer stays");
ok(!(await isLive(14)), "Q14 correct id not among options stays");
ok(!(await isLive(15)), "Q15 reviewer note stays");
ok(!(await isLive(17)), "Q17 NULL answer list stays (no crash)");
ok(!(await isLive(20)), "Q20 sample seed stays");
ok(await isLive(21), "Q21 published with a waiting version gets its version published");
ok(!(await isLive(22)), "Q22 Expo set stays");
ok(!(await isLive(23)), "Q23 on a topic Desk retired stays");

console.log("-- paper drafts");
const draftQ = async (n) => (await q(db, `SELECT d."status", d."questionId", d."reviewedBy", m."autoPublishedAt", m."mapMethod", m."topicId" FROM "PaperQuestionDraft" d LEFT JOIN "PaperDraftMeta" m ON m."draftId"=d."id" WHERE d."id"='${D(100 + n)}'`))[0];
const conv = async (n) => { const d = await draftQ(n); if (d.questionId === null) return null; return { d, q: (await q(db, `SELECT q.*, v."stem", v."options", v."correctOptionIds", v."explanationMarkdown", v."status" vs, v."reviewedBy" vr, s."kind" sk, s."url" su, s."answerKeySource" sak FROM "Question" q JOIN "QuestionVersion" v ON v."questionId"=q."id" JOIN "Source" s ON s."id"=v."sourceId" WHERE q."id"='${d.questionId}'`))[0] }; };
const c1 = await conv(1);
ok(c1 && c1.d.status === "approved" && c1.q.status === "published" && c1.q.vs === "published", "D1 pending draft with topic became an approved draft and a live question");
ok(c1 && c1.q.pyqExamCode === "ex-a" && c1.q.pyqYear === 2024 && c1.q.pyqNumber === 1 && c1.q.topicId === T(4) && c1.q.kind === "single_choice", "D1 question carries pyq exam, year, number, topic");
ok(c1 && JSON.stringify(c1.q.correctOptionIds) === '["B"]' && c1.q.vr === null && c1.q.sk === "pyq" && c1.q.su.includes("paper-ex-a-2024") && c1.q.sak === "https://x/key.pdf", "D1 answer, source row (kind pyq, paper address, answer key), reviewedBy empty");
ok(c1 && c1.d.autoPublishedAt !== null, "D1 meta stamped autoPublishedAt (label 'Auto-checked from the official paper')");
ok(c1 && c1.q.reviewNote === "r35-publish-all", "D1 question carries the r35 marker");
ok((await conv(4)) !== null && (await draftQ(4)).status === "approved", "D4 approved-but-stuck draft got its live question");
const c3 = await conv(3);
ok(c3 && c3.q.topicId === T(6) && c3.d.mapMethod === "r35-single-topic", "D3 mapped to the only topic of its exam");
const c11 = await conv(11);
ok(c11 && c11.q.kind === "descriptive" && c11.q.explanationMarkdown === "Model answer text" && c11.q.sak === "https://x/suggested.pdf", "D11 descriptive: suggested answer is the explanation, its source is the answer key");
for (const [n, why] of [[2, "no topic, exam has several"], [5, "no answer"], [6, "no answer-key source"], [7, "taken down"], [9, "same stem as D1"], [10, "exam unplaced"], [12, "no meta row"], [13, "flagged duplicate"], [14, "same stem as a live question"], [15, "answer not in options"], [16, "no year"]]) {
  ok((await draftQ(n)).questionId === null, `D${n} (${why}) stays a draft`);
}
ok((await draftQ(8)).status === "rejected", "D8 rejected stays rejected");
ok((await draftQ(2)).status === "pending", "D2 left pending");

console.log("-- result table");
ok(rows1.length > 0, "the last statement returned a result table");
const dnt = item(rows1, "5 paper drafts left", "no_topic", "ex-a");
ok(dnt && Number(dnt.after_n) === 2, "no_topic drafts counted per exam (ex-a: D2 and D12)");
ok(item(rows1, "4 excluded", "lessons: empty_lesson") && item(rows1, "4 excluded", "questions: open_learner_report") && item(rows1, "4 excluded", "pyq questions: pyq_no_official_source"), "exclusion counts shown by reason");
const topicsExA = item(rows1, "2 per exam", "live: topics", "ex-a");
ok(topicsExA && Number(topicsExA.before_n) === 1 && Number(topicsExA.after_n) === 3, "per-exam topics before -> after (ex-a 1 -> 3)");
const pyqA = item(rows1, "2 per exam", "live: previous-year", "ex-a");
ok(pyqA && Number(pyqA.after_n) > Number(pyqA.before_n), "per-exam PYQ questions grow");
ok(rows1.filter((r) => r.section === "7 check").every((r) => Number(r.after_n) === 0), "every sanity check is 0");
ok(Number(item(rows1, "3 changed", "paper drafts turned into live PYQ questions").after_n) === 4, "4 drafts converted (D1, D3, D4, D11)");

console.log("== second run is idempotent");
const snapBefore = Number((await q(db, `SELECT count(*) n FROM "GoLiveSnapshot"`))[0].n);
const qCount = Number((await q(db, `SELECT count(*) n FROM "Question"`))[0].n);
const rows2 = await lastRows(db, PUBLISH);
const after2 = await state(db);
ok(JSON.stringify(after1) === JSON.stringify(after2), "no row changed on the second run");
ok(Number((await q(db, `SELECT count(*) n FROM "GoLiveSnapshot"`))[0].n) === snapBefore, "second run wrote no snapshot rows");
ok(Number((await q(db, `SELECT count(*) n FROM "Question"`))[0].n) === qCount, "second run created no question");
ok(rows2.filter((r) => r.section === "3 changed").every((r) => Number(r.after_n) === 0), "second run reports 0 changed");
ok(rows2.filter((r) => r.section === "7 check").every((r) => Number(r.after_n) === 0), "second run checks are 0");

console.log("== undo");
const undoRows = await lastRows(db, UNDO);
console.log(undoRows.map((r) => `${r.batch} | ${r.step} | ${r.tableName} | ${r.rows} | ${r.restored} | ${r.skipped_or_not_undone}`).join("\n"));
const afterUndo = await state(db);
ok(JSON.stringify(afterUndo.topics) === JSON.stringify(before.topics), "topics are held again as before");
ok(JSON.stringify(afterUndo.lessons) === JSON.stringify(before.lessons), "lessons are back to their old status and notes");
const qBefore = Object.fromEntries(before.questions.map((r) => [r.id, r]));
const qAfter = afterUndo.questions;
ok(before.questions.every((b) => { const a = qAfter.find((x) => x.id === b.id); return a && a.qs === b.qs && a.vs === b.vs && a.reviewNote === b.reviewNote; }), "all pre-existing questions are back to their old state");
const created = qAfter.filter((a) => !qBefore[a.id]);
ok(created.length === 4 && created.every((a) => a.qs === "in_review" && a.vs === "in_review"), "the 4 questions created from drafts are hidden (in_review), not deleted");
ok(afterUndo.drafts.every((d) => { const b = before.drafts.find((x) => x.id === d.id); return b && b.status === d.status && b.auto === d.auto; }), "drafts are back to their old status and review facts");
ok(Number((await q(db, `SELECT count(*) n FROM "PaperDraftMeta" WHERE "mapMethod"='r35-single-topic'`))[0].n) === 0, "the single-topic mapping is removed");
const undo2 = await lastRows(db, UNDO);
ok(undo2.length === 1 && String(undo2[0].batch).startsWith("nothing to undo"), "a second undo reports there is nothing left to undo");

console.log("== publish again after the undo (same questions come back, no duplicates)");
const rows3 = await lastRows(db, PUBLISH);
const after3 = await state(db);
ok(after3.questions.length === after1.questions.length, "no second set of questions was created for the drafts");
ok((await live(db, c1.d.questionId)) && (await isLive(5)) && (await live(db, c1.d.questionId)).qs === "published", "the hidden D1 question is live again");
ok(JSON.stringify(after3.topics) === JSON.stringify(after1.topics) && JSON.stringify(after3.lessons) === JSON.stringify(after1.lessons), "topics and lessons are live again as in the first run");
ok((await draftQ(1)).status === "approved" && (await draftQ(11)).status === "approved", "drafts are approved again");
ok(rows3.filter((r) => r.section === "7 check").every((r) => Number(r.after_n) === 0), "checks are 0 after the re-run");

console.log("== attestation block (default off, then enabled for the test)");
ok(!/^DO \$r35attest\$/m.test(PUBLISH.replace(/\/\* ATTEST-START[\s\S]*?ATTEST-END \*\//, "")), "the attestation block is commented out in the file as shipped");
ok((await q(db, `SELECT count(*) n FROM "Lesson" WHERE "reviewedBy" IS NOT NULL`))[0].n === 0n || Number((await q(db, `SELECT count(*) n FROM "Lesson" WHERE "reviewedBy" IS NOT NULL`))[0].n) === 0, "no lesson is attested after a normal run");
const attest = PUBLISH.replace("/* ATTEST-START", "").replace("ATTEST-END */", "").replace("reviewer@example.invalid", "rev@x.test");
await lastRows(db, attest);
ok(Number((await q(db, `SELECT count(*) n FROM "Lesson" WHERE "reviewedBy" IS NOT NULL`))[0].n) > 0, "attestation set reviewedBy on published lessons");
ok(Number((await q(db, `SELECT count(*) n FROM "QuestionVersion" WHERE "reviewedBy" IS NOT NULL`))[0].n) > 0, "attestation set reviewedBy on question versions");
console.log("   verified drafts:", (await q(db, `SELECT d."id", d."status", d."reviewNote", m."verifiedAt" IS NOT NULL v FROM "PaperQuestionDraft" d JOIN "PaperDraftMeta" m ON m."draftId"=d."id" WHERE d."questionId" IS NOT NULL`)).map((r)=>r.id.slice(-3)+":"+r.status+":"+r.reviewNote+":"+r.v).join(" "));
ok(Number((await q(db, `SELECT count(*) n FROM "PaperDraftMeta" WHERE "verifiedAt" IS NOT NULL`))[0].n) === 4, "attestation verified the 4 converted drafts");
await lastRows(db, UNDO);
ok(Number((await q(db, `SELECT count(*) n FROM "Lesson" WHERE "reviewedBy" IS NOT NULL`))[0].n) === 0 && Number((await q(db, `SELECT count(*) n FROM "PaperDraftMeta" WHERE "verifiedAt" IS NOT NULL`))[0].n) === 0, "undo removed the attestation");
ok(JSON.stringify((await state(db)).questions) === JSON.stringify(after1.questions), "attestation undo leaves the published content live");
let wrong = false;
try { await db.exec(PUBLISH.replace("/* ATTEST-START", "").replace("ATTEST-END */", "")); } catch (e) { wrong = /no user has the email/.test(e.message); }
ok(wrong, "attestation with the placeholder email stops with a plain message");

console.log("== missing table gives a plain message");
const bare = new PGlite();
let msg = "";
try { await bare.exec(PUBLISH); } catch (e) { msg = e.message; }
ok(/r35: table ".*" is missing/.test(msg), "preflight stops with 'r35: table ... is missing'");

console.log(failures === 0 ? "\nALL OK" : `\n${failures} FAILED`);
process.exit(failures === 0 ? 0 : 1);
