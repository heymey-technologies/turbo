import { describe, expect, it } from "vitest";
import { loadSyllabi } from "../prisma/seed/catalog.js";

/** Merge every syllabus file the way the seed does: topic code -> exam tags. */
async function tagsByTopic(): Promise<Map<string, { owner: string; tags: Set<string> }>> {
  const out = new Map<string, { owner: string; tags: Set<string> }>();
  for (const s of await loadSyllabi()) {
    for (const subj of s.subjects) {
      for (const t of subj.topics) {
        const row = out.get(t.code) ?? { owner: s.exam.code, tags: new Set<string>() };
        for (const c of [s.exam.code, ...(t.shared_with ?? [])]) row.tags.add(c);
        out.set(t.code, row);
      }
    }
  }
  return out;
}

const mapFor = (all: Map<string, { tags: Set<string> }>, exam: string) =>
  [...all].filter(([, v]) => v.tags.has(exam)).map(([code]) => code);

// r21 personalisation: each exam's Study Map holds only topics tagged to that exam.
describe("syllabus exam tags", () => {
  // Tamil Nadu teaching exams (TN TET, TN TRB) share only the Tamil eligibility paper with TNPSC.
  it("never tags the TNPSC-written seed map to an exam outside Tamil Nadu", async () => {
    const all = await tagsByTopic();
    for (const [code, v] of all) {
      if (!v.owner.startsWith("tnpsc-")) continue;
      const outside = [...v.tags].filter((e) => !e.startsWith("tnpsc-") && !e.startsWith("tn-"));
      expect(outside, code).toEqual([]);
      if ([...v.tags].some((e) => e.startsWith("tn-"))) expect(code.startsWith("tamil-language."), code).toBe(true);
    }
  });

  it("gives SSC CGL and SSC CHSL learners no TNPSC-written topic", async () => {
    const all = await tagsByTopic();
    for (const exam of ["ssc-cgl", "ssc-chsl", "ssc-mts"]) {
      const codes = mapFor(all, exam);
      expect(codes.length).toBeGreaterThan(25);
      for (const c of codes) expect(all.get(c)?.owner.startsWith("tnpsc-"), `${exam}: ${c}`).toBe(false);
    }
  });

  it("extends TNPSC Group 4 past the 25-topic seed with the shared aptitude topics", async () => {
    const codes = mapFor(await tagsByTopic(), "tnpsc-group-4");
    expect(codes.length).toBeGreaterThan(25);
    expect(codes).toEqual(expect.arrayContaining(["aptitude.time-work", "quant.hcf-and-lcm", "quant.mensuration", "reasoning.puzzles"]));
  });
});
