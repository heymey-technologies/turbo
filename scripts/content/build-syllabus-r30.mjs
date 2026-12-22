#!/usr/bin/env node
// Builds content/syllabus/r30-*.yaml and infra/supabase/sql/049_r30_official_syllabus.sql from the data modules in
// scripts/content/syllabus-r30/. Deterministic and idempotent: topic ids are hashes of topic codes.
//   node scripts/content/build-syllabus-r30.mjs          (writes files)
//   node scripts/content/build-syllabus-r30.mjs --check  (fails if the files on disk are out of date)
// Every subject (one paper, or one shared topic block) is its own verifiable unit: it carries source_url, source_title and
// retrieved_at. Nothing here is copied coaching text; topic names are short headings taken from, or written against, the
// exam body's own syllabus.
import { readFileSync, writeFileSync, readdirSync, existsSync } from "node:fs";
import { R30_UNITS, EXTRA_TAGS } from "./syllabus-r30/data-r30.mjs";
import { topicId, topicName, topicCode } from "./syllabus-r29/lib.mjs";

const root = new URL("../../", import.meta.url);
const ALL = R30_UNITS;
const LEVELS = new Set(["basics", "core", "advanced", "practice"]);

const OFFICIAL = {
  "tnpsc-group-1a": "https://tnpsc.gov.in/English/syllabus.html",
  "tnpsc-group-5a": "https://tnpsc.gov.in/English/syllabus.html",
  "cuet-ug": "https://cuet.nta.nic.in/cuetug-2026-syllabus/",
  "ugc-net": "https://www.ugcnetonline.in/syllabus-new.php",
};

const q = (s) => JSON.stringify(String(s)); // JSON strings are valid YAML double-quoted scalars
const sqlq = (s) => `'${String(s).replace(/'/g, "''")}'`;

// ---- shape every unit and check it
const subjectCodes = new Set();
const topicCodes = new Set();
const topicIds = new Set();
const subjects = ALL.map((u) => {
  if (!LEVELS.has(u.level)) throw new Error(`${u.code}: bad level ${u.level}`);
  if (subjectCodes.has(u.code)) throw new Error(`duplicate subject code ${u.code}`);
  subjectCodes.add(u.code);
  if (!u.sources?.length) throw new Error(`${u.code}: a source is required`);
  for (const s of u.sources) if (!s.url || !s.title || !s.at) throw new Error(`${u.code}: source needs url, title, at`);
  const topics = u.topics.map((e, i) => {
    const code = topicCode(u.code, e);
    const id = topicId(code);
    if (topicCodes.has(code)) throw new Error(`duplicate topic code ${code}`);
    if (topicIds.has(id)) throw new Error(`duplicate topic id for ${code}`);
    topicCodes.add(code);
    topicIds.add(id);
    return { id, code, name: topicName(e), order: i + 1 };
  });
  if (!topics.length) throw new Error(`${u.code}: no topics`);
  const exams = [u.exam, ...(u.shared_with ?? [])];
  return { ...u, topics, exams };
});

// Codes must not collide with any other hand-written or generated syllabus file.
const syllabusDir = new URL("content/syllabus/", root);
for (const f of readdirSync(syllabusDir)) {
  if (!f.endsWith(".yaml") || f.startsWith("r29-") || f.startsWith("r30-")) continue;
  const text = readFileSync(new URL(f, syllabusDir), "utf8");
  for (const m of text.matchAll(/^\s+(?:- )?code: ([a-z0-9.-]+)/gm)) if (topicCodes.has(m[1]) || subjectCodes.has(m[1])) throw new Error(`code ${m[1]} also in ${f}`);
}

// ---- YAML, one file per exam family
const files = new Map();
for (const s of subjects) {
  if (!files.has(s.file)) files.set(s.file, []);
  files.get(s.file).push(s);
}
const out = new Map();
for (const [file, list] of files) {
  const owner = list[0].exam;
  const L = [
    `# ${file}: official syllabus, one subject per paper (or per shared topic block). Built by scripts/content/build-syllabus-r30.mjs; edit the data modules, not this file.`,
    "# Every subject is its own verifiable unit with source_url, source_title and retrieved_at. Draft until a reviewer checks it against the official document.",
    "# Subject names: '<Level> · Group <N> · Paper <N> <Title>' (see content/syllabus/README-r29.md). Topic ids are stable hashes of the topic code.",
    "exam:",
    `  code: ${owner}`,
    `  official_syllabus_url: ${OFFICIAL[owner] ?? list[0].sources[0].url}`,
    "review_status: in_review",
    "",
    "subjects:",
  ];
  for (const s of list) {
    L.push(`  - code: ${s.code}`, `    name: ${q(s.name)}`, `    exam: ${s.exam}`);
    if (s.shared_with?.length) L.push(`    shared_with: [${s.shared_with.join(", ")}]`);
    L.push(
      `    level: ${s.level}`,
      `    source_url: ${q(s.sources[0].url)}`,
      `    source_title: ${q(s.sources[0].title)}`,
      `    retrieved_at: ${q(s.sources[0].at)}`,
      "    sources:",
      ...s.sources.flatMap((x) => [`      - url: ${q(x.url)}`, `        title: ${q(x.title)}`, `        retrieved_at: ${q(x.at)}`]),
    );
    if (s.notes) L.push(`    notes: ${q(s.notes)}`);
    L.push("    topics:");
    for (const t of s.topics) {
      L.push(`      - id: ${t.id}`, `        code: ${t.code}`, `        name: ${q(t.name)}`, `        level: ${s.level}`);
      if (s.shared_with?.length) L.push(`        shared_with: [${s.shared_with.join(", ")}]`);
      L.push(`        source: ${q(s.sources[0].url)}`);
    }
    L.push("");
  }
  out.set(`content/syllabus/${file}.yaml`, `${L.join("\n")}\n`);
}

