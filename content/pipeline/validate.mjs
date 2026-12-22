#!/usr/bin/env node
// Validates content/lessons/*.yaml and content/questions/*.yaml against the syllabus map.
//   pnpm content:validate        (exit code 1 on any problem)
// Checks: topic ids exist in content/syllabus/*.yaml, stable UUIDs, no duplicate ids, 4 distinct options,
// exactly one correct option that exists, non-empty explanation, a cited source, and the review_status label.
// One lesson per topic, except that a lesson in a g4-*.yaml file may supersede older lessons for the same topic.
// Self-check for that rule: node content/pipeline/validate.test.mjs
// Still to build (not checked here): Tamil script only in Tamil Language paper content.
import { createHash } from "node:crypto";
import { readdirSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { parse } from "yaml";

// CONTENT_ROOT lets the self-check (validate.test.mjs) run against a small fixture instead of the real content.
const root = process.env.CONTENT_ROOT ? pathToFileURL(`${resolve(process.env.CONTENT_ROOT)}/`) : new URL("../", import.meta.url);
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;
const LEVELS = new Set(["basics", "core", "advanced", "practice"]);
// Same derivation as tools/gen-content-sql.mjs: a question without an `id` gets a stable UUID from its set and stem.
const uuidFrom = (text) => {
  const h = createHash("sha256").update(text).digest("hex");
  const variant = ((parseInt(h[16], 16) & 0x3) | 0x8).toString(16);
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-5${h.slice(13, 16)}-${variant}${h.slice(17, 20)}-${h.slice(20, 32)}`;
};
const norm = (s) => String(s).toLowerCase().replace(/[^a-z0-9஀-௿]+/g, " ").trim();
const errors = [];
const fail = (where, msg) => errors.push(`${where}: ${msg}`);
const load = (dir) =>
  readdirSync(new URL(`${dir}/`, root))
    .filter((f) => f.endsWith(".yaml"))
    .sort()
    .map((f) => ({ file: `${dir}/${f}`, doc: parse(readFileSync(new URL(`${dir}/${f}`, root), "utf8")) }));

// Topic ids from every syllabus file.
const topics = new Set();
for (const { file, doc } of load("syllabus")) {
  for (const s of doc.subjects ?? []) for (const t of s.topics ?? []) {
    if (!UUID.test(t.id)) fail(file, `topic ${t.code} has a non-UUID id`);
    if (t.level !== undefined && !LEVELS.has(t.level)) fail(file, `topic ${t.code} level must be one of ${[...LEVELS].join(", ")}`);
    topics.add(t.id);
  }
}

const REVIEW = new Set(["sample", "in_review", "verified"]);
const ids = new Set();
const stems = new Map();
let lessons = 0;
let questions = 0;

for (const { file, doc } of load("lessons")) {
  if (!REVIEW.has(doc.review_status)) fail(file, `review_status must be one of ${[...REVIEW].join(", ")}`);
  if (!doc.source_citation) fail(file, "source_citation is required");
  for (const l of doc.lessons ?? []) {
    lessons++;
    const w = `${file} lesson "${l.title}"`;
    if (!topics.has(l.topic_id)) fail(w, "topic_id is not in the syllabus");
    // A lesson in a g4-*.yaml file supersedes lessons for the same topic in other files (tools/gen-content-sql.mjs then writes it
    // as the next version and skips the older entry). Two lessons for one topic inside g4-* files, or inside non-g4 files, still fail.
    const key = `lesson:${/^lessons\/(g4|fx)-/.test(file) ? "g4" : "other"}:${l.topic_id}`;
    if (ids.has(key)) fail(w, "two lessons for one topic");
    ids.add(key);
    if (!l.title || !l.body || String(l.body).length < 200) fail(w, "title and a body of at least 200 characters are required");
    if (!Number.isInteger(l.reading_minutes) || l.reading_minutes < 1) fail(w, "reading_minutes must be a positive integer");
  }
}

for (const { file, doc } of load("questions")) {
  if (!REVIEW.has(doc.review_status)) fail(file, `review_status must be one of ${[...REVIEW].join(", ")}`);
  if (!doc.source?.citation || !doc.source?.kind) fail(file, "source.kind and source.citation are required");
  for (const q of doc.questions ?? []) {
    questions++;
    const set = doc.set ?? file.replace(/^questions\//, "").replace(/\.yaml$/, "");
    const key = norm(q.stem ?? "");
    const qid = q.id ?? uuidFrom(`heymey-question:${set}:${key}`);
    const w = `${file} question ${q.id ?? `(derived ${qid})`}`;
    if (q.id !== undefined && !UUID.test(q.id)) fail(w, "id is not a UUID");
    if (ids.has(qid)) fail(w, "duplicate id");
    ids.add(qid);
    // The Expo Challenge has its own tables (Desk > Expo bank), so it may repeat a bank stem; the seed skips it too.
    if (!file.endsWith("/expo-challenge.yaml")) {
      if (stems.has(key)) fail(w, `duplicate stem of ${stems.get(key)}`);
      else stems.set(key, `${file} (${qid})`);
    }
    if (!topics.has(q.topic_id)) fail(w, "topic_id is not in the syllabus");
    if (!q.stem || String(q.stem).length < 10) fail(w, "stem too short");
    if (!Number.isInteger(q.difficulty) || q.difficulty < 1 || q.difficulty > 5) fail(w, "difficulty must be 1..5");
    const opts = q.options ?? [];
    if (opts.length !== 4) fail(w, "exactly 4 options are required");
    if (new Set(opts.map((o) => o.id)).size !== opts.length) fail(w, "duplicate option ids");
    if (new Set(opts.map((o) => String(o.text))).size !== opts.length) fail(w, "duplicate option text");
    if (opts.some((o) => !String(o.text).trim())) fail(w, "empty option text");
    if (!opts.some((o) => o.id === q.correct)) fail(w, "correct does not match an option id");
    if (!q.explanation || String(q.explanation).length < 15) fail(w, "an explanation is required");
  }
}

if (errors.length) {
  console.error(errors.map((e) => `  - ${e}`).join("\n"));
  console.error(`content: ${errors.length} problem(s)`);
  process.exit(1);
}
console.log(`content: ok (${topics.size} syllabus topics, ${lessons} lessons, ${questions} questions)`);
