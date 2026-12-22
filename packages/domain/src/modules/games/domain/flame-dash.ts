import { createHash } from "node:crypto";

/**
 * Flame Dash: pure rules. A 60-second daily course, skill only. The course for an exam and an IST day is always the
 * same (seed = day + exam code). The server keeps the right lane; the client gets gates without it. Nothing here knows
 * about plans, billing or entitlements (FW-008).
 */
export const DASH_RULES = Object.freeze({
  durationMs: 60_000,
  openingMs: 3_000,
  tailMs: 2_000,
  gatesMin: 12,
  gatesMax: 15,
  lanesMin: 2,
  lanesMax: 3,
  maxStemChars: 90,
  maxLaneChars: 32,
  correctPoints: 100,
  comboBonusPerStep: 10,
  comboStepsMax: 5,
  speedBonusMax: 40,
  /** A human cannot read a gate and tap faster than this. */
  minReactionMs: 250,
  /** Extra time after the run for a slow network before the run stops counting. */
  graceMs: 10_000,
  /** Client timestamps may run ahead of the server clock by this much (network jitter). */
  clockSlackMs: 2_000,
});

export interface DashQuestion {
  id: string;
  version: number;
  stem: string;
  imageUrl?: string | undefined;
  kind: string;
  options: { id: string; text: string }[];
  correctOptionIds: readonly string[];
  explanationMarkdown: string;
}

export interface DashGateInternal {
  index: number;
  questionId: string;
  version: number;
  prompt: string;
  lanes: { id: string; text: string }[];
  correctLane: string;
  explanationMarkdown: string;
  opensAtMs: number;
  closesAtMs: number;
}

export interface DashChoice {
  gate: number;
  lane: string;
  atMs: number;
}

export function fnv1a(text: string): number {
  let h = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) h = Math.imul(h ^ text.charCodeAt(i), 0x01000193) >>> 0;
  return h;
}

/** mulberry32: a small deterministic PRNG for the shared daily course. Not for anything secret. */
export function seededRandom(seed: number): () => number {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export const courseSeed = (day: string, examCode: string): number => fnv1a(`${day}|${examCode}`);

function seededShuffle<T>(items: readonly T[], rnd: () => number): T[] {
  const a = [...items];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(rnd() * (i + 1));
    [a[i], a[j]] = [a[j] as T, a[i] as T];
  }
  return a;
}

const ARITHMETIC = /\d\s*[+\-−×x*/÷^%=]\s*\d|\d\s*%|\b(calculate|compute|simplify|evaluate|solve|find the (value|sum|product|average|ratio|time|speed|area|number)|how many|average of|ratio of|per ?cent|profit|loss of|interest|lcm|hcf|gcd|speed of|km\/h|next (number|term)|missing (number|term)|series|odd one out|coded as|code language|clock|angle between|probability)\b/i;
const NUMERIC = /^[\s\d.,:/%+\-−×x]+$/i;

/** Quick recall only: facts, definitions, "which of these". Anything that needs working out in the head is left out. */
export function isQuickRecall(q: DashQuestion): boolean {
  if (ARITHMETIC.test(q.stem)) return false;
  const numbersInStem = q.stem.match(/\d+(\.\d+)?/g)?.length ?? 0;
  // many numbers in the stem with only number answers means a sum, not a fact ("Which year ..." has one at most)
  return !(numbersInStem >= 2 && q.options.every((o) => NUMERIC.test(o.text)));
}

/** Short, text-only, single-answer, quick-recall questions with at least two short options fit a gate. */
export function fitsGate(q: DashQuestion): boolean {
  if (q.kind !== "single_choice" || q.imageUrl || !isQuickRecall(q)) return false;
  if (q.stem.length === 0 || q.stem.length > DASH_RULES.maxStemChars || q.correctOptionIds.length !== 1) return false;
  const right = q.options.find((o) => o.id === q.correctOptionIds[0]);
  if (!right || right.text.length > DASH_RULES.maxLaneChars) return false;
  return q.options.filter((o) => o.id !== right.id && o.text.length > 0 && o.text.length <= DASH_RULES.maxLaneChars).length >= 1;
}

/**
 * The same course for the same (day, exam) from the same question pool. The pool is sorted before the seeded shuffle so
 * its arrival order never matters. Returns null when fewer than `minGates` questions fit (the "not enough questions" state).
 */
