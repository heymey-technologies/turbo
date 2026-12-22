/** Fewer study events than this in 30 days: the usual hour is not learned yet and the default time is used. */
export const MIN_EVENTS_FOR_HOUR = 5;

export interface ProfileFacts {
  /** Study events of the last 30 days per IST hour (24 entries). */
  istHourCounts: readonly number[];
  /** Lengths of recent study sessions in minutes. */
  sessionMinutes: readonly number[];
}

export interface ProfileSignalsComputed {
  /** IST minute to send the daily nudge: 30 minutes before the usual study hour. null = use the default time. */
  notifyMinute: number | null;
  preferredSessionMinutes: number | null;
  /** Up to 3 IST hours, busiest first. */
  activeHours: number[];
}

export function buildProfile(f: ProfileFacts): ProfileSignalsComputed {
  const total = f.istHourCounts.reduce((a, b) => a + b, 0);
  const activeHours = f.istHourCounts
    .map((n, h) => [h, n] as const)
    .filter(([, n]) => n > 0)
    .sort((a, b) => b[1] - a[1] || a[0] - b[0])
    .slice(0, 3)
    .map(([h]) => h);
  const top = activeHours[0];
  const notifyMinute = total >= MIN_EVENTS_FOR_HOUR && top !== undefined ? (top * 60 - 30 + 1440) % 1440 : null;
  const sorted = [...f.sessionMinutes].filter((m) => m > 0).sort((a, b) => a - b);
  const preferredSessionMinutes = sorted.length ? (sorted[Math.floor((sorted.length - 1) / 2)] ?? null) : null;
  return { notifyMinute, preferredSessionMinutes, activeHours };
}
