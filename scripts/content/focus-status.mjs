#!/usr/bin/env node
// Focus-exam content status. Run: node scripts/content/focus-status.mjs [exam-code]
// For each content/syllabus/*-official.yaml, counts the lessons and questions written for every topic in
// content/lessons/{g4,fx}-*.yaml and content/questions/{g4,fx}-*.yaml, and lists the topics still to write.
// Read-only. Use it at the start of every session instead of trusting any written status.
import { readdirSync, readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..", "..");
const YAML = createRequire(join(root, "content", "package.json"))("yaml");
const only = process.argv[2];
const TARGET = 30; // questions per topic; the standard allows 25-40
const MIN = 25;

const load = (dir, key) => {
  const counts = new Map();
  for (const f of readdirSync(join(root, "content", dir)).filter((n) => /^(g4|fx)-.*\.yaml$/.test(n))) {
    let doc;
    try { doc = YAML.parse(readFileSync(join(root, "content", dir, f), "utf8")); } catch (e) { console.log(`! ${dir}/${f} does not parse: ${e.message}`); continue; }
    for (const x of doc?.[key] ?? []) if (x.topic_id) counts.set(x.topic_id, (counts.get(x.topic_id) ?? 0) + 1);
  }
  return counts;
};
const lessons = load("lessons", "lessons");
const questions = load("questions", "questions");

for (const f of readdirSync(join(root, "content", "syllabus")).filter((n) => n.endsWith("-official.yaml")).sort()) {
  const doc = YAML.parse(readFileSync(join(root, "content", "syllabus", f), "utf8"));
  const code = doc.exam?.code ?? f;
  if (only && only !== code) continue;
  const topics = (doc.subjects ?? []).flatMap((s) => (s.topics ?? []).map((t) => ({ ...t, subject: s.code })));
  const done = topics.filter((t) => lessons.has(t.id) && (questions.get(t.id) ?? 0) >= MIN);
  const noLesson = topics.filter((t) => !lessons.has(t.id));
  const thin = topics.filter((t) => (questions.get(t.id) ?? 0) < MIN);
  console.log(`\n${code}: ${topics.length} topics | complete ${done.length} | no lesson ${noLesson.length} | under ${MIN} questions ${thin.length}`);
  for (const t of topics.filter((t) => !done.includes(t)))
    console.log(`  - ${t.subject} ${t.code ?? t.id}: lesson ${lessons.has(t.id) ? "yes" : "NO"}, questions ${questions.get(t.id) ?? 0}/${TARGET}`);
}
console.log("\n(complete = a lesson plus at least 25 questions in a g4-*/fx-* file. Not the same as reviewed or verified.)");
