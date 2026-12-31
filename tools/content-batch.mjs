#!/usr/bin/env node
// Turns one finished content batch into SQL files the founder pastes into Supabase (D-2026-12-30-02, docs/content/INTAKE.md).
// A batch is every content/lessons/<prefix>*.yaml and content/questions/<prefix>*.yaml. The prefix starts with fx-.
//
//   node tools/content-batch.mjs blind fx-g1-01                      questions without answers, for a second AI pass
//   node tools/content-batch.mjs check fx-g1-01                      compares that pass with the answer key
//   node tools/content-batch.mjs build fx-g1-01 run_2027_01_05_g1    validates and writes infra/supabase/sql/run_2027_01_05_g1/
//
// `blind` writes content/inbox/_blind/<file>.json. The checker (an agent that has NOT seen the yaml) answers each question into
// <file>.answers.json beside it, as { "<question id>": "<option id>" }. `check` records a pass in content/checks/. `build` refuses a file
// that has no pass or was edited after it. This tool never connects to a database. Test: node tools/content-batch.test.mjs
import { spawnSync } from "node:child_process";
import { createHash } from "node:crypto";
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const YAML = createRequire(join(root, "content", "package.json"))("yaml");
const BLIND = join(root, "content", "inbox", "_blind");
const CHECKS = join(root, "content", "checks");

// The exams learners can choose (D-2026-12-29-03). Shared topics also carry tags of hidden exams.
const OFFERED = new Set(["tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-2a", "tnpsc-group-1", "tn-tet", "tn-trb-bt", "tn-trb-pg", "ssc-cgl", "rrb-ntpc", "upsc-cse", "ugc-net"]);

const sha = (s) => createHash("sha256").update(s).digest("hex");
const uuidFrom = (text) => {
  const h = sha(text);
  const variant = ((parseInt(h[16], 16) & 0x3) | 0x8).toString(16);
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-5${h.slice(13, 16)}-${variant}${h.slice(17, 20)}-${h.slice(20, 32)}`;
};
const norm = (s) => String(s).toLowerCase().replace(/[^a-z0-9஀-௿]+/g, " ").trim();
const lit = (s) => `'${String(s).replace(/'/g, "''")}'`;

/** Questions of one parsed file with the ids tools/gen-content-sql.mjs gives them. */
export function questionsOf(doc, file) {
  const set = doc.set ?? file.replace(/\.yaml$/, "");
  return (doc.questions ?? []).map((x) => ({
    id: x.id ?? uuidFrom(`heymey-question:${set}:${norm(x.stem ?? "")}`),
    stem: x.stem,
    options: (x.options ?? []).map((o) => ({ id: String(o.id), text: String(o.text) })),
    correct: String(x.correct),
  }));
}

/** Changes when a stem, an option or an answer changes, so an old check cannot cover new text. */
export const fingerprint = (questions) => sha(JSON.stringify(questions.map((x) => [x.id, x.stem, x.options, x.correct])));

/** Where the second pass left a question out or chose another option. */
export function compare(questions, answers) {
  return questions
    .filter((x) => String(answers[x.id] ?? "") !== x.correct)
    .map((x) => ({ id: x.id, stem: x.stem, key: x.correct, second: answers[x.id] ?? null }));
}

