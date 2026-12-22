/** Weekly practice trend for the study stats screen. Pure: days are IST keys ("2026-11-30"), weeks start Monday. */

export interface AnswerDay {
  istDay: string;
  answered: number;
  correct: number;
}

export interface TrendWeek {
  weekStart: string;
  answered: number;
  correct: number;
  accuracyPct: number | null;
}

export interface PracticeTrendDto {
  weeks: TrendWeek[];
  totalAnswered: number;
  totalCorrect: number;
  /** Set when the free plan shows fewer weeks than the full history. */
  limitedToWeeks?: number;
}

export const TREND_WEEKS = 8;

const DAY_MS = 86_400_000;

function dayMs(key: string): number {
  return Date.parse(`${key}T00:00:00Z`);
}

function keyOf(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10);
}

/** The Monday on or before an IST day key. */
export function mondayOf(istDay: string): string {
  const ms = dayMs(istDay);
  const dow = new Date(ms).getUTCDay(); // 0 Sunday
  const back = (dow + 6) % 7;
  return keyOf(ms - back * DAY_MS);
}

/** The first IST day the trend covers (the Monday `weeks - 1` weeks before this week's Monday). */
export function trendStart(today: string, weeks = TREND_WEEKS): string {
  return keyOf(dayMs(mondayOf(today)) - (weeks - 1) * 7 * DAY_MS);
}

export function weeklyTrend(rows: readonly AnswerDay[], today: string, weeks = TREND_WEEKS): PracticeTrendDto {
  const start = dayMs(trendStart(today, weeks));
  const out: TrendWeek[] = [];
  for (let i = 0; i < weeks; i++) out.push({ weekStart: keyOf(start + i * 7 * DAY_MS), answered: 0, correct: 0, accuracyPct: null });
  for (const r of rows) {
    const idx = Math.floor((dayMs(r.istDay) - start) / (7 * DAY_MS));
    const w = out[idx];
    if (idx < 0 || !w) continue;
    w.answered += r.answered;
    w.correct += Math.min(r.correct, r.answered);
  }
  let totalAnswered = 0;
  let totalCorrect = 0;
  for (const w of out) {
    w.accuracyPct = w.answered > 0 ? Math.round((w.correct * 100) / w.answered) : null;
    totalAnswered += w.answered;
    totalCorrect += w.correct;
  }
  return { weeks: out, totalAnswered, totalCorrect };
}
