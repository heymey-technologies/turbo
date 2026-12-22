import { Prisma, type PrismaClient } from "@heymey/db";
import { emptyLearnerState, type LearnerFactsReader, type LearnerState } from "@heymey/domain/modules/engagement";
import { istDayKey } from "@heymey/domain/shared";

/**
 * Read-only facts for the engagement planner and next-action screen, from the tables of mastery, plan, exam-hall, exams,
 * feed, readiness, practice, focus and users. Lives in the composition root (like Desk Growth) so the engagement module
 * imports no other module. Every query takes the whole batch of learners at once: one query per fact, never per learner.
 * Reads only; nothing here writes.
 */
const DAY_MS = 86_400_000;
/** An exam date within this many days is worth a nudge. */
export const EXAM_SOON_DAYS = 30;
const ids = (userIds: readonly string[]) => Prisma.sql`ARRAY[${Prisma.join(userIds.map((u) => Prisma.sql`${u}::uuid`))}]`;

export function createLearnerFactsReader(prisma: PrismaClient): LearnerFactsReader {
  const q = <T>(sql: Prisma.Sql) => prisma.$queryRaw<T[]>(sql);

  return {
    async states(userIds, now) {
      const out = new Map<string, LearnerState>();
      if (userIds.length === 0) return out;
      const today = istDayKey(now);
      const arr = ids(userIds);
      const since = new Date(now.getTime() - DAY_MS);
      const [users, last, lit, recall, plan, mocks, exams, follows, comments, reports] = await Promise.all([
        q<{ id: string; minorUntil: Date | null }>(Prisma.sql`SELECT id::text, "minorUntil" FROM "User" WHERE id = ANY(${arr}) AND "deletedAt" IS NULL`),
        q<{ userId: string; at: Date; topicName: string | null }>(Prisma.sql`
          SELECT DISTINCT ON (s."userId") s."userId"::text, s.at, t.name AS "topicName"
          FROM "StudyLog" s LEFT JOIN "Topic" t ON t.id = s."topicId"
          WHERE s."userId" = ANY(${arr}) ORDER BY s."userId", s.at DESC`),
        q<{ userId: string; topicId: string; topicName: string }>(Prisma.sql`
          SELECT DISTINCT ON (u."userId") u."userId"::text, u."topicId"::text, t.name AS "topicName"
          FROM "UserTopicState" u JOIN "Topic" t ON t.id = u."topicId" AND t."retiredAt" IS NULL
          WHERE u."userId" = ANY(${arr}) AND u."lessonCompletedAt" IS NOT NULL AND u."litAt" IS NULL
          ORDER BY u."userId", u."lessonCompletedAt" DESC`),
        q<{ userId: string; count: number; topicId: string; topicName: string }>(Prisma.sql`
          SELECT DISTINCT ON (u."userId") u."userId"::text, u."topicId"::text, t.name AS "topicName",
                 (count(*) OVER (PARTITION BY u."userId"))::int AS count
          FROM "UserTopicState" u JOIN "Topic" t ON t.id = u."topicId" AND t."retiredAt" IS NULL
          WHERE u."userId" = ANY(${arr}) AND u."litAt" IS NOT NULL AND u."nextDueAt" <= ${now}
          ORDER BY u."userId", u."nextDueAt"`),
        q<{ userId: string; title: string; minutes: number; topicId: string | null }>(Prisma.sql`
          SELECT DISTINCT ON (p."userId") p."userId"::text, i.title, i.minutes, i."topicId"::text
          FROM "PlanItem" i JOIN "Plan" p ON p.id = i."planId"
          WHERE p."userId" = ANY(${arr}) AND i."istDay" = ${today} AND i.status = 'pending'
          ORDER BY p."userId", i."order"`),
        q<{ userId: string; id: string; title: string }>(Prisma.sql`
          SELECT DISTINCT ON (a."userId") a."userId"::text, a.id::text, m.title
          FROM "MockAttempt" a JOIN "Mock" m ON m.id = a."mockId"
          WHERE a."userId" = ANY(${arr}) AND a.status = 'in_progress' AND a."deadlineAt" > ${now}
          ORDER BY a."userId", a."startedAt" DESC`),
        q<{ userId: string; examName: string; stageDates: unknown }>(Prisma.sql`
          SELECT c."userId"::text, e.name AS "examName", y."stageDates"
          FROM "UserExamChoice" c JOIN "Exam" e ON e.code = c."examCode"
          JOIN "ExamAttemptCycle" y ON y.id = c."attemptCycleId"
          WHERE c."userId" = ANY(${arr}) AND c."isMain"`),
        q<{ userId: string; n: number }>(Prisma.sql`
          SELECT "followeeId"::text AS "userId", count(*)::int AS n FROM "Follow"
          WHERE "followeeId" = ANY(${arr}) AND "createdAt" >= ${since} GROUP BY 1`),
        q<{ userId: string; n: number }>(Prisma.sql`
          SELECT p."authorId"::text AS "userId", count(*)::int AS n FROM "PostComment" c JOIN "Post" p ON p.id = c."postId"
          WHERE p."authorId" = ANY(${arr}) AND c."authorId" <> p."authorId" AND c."hiddenAt" IS NULL AND c."createdAt" >= ${since}
          GROUP BY 1`),
        q<{ userId: string; id: string }>(Prisma.sql`
          SELECT DISTINCT ON ("userId") "userId"::text, id::text FROM "SundayReport"
          WHERE "userId" = ANY(${arr}) AND "createdAt" >= ${since} ORDER BY "userId", "createdAt" DESC`),
      ]);
      const by = <T extends { userId: string }>(rows: T[]) => new Map(rows.map((r) => [r.userId, r]));
      const [lastBy, litBy, recallBy, planBy, mockBy, examBy] = [by(last), by(lit), by(recall), by(plan), by(mocks), by(exams)] as const;
      const [followBy, commentBy, reportBy] = [by(follows), by(comments), by(reports)] as const;
      for (const u of users) {
        const s = emptyLearnerState(u.id);
        s.minor = !!u.minorUntil && istDayKey(u.minorUntil) > today;
        const l = lastBy.get(u.id);
        if (l) {
          s.lastActiveAt = l.at;
          s.lastTopicName = l.topicName;
        }
        const li = litBy.get(u.id);
        if (li) s.litCheckPending = { topicId: li.topicId, topicName: li.topicName };
        const r = recallBy.get(u.id);
        if (r) s.recallDue = { count: r.count, topicName: r.topicName, topicId: r.topicId };
        const p = planBy.get(u.id);
        if (p) s.planStep = { title: p.title, minutes: p.minutes, topicId: p.topicId };
        const m = mockBy.get(u.id);
        if (m) s.mockInProgress = { attemptId: m.id, title: m.title };
        const e = examBy.get(u.id);
        const days = e ? daysToNextDate(e.stageDates, today) : null;
        if (e && days !== null && days <= EXAM_SOON_DAYS) s.examSoon = { examName: e.examName, days };
        const f = followBy.get(u.id)?.n ?? 0;
        const c = commentBy.get(u.id)?.n ?? 0;
        if (f + c > 0) s.social = { newFollowers: f, newComments: c };
        s.weeklyReportId = reportBy.get(u.id)?.id ?? null;
        out.set(u.id, s);
      }
      return out;
    },

    async activeUserIds(since, after, limit) {
      const rows = await q<{ userId: string }>(Prisma.sql`
        SELECT DISTINCT "userId"::text FROM "StudyLog" WHERE at >= ${since}
        ${after ? Prisma.sql`AND "userId" > ${after}::uuid` : Prisma.empty}
        ORDER BY 1 LIMIT ${limit}`);
      return rows.map((r) => r.userId);
    },

    async profileFacts(userIds, now) {
      const out = new Map<string, Awaited<ReturnType<LearnerFactsReader["profileFacts"]>> extends Map<string, infer V> ? V : never>();
      if (userIds.length === 0) return out;
      const arr = ids(userIds);
      const since = new Date(now.getTime() - 30 * DAY_MS);
      const today = istDayKey(now);
      const [users, hours, sessions, weak, subjects] = await Promise.all([
        q<{ id: string; minorUntil: Date | null }>(Prisma.sql`SELECT id::text, "minorUntil" FROM "User" WHERE id = ANY(${arr})`),
        q<{ userId: string; h: number; n: number }>(Prisma.sql`
          SELECT "userId"::text, extract(hour FROM at AT TIME ZONE 'Asia/Kolkata')::int AS h, count(*)::int AS n
          FROM "StudyLog" WHERE "userId" = ANY(${arr}) AND at >= ${since} GROUP BY 1, 2`),
        q<{ userId: string; median: number | null; last: Date | null }>(Prisma.sql`
          SELECT "userId"::text, percentile_disc(0.5) WITHIN GROUP (ORDER BY minutes) FILTER (WHERE minutes > 0) AS median, max(at) AS last
          FROM "StudyLog" WHERE "userId" = ANY(${arr}) AND at >= ${since} GROUP BY 1`),
        q<{ userId: string; topicIds: string[] }>(Prisma.sql`
          SELECT "userId"::text, (array_agg("topicId"::text ORDER BY "dimSince" NULLS LAST))[1:5] AS "topicIds"
          FROM "UserTopicState" WHERE "userId" = ANY(${arr}) AND "dimState" IN ('dim', 'dimming') GROUP BY 1`),
        q<{ userId: string; subjectIds: string[] }>(Prisma.sql`
          SELECT "userId", (array_agg("subjectId" ORDER BY n DESC))[1:3] AS "subjectIds" FROM (
            SELECT s."userId"::text AS "userId", t."subjectId"::text AS "subjectId", count(*) AS n
            FROM "StudyLog" s JOIN "Topic" t ON t.id = s."topicId"
            WHERE s."userId" = ANY(${arr}) AND s.at >= ${since} GROUP BY 1, 2) x GROUP BY 1`),
      ]);
      for (const u of users) {
        const counts = Array<number>(24).fill(0);
        for (const h of hours) if (h.userId === u.id) counts[h.h] = h.n;
        const s = sessions.find((x) => x.userId === u.id);
        out.set(u.id, {
          istHourCounts: counts,
          sessionMinutes: s?.median ? [s.median] : [],
          weakTopicIds: weak.find((x) => x.userId === u.id)?.topicIds ?? [],
          favouriteSubjectIds: subjects.find((x) => x.userId === u.id)?.subjectIds ?? [],
          lastActiveAt: s?.last ?? null,
          minor: !!u.minorUntil && istDayKey(u.minorUntil) > today,
        });
      }
      return out;
    },

    async weakTopics(userId, limit) {
      return q<{ topicId: string; topicName: string }>(Prisma.sql`
        SELECT u."topicId"::text AS "topicId", t.name AS "topicName"
        FROM "UserTopicState" u JOIN "Topic" t ON t.id = u."topicId" AND t."retiredAt" IS NULL
        WHERE u."userId" = ${userId}::uuid AND u."dimState" IN ('dim', 'dimming')
        ORDER BY u."dimSince" NULLS LAST LIMIT ${limit}`);
    },

    async milestoneFacts(userId, now) {
      const today = istDayKey(now);
      const [row] = await q<{
        lessons: number; days: number; hard: number; focus: boolean; mock: boolean; practice: boolean; feed: boolean; planner: boolean; today: boolean;
      }>(Prisma.sql`
        SELECT
          (SELECT count(*)::int FROM "UserTopicState" WHERE "userId" = ${userId}::uuid AND "lessonCompletedAt" IS NOT NULL) AS lessons,
          (SELECT count(DISTINCT "istDay")::int FROM "StudyLog" WHERE "userId" = ${userId}::uuid) AS days,
          (SELECT count(*)::int FROM (SELECT 1 FROM "PracticeAnswer" a JOIN "Question" q ON q.id = a."questionId"
             WHERE a."userId" = ${userId}::uuid AND a.correct AND q.difficulty >= 4 LIMIT 1) h) AS hard,
          EXISTS (SELECT 1 FROM "FocusSession" WHERE "userId" = ${userId}::uuid) AS focus,
          EXISTS (SELECT 1 FROM "MockAttempt" WHERE "userId" = ${userId}::uuid AND status = 'submitted') AS mock,
          EXISTS (SELECT 1 FROM "PracticeAnswer" WHERE "userId" = ${userId}::uuid) AS practice,
          EXISTS (SELECT 1 FROM "Post" WHERE "authorId" = ${userId}::uuid) AS feed,
          EXISTS (SELECT 1 FROM "StudyTask" WHERE "userId" = ${userId}::uuid) AS planner,
          (EXISTS (SELECT 1 FROM "StudyLog" WHERE "userId" = ${userId}::uuid AND "istDay" = ${today})
            OR EXISTS (SELECT 1 FROM "PracticeAnswer" WHERE "userId" = ${userId}::uuid AND "istDay" = ${today})) AS today`);
      const mocks = await q<{ id: string; num: number; den: number }>(Prisma.sql`
        SELECT id::text, "scoreNum" AS num, "scoreDen" AS den FROM "MockAttempt"
        WHERE "userId" = ${userId}::uuid AND status = 'submitted' AND "scoreDen" > 0
        ORDER BY "submittedAt" DESC LIMIT 50`);
      const [latest, ...earlier] = mocks;
      const best = earlier.reduce((m, a) => Math.max(m, a.num / a.den), -Infinity);
      const r = row ?? { lessons: 0, days: 0, hard: 0, focus: false, mock: false, practice: false, feed: false, planner: false, today: false };
      return {
        lessonsCompleted: r.lessons,
        activeDays: r.days,
        hardCorrect: r.hard,
        mockBestImproved: !!latest && earlier.length > 0 && latest.num / latest.den > best,
        latestMockAttemptId: latest?.id ?? null,
        featuresUsed: (["focus", "mock", "practice", "feed", "planner"] as const).filter((k) => r[k]),
        completedToday: r.today,
      };
    },
  };
}

/** Days from `today` to the first stage date on or after it, from ExamAttemptCycle.stageDates. null = none known. */
export function daysToNextDate(stageDates: unknown, today: string): number | null {
  if (!Array.isArray(stageDates)) return null;
  const t = Date.parse(`${today}T00:00:00Z`);
  let best: number | null = null;
  for (const s of stageDates as { date?: unknown }[]) {
    if (typeof s?.date !== "string") continue;
    const d = Date.parse(`${s.date}T00:00:00Z`);
    if (Number.isNaN(d) || d < t) continue;
    const days = Math.round((d - t) / DAY_MS);
    if (best === null || days < best) best = days;
  }
  return best;
}
