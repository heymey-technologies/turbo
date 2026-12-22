import type { EconomyRepository, PeoplePort, TrophyDefRow } from "../../src/modules/economy/index.js";

/** The catalogue the migration seeds, enough of it for the unit tests. */
export const SEED_TROPHIES: TrophyDefRow[] = [
  { code: "first_lamp", title: "First lamp lit", description: "You lit your first lamp.", hint: "Pass a Lit check.", tier: "bronze", criteria: "lamps_lit", threshold: 1, rewardPoints: 10, sortOrder: 10 },
  { code: "first_gold", title: "First Gold", description: "A lamp turned Gold.", hint: "Earn Gold.", tier: "silver", criteria: "gold_lamps", threshold: 1, rewardPoints: 25, sortOrder: 20 },
  { code: "subject_lit", title: "A whole subject lit", description: "A subject is lit.", hint: "Light a subject.", tier: "silver", criteria: "event", threshold: 1, rewardPoints: 25, sortOrder: 30 },
  { code: "first_mock", title: "First mock finished", description: "A mock finished.", hint: "Finish a mock.", tier: "bronze", criteria: "mocks_finished", threshold: 1, rewardPoints: 10, sortOrder: 40 },
  { code: "five_study_days", title: "Five study days", description: "Five days.", hint: "Study on five days.", tier: "bronze", criteria: "study_days", threshold: 5, rewardPoints: 15, sortOrder: 50 },
  { code: "lamps_10", title: "Ten lamps lit", description: "Ten lamps.", hint: "Light ten topics.", tier: "silver", criteria: "lamps_lit", threshold: 10, rewardPoints: 25, sortOrder: 60 },
  { code: "mock_score_60", title: "A mock above 60%", description: "60% right.", hint: "Get 60% right.", tier: "silver", criteria: "best_mock_percent", threshold: 60, rewardPoints: 25, sortOrder: 75 },
  { code: "mock_score_80", title: "A mock above 80%", description: "80% right.", hint: "Get 80% right.", tier: "gold", criteria: "best_mock_percent", threshold: 80, rewardPoints: 50, sortOrder: 78 },
  { code: "level_5", title: "Level 5", description: "Level 5.", hint: "Earn XP.", tier: "silver", criteria: "level", threshold: 5, rewardPoints: 25, sortOrder: 80 },
  { code: "first_post", title: "First post", description: "First post.", hint: "Write a post.", tier: "bronze", criteria: "posts", threshold: 1, rewardPoints: 10, sortOrder: 90 },
  { code: "followers_10", title: "Ten followers", description: "Ten followers.", hint: "Share posts.", tier: "silver", criteria: "followers", threshold: 10, rewardPoints: 25, sortOrder: 95 },
  { code: "first_referral", title: "First friend invited", description: "A friend started.", hint: "Invite a friend.", tier: "bronze", criteria: "referrals", threshold: 1, rewardPoints: 20, sortOrder: 100 },
  { code: "expo_challenge", title: "Expo Challenge finished", description: "Finished the challenge.", hint: "Finish it at the stall.", tier: "bronze", criteria: "event", threshold: 1, rewardPoints: 0, sortOrder: 110 },
];

const istDay = (d: Date) => new Date(d.getTime() + 330 * 60_000).toISOString().slice(0, 10);

/** In-memory EconomyRepository with the same uniqueness rules as the Prisma adapter. */
export class FakeEconomyRepo implements EconomyRepository {
  xp: { userId: string; amount: number; reason: string; sourceKey: string; at: Date }[] = [];
  points: { userId: string; delta: number; reason: string; key: string; at?: Date }[] = [];
  trophies: { userId: string; code: string; earnedAt: Date; celebratedAt: Date | null }[] = [];
  catalogue: TrophyDefRow[] = SEED_TROPHIES.map((t) => ({ ...t }));
  metrics = new Map<string, number>();
  optIns = new Map<string, boolean>();

