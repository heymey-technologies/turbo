import { istDayKey } from "../../../shared/clock.js";
import { READINESS_CONFIG } from "../domain/config.js";
import { getMeter } from "./meter.js";
import type { ReadinessDeps } from "./ports.js";

const DAY_MS = 24 * 60 * 60 * 1000;

export interface SnapshotRunResult {
  istDay: string;
  users: number;
  written: number;
  existing: number;
  failed: number;
  /** False when the run stopped at its budget; call again to carry on (finished meters are skipped). */
  done: boolean;
}

/**
 * Job `readiness-snapshot` (nightly): stores today's meter for every learner with lamp activity in the last 14 days,
 * for each exam they have lamps in, so the Pro trend has a point even on days nobody opened the meter. One row per
 * user, exam and IST day: a rerun writes nothing twice. One failing user never stops the batch.
 * `getMeter` is the only writer, so the stored numbers are exactly what the meter screen would show.
 */
export async function snapshotAll(d: ReadinessDeps, opts: { maxWritten?: number } = {}): Promise<SnapshotRunResult> {
  const now = d.clock.now();
  const istDay = istDayKey(now);
  const cfg = READINESS_CONFIG.sundayReport;
  const since = new Date(now.getTime() - cfg.activeWithinDays * DAY_MS);
  const budget = opts.maxWritten ?? Number.POSITIVE_INFINITY;
  const result: SnapshotRunResult = { istDay, users: 0, written: 0, existing: 0, failed: 0, done: true };
  let after: string | null = null;
  for (;;) {
    const ids = await d.masteryActivity.activeUserIds({ since, afterUserId: after, limit: cfg.batchSize });
    for (const userId of ids) {
      result.users++;
      try {
        const exams = (await d.mastery.summary(userId)).byExam.map((e) => e.examCode);
        for (const examCode of exams) {
          if (await d.repo.hasSnapshot(userId, examCode, istDay)) {
            result.existing++;
            continue;
          }
          await getMeter(d, userId, examCode);
          // getMeter stores nothing when the learner has no lamp evidence for this exam; count only real rows.
          if (await d.repo.hasSnapshot(userId, examCode, istDay)) result.written++;
        }
      } catch {
        result.failed++;
      }
      if (result.written >= budget) {
        result.done = false;
        return result;
      }
    }
    if (ids.length < cfg.batchSize) break;
    after = ids[ids.length - 1] ?? null;
  }
  return result;
}
