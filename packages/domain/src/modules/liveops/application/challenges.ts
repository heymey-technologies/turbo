import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";

/**
 * Seasonal challenges (r22): management creates a challenge for any season, event or venue, fills its question set,
 * publishes it and archives it. Learners take the one live challenge whose dates include today.
 */
export type ChallengeStatus = "draft" | "live" | "archived";

export interface ChallengeRow {
  id: string;
  slug: string;
  name: string;
  venueTag: string;
  setName: string;
  startsAt: Date;
  endsAt: Date;
  passPercent: number;
  questionCount: number;
  timeLimitSeconds: number;
  blockScreenshots: boolean;
  maxLeaves: number;
  codePrefix: string;
  status: ChallengeStatus;
  perExamSets: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface ChallengeInput {
  name: string;
  venueTag: string;
  startsAt: Date;
  endsAt: Date;
  passPercent: number;
  questionCount: number;
  timeLimitSeconds: number;
  blockScreenshots: boolean;
  maxLeaves: number;
  codePrefix: string;
}

export interface ChallengeStore {
  list(): Promise<ChallengeRow[]>;
  get(id: string): Promise<ChallengeRow | null>;
  insert(row: Omit<ChallengeRow, "id" | "createdAt" | "updatedAt" | "perExamSets"> & { createdBy: string | null; at: Date }): Promise<ChallengeRow>;
  update(id: string, patch: Partial<ChallengeInput> & { status?: ChallengeStatus }, at: Date): Promise<ChallengeRow>;
  prefixTakenBy(prefix: string): Promise<string | null>;
  slugTaken(slug: string): Promise<boolean>;
  /** The live challenge whose dates include `now`; if several, the one that started last. */
  liveAt(now: Date): Promise<ChallengeRow | null>;
}

/** Counts of active questions in a challenge's set (content owns the bank). */
export interface ChallengeQuestionCounts {
  activeIn(setName: string): Promise<number>;
}

const PREFIX = /^[A-Z]{2,6}$/;
const MIN_SECONDS_PER_QUESTION = 5;

export function slugOf(name: string): string {
  return name
    .toLowerCase()
    .normalize("NFKD")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 40);
}

/** The question set a new challenge draws from. Starts with the prefix the existing bank screen already lists. */
export function setNameOf(slug: string): string {
  return `expo-challenge-${slug}`;
}

/** Rules the schema cannot express. First problem as a field and a plain message, or null. */
export function challengeProblem(i: ChallengeInput): { field: string; message: string } | null {
  if (i.name.trim().length < 3 || i.name.length > 80) return { field: "name", message: "Give the challenge a name of 3 to 80 characters." };
  if (!i.venueTag.trim() || i.venueTag.length > 40) return { field: "venueTag", message: "Add a short venue or event tag, up to 40 characters." };
  if (!(i.endsAt.getTime() > i.startsAt.getTime())) return { field: "endsAt", message: "The end must be after the start." };
  if (!Number.isInteger(i.passPercent) || i.passPercent < 1 || i.passPercent > 100) return { field: "passPercent", message: "The pass mark is a percentage from 1 to 100." };
  if (!Number.isInteger(i.questionCount) || i.questionCount < 3 || i.questionCount > 50) return { field: "questionCount", message: "Use 3 to 50 questions." };
  if (!Number.isInteger(i.timeLimitSeconds) || i.timeLimitSeconds < i.questionCount * MIN_SECONDS_PER_QUESTION || i.timeLimitSeconds > 3600) {
    return { field: "timeLimitSeconds", message: `Allow at least ${MIN_SECONDS_PER_QUESTION} seconds a question, and at most an hour.` };
  }
  if (!Number.isInteger(i.maxLeaves) || i.maxLeaves < 0 || i.maxLeaves > 10) return { field: "maxLeaves", message: "Allowed times leaving the app: 0 to 10." };
  if (!PREFIX.test(i.codePrefix)) return { field: "codePrefix", message: "The redeem-code prefix is 2 to 6 capital letters." };
  return null;
}

export interface ChallengeDeps {
  store: ChallengeStore;
  questions: ChallengeQuestionCounts;
  audit: AuditApi;
  now: () => Date;
}

const snapshot = (r: ChallengeRow) => ({ name: r.name, status: r.status, startsAt: r.startsAt.toISOString(), endsAt: r.endsAt.toISOString(), passPercent: r.passPercent, questionCount: r.questionCount });

export async function createChallenge(d: ChallengeDeps, actor: Actor, input: ChallengeInput): Promise<ChallengeRow> {
  const clean: ChallengeInput = { ...input, name: input.name.trim(), venueTag: input.venueTag.trim(), codePrefix: input.codePrefix.trim().toUpperCase() };
  const problem = challengeProblem(clean);
  if (problem) throw new DomainError("VALIDATION_FAILED", { issues: [{ path: problem.field, message: problem.message }] });
  if (await d.store.prefixTakenBy(clean.codePrefix)) throw new DomainError("CHALLENGE_PREFIX_TAKEN");
  let slug = slugOf(clean.name) || "challenge";
  for (let n = 2; await d.store.slugTaken(slug); n++) slug = `${slugOf(clean.name).slice(0, 36)}-${n}`;
  const row = await d.store.insert({
    ...clean,
    slug,
    setName: setNameOf(slug),
    status: "draft",
    createdBy: actor.userId,
    at: d.now(),
  });
  await d.audit.record({ actor, action: "challenge.create", target: `challenge:${row.id}`, after: snapshot(row) });
  return row;
}

