import type { FlameDashCourse, FlameDashResult, FlameDashState, FlameDashSubmitBody, z } from "@heymey/contracts";
import { DomainError, istDayKey, type Clock, type SettingsPort } from "../../../shared/index.js";
import { assertGameEntry, assertGameReward } from "../../economy/index.js";
import {
  DASH_RULES, buildCourse, courseDigest, publicGates, scoreChoices, shapeProblem, timingProblem,
  type DashChoice, type DashGateInternal, type DashQuestion,
} from "../domain/flame-dash.js";
import { gamesAreSleeping } from "../domain/limits.js";
import type { GameRewardsPort } from "./games.js";

export interface DashCourseRow {
  day: string;
  examCode: string;
  digest: string;
  gates: DashGateInternal[];
  createdAt: Date;
}

export interface DashRunRow {
  userId: string;
  day: string;
  examCode: string;
  digest: string;
  startedAt: Date;
  submittedAt: Date | null;
  score: number;
  correctCount: number;
  totalGates: number;
  bestCombo: number;
  notCounted: boolean;
  pointsAwarded: number;
  result: z.infer<typeof FlameDashResult> | null;
}

export interface DashBoardEntry {
  userId: string;
  displayName: string;
  score: number;
}

/** Port: Flame Dash storage. One course per (day, exam); one scored run per (user, day). */
export interface DashRepository {
  course(day: string, examCode: string): Promise<DashCourseRow | null>;
  /** false = another request created the course first (unique (day, examCode)). */
  insertCourse(row: DashCourseRow): Promise<boolean>;
  run(userId: string, day: string): Promise<DashRunRow | null>;
  /** false = this user already has a run that day (unique (userId, day)). */
  insertRun(row: DashRunRow): Promise<boolean>;
  /** false = already submitted (only an open run is finished). */
  finishRun(userId: string, day: string, f: Pick<DashRunRow, "submittedAt" | "score" | "correctCount" | "bestCombo" | "notCounted" | "pointsAwarded" | "result">): Promise<boolean>;
  boardOptIn(userId: string): Promise<boolean>;
  setBoardOptIn(userId: string, on: boolean): Promise<void>;
  /**
   * Scored, counted runs of that day for the user and the mates and squad mates who ALSO opted in; empty when the user
   * has not opted in. Display names only. Order: score high to low, earlier finish first. Never a public board.
   */
  friendsBoard(userId: string, day: string): Promise<DashBoardEntry[]>;
}

/** Port: a pool of published questions (with keys) for an exam. Order does not matter; the course sorts it. */
export interface DashQuestionsPort {
  pool(examCode: string): Promise<DashQuestion[]>;
}

export interface DashDeps {
  repo: DashRepository;
  clock: Clock;
  rewards: GameRewardsPort;
  questions: DashQuestionsPort;
  settings: SettingsPort;
}

type State = z.infer<typeof FlameDashState>;
type Course = z.infer<typeof FlameDashCourse>;
type Result = z.infer<typeof FlameDashResult>;
type SubmitBody = z.infer<typeof FlameDashSubmitBody>;

const IST_MS = 330 * 60_000;
const HOUR_MS = 3_600_000;
const WAKE_HOUR = 5;
const DAY_MS = 24 * HOUR_MS;
const POINTS_CAP = 50;

export const dashRules = (): State["rules"] => ({
  durationSeconds: DASH_RULES.durationMs / 1000,
  gatesMin: DASH_RULES.gatesMin,
  gatesMax: DASH_RULES.gatesMax,
  lanesPerGate: { min: DASH_RULES.lanesMin, max: DASH_RULES.lanesMax },
  scoredRunsPerDay: 1,
  stake: "none",
  chanceElement: "none",
  correctPoints: DASH_RULES.correctPoints,
  comboBonusPerStep: DASH_RULES.comboBonusPerStep,
  comboStepsMax: DASH_RULES.comboStepsMax,
  speedBonusMax: DASH_RULES.speedBonusMax,
  prizeCurrencies: ["POINTS"],
});

const previousDay = (day: string): string => new Date(Date.parse(`${day}T00:00:00.000Z`) - DAY_MS).toISOString().slice(0, 10);
const nextCourseAt = (now: Date): Date => new Date(Date.parse(`${istDayKey(now)}T00:00:00.000Z`) - IST_MS + DAY_MS + WAKE_HOUR * HOUR_MS);

async function finishPoints(d: DashDeps): Promise<number> {
  const v = await d.settings.int("flame_dash.finish_points", 10);
  return Number.isFinite(v) ? Math.min(Math.max(Math.trunc(v), 0), POINTS_CAP) : 0;
}

