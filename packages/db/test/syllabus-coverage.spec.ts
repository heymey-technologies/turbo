import { describe, expect, it } from "vitest";
import { loadSyllabi } from "../prisma/seed/catalog.js";
import { RETIRED, TRACKS } from "../prisma/seed/tracks.js";

describe("full syllabus coverage (r21 bolt B)", () => {
  it("gives every catalogue track at least one topic, tagged only to real exams", async () => {
    const perExam = new Map<string, number>();
    for (const s of await loadSyllabi()) {
      for (const subj of s.subjects) {
        for (const t of subj.topics) {
          for (const e of new Set([s.exam.code, ...(t.shared_with ?? [])])) perExam.set(e, (perExam.get(e) ?? 0) + 1);
        }
      }
    }
    const missing = TRACKS.map((t) => t.code).filter((c) => !perExam.get(c));
    expect(missing).toEqual([]);
    // Priority depth for the PSG stall: TNPSC, TN TET and TRB, UPSC, CA and CS.
    for (const code of ["tnpsc-group-4", "tnpsc-group-2", "tnpsc-group-1", "tn-tet", "upsc-cse", "ssc-cgl", "ca-foundation", "cs-executive"]) {
      expect(perExam.get(code), code).toBeGreaterThan(15);
    }
  });

  it("uses only the four levels, and one code per id and one id per code (a later map may reuse an id with its own code)", async () => {
    const codeOfId = new Map<string, string>();
    const idOfCode = new Map<string, string>();
    for (const s of await loadSyllabi()) {
      for (const subj of s.subjects) {
        for (const t of subj.topics) {
          expect(["basics", "core", "advanced", "practice", undefined], t.code).toContain(t.level);
          expect(codeOfId.get(t.id) ?? t.code, t.id).toBe(t.code);
          expect(idOfCode.get(t.code) ?? t.id, t.code).toBe(t.id);
          codeOfId.set(t.id, t.code);
          idOfCode.set(t.code, t.id);
        }
      }
    }
    expect(idOfCode.size).toBe(codeOfId.size);
  });
});

// Founder decision 2026-12-02: the learner catalogue is exactly this list (plus the five FIRST tracks in
// tools/gen-tracks-sql.mts: tnpsc-group-4, tnpsc-group-2, tnpsc-group-2a, ssc-chsl, ssc-mts).
describe("exam catalogue (R24)", () => {
  const EXPECTED = [
    "upsc-cse", "ssc-cgl", "ssc-gd", "ibps-po", "ibps-clerk", "sbi-po", "sbi-clerk", "rbi-grade-b", "rbi-assistant",
    "rrb-ntpc", "rrb-group-d", "rrb-alp",
    "tnpsc-group-1", "tnpsc-group-3", "tnpsc-group-5a", "tnpsc-group-7", "tnpsc-group-8", "tnpsc-ctse",
    "kpsc-kas", "kerala-psc-kas", "appsc-group-1", "tgpsc-group-1", "mpsc-rajyaseva", "uppsc-pcs", "bpsc-cce", "rpsc-ras",
    "wbpsc-wbcs", "mppsc-sse",
    "cds", "afcat", "nda", "ctet", "tn-tet", "tn-trb-pg", "tn-trb-bt", "tn-trb-poly", "judicial-services",
    "ca-foundation", "ca-inter", "ca-final", "cs-foundation", "cs-executive", "cs-professional",
    "cma-foundation", "cma-inter", "cma-final", "ugc-net", "csir-net", "tnpsc-group-1a", "tnpsc-group-1b", "tnpsc-group-1c",
  ];

  it("lists exactly the founder's exams, each once, in government or professional", () => {
    expect(TRACKS.map((t) => t.code).sort()).toEqual([...EXPECTED].sort());
    for (const t of TRACKS) expect(["government", "professional"], t.code).toContain(t.category);
  });

  it("retires the old tracks instead of deleting them, and never retires a live one", () => {
    const live = new Set(TRACKS.map((t) => t.code));
    for (const code of ["jee", "neet-ug", "school-primary", "ca", "cs", "cma", "ielts", "gate"]) expect(RETIRED).toContain(code);
    for (const code of RETIRED) expect(live.has(code), code).toBe(false);
    expect(new Set(RETIRED).size).toBe(RETIRED.length);
  });
});