// ---- SQL 049
const sql = [
  "-- 049_r30_official_syllabus: official syllabus for TNPSC Groups 1A, 1B, 1C and 5A (English), CUET UG 2026 and UGC NET (Paper 1, Commerce, Computer Science, Education, Economics).",
  "-- Generated by scripts/content/build-syllabus-r30.mjs from the data in scripts/content/syllabus-r30/. Do not edit by hand.",
  "-- Additive and idempotent (same style as 040): new subjects and topics are inserted, existing rows and any Desk edit are kept, exam tags are added and never removed.",
  "-- Needs 003 (tables) and 015 (exams). Topics stay in review until staff verify each paper against its source_url in Desk.",
  "-- HELD: unlike 040, these topics are inserted with retiredAt set, so they are NOT on any Study Map yet. Desk (Ops, Content coverage, Publish held",
  "-- topics) or the optional 050_publish_syllabus_topics_optional.sql brings them back, per exam, after a reviewer checked each paper against its source_url.",
  "-- An exam code that is not in \"Exam\" yet gets no tag (tnpsc-group-1a, 1b, 1c come from 015); run 015 first, then this file.",
  "",
  "BEGIN;",
  "",
];
let total = 0;
for (const s of subjects) {
  sql.push(
    `-- ${s.name}`,
    `INSERT INTO "Subject" ("id","code","name","order") VALUES (gen_random_uuid(), ${sqlq(s.code)}, ${sqlq(s.name)}, 50)`,
    `ON CONFLICT ("code") DO NOTHING;`,
  );
  for (const t of s.topics) {
    total++;
    sql.push(
      `INSERT INTO "Topic" ("id","subjectId","code","name","order","level","retiredAt") VALUES (${sqlq(t.id)}, (SELECT "id" FROM "Subject" WHERE "code" = ${sqlq(s.code)}), ${sqlq(t.code)}, ${sqlq(t.name)}, ${t.order}, ${sqlq(s.level)}, now())`,
      `ON CONFLICT ("id") DO NOTHING;`,
      `INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT ${sqlq(t.id)}, e, 0 FROM unnest(ARRAY[${s.exams.map(sqlq).join(",")}]) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;`,
    );
  }
  sql.push("");
}
sql.push(
  "-- Extra exam tags for topics already seeded by 040 (the official text was compared with the Group 1 file; only title lines differ).",
);
for (const x of EXTRA_TAGS) {
  sql.push(
    `INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT t."id", e, 0 FROM "Topic" t CROSS JOIN unnest(ARRAY[${x.exams.map(sqlq).join(",")}]) AS e WHERE t."subjectId" = (SELECT "id" FROM "Subject" WHERE "code" = ${sqlq(x.subject)}) AND EXISTS (SELECT 1 FROM "Exam" y WHERE y."code" = e) ON CONFLICT DO NOTHING;`,
  );
}
const examList = [...new Set(subjects.flatMap((s) => s.exams))].sort();
sql.push(
  "",
  "COMMIT;",
  "",
  `-- Verify: missing must be 0 (${subjects.length} subjects, ${total} topics).`,
  `SELECT ${total} AS expected, ${total} - count(*) AS missing FROM "Topic" WHERE "code" IN (${[...topicCodes].map(sqlq).join(", ")});`,
  `-- Verify: exam tags per exam (an exam code missing from "Exam" gets no tag).`,
  `SELECT "examCode", count(*) AS topics FROM "TopicExamTag" WHERE "topicId" IN (SELECT "id" FROM "Topic" WHERE "code" LIKE 'r30-%') GROUP BY 1 ORDER BY 1;`,
  `-- Verify: exams in this file that are not in the catalogue yet (create them in Desk, then run this file again).`,
  `SELECT e AS missing_exam FROM unnest(ARRAY[${examList.map(sqlq).join(",")}]) AS e WHERE NOT EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e);`,
);
out.set("infra/supabase/sql/049_r30_official_syllabus.sql", `${sql.join("\n")}\n`);

const check = process.argv.includes("--check");
let stale = 0;
for (const [path, body] of out) {
  const url = new URL(path, root);
  if (check) {
    if (!existsSync(url) || readFileSync(url, "utf8") !== body) {
      console.error(`stale: ${path}`);
      stale++;
    }
  } else writeFileSync(url, body);
}
if (check && stale) process.exit(1);
console.log(`${check ? "checked" : "wrote"} ${out.size} files: ${subjects.length} subjects, ${total} topics, ${examList.length} exams (${examList.join(", ")})`);
