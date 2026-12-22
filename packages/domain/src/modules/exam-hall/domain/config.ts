/** Every tunable number for `exam-hall` (§9.9, §11, §19.4). PROVISIONAL, founder to confirm (D-2026-10-22-21 ... -24). */
export const EXAM_HALL_CONFIG = {
  version: "2026-10-22.1",
  /** Release 2.1: free = this many full mocks per IST week (Desk setting below) + sectional tests + State Mock Sunday. */
  freeFullMocksPerMonthSetting: "limits.mocks_per_month_free",
  freeFullMocksPerMonthDefault: 1,
  /** R25 mock builder: live auto mocks kept per exam (Desk settings, defaults below). */
  mockBuilder: {
    targetFullSetting: "exam_hall.mock_target_full",
    targetFullDefault: 10,
    targetSectionalSetting: "exam_hall.mock_target_sectional",
    targetSectionalDefault: 5,
    freeFullSetting: "exam_hall.mock_free_full",
    freeFullDefault: 2,
    /** Difficulty mix of full mocks, in percent (Desk settings). Easy is questions rated 1-2, medium 3, hard 4-5. */
    mixEasySetting: "exam_hall.mock_mix_easy",
    mixMediumSetting: "exam_hall.mock_mix_medium",
    mixHardSetting: "exam_hall.mock_mix_hard",
    mixDefault: { easy: 20, medium: 50, hard: 30 },
  },
  /** Pro report: accuracy over this many recent mocks of the same exam. */
  accuracyTrendLength: 10,
  /** Q13: 1st and 3rd Sunday (IST). Times are IST minutes after midnight. Exact dates/times live on Mock rows (data). */
  stateMockSunday: { sundaysOfMonth: [1, 3] as const, opensAtMinute: 10 * 60, lateJoinMinutes: 30, practiceUntilMinute: 23 * 60 + 59, rankPublishMinute: 20 * 60 },
  /** Q25: start needs a connection; answers arriving after the deadline + grace are ignored; any late answer = unranked. */
  answerGraceSeconds: 120,
  rankedRequiresOnTimeAnswers: true,
  /** Display rounding only; scores are exact fractions. */
  scoreDisplayDecimals: 2,
} as const;