export function buildCourse(day: string, examCode: string, pool: readonly DashQuestion[], minGates: number = DASH_RULES.gatesMin): DashGateInternal[] | null {
  const seen = new Set<string>(); // no repeat in a run: one gate per distinct question text
  const fit = pool
    .filter(fitsGate)
    .sort((a, b) => (a.id < b.id ? -1 : a.id > b.id ? 1 : 0))
    .filter((q) => { const k = q.stem.trim().toLowerCase(); return seen.has(k) ? false : (seen.add(k), true); });
  const need = Math.max(minGates, DASH_RULES.gatesMin);
  if (fit.length < need) return null;
  const rnd = seededRandom(courseSeed(day, examCode));
  const picked = seededShuffle(fit, rnd).slice(0, Math.min(DASH_RULES.gatesMax, fit.length));
  const n = picked.length;
  const spacing = Math.floor((DASH_RULES.durationMs - DASH_RULES.openingMs - DASH_RULES.tailMs) / n);
  return picked.map((q, index) => {
    const right = q.options.find((o) => o.id === q.correctOptionIds[0]) as { id: string; text: string };
    const wrong = seededShuffle(q.options.filter((o) => o.id !== right.id && o.text.length > 0 && o.text.length <= DASH_RULES.maxLaneChars), rnd);
    const laneCount = wrong.length >= 2 && rnd() < 0.5 ? 3 : 2;
    const ordered = seededShuffle([right, ...wrong.slice(0, laneCount - 1)], rnd);
    const lanes = ordered.map((o, i) => ({ id: "abc"[i] as string, text: o.text }));
    const correctLane = lanes[ordered.indexOf(right)]?.id as string;
    const opensAtMs = DASH_RULES.openingMs + index * spacing;
    return { index, questionId: q.id, version: q.version, prompt: q.stem, lanes, correctLane, explanationMarkdown: q.explanationMarkdown, opensAtMs, closesAtMs: opensAtMs + spacing };
  });
}

/** Binds a submission to the exact course served: layout, texts and the right lane. */
export function courseDigest(gates: readonly DashGateInternal[]): string {
  return createHash("sha256").update(JSON.stringify(gates.map((g) => [g.questionId, g.version, g.lanes.map((l) => l.text), g.correctLane, g.opensAtMs]))).digest("hex").slice(0, 32);
}

/** What the client may see: no right lane, no explanation. */
export function publicGates(gates: readonly DashGateInternal[]) {
  return gates.map((g) => ({ index: g.index, prompt: g.prompt, lanes: g.lanes.map((l) => ({ ...l })), opensAtMs: g.opensAtMs, closesAtMs: g.closesAtMs }));
}

export type ChoiceProblem = "bad_shape" | "too_fast_reaction" | "outside_gate_window";

/** Shape problems are a bad request; timing problems make the run "not counted". */
export function shapeProblem(gates: readonly DashGateInternal[], choices: readonly DashChoice[]): boolean {
  const seen = new Set<number>();
  for (const c of choices) {
    const g = gates[c.gate];
    if (!g || seen.has(c.gate) || !g.lanes.some((l) => l.id === c.lane)) return true;
    seen.add(c.gate);
  }
  return false;
}

/** Every timestamp inside its gate window and no faster than a person can react. */
export function timingProblem(gates: readonly DashGateInternal[], choices: readonly DashChoice[]): ChoiceProblem | null {
  for (const c of choices) {
    const g = gates[c.gate] as DashGateInternal;
    if (c.atMs < g.opensAtMs + DASH_RULES.minReactionMs) return "too_fast_reaction";
    if (c.atMs > g.closesAtMs) return "outside_gate_window";
  }
  return null;
}

export interface DashScore {
  score: number;
  correctCount: number;
  bestCombo: number;
  accuracyPercent: number;
  perGate: { gate: number; chosenLane: string | null; correct: boolean }[];
}

/** Score in gate order: 100 per right lane, +10 per combo step (up to 5), up to +40 for speed inside the window. A wrong lane or a miss resets the combo and scores 0. */
export function scoreChoices(gates: readonly DashGateInternal[], choices: readonly DashChoice[]): DashScore {
  const byGate = new Map(choices.map((c) => [c.gate, c]));
  let combo = 0;
  let bestCombo = 0;
  let score = 0;
  let correctCount = 0;
  const perGate = gates.map((g) => {
    const c = byGate.get(g.index);
    const correct = c !== undefined && c.lane === g.correctLane;
    if (correct) {
      const window = g.closesAtMs - g.opensAtMs - DASH_RULES.minReactionMs;
      const used = Math.min(Math.max(c.atMs - g.opensAtMs - DASH_RULES.minReactionMs, 0), window);
      const speed = Math.round(DASH_RULES.speedBonusMax * (1 - used / window));
      score += DASH_RULES.correctPoints + Math.min(combo, DASH_RULES.comboStepsMax) * DASH_RULES.comboBonusPerStep + speed;
      combo += 1;
      bestCombo = Math.max(bestCombo, combo);
      correctCount += 1;
    } else combo = 0;
    return { gate: g.index, chosenLane: c?.lane ?? null, correct };
  });
  return { score, correctCount, bestCombo, accuracyPercent: gates.length ? Math.round((correctCount * 100) / gates.length) : 0, perGate };
}

/** The highest score a run can reach; used to reject impossible numbers in tests and monitoring. */
export function maxScore(gateCount: number): number {
  let total = 0;
  for (let i = 0; i < gateCount; i++) total += DASH_RULES.correctPoints + Math.min(i, DASH_RULES.comboStepsMax) * DASH_RULES.comboBonusPerStep + DASH_RULES.speedBonusMax;
  return total;
}
