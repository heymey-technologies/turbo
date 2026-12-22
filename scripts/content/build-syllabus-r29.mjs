#!/usr/bin/env node
// Builds content/syllabus/r29-*.yaml and infra/supabase/sql/040_r29_official_syllabus.sql from the data modules in
// scripts/content/syllabus-r29/. Deterministic and idempotent: topic ids are hashes of topic codes.
//   node scripts/content/build-syllabus-r29.mjs          (writes files)
//   node scripts/content/build-syllabus-r29.mjs --check  (fails if the files on disk are out of date)
// Every subject (one paper, or one shared topic block) is its own verifiable unit: it carries source_url, source_title and
// retrieved_at. Nothing here is copied coaching text; topic names are short headings taken from, or written against, the
// exam body's own syllabus.
import { readFileSync, writeFileSync, readdirSync, existsSync } from "node:fs";
import { CA_UNITS } from "./syllabus-r29/data-ca.mjs";
import { CS_UNITS } from "./syllabus-r29/data-cs.mjs";
import { GOVT_UNITS } from "./syllabus-r29/data-govt.mjs";
import { topicId, topicName, topicCode } from "./syllabus-r29/lib.mjs";

const root = new URL("../../", import.meta.url);
const ALL = [...CA_UNITS, ...CS_UNITS, ...GOVT_UNITS];
const LEVELS = new Set(["basics", "core", "advanced", "practice"]);

const OFFICIAL = {
  "ca-foundation": "https://www.icai.org/post/syllabus-nset-fnd",
  "ca-inter": "https://www.icai.org/post/syllabus-nset-intermediate",
  "ca-final": "https://www.icai.org/post/syllabus-nset-final",
  "cs-foundation": "https://www.icsi.edu/cseet-academics",
  "cs-executive": "https://www.icsi.edu/new-syllabus-2022",
  "cs-professional": "https://www.icsi.edu/new-syllabus-2022",
  "tnpsc-group-1": "https://tnpsc.gov.in/English/syllabus.html",
  "ssc-cgl": "https://ssc.gov.in/for-candidates/scheme-of-examination",
  "ibps-po": "https://www.ibps.in/",
  ctet: "https://ctet.nic.in/information-bulletin/",
  "tn-tet": "https://trb.tn.gov.in/syllabus1.php?language=LG-1&status=Active",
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
  if (!f.endsWith(".yaml") || f.startsWith("r29-")) continue;
  const text = readFileSync(new URL(f, syllabusDir), "utf8");
  for (const m of text.matchAll(/^\s+(?:- )?code: ([a-z0-9.-]+)/gm)) {
    if (!topicCodes.has(m[1]) && !subjectCodes.has(m[1])) continue;
    // A later file may reuse an r29 topic (same code AND same id) so learners keep their lamps. A different id is a real clash.
    const reuse = topicCodes.has(m[1]) && new RegExp(`id: ([0-9a-f-]{36})\\s*\\n\\s+code: ${m[1].replace(/\./g, "\\.")}\\s*$`, "m").exec(text)?.[1] === topicId(m[1]);
    if (!reuse) throw new Error(`code ${m[1]} also in ${f}`);
  }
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
    `# ${file}: official syllabus, one subject per paper (or per shared topic block). Built by scripts/content/build-syllabus-r29.mjs; edit the data modules, not this file.`,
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

// ---- SQL 035
const sql = [
  "-- 040_r29_official_syllabus: full official syllabus per level, group and paper for CA, CS, TNPSC, SSC, IBPS, CTET and TN TET.",
  "-- Generated by scripts/content/build-syllabus-r29.mjs from content/syllabus/r29-*.yaml sources. Do not edit by hand.",
  "-- Additive and idempotent: new subjects and topics are inserted, existing rows (and any Desk rename, reorder or retirement) are kept,",
  "-- exam tags are added and never removed. Needs 003 (tables) and 015 (exams). Topics stay in review until staff verify them in Desk.",
  "-- Nothing here retires the older outline topics from 016; see the commented block at the end for the founder's decision.",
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
      `INSERT INTO "Topic" ("id","subjectId","code","name","order","level") VALUES (${sqlq(t.id)}, (SELECT "id" FROM "Subject" WHERE "code" = ${sqlq(s.code)}), ${sqlq(t.code)}, ${sqlq(t.name)}, ${t.order}, ${sqlq(s.level)})`,
      `ON CONFLICT ("id") DO NOTHING;`,
      `INSERT INTO "TopicExamTag" ("topicId","examCode","priority") SELECT ${sqlq(t.id)}, e, 0 FROM unnest(ARRAY[${s.exams.map(sqlq).join(",")}]) AS e WHERE EXISTS (SELECT 1 FROM "Exam" x WHERE x."code" = e) ON CONFLICT DO NOTHING;`,
    );
  }
  sql.push("");
}
const examList = [...new Set(subjects.flatMap((s) => s.exams))].sort();
sql.push(
  "COMMIT;",
  "",
  `-- Verify: missing must be 0 (${subjects.length} subjects, ${total} topics).`,
  `SELECT ${total} AS expected, ${total} - count(*) AS missing FROM "Topic" WHERE "code" IN (${[...topicCodes].map(sqlq).join(", ")});`,
  `-- Verify: exam tags per exam (an exam code missing from "Exam" gets no tag; run 015 first).`,
  `SELECT "examCode", count(*) AS topics FROM "TopicExamTag" WHERE "topicId" IN (SELECT "id" FROM "Topic" WHERE "code" LIKE 'r29-%') GROUP BY 1 ORDER BY 1;`,
  "",
  "-- FOUNDER DECISION (not run): once these official topics are reviewed, retire the older, unsourced outline topics (016) for the same exams,",
  "-- so a learner sees one syllabus per exam. Retiring keeps the rows and any progress; Desk can undo it. Uncomment to apply.",
  "-- UPDATE \"Topic\" SET \"retiredAt\" = now()",
  "--  WHERE \"retiredAt\" IS NULL AND \"code\" NOT LIKE 'r29-%'",
  `--    AND "id" IN (SELECT "topicId" FROM "TopicExamTag" WHERE "examCode" IN (${["ca-foundation", "ca-inter", "ca-final", "cs-foundation", "cs-executive", "cs-professional"].map(sqlq).join(", ")}))`,
  "--    AND \"id\" NOT IN (SELECT \"topicId\" FROM \"TopicExamTag\" WHERE \"examCode\" NOT IN ('ca-foundation','ca-inter','ca-final','cs-foundation','cs-executive','cs-professional'));",
);
out.set("infra/supabase/sql/040_r29_official_syllabus.sql", `${sql.join("\n")}\n`);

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
