import { execFileSync } from "node:child_process";
import { readdir, readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";
import { loadSyllabi } from "../prisma/seed/catalog.js";

const DIR = new URL("../../../content/syllabus/", import.meta.url);
type Doc = {
  exam: { code: string };
  subjects: { code: string; topics: { id: string; code: string; source: string; official_lines: string[] }[] }[];
};

/** What the seed does: the first registration of a topic id wins its subject. */
function firstSubjectById(docs: Doc[]): Map<string, string> {
  const out = new Map<string, string>();
  for (const d of docs) for (const s of d.subjects) for (const t of s.topics) if (!out.has(t.id)) out.set(t.id, s.code);
  return out;
}

async function readMap(): Promise<Doc> {
  return parse(await readFile(new URL("ca-foundation-official.yaml", DIR), "utf8")) as Doc;
}

describe("ca-foundation-official.yaml and the staging seed order", () => {
  it("keeps every reused topic under its original subject and adds nothing it did not need", async () => {
    // Independent expectation: the subject from the plain alphabetical read of every file except the official maps.
    const names = (await readdir(DIR)).filter((f) => f.endsWith(".yaml") && !f.startsWith("g4-") && !f.endsWith("-official.yaml")).sort();
    const original = firstSubjectById(await Promise.all(names.map(async (f) => parse(await readFile(new URL(f, DIR), "utf8")) as Doc)));
    const map = await readMap();
    const seeded = firstSubjectById(await loadSyllabi());

    let reused = 0;
    let added = 0;
    for (const s of map.subjects) for (const t of s.topics) {
      if (original.has(t.id)) {
        reused++;
        expect(seeded.get(t.id), t.id).toBe(original.get(t.id));
      } else {
        added++;
        expect(seeded.get(t.id), t.id).toBe(s.code);
      }
    }
    expect(map.subjects.map((s) => s.code)).toEqual(["r29-ca-fnd-p1", "r29-ca-fnd-p2", "r29-ca-fnd-p3", "r29-ca-fnd-p4"]);
    expect(reused + added).toBe(46);
    expect(added).toBe(0);
  });

  it("matches the official chapter counts (11, 7, 18, 10), quotes its official line and cites a PDF page for every topic", async () => {
    const map = await readMap();
    expect(map.exam.code).toBe("ca-foundation");
    expect(map.subjects.map((s) => s.topics.length)).toEqual([11, 7, 18, 10]);
    const ids = new Set<string>();
    for (const s of map.subjects) for (const t of s.topics) {
      expect(ids.has(t.id), t.id).toBe(false);
      ids.add(t.id);
      expect(t.official_lines.length, t.code).toBeGreaterThan(0);
      expect(t.source, t.code).toMatch(/^https:\/\/resource\.cdn\.icai\.org\/\d+bos-aps5079-fnd-p[1-4]\.pdf#page=\d+$/);
    }
  });

  it("has a production SQL file that is current", () => {
    const script = new URL("../../../scripts/content/build-syllabus-ca-foundation.mjs", import.meta.url);
    expect(() => execFileSync(process.execPath, [fileURLToPath(script), "--check"], { stdio: "pipe" })).not.toThrow();
  });
});
