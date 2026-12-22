/**
 * Mock quality rules (pure). A full test must carry the official pattern of its track: a time limit, the official
 * number of questions and the official sections. These checks run in three places: the builder (a mock that fails is
 * never created), the start of an attempt (no time limit, no start) and the Desk Mock tests screen (the list of what is
 * wrong, in plain English). Difficulty mix lives here too, because it is the same "is this a real test" question.
 */
import type { MockSectionRef } from "./types.js";

export interface PatternFacts {
  durationMinutes: number;
  totalQuestions: number;
  sections: readonly { code: string; name: string; questionCount: number; minutes?: number | null | undefined }[];
  /** No official pattern sourced yet: the paper is a practice pattern. */
  practice?: boolean | undefined;
}

const plural = (n: number, one: string, many: string) => `${n} ${n === 1 ? one : many}`;

/** Problems in the pattern itself. Any entry blocks building full tests for the exam. */
export function patternIssues(p: PatternFacts): string[] {
  const issues: string[] = [];
  if (!(p.durationMinutes >= 1)) issues.push("No time limit is set for this paper. Add the official duration in Tracks.");
  const counted = p.sections.reduce((n, s) => n + s.questionCount, 0);
  if (p.sections.length === 0) issues.push("The paper has no sections. Add them in Tracks.");
  else if (counted !== p.totalQuestions) issues.push(`The sections add up to ${plural(counted, "question", "questions")}, but the paper says ${p.totalQuestions}.`);
  const timed = p.sections.reduce((n, s) => n + (s.minutes ?? 0), 0);
  if (timed > p.durationMinutes && p.durationMinutes >= 1) issues.push(`The section times add up to ${timed} minutes, more than the ${p.durationMinutes} minutes for the whole paper.`);
  return issues;
}

/** Things worth knowing that do not block a test (shown in Desk, never hidden from learners). */
export function patternNotes(p: PatternFacts): string[] {
  return p.practice ? ["This is a practice pattern, not the official exam pattern. Learners see these as practice tests. Add the official pattern in Tracks."] : [];
}

/** Problems with one built full mock against its paper pattern. Empty = it matches. */
export function fullMockIssues(p: PatternFacts, sections: readonly MockSectionRef[]): string[] {
  const issues = patternIssues(p).filter((i) => i.startsWith("No time limit"));
  const byCode = new Map(sections.map((s) => [s.sectionCode, s]));
  for (const s of p.sections) {
    const have = byCode.get(s.code)?.questionIds.length ?? 0;
    if (have !== s.questionCount) issues.push(`${s.name} has ${plural(have, "question", "questions")}; the exam asks ${s.questionCount}.`);
  }
  const known = new Set(p.sections.map((s) => s.code));
  for (const s of sections) if (!known.has(s.sectionCode)) issues.push(`The section "${s.sectionCode}" is not part of this exam's pattern.`);
  const ids = sections.flatMap((s) => s.questionIds);
  if (new Set(ids).size !== ids.length) issues.push("The same question appears twice.");
  if (ids.length !== p.totalQuestions) issues.push(`The test has ${plural(ids.length, "question", "questions")}; the exam asks ${p.totalQuestions}.`);
  return issues;
}

export interface DifficultyMix {
  easy: number;
  medium: number;
  hard: number;
}

export const DEFAULT_DIFFICULTY_MIX: DifficultyMix = { easy: 20, medium: 50, hard: 30 };

/** Desk entries are whole percents that add to 100. Anything else falls back to the default mix. */
export function normaliseMix(m: DifficultyMix): { mix: DifficultyMix; valid: boolean } {
  const ok = [m.easy, m.medium, m.hard].every((n) => Number.isInteger(n) && n >= 0 && n <= 100) && m.easy + m.medium + m.hard === 100;
  return ok ? { mix: m, valid: true } : { mix: DEFAULT_DIFFICULTY_MIX, valid: false };
}

export type Band = "easy" | "medium" | "hard";

/** 1-2 easy, 3 medium, 4-5 hard (the tags staff set when they write or review a question). */
export function bandOf(difficulty: number): Band {
  return difficulty <= 2 ? "easy" : difficulty >= 4 ? "hard" : "medium";
}

/** Questions per band for `count` picks (largest remainder, ties go to harder bands first). Adds up to `count`. */
export function bandTargets(count: number, mix: DifficultyMix): Record<Band, number> {
  const bands: Band[] = ["hard", "medium", "easy"];
  const raw = bands.map((b) => ({ b, exact: (count * mix[b]) / 100 }));
  const out: Record<Band, number> = { easy: 0, medium: 0, hard: 0 };
  for (const r of raw) out[r.b] = Math.floor(r.exact);
  let left = count - bands.reduce((n, b) => n + out[b], 0);
  for (const r of [...raw].sort((a, b) => b.exact - Math.floor(b.exact) - (a.exact - Math.floor(a.exact)))) {
    if (left <= 0) break;
    out[r.b]++;
    left--;
  }
  return out;
}