export function publishSql(name, lessonIds, sets) {
  const marker = `bulk-${name}`;
  const lessons = lessonIds.length ? `ARRAY[${lessonIds.map(lit).join(",")}]::uuid[]` : "ARRAY[]::uuid[]";
  const setList = sets.length ? `ARRAY[${sets.map(lit).join(",")}]::text[]` : "ARRAY[]::text[]";
  return `-- 90_publish.sql: puts the lessons and questions of this folder in front of learners. Run it after the numbered files.
-- They passed the automatic checks (D-2026-12-30-02). No person has read them yet, so "reviewedBy" stays empty and the app marks the
-- questions as not yet verified. Learner progress is not touched and nothing is deleted. Every changed row is copied to "FocusSnapshot"
-- first; undo/UNDO_90.sql puts it back. Safe to run again.

BEGIN;
SET LOCAL statement_timeout = '10min';

CREATE TABLE IF NOT EXISTS "FocusSnapshot" (
  "id" BIGSERIAL PRIMARY KEY, "step" TEXT NOT NULL, "tableName" TEXT NOT NULL, "rowId" UUID NOT NULL, "oldValues" JSONB NOT NULL,
  "changedAt" TIMESTAMPTZ NOT NULL DEFAULT now(), "undoneAt" TIMESTAMPTZ
);
ALTER TABLE "FocusSnapshot" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE "FocusSnapshot" FROM PUBLIC;

-- The newest waiting lesson of each topic, when it is newer than the live one. A topic staff retired on purpose stays hidden.
CREATE TEMP TABLE _lessons ON COMMIT DROP AS
SELECT DISTINCT ON (l."topicId") l."id", l."topicId", l."version"
FROM "Lesson" l JOIN "Topic" t ON t."id" = l."topicId"
WHERE l."id" = ANY(${lessons}) AND l."status" = 'in_review' AND l."createdBy" IS NULL AND l."reviewNote" = 'g4'
  AND (t."retiredAt" IS NULL OR t."code" ~ '^(r[0-9]+-|g4-tn-|g2-|g2a-)')
  AND l."version" > coalesce((SELECT max(p."version") FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published'), 0)
ORDER BY l."topicId", l."version" DESC;

-- Waiting questions of this batch: a source, an answer among the options, an explanation, no open learner report, and not a repeat of a
-- question already live in the topic. A previous-year question also needs its official paper and official key.
CREATE TEMP TABLE _questions ON COMMIT DROP AS
SELECT q."id", v."id" AS version_id, q."topicId"
FROM "Question" q JOIN "Topic" t ON t."id" = q."topicId"
JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
JOIN "Source" s ON s."id" = v."sourceId"
WHERE s."setName" = ANY(${setList}) AND q."status" = 'in_review' AND v."status" = 'in_review'
  AND q."createdBy" IS NULL AND (q."reviewNote" IS NULL OR q."reviewNote" LIKE 'bulk-%')
  AND (t."retiredAt" IS NULL OR t."code" ~ '^(r[0-9]+-|g4-tn-|g2-|g2a-)')
  AND length(btrim(coalesce(v."explanationMarkdown", ''))) > 0
  AND cardinality(v."correctOptionIds") = 1 AND v."correctOptionIds" <@ ARRAY(SELECT o ->> 'id' FROM jsonb_array_elements(v."options") o)
  AND (s."kind" <> 'pyq' OR (s."url" IS NOT NULL AND s."answerKeySource" IS NOT NULL AND q."pyqExamCode" IS NOT NULL AND q."pyqYear" IS NOT NULL))
  AND NOT EXISTS (SELECT 1 FROM "QuestionReport" x WHERE x."questionId" = q."id" AND x."status" IN ('received', 'triaged'))
  AND NOT EXISTS (
    SELECT 1 FROM "Question" q2 JOIN "QuestionVersion" v2 ON v2."questionId" = q2."id" AND v2."version" = q2."currentVersion"
    WHERE q2."topicId" = q."topicId" AND q2."id" <> q."id" AND q2."status" = 'published'
      AND btrim(regexp_replace(lower(v2."stem"), '[^a-z0-9஀-௿]+', ' ', 'g')) = btrim(regexp_replace(lower(v."stem"), '[^a-z0-9஀-௿]+', ' ', 'g')));

-- 1. A held topic goes on the Study Map once it has a lesson or at least 3 questions. Nothing goes live on a topic that stays hidden.
CREATE TEMP TABLE _release ON COMMIT DROP AS
SELECT t."id", t."retiredAt" FROM "Topic" t WHERE t."retiredAt" IS NOT NULL AND (
  EXISTS (SELECT 1 FROM _lessons l WHERE l."topicId" = t."id") OR (SELECT count(*) FROM _questions q WHERE q."topicId" = t."id") >= 3);
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT ${lit(marker)}, 'Topic', "id", jsonb_build_object('retiredAt', "retiredAt") FROM _release;
UPDATE "Topic" t SET "retiredAt" = NULL FROM _release r WHERE r."id" = t."id";
DELETE FROM _questions q USING "Topic" t WHERE t."id" = q."topicId" AND t."retiredAt" IS NOT NULL;

-- 2. Lessons: the new one goes live, older ones step back.
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT ${lit(marker)}, 'Lesson', l."id", jsonb_build_object('status', l."status", 'publishedAt', l."publishedAt", 'reviewNote', l."reviewNote")
FROM "Lesson" l JOIN _lessons n ON n."topicId" = l."topicId"
WHERE l."id" = n."id" OR (l."version" < n."version" AND (l."status" = 'published' OR (l."status" = 'in_review' AND l."createdBy" IS NULL)));
UPDATE "Lesson" l SET "status" = 'superseded', "updatedAt" = now() FROM _lessons n
WHERE l."topicId" = n."topicId" AND l."version" < n."version" AND (l."status" = 'published' OR (l."status" = 'in_review' AND l."createdBy" IS NULL));
UPDATE "Lesson" l SET "status" = 'published', "publishedAt" = now(), "updatedAt" = now(), "reviewNote" = ${lit(marker)} FROM _lessons n WHERE n."id" = l."id";

-- 3. Questions
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT ${lit(marker)}, 'QuestionVersion', v."id", jsonb_build_object('status', v."status", 'publishedAt', v."publishedAt") FROM "QuestionVersion" v JOIN _questions n ON n.version_id = v."id"
UNION ALL
SELECT ${lit(marker)}, 'Question', q."id", jsonb_build_object('status', q."status", 'reviewNote', q."reviewNote") FROM "Question" q JOIN _questions n ON n."id" = q."id";
UPDATE "QuestionVersion" v SET "status" = 'published', "publishedAt" = now() FROM _questions n WHERE n.version_id = v."id";
UPDATE "Question" q SET "status" = 'published', "reviewNote" = ${lit(marker)} FROM _questions n WHERE n."id" = q."id";

-- 4. Waiting machine-read copies of the same official paper step aside, so that a question never goes live twice.
CREATE TEMP TABLE _repeats ON COMMIT DROP AS
SELECT d."id", d."status", d."reviewNote" FROM "PaperQuestionDraft" d
WHERE d."status" = 'pending' AND d."questionId" IS NULL AND EXISTS (
  SELECT 1 FROM "Source" s JOIN "QuestionVersion" v ON v."sourceId" = s."id" JOIN "Question" q ON q."id" = v."questionId"
  WHERE s."setName" = ANY(${setList}) AND s."kind" = 'pyq' AND q."status" = 'published' AND q."pyqExamCode" = d."examCode"
    AND regexp_replace(s."url", '^.*/', '') = regexp_replace(d."sourceUrl", '^.*/', ''));
INSERT INTO "FocusSnapshot" ("step", "tableName", "rowId", "oldValues")
SELECT ${lit(marker)}, 'PaperQuestionDraft', "id", jsonb_build_object('status', "status", 'reviewNote', "reviewNote") FROM _repeats;
UPDATE "PaperQuestionDraft" d SET "status" = 'rejected', "reviewNote" = ${lit(marker)}, "updatedAt" = now() FROM _repeats r WHERE r."id" = d."id";

COMMIT;

-- Result. topics_with_two_live_lessons must be 0.
SELECT (SELECT count(*) FROM "Lesson" WHERE "id" = ANY(${lessons}) AND "status" = 'published') AS lessons_live,
       (SELECT count(*) FROM "Question" q JOIN "QuestionVersion" v ON v."questionId" = q."id" AND v."version" = q."currentVersion"
         JOIN "Source" s ON s."id" = v."sourceId" WHERE s."setName" = ANY(${setList}) AND q."status" = 'published') AS questions_live,
       (SELECT count(*) FROM (SELECT 1 FROM "Lesson" WHERE "status" = 'published' GROUP BY "topicId" HAVING count(*) > 1) x) AS topics_with_two_live_lessons;
`;
}

