// Self-check of tools/content-batch.mjs and run_2026_12_30/07, on an in-memory PostgreSQL (PGlite) with INVENTED rows.
// It never connects to a real database and never writes to content/ or infra/. Run: node tools/content-batch.test.mjs
import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { compare, fingerprint, publishSql, questionsOf, undoSql } from "./content-batch.mjs";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const read = (p) => readFileSync(join(root, p), "utf8");

// ---- the answer check
const doc = { set: "fx-t", questions: [{ stem: "What is 2 + 2 in base ten?", options: [{ id: "a", text: "4" }, { id: "b", text: "5" }], correct: "a" }] };
const [one] = questionsOf(doc, "fx-t.yaml");
assert.deepEqual(compare([one], { [one.id]: "a" }), []);
assert.equal(compare([one], { [one.id]: "b" }).length, 1);
assert.equal(compare([one], {}).length, 1, "a question left out counts as disagreement");
assert.notEqual(fingerprint([one]), fingerprint([{ ...one, correct: "b" }]));
assert.notEqual(fingerprint([one]), fingerprint([{ ...one, stem: "Edited" }]));

// ---- the SQL
const pnpm = join(root, "node_modules", ".pnpm");
const hit = existsSync(pnpm) && readdirSync(pnpm).find((d) => d.startsWith("@electric-sql+pglite@"));
if (!hit) throw new Error("PGlite not found (it arrives with Prisma's tooling): run pnpm install");
const dist = join(pnpm, hit, "node_modules", "@electric-sql", "pglite", "dist");
const { PGlite } = await import(pathToFileURL(join(dist, "index.js")).href);
const { pg_trgm } = await import(pathToFileURL(join(dist, "contrib", "pg_trgm.js")).href);
const db = new PGlite({ extensions: { pg_trgm } });
await db.exec(read("packages/db/prisma/migrations/20261205000000_baseline/migration.sql").replace(/CREATE EXTENSION IF NOT EXISTS pgcrypto;?/g, ""));
for (const f of ["010_papers_pipeline.sql", "022_papers_auto.sql"]) await db.exec(read(`infra/supabase/sql/${f}`));
const rows = async (sql) => (await db.query(sql)).rows;
const last = async (sql) => (await db.exec(sql)).at(-1).rows;
const id = (kind, n) => `${kind}0000000-0000-4000-8000-${String(n).padStart(12, "0")}`;
const T = (n) => id(1, n), L = (n) => id(2, n), S = (n) => id(3, n), Q = (n) => id(4, n), D = (n) => id(7, n);
const OPTS = `[{"id":"A","text":"one"},{"id":"B","text":"two"},{"id":"C","text":"three"},{"id":"D","text":"four"}]`;

await db.exec(`
INSERT INTO "Subject"("id","code","name","order") VALUES ('${id(9, 1)}','s','S',1);
INSERT INTO "Topic"("id","subjectId","code","name","order","level","retiredAt") VALUES
 ('${T(1)}','${id(9, 1)}','live.1','Live',1,'core',NULL), ('${T(2)}','${id(9, 1)}','r30-a','Held',2,'core',now()), ('${T(3)}','${id(9, 1)}','desk.3','Retired by staff',3,'core',now());
INSERT INTO "Lesson"("id","topicId","version","title","bodyMarkdown","readingMinutes","sourceCitation","status","reviewNote","updatedAt","publishedAt") VALUES
 ('${L(1)}','${T(1)}',1,'Old',repeat('x',300),3,'src','published',NULL,now(),now()), ('${L(2)}','${T(1)}',2,'New',repeat('x',300),3,'src','in_review','g4',now(),NULL),
 ('${L(3)}','${T(2)}',1,'Held',repeat('x',300),3,'src','in_review','g4',now(),NULL), ('${L(4)}','${T(3)}',1,'Hidden',repeat('x',300),3,'src','in_review','g4',now(),NULL);
INSERT INTO "Source"("id","citation","kind","setName") VALUES ('${S(1)}','HeyMey original','original','fx-t'), ('${S(2)}','Other batch','original','fx-other'), ('${S(3)}','No key','pyq','fx-pyq');`);
const addQ = (n, topic, stem, source, over = {}) =>
  db.exec(`INSERT INTO "Question"("id","topicId","kind","status","difficulty","currentVersion") VALUES ('${Q(n)}','${topic}','single_choice','${over.status ?? "in_review"}',3,1);
   INSERT INTO "QuestionVersion"("id","questionId","version","stem","options","correctOptionIds","explanationMarkdown","sourceId","status")
   VALUES ('${id(5, n)}','${Q(n)}',1,'${stem}','${OPTS}',ARRAY['${over.correct ?? "A"}'],'because','${source}','${over.status ?? "in_review"}');`);
