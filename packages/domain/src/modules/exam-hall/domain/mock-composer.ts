/**
 * Mock builder (R25): composes mock tests from PUBLISHED questions, following the exam's official marking scheme.
 * PURE: no I/O, no clock, no randomness. The same inputs always give the same mocks (a seeded hash orders candidates).
 *
 * Which questions may fill a section is data: each scheme section carries `topicPrefixes` (stored on PaperSection),
 * e.g. ["reasoning."] or ["tnpsc-gs.", "tamil-nadu."]. A question fits a section when its topic is tagged for the exam
 * and the topic code starts with one of the prefixes. A section without prefixes never fills.
 *
 * Rules:
 * - A FULL mock is built only when every section can be filled; no question appears twice in one mock.
 * - Otherwise (and in addition) SECTIONAL mocks are built for every section that can be filled on its own.
 * - Questions used least by the exam's live auto mocks are preferred, so mocks overlap as little as the pool allows.
 * - Within a section, picks rotate over topics and follow the difficulty mix (Desk setting, default 20% easy (1-2),
 *   50% medium (3), 30% hard (4-5)). Sectional tests use the same mix.
 * - The first `freeFull` live full mocks are free for everyone; later full mocks are Pro (free=false). Sectional tests
 *   are free (they never use the weekly allowance, see rules.ts `usesAllowance`).
 * - A one-section pattern gets no sectional tests. Practice patterns (not official) say so in every title.
 * - Nothing is deleted: a live auto mock that holds a question no longer in the pool is archived.
 */

import { bandOf, bandTargets, DEFAULT_DIFFICULTY_MIX, type DifficultyMix } from "./mock-quality.js";

export interface ComposerSection {
  code: string;
  name: string;
  questionCount: number;
  topicPrefixes: readonly string[];
  /** The section's own time limit in the official pattern, if it has one. */
  minutes?: number | null;
}

export interface PoolQuestion {
  id: string;
  topicId: string;
  topicCode: string;
  difficulty: number;
}

export interface ExistingAutoMock {
  id: string;
  code: string;
  kind: "full" | "sectional";
  free: boolean;
  status: string;
  sections: { sectionCode: string; questionIds: string[] }[];
  /** Paper the mock was built for; a mock of another paper than the current pattern is archived. */
  paperId?: string;
}

export interface ComposerTargets {
  /** Difficulty mix for full mocks (percent). Defaults to 20% easy, 50% medium, 30% hard. */
  mix?: DifficultyMix;
  /** Live full mocks to keep per exam. */
  full: number;
  /** Live sectional tests to keep per section. */
  sectional: number;
  /** How many of the live full mocks are free for everyone. */
  freeFull: number;
}

export interface ComposerInput {
  examCode: string;
  examName: string;
  sections: readonly ComposerSection[];
  pool: readonly PoolQuestion[];
  existing: readonly ExistingAutoMock[];
  targets: ComposerTargets;
  /** A practice pattern (no official one sourced yet): every title says so. */
  practice?: boolean;
}

export interface MockDraft {
  code: string;
  title: string;
  kind: "full" | "sectional";
  free: boolean;
  sections: { sectionCode: string; questionIds: string[] }[];
}

export interface SectionCoverage {
  code: string;
  name: string;
  needed: number;
  available: number;
  /** Fitting published questions by difficulty band (1-2 easy, 3 medium, 4-5 hard). */
  easy: number;
  medium: number;
  hard: number;
  /** Hard questions one test would take at the Desk mix, and how many the pool is short by. */
  hardWanted: number;
  hardShort: number;
}

export interface ComposerPlan {
  create: MockDraft[];
  archive: string[];
  coverage: SectionCoverage[];
  /** Every section can be filled at once (enough distinct questions for a full mock). */
  fullPossible: boolean;
}

/** Codes of mocks this builder owns. Mocks made any other way (Desk, State Mock Sunday) are never touched. */
export const AUTO_MOCK_PREFIX = "auto-";

export function autoMockCode(examCode: string, kind: "full" | "sectional", n: number, sectionCode?: string): string {
  return kind === "full" ? `${AUTO_MOCK_PREFIX}${examCode}-full-${n}` : `${AUTO_MOCK_PREFIX}${examCode}-sec-${sectionCode}-${n}`;
}