export function undoSql(name) {
  const marker = lit(`bulk-${name}`);
  return `-- UNDO_90.sql: takes back what 90_publish.sql put live. Nothing is deleted. A row a person changed in Desk afterwards is left alone.
BEGIN;
SET LOCAL statement_timeout = '10min';
-- The oldest snapshot of a row holds its value from before the first run.
CREATE TEMP TABLE _undo ON COMMIT DROP AS
SELECT DISTINCT ON ("tableName", "rowId") "tableName", "rowId", "oldValues" AS o FROM "FocusSnapshot"
WHERE "step" = ${marker} AND "undoneAt" IS NULL ORDER BY "tableName", "rowId", "id";

UPDATE "Question" q SET "status" = u.o ->> 'status', "reviewNote" = u.o ->> 'reviewNote' FROM _undo u
WHERE u."tableName" = 'Question' AND u."rowId" = q."id" AND q."reviewNote" = ${marker};
UPDATE "QuestionVersion" v SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp FROM _undo u
WHERE u."tableName" = 'QuestionVersion' AND u."rowId" = v."id" AND v."status" = 'published' AND v."reviewedBy" IS NULL
  AND EXISTS (SELECT 1 FROM "Question" q WHERE q."id" = v."questionId" AND q."status" <> 'published');
-- An older lesson comes back only when the new one of its topic really stepped back.
UPDATE "Lesson" l SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp, "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now()
FROM _undo u WHERE u."tableName" = 'Lesson' AND u."rowId" = l."id" AND l."status" = 'published' AND l."reviewNote" = ${marker} AND l."reviewedBy" IS NULL;
UPDATE "Lesson" l SET "status" = u.o ->> 'status', "publishedAt" = (u.o ->> 'publishedAt')::timestamp, "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now()
FROM _undo u WHERE u."tableName" = 'Lesson' AND u."rowId" = l."id" AND l."status" = 'superseded'
  AND NOT EXISTS (SELECT 1 FROM "Lesson" p WHERE p."topicId" = l."topicId" AND p."status" = 'published');
UPDATE "PaperQuestionDraft" d SET "status" = u.o ->> 'status', "reviewNote" = u.o ->> 'reviewNote', "updatedAt" = now() FROM _undo u
WHERE u."tableName" = 'PaperQuestionDraft' AND u."rowId" = d."id" AND d."status" = 'rejected' AND d."reviewNote" = ${marker};
UPDATE "Topic" t SET "retiredAt" = (u.o ->> 'retiredAt')::timestamp FROM _undo u WHERE u."tableName" = 'Topic' AND u."rowId" = t."id" AND t."retiredAt" IS NULL;
UPDATE "FocusSnapshot" SET "undoneAt" = now() WHERE "step" = ${marker} AND "undoneAt" IS NULL;
COMMIT;
SELECT "tableName", count(DISTINCT "rowId") AS rows_put_back FROM "FocusSnapshot" WHERE "step" = ${marker} AND "undoneAt" IS NOT NULL GROUP BY 1 ORDER BY 1;
`;
}

