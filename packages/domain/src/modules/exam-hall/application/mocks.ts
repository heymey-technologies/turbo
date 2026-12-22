import { EXAM_HALL_CONFIG } from "../domain/config.js";
import { istMonthResetsAt, istMonthStart, nextStateMockSunday, usesAllowance } from "../domain/rules.js";
import { DomainError } from "../../../shared/errors.js";
import { checkWindow, modeForPaper } from "../domain/rules.js";
import type { ExamHallDeps, MockBriefDto, MockListDto, StateMockInfoDto } from "./ports.js";
import { assertTimed, paperOf, toSummary } from "./shared.js";

/**
 * GET /v1/mocks?examCode (§9.9, §11, §13): published mocks whose scheme version is PUBLISHED (unverified schemes in
 * production stay draft and are not listed). Free users see `locked` on full mocks once this IST month's allowance is used.
 * Descriptive papers are listed nowhere in Phase 2 (R4).
 */
export async function listMocks(deps: ExamHallDeps, userId: string, examCode: string): Promise<MockListDto> {
  const now = deps.clock.now();
  const periodStart = istMonthStart(now);
  const [mocks, pro, used, limit] = await Promise.all([
    deps.repo.listPublishedMocks(examCode),
    deps.entitlements.isPro(userId),
    deps.repo.allowanceUsed(userId, periodStart, examCode),
    freeMonthlyLimit(deps),
  ]);
  const spent = !pro && used >= limit;
  const last = await deps.repo.lastAttemptIds(userId, mocks.map((m) => m.id));
  const items: MockListDto["items"] = [];
  // One read per distinct paper version, all at once (a list of 20 mocks usually shares 1 to 3 papers).
  const keys = [...new Map(mocks.map((m) => [`${m.paperId}|${m.schemeVersion}`, m])).values()];
  const loaded = new Map(await Promise.all(keys.map(async (m) => [`${m.paperId}|${m.schemeVersion}`, await deps.papers.paperForMock(m.paperId, m.schemeVersion)] as const)));
  for (const mock of mocks) {
    const paper = loaded.get(`${mock.paperId}|${mock.schemeVersion}`) ?? null;
    if (!paper || paper.scheme.status !== "published" || paper.answerMode === "descriptive") continue;
    if (!(paper.scheme.durationMinutes >= 1)) continue; // no time limit set: not listed until Ops fixes the pattern
    if (mock.closesAt && now >= mock.closesAt) continue;
    items.push(toSummary(mock, paper, spent && usesAllowance(mock), last.get(mock.id) ?? null));
  }
  return {
    items,
    allowance: {
      periodStart,
      resetsAt: istMonthResetsAt(now).toISOString(),
      freeFullMocksUsed: used,
      freeFullMocksLimit: pro ? null : limit,
      pro,
    },
  };
}

/** Free full mocks per exam per IST month, from Desk settings (0 = sectional tests and State Mock Sunday only). */
export async function freeMonthlyLimit(deps: Pick<ExamHallDeps, "settings">): Promise<number> {
  const n = await deps.settings.int(EXAM_HALL_CONFIG.freeFullMocksPerMonthSetting, EXAM_HALL_CONFIG.freeFullMocksPerMonthDefault);
  return Math.max(0, n);
}

/** GET /v1/state-mock-sunday?examCode (Q13): the scheduled mock if Ops created one, and the next 1st/3rd Sunday (IST). */
export async function stateMockInfo(deps: ExamHallDeps, examCode: string): Promise<StateMockInfoDto> {
  const now = deps.clock.now();
  const mock = await deps.repo.nextStateMock(examCode, now);
  const paper = mock ? await deps.papers.paperForMock(mock.paperId, mock.schemeVersion) : null;
  const usable = mock && paper && paper.scheme.status === "published" && paper.answerMode !== "descriptive" ? { mock, paper } : null;
  return {
    mock: usable ? toSummary(usable.mock, usable.paper, false, null) : null,
    nextSunday: nextStateMockSunday(now),
    rankPublishAt: usable?.mock.rankPublishAt?.toISOString() ?? null,
  };
}

/**
 * GET /v1/mocks/{mockId}/brief: what the start screen needs (rules, sections, timing), with no questions and no attempt.
 * The allowance lock is the same as in the list, so the screen can say "Not now" before the learner taps Start.
 */
export async function mockBrief(deps: ExamHallDeps, userId: string, mockId: string): Promise<MockBriefDto> {
  const mock = await deps.repo.findMock(mockId);
  if (!mock || mock.status !== "published") throw new DomainError("MOCK_NOT_FOUND", { mockId });
  const paper = await paperOf(deps, mock);
  if (paper.scheme.status !== "published") throw new DomainError("MOCK_NOT_FOUND", { mockId });
  assertTimed(mock, paper);
  const mode = modeForPaper(paper);
  const now = deps.clock.now();
  const periodStart = istMonthStart(now);
  const [pro, used, limit, last] = await Promise.all([
    deps.entitlements.isPro(userId),
    deps.repo.allowanceUsed(userId, periodStart, mock.examCode),
    freeMonthlyLimit(deps),
    deps.repo.lastAttemptIds(userId, [mock.id]),
  ]);
  const live = (() => {
    try {
      return checkWindow(mock, now).live;
    } catch {
      return false; // not open yet or closed: the summary carries opensAt / closesAt for the screen
    }
  })();
  const sectionsInMock = new Set(mock.sections.map((s) => s.sectionCode));
  return {
    mock: toSummary(mock, paper, !pro && used >= limit && usesAllowance(mock), last.get(mock.id) ?? null),
    mode,
    sections: paper.scheme.sections
      .filter((s) => sectionsInMock.has(s.code))
      .map((s) => ({
        code: s.code,
        name: s.name,
        questionCount: mock.sections.find((m) => m.sectionCode === s.code)?.questionIds.length ?? s.questionCount,
        minutes: s.minutes,
        attemptLimit: s.attemptLimit,
      })),
    liveWindowOpen: live,
    serverNow: now.toISOString(),
  };
}