/** FNV-1a 32-bit: a stable, platform-independent order for "random-looking" but repeatable picks. */
export function stableHash(text: string): number {
  let h = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    h ^= text.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h >>> 0;
}

export function fitsSection(section: Pick<ComposerSection, "topicPrefixes">, q: Pick<PoolQuestion, "topicCode">): boolean {
  return section.topicPrefixes.some((p) => p.length > 0 && q.topicCode.startsWith(p));
}

/**
 * Pick `count` questions for one section from `candidates`, skipping `taken`. The difficulty mix is a quota per band
 * (hard first, then medium, then easy; a band the pool cannot fill hands its shortfall to the next easier band, and
 * the last shortfall is filled from whatever is left). Inside a band the least-used questions come first, rotating
 * over topics. Returns null when there are not enough questions.
 */
export function pickSection(
  candidates: readonly PoolQuestion[],
  count: number,
  taken: ReadonlySet<string>,
  usage: ReadonlyMap<string, number>,
  seed: string,
  mix: DifficultyMix = DEFAULT_DIFFICULTY_MIX,
): string[] | null {
  const free = candidates.filter((q) => !taken.has(q.id));
  if (count <= 0 || free.length < count) return null;
  const rank = (q: PoolQuestion) => stableHash(`${seed}|${q.id}`);
  const used = (q: PoolQuestion) => usage.get(q.id) ?? 0;
  const take = (from: readonly PoolQuestion[], n: number): PoolQuestion[] => {
    if (n <= 0) return [];
    const byTopic = new Map<string, PoolQuestion[]>();
    for (const q of from) {
      const list = byTopic.get(q.topicId) ?? [];
      list.push(q);
      byTopic.set(q.topicId, list);
    }
    for (const list of byTopic.values()) list.sort((a, b) => used(a) - used(b) || rank(a) - rank(b) || a.id.localeCompare(b.id));
    const lists = [...byTopic.entries()]
      .sort(([a], [b]) => stableHash(`${seed}|t|${a}`) - stableHash(`${seed}|t|${b}`) || a.localeCompare(b))
      .map(([, list]) => list);
    const out: PoolQuestion[] = [];
    // Callers never ask for more than `from` holds, so each round takes at least one question.
    while (out.length < Math.min(n, from.length)) {
      for (const list of lists) {
        const next = list.shift();
        if (next && out.length < n) out.push(next);
      }
    }
    return out;
  };
  const target = bandTargets(count, mix);
  const picked: PoolQuestion[] = [];
  const chosen = new Set<string>();
  let carry = 0;
  for (const band of ["hard", "medium", "easy"] as const) {
    const want = target[band] + carry;
    const got = take(free.filter((q) => bandOf(q.difficulty) === band), want);
    got.forEach((q) => chosen.add(q.id));
    picked.push(...got);
    carry = want - got.length;
  }
  if (carry > 0) picked.push(...take(free.filter((q) => !chosen.has(q.id)), carry));
  // Paper order: easier first inside a section, ties by the seeded order (stable).
  return picked
    .sort((a, b) => a.difficulty - b.difficulty || rank(a) - rank(b) || a.id.localeCompare(b.id))
    .map((q) => q.id);
}

function nextNumber(existing: readonly ExistingAutoMock[], prefix: string): number {
  let max = 0;
  for (const m of existing) {
    if (!m.code.startsWith(prefix)) continue;
    const n = Number(m.code.slice(prefix.length));
    if (Number.isInteger(n) && n > max) max = n;
  }
  return max + 1;
}