const stop = (msg) => {
  console.error(msg);
  process.exit(1);
};
const yamls = (dir, prefix) => readdirSync(join(root, "content", dir)).filter((f) => f.startsWith(prefix) && f.endsWith(".yaml")).sort();
const load = (file) => YAML.parse(readFileSync(join(root, "content", "questions", file), "utf8"));

function blind(files) {
  mkdirSync(BLIND, { recursive: true });
  for (const f of files) {
    const out = join(BLIND, f.replace(/\.yaml$/, ".json"));
    writeFileSync(out, JSON.stringify(questionsOf(load(f), f).map(({ correct: _key, ...rest }) => rest), null, 1));
    console.log(out);
  }
}

function check(files) {
  let bad = 0;
  mkdirSync(CHECKS, { recursive: true });
  for (const f of files) {
    const path = join(BLIND, f.replace(/\.yaml$/, ".answers.json"));
    if (!existsSync(path)) stop(`${f}: no answers from the second pass (${path})`);
    const doc = load(f);
    const questions = questionsOf(doc, f);
    const wrong = compare(questions, JSON.parse(readFileSync(path, "utf8")));
    for (const w of wrong) console.log(`${f}: key ${w.key}, second pass ${w.second ?? "no answer"}: ${w.stem} (${w.id})`);
    // The official key decides a previous-year question; a different second answer is only something to look at.
    const blocking = doc.source?.kind === "pyq" ? wrong.filter((w) => w.second === null) : wrong;
    bad += blocking.length;
    if (!blocking.length) {
      const record = { questions: questions.length, agreed: questions.length - wrong.length, fingerprint: fingerprint(questions), checkedAt: new Date().toISOString().slice(0, 10) };
      writeFileSync(join(CHECKS, f.replace(/\.yaml$/, ".json")), `${JSON.stringify(record, null, 1)}\n`);
      console.log(`${f}: ${record.agreed} of ${record.questions} agree, recorded`);
    }
  }
  if (bad) stop(`${bad} answer(s) to settle: solve them again, fix the wrong side in the yaml, then run blind and check again.`);
}