  async awardXp(a: { userId: string; amount: number; reason: string; sourceKey: string; at: Date }) {
    if (this.xp.some((x) => x.userId === a.userId && x.sourceKey === a.sourceKey)) return false;
    this.xp.push(a);
    return true;
  }
  async checkIn(a: { userId: string; day: string; xp: number; points: number; at: Date }) {
    const key = `check_in:${a.userId}:${a.day}`;
    if (this.points.some((p) => p.key === key)) return false;
    this.points.push({ userId: a.userId, delta: a.points, reason: "check_in", key });
    this.xp.push({ userId: a.userId, amount: a.xp, reason: "check_in", sourceKey: `check_in:${a.day}`, at: a.at });
    return true;
  }
  async hasCheckedIn(userId: string, day: string) {
    return this.points.some((p) => p.key === `check_in:${userId}:${day}`);
  }
  async studiedOn(userId: string, day: string) {
    return this.xp.some((x) => x.userId === userId && x.reason !== "check_in" && istDay(x.at) === day);
  }
  async pointsByKey(key: string) {
    return this.points.find((p) => p.key === key)?.delta ?? null;
  }
  async awardPoints(a: { userId: string; delta: number; reason: string; key: string; at: Date }) {
    if (this.points.some((p) => p.key === a.key)) return false;
    this.points.push({ userId: a.userId, delta: a.delta, reason: a.reason, key: a.key, at: a.at });
    return true;
  }
  async optedInUserIds() {
    return [...this.optIns].filter(([, v]) => v).map(([k]) => k);
  }
  async pointsEarned(userIds: string[], from: Date, to: Date) {
    const ids = new Set(userIds);
    const sums = new Map<string, number>();
    for (const p of this.points) {
      if (ids.has(p.userId) && p.delta > 0 && p.at && p.at >= from && p.at < to) sums.set(p.userId, (sums.get(p.userId) ?? 0) + p.delta);
    }
    return sums;
  }
  async xpTotal(userId: string) {
    return this.xp.filter((x) => x.userId === userId).reduce((s, x) => s + x.amount, 0);
  }
  async pointsBalance(userId: string) {
    return this.points.filter((p) => p.userId === userId).reduce((s, p) => s + p.delta, 0);
  }
  async trophiesOf(userId: string) {
    return this.trophies.filter((t) => t.userId === userId).map(({ code, earnedAt, celebratedAt }) => ({ code, earnedAt, celebrated: celebratedAt !== null }));
  }
  async awardTrophy(userId: string, code: string, at: Date, reward?: { points: number }) {
    if (this.trophies.some((t) => t.userId === userId && t.code === code)) return false;
    this.trophies.push({ userId, code, earnedAt: at, celebratedAt: null });
    if (reward && reward.points > 0) this.points.push({ userId, delta: reward.points, reason: `trophy:${code}`, key: `trophy:${code}:${userId}`, at });
    return true;
  }
  async trophyCatalogue() {
    return this.catalogue.filter((t) => t.active !== false).sort((a, b) => a.sortOrder - b.sortOrder);
  }
  async countXp(userId: string, reason: string) {
    return this.xp.filter((x) => x.userId === userId && x.reason === reason).length;
  }
  async metric(userId: string, key: string) {
    return this.metrics.get(`${userId}:${key}`) ?? 0;
  }
  async bumpMetric(userId: string, key: string, value: number) {
    const k = `${userId}:${key}`;
    this.metrics.set(k, Math.max(this.metrics.get(k) ?? 0, value));
  }
  async markTrophiesCelebrated(userId: string, at: Date) {
    let n = 0;
    for (const t of this.trophies) if (t.userId === userId && t.celebratedAt === null) { t.celebratedAt = at; n++; }
    return n;
  }
  async studyDays(userId: string) {
    return new Set(this.xp.filter((x) => x.userId === userId && x.reason !== "check_in").map((x) => istDay(x.at))).size;
  }
  async setOptIn(userId: string, optIn: boolean) {
    this.optIns.set(userId, optIn);
  }
  async isOptedIn(userId: string) {
    return this.optIns.get(userId) ?? false;
  }
  async weeklyXp(from: Date, to: Date, limit: number) {
    const sums = new Map<string, number>();
    for (const x of this.xp) if (this.optIns.get(x.userId) && x.at >= from && x.at < to) sums.set(x.userId, (sums.get(x.userId) ?? 0) + x.amount);
    return [...sums].map(([userId, xp]) => ({ userId, xp })).sort((a, b) => b.xp - a.xp || a.userId.localeCompare(b.userId)).slice(0, limit);
  }
}

export function fakePeople(rows: Record<string, { nickname?: string | null; isGuest?: boolean; hidden?: boolean; deleted?: boolean }>): PeoplePort {
  return {
    async profile(userId) {
      const r = rows[userId];
      if (!r) return null;
      return { nickname: r.nickname ?? null, isGuest: r.isGuest ?? false, hideFromLeaderboards: r.hidden ?? false, deleted: r.deleted ?? false };
    },
  };
}