/** Today's shared course: built on the first request and cached. Null = not enough questions for this exam yet. */
async function courseFor(d: DashDeps, day: string, examCode: string, now: Date): Promise<DashCourseRow | null> {
  const cached = await d.repo.course(day, examCode);
  if (cached) return cached;
  const minGates = await d.settings.int("flame_dash.min_gates", DASH_RULES.gatesMin);
  const gates = buildCourse(day, examCode, await d.questions.pool(examCode), minGates);
  if (!gates) return null;
  const row: DashCourseRow = { day, examCode, digest: courseDigest(gates), gates, createdAt: now };
  if (await d.repo.insertCourse(row)) return row;
  return (await d.repo.course(day, examCode)) ?? row;
}

const expired = (run: DashRunRow, now: Date) => now.getTime() - run.startedAt.getTime() > DASH_RULES.durationMs + DASH_RULES.graceMs;

/** A run that was started and never submitted before its time ran out is closed as not counted, so the day stays one run. */
async function closeIfAbandoned(d: DashDeps, run: DashRunRow, now: Date): Promise<DashRunRow> {
  if (run.submittedAt || !expired(run, now)) return run;
  const result: Result = { practice: false, score: 0, correctCount: 0, totalGates: run.totalGates, accuracyPercent: 0, bestCombo: 0, pointsAwarded: 0, notCounted: true, review: [], board: [] };
  const done = { submittedAt: now, score: 0, correctCount: 0, bestCombo: 0, notCounted: true, pointsAwarded: 0, result };
  await d.repo.finishRun(run.userId, run.day, done);
  return { ...run, ...done };
}

const board = async (d: DashDeps, userId: string, day: string): Promise<Result["board"]> =>
  (await d.repo.friendsBoard(userId, day)).map((e) => ({ displayName: e.displayName, score: e.score, isMe: e.userId === userId }));

export async function dashState(d: DashDeps, userId: string, examCode: string): Promise<State> {
  const now = d.clock.now();
  const day = istDayKey(now);
  const [course, optIn, points] = await Promise.all([courseFor(d, day, examCode, now), d.repo.boardOptIn(userId), finishPoints(d)]);
  let run = await d.repo.run(userId, day);
  if (run) run = await closeIfAbandoned(d, run, now);
  const yesterday = await d.repo.friendsBoard(userId, previousDay(day));
  const status: State["status"] = run?.submittedAt ? "played" : run ? "in_progress" : course ? "ready" : "not_enough_questions";
  return {
    day,
    examCode,
    asleep: gamesAreSleeping(now),
    status,
    rules: dashRules(),
    finishPoints: points,
    result: run?.submittedAt ? run.result : null,
    boardOptIn: optIn,
    flameTrailToday: yesterday.length >= 2 && yesterday[0]?.userId === userId,
    board: await board(d, userId, day),
    nextCourseAt: nextCourseAt(now).toISOString(),
  };
}

/**
 * Start the scored run (server clock) or, once today's scored run is done, a practice run on the same course. Starting
 * again inside a running run returns the same run and the same start time, so a reconnect restores it (60 s window is
 * inside the run's own time). Practice opens only after the scored run so it can never reveal the scored answers.
 */
export async function startDash(d: DashDeps, userId: string, examCode: string, practice: boolean): Promise<Course> {
  assertGameEntry(null);
  const now = d.clock.now();
  if (gamesAreSleeping(now)) throw new DomainError("GAMES_SLEEPING");
  const day = istDayKey(now);
  const course = await courseFor(d, day, examCode, now);
  if (!course) throw new DomainError("DASH_NOT_ENOUGH_QUESTIONS", { examCode });
  let run = await d.repo.run(userId, day);
  if (run) run = await closeIfAbandoned(d, run, now);
  const view = (startedAt: Date, isPractice: boolean): Course => ({ digest: course.digest, practice: isPractice, startedAt: startedAt.toISOString(), durationMs: DASH_RULES.durationMs, gates: publicGates(course.gates) });
  if (practice) {
    if (!run?.submittedAt) throw new DomainError("DASH_PRACTICE_LOCKED");
    return view(now, true);
  }
  if (run?.submittedAt) throw new DomainError("DASH_ALREADY_PLAYED");
  if (run) return view(run.startedAt, false);
  const fresh: DashRunRow = { userId, day, examCode, digest: course.digest, startedAt: now, submittedAt: null, score: 0, correctCount: 0, totalGates: course.gates.length, bestCombo: 0, notCounted: false, pointsAwarded: 0, result: null };
  if (await d.repo.insertRun(fresh)) return view(now, false);
  const winner = await d.repo.run(userId, day);
  if (winner?.submittedAt) throw new DomainError("DASH_ALREADY_PLAYED");
  return view(winner?.startedAt ?? now, false);
}