await addQ(1, T(1), "Good question", S(1));
await addQ(2, T(1), "Other batch stays waiting", S(2));
await addQ(3, T(1), "Answer is not an option", S(1), { correct: "Z" });
await addQ(4, T(1), "already LIVE stem!", S(1));
await addQ(5, T(1), "Already live stem", S(2), { status: "published" });
await addQ(6, T(1), "Reported question", S(1));
await addQ(7, T(1), "Past question without a key", S(3));
await addQ(8, T(3), "Topic hidden by staff", S(1));
await db.exec(`INSERT INTO "QuestionReport"("id","userId","questionId","questionVersion","reason") VALUES (gen_random_uuid(),gen_random_uuid(),'${Q(6)}',1,'wrong_answer')`);

const state = async () =>
  JSON.stringify([
    await rows(`SELECT "id","status","reviewNote","publishedAt" FROM "Lesson" ORDER BY 1`),
    await rows(`SELECT q."id",q."status",v."status" AS vs,q."reviewNote" FROM "Question" q JOIN "QuestionVersion" v ON v."questionId"=q."id" ORDER BY 1`),
    await rows(`SELECT "id","retiredAt" FROM "Topic" ORDER BY 1`),
  ]);
const liveQ = async () => (await rows(`SELECT "id" FROM "Question" WHERE "status"='published' ORDER BY 1`)).map((r) => r.id);
const start = await state();
const publish = publishSql("run_2027_01_01_t", [L(2), L(3), L(4)], ["fx-t", "fx-pyq"]);
assert.deepEqual(await last(publish), [{ lessons_live: 2, questions_live: 1, topics_with_two_live_lessons: 0 }]);
assert.deepEqual(await liveQ(), [Q(1), Q(5)], "only the good question of this batch went live");
assert.equal((await rows(`SELECT "status" FROM "Lesson" WHERE "id"='${L(1)}'`))[0].status, "superseded");
assert.equal((await rows(`SELECT "retiredAt" FROM "Topic" WHERE "id"='${T(2)}'`))[0].retiredAt, null, "the held topic is on the map");
const after = await state();
await last(publish);
assert.equal(await state(), after, "a second run changes nothing");
await last(undoSql("run_2027_01_01_t"));
assert.equal(await state(), start, "undo restores every row");
await last(publish);
assert.deepEqual(await liveQ(), [Q(1), Q(5)], "it can be published again after an undo");

// ---- run_2026_12_30/07: official papers
await db.exec(`INSERT INTO "Exam"("id","code","name","conductingBody","level","minQualification","description","patternMode","officialUrl","sourceUrl","status","updatedAt")
  SELECT gen_random_uuid(), c, c, 'x', 'central', 'degree', 'x', 'omr', 'x', 'x', 'published', now() FROM unnest(ARRAY['upsc-cse','ssc-cgl']) c`);
const addD = (n, over = {}) =>
  db.exec(`INSERT INTO "PaperQuestionDraft"("id","examCode","year","questionNo","stem","options","correctOptionId","answerKeySource","sourceUrl","sourceTitle","retrievedAt","imageUrls","status","updatedAt")
   VALUES ('${D(n)}','${over.exam ?? "upsc-cse"}',2024,${n},'${over.stem ?? `Official question number ${n}`}','${OPTS}',${over.key === false ? "NULL,NULL" : "'B','https://upsc.gov.in/key.pdf'"},'https://upsc.gov.in/p.pdf','Paper',now(),${over.pic ? "ARRAY['https://res.cloudinary.com/x/f.webp']" : "ARRAY[]::text[]"},'${over.status ?? "pending"}',now());
   INSERT INTO "PaperDraftMeta"("draftId","confidence","stemHash","topicId") VALUES ('${D(n)}',${over.confidence ?? 0.95},'h${n}',${over.topic === null ? "NULL" : `'${T(1)}'`})`);
await addD(1);
await addD(2, { key: false });
await addD(3, { topic: null });
await addD(4, { stem: "Look at the figure and choose" });
await addD(5, { confidence: 0.5 });
await addD(6, { exam: "tnpsc-ctse" });
await addD(7, { stem: "See the figure and pick", pic: true });
await addD(8, { topic: null, status: "approved" });
const addP = (n, over) =>
  db.exec(`INSERT INTO "PastPaper"("id","examCode","title","year","kind","sourceUrl","sourcePage","fileUrl","bytes","sha256","updatedAt")
   VALUES ('${id(8, n)}','${over.exam ?? "upsc-cse"}','Paper ${n}',${over.year ?? 2024},'question_paper','https://upsc.gov.in/${n}.pdf','https://upsc.gov.in','https://res.cloudinary.com/x/${n}.pdf',1,'s${n}',now())`);