/** Plan the mocks to add and archive for one exam. */
export function composeMocks(input: ComposerInput): ComposerPlan {
  const { examCode, examName, sections, pool, targets } = input;
  const mix = targets.mix ?? DEFAULT_DIFFICULTY_MIX;
  const poolIds = new Set(pool.map((q) => q.id));
  const live = input.existing.filter((m) => m.status === "published");

  // 1. Archive live auto mocks that hold a question that is no longer published for this exam.
  const archive = live.filter((m) => m.sections.some((s) => s.questionIds.some((id) => !poolIds.has(id)))).map((m) => m.id);
  const archived = new Set(archive);
  const kept = live.filter((m) => !archived.has(m.id));

  const usage = new Map<string, number>();
  for (const m of kept) for (const s of m.sections) for (const id of s.questionIds) usage.set(id, (usage.get(id) ?? 0) + 1);

  const byCode = new Map(sections.map((s) => [s.code, pool.filter((q) => fitsSection(s, q))]));
  const candidates = (code: string): PoolQuestion[] => byCode.get(code) ?? [];
  const coverage: SectionCoverage[] = sections.map((s) => {
    const pooled = candidates(s.code);
    const count = (band: "easy" | "medium" | "hard") => pooled.filter((q) => bandOf(q.difficulty) === band).length;
    const hardWanted = bandTargets(s.questionCount, mix).hard;
    return { code: s.code, name: s.name, needed: s.questionCount, available: pooled.length, easy: count("easy"), medium: count("medium"), hard: count("hard"), hardWanted, hardShort: Math.max(0, hardWanted - count("hard")) };
  });
  const create: MockDraft[] = [];
  const all = [...input.existing];

  // 2. Full mocks: fill the scarcest section first so shared pools (e.g. general science inside general awareness)
  //    are spent where they are needed most.
  const order = [...sections].sort((a, b) => candidates(a.code).length - a.questionCount - (candidates(b.code).length - b.questionCount) || a.code.localeCompare(b.code));
  const tryFull = (seed: string): MockDraft["sections"] | null => {
    if (!sections.length) return null;
    const taken = new Set<string>();
    const picked = new Map<string, string[]>();
    for (const s of order) {
      const ids = pickSection(candidates(s.code), s.questionCount, taken, usage, `${seed}|${s.code}`, mix);
      if (!ids) return null;
      ids.forEach((id) => taken.add(id));
      picked.set(s.code, ids);
    }
    return sections.map((s) => ({ sectionCode: s.code, questionIds: picked.get(s.code) ?? [] }));
  };
  const fullPossible = tryFull(`${AUTO_MOCK_PREFIX}${examCode}-probe`) !== null;
  let liveFull = kept.filter((m) => m.kind === "full");
  let freeFull = liveFull.filter((m) => m.free).length;
  const fullPrefix = `${AUTO_MOCK_PREFIX}${examCode}-full-`;
  while (fullPossible && liveFull.length < targets.full) {
    const code = `${fullPrefix}${nextNumber(all, fullPrefix)}`;
    const built = tryFull(code);
    /* c8 ignore next */ // the probe proved the pool is large enough; usage only reorders it.
    if (!built) break;
    const draft: MockDraft = { code, title: `${examName}: ${input.practice ? "practice test" : "full mock"} ${code.slice(fullPrefix.length)}`, kind: "full", free: freeFull < targets.freeFull, sections: built };
    create.push(draft);
    const added: ExistingAutoMock = { id: code, code, kind: "full", free: draft.free, status: "published", sections: built };
    all.push(added);
    liveFull = [...liveFull, added];
    if (draft.free) freeFull++;
    for (const s of built) for (const id of s.questionIds) usage.set(id, (usage.get(id) ?? 0) + 1);
  }

  // 3. Sectional tests: per section that can be filled on its own.
  // With one section a sectional test would be the full mock again (and free), so none is built.
  for (const s of sections.length > 1 ? sections : []) {
    const prefix = `${AUTO_MOCK_PREFIX}${examCode}-sec-${s.code}-`;
    let liveSec = kept.filter((m) => m.kind === "sectional" && m.code.startsWith(prefix)).length;
    while (liveSec < targets.sectional) {
      const code = `${prefix}${nextNumber(all, prefix)}`;
      const ids = pickSection(candidates(s.code), s.questionCount, new Set(), usage, code, mix);
      if (!ids) break;
      const built = [{ sectionCode: s.code, questionIds: ids }];
      create.push({ code, title: `${examName}: ${s.name} test ${code.slice(prefix.length)}`, kind: "sectional", free: true, sections: built });
      all.push({ id: code, code, kind: "sectional", free: true, status: "published", sections: built });
      liveSec++;
      for (const id of ids) usage.set(id, (usage.get(id) ?? 0) + 1);
    }
  }

  return { create, archive, coverage, fullPossible };
}
