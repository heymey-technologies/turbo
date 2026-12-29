import type { UserExams, z } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import { isPublished, toSummary } from "../domain/exam.js";
import { validateExamChoice, type UserExamsInput } from "../domain/my-exams.js";
import { assertCyclesBelong } from "./plan-targets.js";
import type { ExamsRepository } from "./ports.js";

export type UserExamsDto = z.infer<typeof UserExams>;

/** GET /v1/me/exams. Exams that were unpublished since the choice are listed under `paused`, main first. */
export async function getMyExams(repo: ExamsRepository, userId: string): Promise<UserExamsDto> {
  const [choices, exams] = await Promise.all([repo.getChoices(userId), repo.listPublished()]);
  const byCode = new Map(exams.filter(isPublished).map((e) => [e.code, e]));
  const main = choices.find((c) => c.isMain);
  const mainExam = main ? byCode.get(main.examCode) : undefined;
  const others = choices
    .filter((c) => !c.isMain)
    .map((c) => byCode.get(c.examCode))
    .filter((e) => e !== undefined)
    .sort((a, b) => a.name.localeCompare(b.name));
  // Only a learner of a hidden exam pays for these extra reads.
  const hidden = choices.filter((c) => !byCode.has(c.examCode)).sort((a, b) => Number(b.isMain) - Number(a.isMain));
  const paused = (await Promise.all(hidden.map((c) => repo.findByCode(c.examCode)))).filter((e) => e !== null);
  return { main: mainExam ? toSummary(mainExam) : null, others: others.map(toSummary), paused: paused.map(toSummary) };
}

/** PUT /v1/me/exams: validate, check every code is a published exam, replace atomically. */
export async function setMyExams(
  repo: ExamsRepository,
  userId: string,
  input: UserExamsInput,
  /** `trackCap`: most tracks this learner may follow (R31). Someone already above it keeps theirs but cannot add more. */
  opts: { minor?: boolean; trackCap?: number } = {},
): Promise<UserExamsDto> {
  const choices = validateExamChoice(input);
  const all = (await repo.listPublished()).filter(isPublished);
  const published = new Set(all.map((e) => e.code));
  if (opts.minor) {
    // An approved under-18 may follow only exams written for minors (school, JEE, NEET, CUET, CLAT, NDA).
    const minorOk = new Set(all.filter((e) => e.audience === "minor").map((e) => e.code));
    const refused = choices.map((c) => c.examCode).filter((code) => published.has(code) && !minorOk.has(code));
    if (refused.length) throw new DomainError("MINOR_RESTRICTED", { reason: "exam_audience", codes: refused });
  }
  const missing = choices.map((c) => c.examCode).filter((code) => !published.has(code));
  if (missing.length) throw new DomainError("EXAM_NOT_FOUND", { codes: missing });
  if (opts.trackCap !== undefined) {
    const existing = (await repo.getChoices(userId)).length;
    if (choices.length > Math.max(opts.trackCap, existing)) {
      throw new DomainError("LIMIT_REACHED", { feature: "tracks", limit: opts.trackCap, used: existing, resetsAt: null, proFeature: true });
    }
  }
  await assertCyclesBelong(repo, choices); // R2: attemptCycles (BOLT-0012)
  await repo.replaceChoices(userId, choices);
  return getMyExams(repo, userId);
}