await addP(1, {});
await addP(2, { year: "NULL" });
await addP(3, { exam: "tnpsc-ctse" });

const papers = read("infra/supabase/sql/run_2026_12_30/07_publish_official_papers.sql");
const undoPapers = read("infra/supabase/sql/run_2026_12_30/undo/UNDO_07.sql");
const expected = { exam: "upsc-cse", past_questions_live: 1, papers_live: 1, questions_held: 6, needs_a_topic: 2, no_official_answer: 1, badly_read: 1, picture_missing: 1, has_a_picture: 1, other: 0 };
const upsc = (r) => { const { practice_questions_waiting: _w, ...rest } = r.find((x) => x.exam === "upsc-cse"); return rest; };
assert.deepEqual(upsc(await last(papers)), expected);
assert.deepEqual(upsc(await last(papers)), expected, "a second run publishes nothing twice");
const [live] = await rows(`SELECT q."pyqYear" AS y, v."correctOptionIds" AS c, v."reviewedBy" AS r, s."answerKeySource" AS k FROM "Question" q JOIN "QuestionVersion" v ON v."questionId"=q."id" JOIN "Source" s ON s."id"=v."sourceId" WHERE q."pyqExamCode"='upsc-cse'`);
assert.deepEqual(live, { y: 2024, c: ["B"], r: null, k: "https://upsc.gov.in/key.pdf" });
assert.equal((await rows(`SELECT count(*)::int AS n FROM "Setting" WHERE "key" LIKE '%auto_publish' AND "value" = '1'`))[0].n, 3);
await last(undoPapers);
assert.deepEqual(await rows(`SELECT (SELECT count(*)::int FROM "Question" WHERE "pyqExamCode"='upsc-cse' AND "status"='published') AS q, (SELECT count(*)::int FROM "PastPaper" WHERE "status"='published') AS p, (SELECT count(*)::int FROM "PaperQuestionDraft" WHERE "status"='approved') AS d`), [{ q: 0, p: 0, d: 1 }]);
assert.deepEqual(upsc(await last(papers)), expected, "it can be published again after an undo");
assert.equal((await rows(`SELECT count(*)::int AS n FROM "Question" WHERE "pyqExamCode"='upsc-cse'`))[0].n, 1, "and makes no second copy");

// With the pictures switch on, a question with one picture goes live with it.
await db.exec(`INSERT INTO "Setting"("key","value") VALUES ('papers.publish_figures','1') ON CONFLICT ("key") DO UPDATE SET "value"='1'`);
assert.deepEqual(upsc(await last(papers)), { ...expected, past_questions_live: 2, questions_held: 5, has_a_picture: 0 });
assert.deepEqual(await rows(`SELECT v."imageUrl" AS u, v."imageAlt" AS a FROM "QuestionVersion" v WHERE v."stem" LIKE 'See the figure%'`), [
  { u: "https://res.cloudinary.com/x/f.webp", a: "Picture printed with question 7 in the official paper" },
]);

// ---- a typed official paper: waiting machine-read copies of the same PDF step aside, other papers stay
await db.exec(`INSERT INTO "Source"("id","citation","kind","setName","url","answerKeySource") VALUES ('${S(9)}','Paper','pyq','fx-typed','https://upsc.gov.in/files/typed.pdf','https://upsc.gov.in/typed-key.pdf')`);
await addQ(20, T(1), "Typed from the official paper", S(9));
await db.exec(`UPDATE "Question" SET "pyqExamCode"='upsc-cse', "pyqYear"=2018, "pyqNumber"=1 WHERE "id"='${Q(20)}'`);
await addD(21, { key: false });
await db.exec(`UPDATE "PaperQuestionDraft" SET "sourceUrl"='http://www.upsc.gov.in/other/typed.pdf' WHERE "id"='${D(21)}'`);
const drafts = async () => (await rows(`SELECT "id","status","reviewNote" FROM "PaperQuestionDraft" ORDER BY 1`));
const draftsBefore = await drafts();
const typed = publishSql("run_2027_01_02_p", [], ["fx-typed"]);
assert.equal((await last(typed))[0].questions_live, 1);
await last(typed);
assert.deepEqual((await drafts()).filter((d, i) => d.status !== draftsBefore[i].status).map((d) => d.id), [D(21)], "only the copy of the same paper steps aside");
await last(undoSql("run_2027_01_02_p"));
assert.deepEqual(await drafts(), draftsBefore, "undo brings the copy back");

await db.close();
// PGlite leaves its own exit code (99) behind. A failed assertion throws before this line, so failures still fail.
process.exitCode = 0;
console.log("content-batch: ok");
