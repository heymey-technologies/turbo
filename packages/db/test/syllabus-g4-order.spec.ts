import { readdir, readFile } from "node:fs/promises";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";
import { loadSyllabi } from "../prisma/seed/catalog.js";

const DIR = new URL("../../../content/syllabus/", import.meta.url);
type Doc = { subjects: { code: string; topics: { id: string }[] }[] };

/** What the seed does: the first registration of a topic id wins its subject. */
function firstSubjectById(docs: Doc[]): Map<string, string> {
  const out = new Map<string, string>();
  for (const d of docs) for (const s of d.subjects) for (const t of s.topics) if (!out.has(t.id)) out.set(t.id, s.code);
  return out;
}

describe("g4-official.yaml and the staging seed order", () => {
  it("keeps every reused topic under its original subject", async () => {
    // Independent expectation: the subject from the plain alphabetical read of every file except the official maps (g4-*, *-official.yaml).
    const names = (await readdir(DIR)).filter((f) => f.endsWith(".yaml") && !f.startsWith("g4-") && !f.endsWith("-official.yaml")).sort();
    const original = firstSubjectById(await Promise.all(names.map(async (f) => parse(await readFile(new URL(f, DIR), "utf8")) as Doc)));
    const g4 = parse(await readFile(new URL("g4-official.yaml", DIR), "utf8")) as Doc;
    const seeded = firstSubjectById(await loadSyllabi());

    let reused = 0;
    let added = 0;
    for (const s of g4.subjects) for (const t of s.topics) {
      if (original.has(t.id)) {
        reused++;
        expect(seeded.get(t.id), t.id).toBe(original.get(t.id));
      } else {
        added++;
        expect(seeded.get(t.id), t.id).toBe(s.code);
      }
    }
    expect(reused + added).toBe(107);
    expect(added).toBe(6);
  });
});
