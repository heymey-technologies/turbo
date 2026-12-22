// Self-check for the lesson-per-topic rule of validate.mjs. Run: node --test content/pipeline/validate.test.mjs  (or `pnpm --filter content test`)
import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync, mkdirSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { spawnSync } from "node:child_process";

const TOPIC = "11111111-1111-7111-8111-111111111111";
const body = "A lesson body that is comfortably longer than two hundred characters so the validator accepts it. ".repeat(3);
const lesson = (title) => `review_status: in_review\nsource_citation: "test"\nlessons:\n  - topic_id: ${TOPIC}\n    title: "${title}"\n    reading_minutes: 3\n    body: |\n      ${body}\n`;

function run(files) {
  const dir = mkdtempSync(join(tmpdir(), "hm-validate-"));
  try {
    for (const d of ["syllabus", "lessons", "questions"]) mkdirSync(join(dir, d));
    writeFileSync(join(dir, "syllabus", "s.yaml"), `subjects:\n  - code: s\n    topics:\n      - id: ${TOPIC}\n        code: s.t\n        level: core\n`);
    for (const [name, text] of Object.entries(files)) writeFileSync(join(dir, "lessons", name), text);
    return spawnSync(process.execPath, [new URL("./validate.mjs", import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, "$1")], { env: { ...process.env, CONTENT_ROOT: dir }, encoding: "utf8" });
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

test("a g4-* lesson may supersede a lesson for the same topic in another file", () => {
  const r = run({ "r24-old.yaml": lesson("Old"), "g4-gold.yaml": lesson("New") });
  assert.equal(r.status, 0, r.stderr);
});

test("two lessons for one topic in g4-* files still fail", () => {
  const r = run({ "g4-a.yaml": lesson("A"), "g4-b.yaml": lesson("B") });
  assert.equal(r.status, 1);
  assert.match(r.stderr, /two lessons for one topic/);
});

test("two lessons for one topic in non-g4 files still fail", () => {
  const r = run({ "r24-a.yaml": lesson("A"), "r25-b.yaml": lesson("B") });
  assert.equal(r.status, 1);
  assert.match(r.stderr, /two lessons for one topic/);
});