function build(prefix, files, name, rebuild) {
  if (!/^run_\d{4}_\d{2}_\d{2}(_[a-z0-9_]+)?$/.test(name ?? "")) stop("The folder name must look like run_2027_01_05_group1");
  const out = join(root, "infra", "supabase", "sql", name);
  if (existsSync(out) && !rebuild) stop(`${name} already exists. Use a new name, or add --rebuild if the founder has not run it yet.`);
  for (const f of files) {
    const path = join(CHECKS, f.replace(/\.yaml$/, ".json"));
    if (!existsSync(path)) stop(`${f}: answers were not checked by a second pass. Run blind, then check.`);
    if (JSON.parse(readFileSync(path, "utf8")).fingerprint !== fingerprint(questionsOf(load(f), f))) stop(`${f}: edited after its check. Run blind and check again.`);
  }
  const run = (script, env = {}) => {
    const r = spawnSync(process.execPath, [join(root, script)], { cwd: root, env: { ...process.env, ...env }, encoding: "utf8" });
    if (r.status !== 0) stop(`${r.stdout}${r.stderr}`);
    return r.stdout.trim();
  };
  console.log(run("content/pipeline/validate.mjs"));
  const reportPath = join(root, "content", "pipeline", "last-sql-report.json");
  const before = readFileSync(reportPath);
  console.log(run("tools/gen-content-sql.mjs", { ONLY_QUESTIONS_PREFIX: prefix, ONLY_LESSONS_PREFIX: prefix, OUT_NAME: name }));
  const report = JSON.parse(readFileSync(reportPath, "utf8"));
  writeFileSync(reportPath, before);
  if (report.skipped.length) {
    rmSync(out, { recursive: true, force: true }); // written a moment ago by the generator
    stop(`Not built, these items have problems:\n${report.skipped.join("\n")}`);
  }
  rmSync(join(out, "99_verify.sql"));
  mkdirSync(join(out, "undo"));
  writeFileSync(join(out, "90_publish.sql"), publishSql(name, report.lessonIds, report.sets));
  writeFileSync(join(out, "undo", "UNDO_90.sql"), undoSql(name));
  const exams = Object.entries(report.perExam).filter(([e]) => OFFERED.has(e)).sort().map(([e, n]) => `| ${e} | ${n} |`).join("\n");
  writeFileSync(join(out, "README.md"), `# ${name}

Open **heymey-prod** in Supabase, then **SQL Editor**. For each file in this order: copy everything, paste, press **Run**. Each file either
runs completely or changes nothing, and running one twice is safe.

| File | Result to expect |
| --- | --- |
${report.files.map((f) => `| \`${f}\` | Success. No rows returned |`).join("\n")}
| \`90_publish.sql\` | \`lessons_live\` up to ${report.lessons}, \`questions_live\` up to ${report.questions}, \`topics_with_two_live_lessons 0\` |

Learners see nothing until \`90_publish.sql\`. A number below the maximum means some items were already live, repeated or reported.
To take everything back, run \`undo/UNDO_90.sql\`.

Contents: ${report.lessons} lessons, ${report.questions} questions. The answers were solved again by a second AI pass that did not see the key.
${files.length && files.every((f) => load(f).source?.kind === "pyq") ? `The answers are the exam body's own final key. The app labels them "Auto-checked from the official paper", because no person has read them.` : "No person has read them, so the app marks the questions as not yet verified."}
${exams ? `\n| Exam | Questions (a shared topic counts for each exam) |\n| --- | --- |\n${exams}\n` : ""}`);
  console.log(`infra/supabase/sql/${name}: ${report.files.join(", ")}, 90_publish.sql, undo/UNDO_90.sql, README.md`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const [cmd, prefix, name] = process.argv.slice(2).filter((a) => !a.startsWith("--"));
  if (!["blind", "check", "build"].includes(cmd) || !/^fx-[a-z0-9-]+$/.test(prefix ?? "")) stop("Usage: node tools/content-batch.mjs blind|check|build fx-<batch> [run_YYYY_MM_DD_name] [--rebuild]");
  const files = yamls("questions", prefix);
  if (!files.length && !yamls("lessons", prefix).length) stop(`No content files start with ${prefix}`);
  if (cmd === "blind") blind(files);
  else if (cmd === "check") check(files);
  else build(prefix, files, name, process.argv.includes("--rebuild"));
}
