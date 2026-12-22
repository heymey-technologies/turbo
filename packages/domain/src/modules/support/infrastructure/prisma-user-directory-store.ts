import { Prisma, type PrismaClient } from "@heymey/db";
import type { RawEvent, ReadinessFacts, UserDirectoryStore, UserFacts, UserListFilter, UserListRecord } from "../application/user-directory.js";

/**
 * Read-only adapter for Desk Users. It reads other modules' tables on purpose (a staff directory has to), the way the
 * Growth cards do, and it only ever selects the columns the directory shows: never password, token, device, IP or
 * location columns, and never chat text.
 */
const RING_KINDS: Record<string, RawEvent["kind"]> = {
  lesson_done: "lesson_done",
  lit: "lit_pass",
  lit_fail: "lit_fail",
  recall_pass: "recall_pass",
  recall_fail: "recall_fail",
  relight: "relight",
  gold: "gold",
};

const EPOCH = Prisma.sql`TIMESTAMP '1970-01-01 00:00:00'`;

export class PrismaUserDirectoryStore implements UserDirectoryStore {
  constructor(private readonly prisma: PrismaClient) {}

  async list(f: UserListFilter): Promise<UserListRecord[]> {
    const inner: Prisma.Sql[] = [Prisma.sql`u."deletedAt" IS NULL`];
    if (f.namePrefix !== undefined) {
      const parts = [Prisma.sql`lower(u."nickname") LIKE ${`${f.namePrefix}%`}`];
      if (f.emailPrefix !== undefined) parts.push(Prisma.sql`u."email" LIKE ${`${f.emailPrefix}%`}`);
      inner.push(Prisma.sql`(${Prisma.join(parts, " OR ")})`);
    }
    const adultBy = new Date(f.now.getTime());
    adultBy.setUTCFullYear(adultBy.getUTCFullYear() - 18);
    const outer: Prisma.Sql[] = [];
    if (f.track) outer.push(Prisma.sql`x."tracks" @> ARRAY[${f.track}]::text[]`);
    if (f.plan) outer.push(f.plan === "pro" ? Prisma.sql`x."pro" = true` : Prisma.sql`x."pro" = false`);
    // Under-18 accounts never match an activity filter: their activity is not shown to staff.
    if (f.neverActive) outer.push(Prisma.sql`x."lastActiveAt" IS NULL AND x."minor" = false`);
    else if (f.activeSince) outer.push(Prisma.sql`x."lastActiveAt" >= ${f.activeSince} AND x."minor" = false`);
    // An under-18 account sorts as never active, so order and cursor never carry its real last-active time.
    const key = f.sort === "joined" ? Prisma.sql`x."createdAt"` : Prisma.sql`CASE WHEN x."minor" THEN ${EPOCH} ELSE COALESCE(x."lastActiveAt", ${EPOCH}) END`;
    if (f.after) outer.push(Prisma.sql`(${key}, x."id") < (${f.after.key}, ${f.after.id}::uuid)`);
    const whereOuter = outer.length ? Prisma.sql`WHERE ${Prisma.join(outer, " AND ")}` : Prisma.empty;

    const rows = await this.prisma.$queryRaw<
      { id: string; displayName: string | null; avatarKey: string | null; createdAt: Date; lastActiveAt: Date | null; sortKey: Date; tracks: string[]; pro: boolean; minor: boolean; minorUntil: Date | null; dateOfBirth: Date | null }[]
    >(Prisma.sql`
      SELECT x."id", x."displayName", x."avatarKey", x."createdAt", x."lastActiveAt", ${key} AS "sortKey", x."tracks", x."pro", x."minor", x."minorUntil", x."dateOfBirth"
      FROM (
        SELECT u."id", u."nickname" AS "displayName", u."avatarKey", u."createdAt", u."minorUntil",
          (SELECT p2."dateOfBirth" FROM "UserProfile" p2 WHERE p2."userId" = u."id") AS "dateOfBirth",
          (
            (u."minorUntil" IS NOT NULL AND u."minorUntil" > ${f.now})
            OR EXISTS (SELECT 1 FROM "UserProfile" p WHERE p."userId" = u."id" AND p."dateOfBirth" > ${adultBy}::date)
          ) AS "minor",
          (SELECT max(s."lastUsedAt") FROM "Session" s WHERE s."userId" = u."id" AND s."isDesk" = false) AS "lastActiveAt",
          EXISTS (SELECT 1 FROM "Entitlement" e WHERE e."userId" = u."id" AND e."kind" = 'pro' AND e."revokedAt" IS NULL
            AND e."startsAt" <= ${f.now} AND (e."endsAt" IS NULL OR e."endsAt" > ${f.now})) AS "pro",
          ARRAY(SELECT c."examCode"::text FROM "UserExamChoice" c WHERE c."userId" = u."id" ORDER BY c."isMain" DESC, c."examCode") AS "tracks"
        FROM "User" u
        WHERE ${Prisma.join(inner, " AND ")}
      ) x
      ${whereOuter}
      ORDER BY ${key} DESC, x."id" DESC
      LIMIT ${f.limit}`);
    return rows.map((r) => ({
      id: r.id,
      displayName: r.displayName,
      avatarKey: r.avatarKey,
      createdAt: r.createdAt,
      lastActiveAt: r.lastActiveAt,
      sortKey: r.sortKey,
      tracks: r.tracks,
      plan: r.pro ? "pro" : "free",
      minorUntil: r.minorUntil,
      dateOfBirth: r.dateOfBirth,
    }));
  }

