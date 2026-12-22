import { readdir, readFile } from "node:fs/promises";
import { describe, expect, it } from "vitest";
import { parse } from "yaml";
import { loadSyllabi } from "../prisma/seed/catalog.js";

const DIR = new URL("../../../content/syllabus/", import.meta.url);
type Topic = { id: string; code: string; exams?: string[]; shared_with?: string[]; source: string };
type Doc = { exam: { code: string }; subjects: { code: string; topics: Topic[] }[] };

/** What the seed does: the first registration of a topic id wins its subject. */
function firstSubjectById(docs: Doc[]): Map<string, string> {
  const out = new Map<string, string>();
  for (const d of docs) for (const s of d.subjects) for (const t of s.topics) if (!out.has(t.id)) out.set(t.id, s.code);
  return out;
}

const readDoc = async (f: string) => parse(await readFile(new URL(f, DIR), "utf8")) as Doc;

describe("g2-official.yaml and the staging seed order", () => {
  it("keeps every reused topic under its original subject, including the five that g4-official.yaml added", async () => {
    // Independent expectation: the plain alphabetical read of the ordinary files, then the other official maps (ca-foundation, g4),
    // and never g2-official.yaml itself.
    const files = (await readdir(DIR)).filter((f) => f.endsWith(".yaml") && f !== "g2-official.yaml");
    const ordinary = files.filter((f) => !f.endsWith("-official.yaml") && !f.startsWith("g4-")).sort();
    const official = files.filter((f) => f.endsWith("-official.yaml") || f.startsWith("g4-")).sort();
    const original = firstSubjectById(await Promise.all([...ordinary, ...official].map(readDoc)));
    const g2 = await readDoc("g2-official.yaml");
    const seeded = firstSubjectById(await loadSyllabi());

    let reused = 0;
    let added = 0;
    for (const s of g2.subjects) for (const t of s.topics) {
      if (original.has(t.id)) {
        reused++;
        expect(seeded.get(t.id), t.id).toBe(original.get(t.id));
      } else {
        added++;
        expect(seeded.get(t.id), t.id).toBe(s.code);
      }
    }
    expect(reused + added).toBe(213);
    expect(added).toBe(67);
  });

  it("uses each topic id and code once, and tags every topic to Group 2, Group 2A or both", async () => {
    const g2 = await readDoc("g2-official.yaml");
    const ids = new Set<string>();
    const codes = new Set<string>();
    let onlyG2a = 0;
    for (const s of g2.subjects) for (const t of s.topics) {
      expect(ids.has(t.id), `id used twice: ${t.id}`).toBe(false);
      expect(codes.has(t.code), `code used twice: ${t.code}`).toBe(false);
      ids.add(t.id);
      codes.add(t.code);
      expect(t.exams?.length, t.code).toBeGreaterThan(0);
      for (const e of t.exams ?? []) expect(["tnpsc-group-2", "tnpsc-group-2a"], t.code).toContain(e);
      // shared_with is `exams` without the file owner, so readers that ignore `exams` still see the same shared list.
      expect(t.shared_with ?? [], t.code).toEqual((t.exams ?? []).filter((e) => e !== g2.exam.code));
      expect(t.source, t.code).toMatch(/^https:\/\/tnpsc\.gov\.in\/static_pdf\/syllabus\/.+#page=\d+$/);
      if (!t.exams?.includes("tnpsc-group-2")) onlyG2a++;
    }
    expect(onlyG2a).toBe(38);
  });

  it("seeds a Group 2A-only topic without the Group 2 tag", async () => {
    // The seed merges tags as `exams ?? [file owner, ...shared_with]`; the 22 reasoning topics that prelims does not test are in the Group 2A mains only.
    const g2 = await readDoc("g2-official.yaml");
    const reasoning = g2.subjects.find((s) => s.code === "g2a-mains-reasoning");
    expect(reasoning?.topics).toHaveLength(22);
    for (const t of reasoning?.topics ?? []) expect(t.exams).toEqual(["tnpsc-group-2a"]);
  });
});