export async function updateChallenge(d: ChallengeDeps, actor: Actor, id: string, patch: Partial<ChallengeInput>): Promise<ChallengeRow> {
  const cur = await d.store.get(id);
  if (!cur) throw new DomainError("CHALLENGE_NOT_FOUND");
  if (cur.status === "archived") throw new DomainError("CHALLENGE_LOCKED");
  const merged: ChallengeInput = {
    name: (patch.name ?? cur.name).trim(),
    venueTag: (patch.venueTag ?? cur.venueTag).trim(),
    startsAt: patch.startsAt ?? cur.startsAt,
    endsAt: patch.endsAt ?? cur.endsAt,
    passPercent: patch.passPercent ?? cur.passPercent,
    questionCount: patch.questionCount ?? cur.questionCount,
    timeLimitSeconds: patch.timeLimitSeconds ?? cur.timeLimitSeconds,
    blockScreenshots: patch.blockScreenshots ?? cur.blockScreenshots,
    maxLeaves: patch.maxLeaves ?? cur.maxLeaves,
    codePrefix: (patch.codePrefix ?? cur.codePrefix).trim().toUpperCase(),
  };
  const problem = challengeProblem(merged);
  if (problem) throw new DomainError("VALIDATION_FAILED", { issues: [{ path: problem.field, message: problem.message }] });
  if (merged.codePrefix !== cur.codePrefix) {
    // Codes already handed out keep their prefix, so a live challenge cannot change it.
    if (cur.status === "live") throw new DomainError("CHALLENGE_LOCKED", { reason: "A live challenge keeps its code prefix." });
    const other = await d.store.prefixTakenBy(merged.codePrefix);
    if (other && other !== id) throw new DomainError("CHALLENGE_PREFIX_TAKEN");
  }
  const row = await d.store.update(id, merged, d.now());
  await d.audit.record({ actor, action: "challenge.update", target: `challenge:${id}`, before: snapshot(cur), after: snapshot(row) });
  return row;
}

/** Publishing needs enough active questions to fill one attempt. */
export async function publishChallenge(d: ChallengeDeps, actor: Actor, id: string): Promise<ChallengeRow> {
  const cur = await d.store.get(id);
  if (!cur) throw new DomainError("CHALLENGE_NOT_FOUND");
  if (cur.status === "archived") throw new DomainError("CHALLENGE_LOCKED");
  if (cur.status === "live") return cur;
  const active = await d.questions.activeIn(cur.setName);
  if (active < cur.questionCount) throw new DomainError("CHALLENGE_NOT_READY", { have: active, need: cur.questionCount });
  const row = await d.store.update(id, { status: "live" }, d.now());
  await d.audit.record({ actor, action: "challenge.publish", target: `challenge:${id}`, before: { status: cur.status }, after: { status: "live", activeQuestions: active } });
  return row;
}

export async function archiveChallenge(d: ChallengeDeps, actor: Actor, id: string): Promise<ChallengeRow> {
  const cur = await d.store.get(id);
  if (!cur) throw new DomainError("CHALLENGE_NOT_FOUND");
  if (cur.status === "archived") return cur;
  const row = await d.store.update(id, { status: "archived" }, d.now());
  await d.audit.record({ actor, action: "challenge.archive", target: `challenge:${id}`, before: { status: cur.status }, after: { status: "archived" } });
  return row;
}

/** What practice needs to run one attempt. Same shape as practice's ChallengeConfig. */
export function toRunnerConfig(r: ChallengeRow) {
  return {
    id: r.id,
    name: r.name,
    venueTag: r.venueTag,
    setName: r.setName,
    passShare: r.passPercent / 100,
    questionCount: r.questionCount,
    timeLimitSeconds: r.timeLimitSeconds,
    secondsPerQuestion: Math.max(MIN_SECONDS_PER_QUESTION, Math.floor(r.timeLimitSeconds / Math.max(1, r.questionCount))),
    blockScreenshots: r.blockScreenshots,
    maxLeaves: r.maxLeaves,
    codePrefix: r.codePrefix,
    perExamSets: r.perExamSets,
  };
}

/** Where a challenge is in time, for the Desk list. */
export function phaseOf(r: Pick<ChallengeRow, "status" | "startsAt" | "endsAt">, now: Date): "draft" | "scheduled" | "running" | "ended" | "archived" {
  if (r.status === "archived") return "archived";
  if (r.status === "draft") return "draft";
  if (now < r.startsAt) return "scheduled";
  if (now > r.endsAt) return "ended";
  return "running";
}