  async facts(userId: string): Promise<UserFacts | null> {
    const u = await this.prisma.user.findUnique({
      where: { id: userId },
      select: { id: true, nickname: true, avatarKey: true, email: true, isGuest: true, createdAt: true, minorUntil: true, deletedAt: true, profile: { select: { dateOfBirth: true } } },
    });
    if (!u || u.deletedAt) return null;
    const now = new Date();
    const [goal, last, pro] = await Promise.all([
      this.prisma.focusSettings.findUnique({ where: { userId }, select: { dailyGoalMinutes: true } }),
      this.prisma.session.aggregate({ where: { userId, isDesk: false }, _max: { lastUsedAt: true } }),
      this.prisma.entitlement.findFirst({
        where: { userId, kind: "pro", revokedAt: null, startsAt: { lte: now }, OR: [{ endsAt: null }, { endsAt: { gt: now } }] },
        orderBy: { endsAt: { sort: "desc", nulls: "first" } },
        select: { endsAt: true },
      }),
    ]);
    return {
      id: u.id,
      displayName: u.nickname,
      avatarKey: u.avatarKey,
      email: u.email,
      isGuest: u.isGuest,
      createdAt: u.createdAt,
      minorUntil: u.minorUntil,
      dateOfBirth: u.profile?.dateOfBirth ?? null,
      hasProfile: u.profile !== null,
      dailyGoalMinutes: goal?.dailyGoalMinutes ?? null,
      lastActiveAt: last._max.lastUsedAt,
      pro: pro !== null,
      proEndsAt: pro?.endsAt ?? null,
    };
  }

  tracks(userId: string) {
    return this.prisma.userExamChoice.findMany({ where: { userId }, orderBy: [{ isMain: "desc" }, { examCode: "asc" }], select: { examCode: true, isMain: true } });
  }

  async readiness(userId: string): Promise<ReadinessFacts[]> {
    const rows = await this.prisma.readinessSnapshot.findMany({
      where: { userId },
      distinct: ["examCode"],
      orderBy: [{ examCode: "asc" }, { istDay: "desc" }],
      select: { examCode: true, istDay: true, label: true, coverage: true, memory: true, examPerformance: true, speed: true, litPct: true, steadyPct: true, goldPct: true },
    });
    return rows.map(({ istDay, ...r }) => ({ ...r, day: istDay }));
  }

  focusSince(userId: string, since: Date) {
    return this.prisma.focusSession.findMany({ where: { userId, startedAt: { gte: since }, status: { not: "running" } }, select: { startedAt: true, focusSeconds: true }, take: 2000 });
  }

  async focusTotalSeconds(userId: string): Promise<number> {
    const r = await this.prisma.focusSession.aggregate({ where: { userId, status: { not: "running" } }, _sum: { focusSeconds: true } });
    return r._sum.focusSeconds ?? 0;
  }

  async activeDays(userId: string, sinceDay: string): Promise<string[]> {
    const since = new Date(`${sinceDay}T00:00:00.000Z`);
    const rows = await this.prisma.$queryRaw<{ day: string }[]>`
      SELECT DISTINCT d AS day FROM (
        SELECT "istDay" AS d FROM "PracticeAnswer" WHERE "userId" = ${userId}::uuid AND "istDay" >= ${sinceDay}
        UNION ALL SELECT "istDay" FROM "StudyLog" WHERE "userId" = ${userId}::uuid AND "istDay" >= ${sinceDay}
        UNION ALL SELECT to_char("startedAt" + interval '330 minutes', 'YYYY-MM-DD') FROM "FocusSession"
          WHERE "userId" = ${userId}::uuid AND "startedAt" >= ${since} AND "focusSeconds" > 0
      ) t ORDER BY 1 DESC`;
    return rows.map((r) => r.day);
  }

