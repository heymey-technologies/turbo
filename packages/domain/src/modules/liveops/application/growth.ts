/**
 * Desk Growth (plan v2 Phase 4): aggregate-only, real numbers per IST day. The owning modules count; this only lines
 * the counts up on one calendar. No row here names a person: learner ids are used only to count each learner once
 * per day across study sources, and only the count leaves the server.
 */
export interface DayCount {
  day: string;
  n: number;
}

export interface DayUser {
  day: string;
  userId: string;
}

export interface GrowthSources {
  signups: DayCount[];
  posts: DayCount[];
  comments: DayCount[];
  focusMinutes: DayCount[];
  proPurchases: DayCount[];
  /** One list per study source (practice, study log, focus, mocks). */
  active: DayUser[][];
}

export type GrowthKey = "signups" | "activeLearners" | "posts" | "comments" | "focusMinutes" | "proPurchases";

export interface GrowthSeries {
  key: GrowthKey;
  label: string;
  points: number[];
  /** Sum over the window, or the busiest day for distinct learners (they do not add up across days). */
  total: number;
  totalKind: "sum" | "peak";
}

const IST_MS = 330 * 60 * 1000;
const DAY_MS = 24 * 3600 * 1000;

/** The last `n` IST calendar days ending today, oldest first, and the UTC instant the first one starts. */
export function growthWindow(now: Date, n = 30): { since: Date; days: string[] } {
  const istToday = Math.floor((now.getTime() + IST_MS) / DAY_MS) * DAY_MS;
  const days: string[] = [];
  for (let i = n - 1; i >= 0; i--) days.push(new Date(istToday - i * DAY_MS).toISOString().slice(0, 10));
  return { since: new Date(istToday - (n - 1) * DAY_MS - IST_MS), days };
}

export function composeGrowth(days: string[], src: GrowthSources): { days: string[]; series: GrowthSeries[] } {
  const index = new Map(days.map((d, i) => [d, i]));
  const counted = (key: GrowthKey, label: string, rows: DayCount[]): GrowthSeries => {
    const points = days.map(() => 0);
    for (const r of rows) {
      const i = index.get(r.day);
      if (i !== undefined) points[i] = (points[i] ?? 0) + Number(r.n);
    }
    return { key, label, points, total: points.reduce((a, b) => a + b, 0), totalKind: "sum" };
  };
  const seen = days.map(() => new Set<string>());
  for (const source of src.active) {
    for (const r of source) {
      const i = index.get(r.day);
      if (i !== undefined) seen[i]?.add(r.userId);
    }
  }
  const activePoints = seen.map((s) => s.size);
  return {
    days,
    series: [
      counted("signups", "Sign-ups", src.signups),
      { key: "activeLearners", label: "Active learners", points: activePoints, total: Math.max(0, ...activePoints), totalKind: "peak" },
      counted("posts", "Posts", src.posts),
      counted("comments", "Comments", src.comments),
      counted("focusMinutes", "Focus minutes", src.focusMinutes),
      counted("proPurchases", "Pro purchases", src.proPurchases),
    ],
  };
}