function review(gates: readonly DashGateInternal[], perGate: { gate: number; chosenLane: string | null; correct: boolean }[]): Result["review"] {
  return gates.map((g, i) => ({
    gate: g.index,
    prompt: g.prompt,
    chosenLane: perGate[i]?.chosenLane ?? null,
    correct: perGate[i]?.correct ?? false,
    correctText: g.lanes.find((l) => l.id === g.correctLane)?.text ?? "",
    explanationMarkdown: g.explanationMarkdown,
  }));
}

function grade(course: DashCourseRow, choices: readonly DashChoice[], practice: boolean): Omit<Result, "pointsAwarded" | "board"> {
  if (shapeProblem(course.gates, choices)) throw new DomainError("VALIDATION_FAILED", { field: "choices" });
  const s = scoreChoices(course.gates, choices);
  return { practice, score: s.score, correctCount: s.correctCount, totalGates: course.gates.length, accuracyPercent: s.accuracyPercent, bestCombo: s.bestCombo, notCounted: false, review: review(course.gates, s.perGate) };
}

/**
 * Score a scored run on the server. The client sends lane choices and in-run timestamps; the server checks them against
 * the stored course, the course digest and its own clock. A run that is too fast, outside its gate windows, ahead of the
 * server clock or too late is still shown (so it teaches) but is "not counted": 0 score, no Points, not on the board.
 * One scored run a day: the run row is the idempotency record, and Points use a per-day source key.
 */
export async function submitDash(d: DashDeps, userId: string, body: SubmitBody): Promise<Result> {
  const now = d.clock.now();
  const day = istDayKey(now);
  const run = await d.repo.run(userId, day);
  if (!run) throw new DomainError("DASH_RUN_NOT_FOUND");
  if (run.submittedAt) throw new DomainError("DASH_ALREADY_PLAYED");
  const course = await d.repo.course(run.day, run.examCode);
  if (!course || course.digest !== body.digest || run.digest !== body.digest || run.examCode !== body.examCode) throw new DomainError("DASH_COURSE_CHANGED");
  const graded = grade(course, body.choices, false);
  const elapsed = now.getTime() - run.startedAt.getTime();
  const lastAt = body.choices.reduce((m, c) => Math.max(m, c.atMs), 0);
  const cheated =
    timingProblem(course.gates, body.choices) !== null ||
    lastAt > elapsed + DASH_RULES.clockSlackMs ||
    elapsed < DASH_RULES.durationMs - DASH_RULES.clockSlackMs || // a run lasts its full 60 seconds; an instant submit is not a run
    elapsed > DASH_RULES.durationMs + DASH_RULES.graceMs;
  const points = cheated ? 0 : await finishPoints(d);
  const base = cheated ? { ...graded, score: 0, bestCombo: 0, notCounted: true } : graded;
  const final: Result = { ...base, pointsAwarded: points, board: [] };
  const done = { submittedAt: now, score: final.score, correctCount: final.correctCount, bestCombo: final.bestCombo, notCounted: final.notCounted, pointsAwarded: points, result: final };
  if (!(await d.repo.finishRun(userId, run.day, done))) throw new DomainError("DASH_ALREADY_PLAYED");
  if (points > 0) {
    assertGameReward({ kind: "currency", currency: "POINTS", amount: points });
    await d.rewards.awardPoints({ userId, game: "flame_dash", amount: points, sourceKey: `flame_dash:${userId}:${run.day}` });
  }
  return { ...final, board: await board(d, userId, run.day) };
}

/** Practice: same course, same grading, nothing stored and nothing awarded. Only after today's scored run. */
export async function practiceDash(d: DashDeps, userId: string, body: SubmitBody): Promise<Result> {
  const now = d.clock.now();
  const day = istDayKey(now);
  let run = await d.repo.run(userId, day);
  if (run) run = await closeIfAbandoned(d, run, now);
  if (!run?.submittedAt) throw new DomainError("DASH_PRACTICE_LOCKED");
  const course = await d.repo.course(day, body.examCode);
  if (!course || course.digest !== body.digest) throw new DomainError("DASH_COURSE_CHANGED");
  return { ...grade(course, body.choices, true), pointsAwarded: 0, board: [] };
}

export async function setDashBoard(d: DashDeps, userId: string, optIn: boolean): Promise<{ optIn: boolean }> {
  await d.repo.setBoardOptIn(userId, optIn);
  return { optIn };
}