  async lamps(userId: string) {
    const rows = await this.prisma.userTopicState.findMany({ where: { userId }, select: { litAt: true, steadyEarnedAt: true, goldAt: true, dimState: true }, take: 5000 });
    return {
      lit: rows.filter((r) => r.litAt).length,
      steady: rows.filter((r) => r.steadyEarnedAt).length,
      gold: rows.filter((r) => r.goldAt).length,
      bright: rows.filter((r) => r.litAt && r.dimState === "bright").length,
      dimming: rows.filter((r) => r.dimState === "dimming").length,
      dim: rows.filter((r) => r.dimState === "dim").length,
    };
  }

  async practice(userId: string) {
    const [answered, correct] = await Promise.all([
      this.prisma.practiceAnswer.count({ where: { userId, studyLogOnly: false } }),
      this.prisma.practiceAnswer.count({ where: { userId, studyLogOnly: false, correct: true } }),
    ]);
    return { answered, correct };
  }

  async mocks(userId: string, limit: number) {
    const where = { userId, status: "submitted" as const, submittedAt: { not: null } };
    const [taken, rows] = await Promise.all([
      this.prisma.mockAttempt.count({ where }),
      this.prisma.mockAttempt.findMany({
        where,
        orderBy: { submittedAt: "desc" },
        take: limit,
        select: { id: true, submittedAt: true, scoreNum: true, scoreDen: true, correct: true, wrong: true, mock: { select: { title: true } } },
      }),
    ]);
    return { taken, recent: rows.map((r) => ({ id: r.id, title: r.mock.title, submittedAt: r.submittedAt as Date, scoreNum: r.scoreNum, scoreDen: r.scoreDen, correct: r.correct, wrong: r.wrong })) };
  }

  async events(userId: string, limit: number): Promise<RawEvent[]> {
    const [ring, practice, mocks, posts, squads, buys, signIns] = await Promise.all([
      this.prisma.ringEvent.findMany({ where: { userId, kind: { in: Object.keys(RING_KINDS) } }, orderBy: { at: "desc" }, take: limit, select: { kind: true, at: true, topicId: true } }),
      this.prisma.practiceSession.findMany({ where: { userId }, orderBy: { startedAt: "desc" }, take: limit, select: { startedAt: true, mode: true, questionIds: true } }),
      this.prisma.mockAttempt.findMany({ where: { userId, status: "submitted", submittedAt: { not: null } }, orderBy: { submittedAt: "desc" }, take: limit, select: { submittedAt: true, mock: { select: { title: true } } } }),
      this.prisma.post.findMany({ where: { authorId: userId, hiddenAt: null }, orderBy: { createdAt: "desc" }, take: limit, select: { createdAt: true } }),
      this.prisma.squadMember.findMany({ where: { userId }, orderBy: { joinedAt: "desc" }, take: limit, select: { joinedAt: true, squad: { select: { name: true } } } }),
      this.prisma.purchase.findMany({ where: { userId, status: "paid" }, orderBy: { createdAt: "desc" }, take: limit, select: { createdAt: true, productId: true } }),
      this.prisma.session.findMany({ where: { userId, isDesk: false }, orderBy: { createdAt: "desc" }, take: limit, select: { createdAt: true } }),
    ]);
    const topics = await this.prisma.topic.findMany({ where: { id: { in: [...new Set(ring.map((r) => r.topicId))] } }, select: { id: true, name: true } });
    const topicName = new Map(topics.map((t) => [t.id, t.name]));
    return [
      ...ring.map((r): RawEvent => ({ at: r.at, kind: RING_KINDS[r.kind] as RawEvent["kind"], detail: topicName.get(r.topicId) ?? null })),
      ...practice.map((p): RawEvent => ({ at: p.startedAt, kind: "practice", detail: `${p.mode}, ${p.questionIds.length} questions` })),
      ...mocks.map((m): RawEvent => ({ at: m.submittedAt as Date, kind: "mock", detail: m.mock.title })),
      ...posts.map((p): RawEvent => ({ at: p.createdAt, kind: "post" })),
      ...squads.map((s): RawEvent => ({ at: s.joinedAt, kind: "squad_join", detail: s.squad.name })),
      ...buys.map((b): RawEvent => ({ at: b.createdAt, kind: "purchase", detail: b.productId })),
      ...signIns.map((s): RawEvent => ({ at: s.createdAt, kind: "sign_in" })),
    ];
  }

  async squads(userId: string) {
    const rows = await this.prisma.squadMember.findMany({ where: { userId }, orderBy: { joinedAt: "desc" }, take: 20, select: { role: true, joinedAt: true, squad: { select: { id: true, name: true } } } });
    return rows.map((r) => ({ id: r.squad.id, name: r.squad.name, role: r.role, joinedAt: r.joinedAt }));
  }

  async tickets(userId: string) {
    const [total, open] = await Promise.all([
      this.prisma.ticket.count({ where: { userId } }),
      this.prisma.ticket.count({ where: { userId, status: { not: "solved" } } }),
    ]);
    return { total, open };
  }
}
