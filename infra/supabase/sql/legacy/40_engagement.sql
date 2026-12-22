-- 40_engagement.sql (r23): engagement and first-party analytics. Run after 39 (or any time after 38). Idempotent: safe to
-- run again. Mirrored as the Prisma migration 20261204100000_engagement (tables, columns and indexes).
--
-- What it adds
--   * NotifyTemplate: nudge text staff can edit (seeded below; existing rows are never overwritten).
--   * EngagementProfile: per-learner signals learned from real activity (usual study hour, session length, weak topics).
--   * Milestone: milestones and the once-a-day surprise roll (Points only, through the economy firewall API).
--   * AnalyticsEvent (raw, 30 days), AnalyticsActiveDay (120 days), AnalyticsCohort, AnalyticsDaily (aggregates only).
--   * SendLog title/body/route/openedAt, UserNotice route, AlertPreference nudgeFrequency.
-- Free tier: every job is one bounded chunk under 15 s; no per-user schedules, no fan-out storms.

-- ------------------------------------------------------------------ tables, columns, indexes
-- AlterTable
ALTER TABLE "AlertPreference" ADD COLUMN IF NOT EXISTS "nudgeFrequency" TEXT NOT NULL DEFAULT 'daily';

-- AlterTable
ALTER TABLE "SendLog" ADD COLUMN IF NOT EXISTS "body" TEXT,
ADD COLUMN IF NOT EXISTS "openedAt" TIMESTAMP(3),
ADD COLUMN IF NOT EXISTS "route" TEXT,
ADD COLUMN IF NOT EXISTS "title" TEXT;

-- AlterTable
ALTER TABLE "UserNotice" ADD COLUMN IF NOT EXISTS "route" TEXT;

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsEvent" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "props" JSONB,
    "at" TIMESTAMP(3) NOT NULL,
    "istDay" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AnalyticsEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsActiveDay" (
    "userId" UUID NOT NULL,
    "istDay" TEXT NOT NULL,
    "sessions" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "AnalyticsActiveDay_pkey" PRIMARY KEY ("userId","istDay")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsCohort" (
    "userId" UUID NOT NULL,
    "firstDay" TEXT NOT NULL,

    CONSTRAINT "AnalyticsCohort_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "AnalyticsDaily" (
    "istDay" TEXT NOT NULL,
    "metric" TEXT NOT NULL,
    "key" TEXT NOT NULL DEFAULT '',
    "value" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AnalyticsDaily_pkey" PRIMARY KEY ("istDay","metric","key")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "NotifyTemplate" (
    "key" TEXT NOT NULL,
    "trigger" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" UUID,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "NotifyTemplate_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "EngagementProfile" (
    "userId" UUID NOT NULL,
    "notifyMinute" INTEGER,
    "preferredSessionMinutes" INTEGER,
    "activeHours" INTEGER[],
    "weakTopicIds" UUID[],
    "favouriteSubjectIds" UUID[],
    "lastActiveAt" TIMESTAMP(3),
    "minor" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EngagementProfile_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "Milestone" (
    "userId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "points" INTEGER NOT NULL DEFAULT 0,
    "at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Milestone_pkey" PRIMARY KEY ("userId","code")
);

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsEvent_createdAt_idx" ON "AnalyticsEvent"("createdAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsEvent_istDay_name_idx" ON "AnalyticsEvent"("istDay", "name");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsEvent_userId_idx" ON "AnalyticsEvent"("userId");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsActiveDay_istDay_idx" ON "AnalyticsActiveDay"("istDay");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "AnalyticsCohort_firstDay_idx" ON "AnalyticsCohort"("firstDay");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "EngagementProfile_notifyMinute_lastActiveAt_idx" ON "EngagementProfile"("notifyMinute", "lastActiveAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "SendLog_userId_createdAt_idx" ON "SendLog"("userId", "createdAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "SendLog_istDay_templateKey_idx" ON "SendLog"("istDay", "templateKey");

-- Server-only tables: RLS on, no policies, no rights for anon / authenticated (same rule as 03_security.sql).
ALTER TABLE "AnalyticsEvent" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "AnalyticsEvent" FROM anon, authenticated;
ALTER TABLE "AnalyticsActiveDay" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "AnalyticsActiveDay" FROM anon, authenticated;
ALTER TABLE "AnalyticsCohort" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "AnalyticsCohort" FROM anon, authenticated;
ALTER TABLE "AnalyticsDaily" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "AnalyticsDaily" FROM anon, authenticated;
ALTER TABLE "NotifyTemplate" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "NotifyTemplate" FROM anon, authenticated;
ALTER TABLE "EngagementProfile" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "EngagementProfile" FROM anon, authenticated;
ALTER TABLE "Milestone" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "Milestone" FROM anon, authenticated;

-- ------------------------------------------------------------------ default nudge templates
INSERT INTO "NotifyTemplate" (key, trigger, category, title, body) VALUES
  ('nudge.return_pickup', 'bored', 'study', 'Pick up where you left off', 'Your last topic was {topic}. One short session is enough to get going again.'),
  ('nudge.mock_in_progress', 'behind', 'study', 'Your mock is still open', '{mock} is where you left it. Finish it to see your score and report.'),
  ('nudge.lit_check_pending', 'motivated', 'study', 'Ready to light {topic}?', 'You finished the lesson on {topic}. A short Lit check turns its lamp on.'),
  ('nudge.recall_due', 'behind', 'study', 'Time for a quick recall', '{lamps} due for recall, starting with {topic}. A recall keeps them bright.'),
  ('nudge.exam_soon', 'uncertain', 'exam', '{exam} in {days}', '{exam} is {days} away. Today''s plan shows what to cover first.'),
  ('nudge.plan_next', 'uncertain', 'study', 'Today''s next step', '{step}, about {minutes} minutes.'),
  ('nudge.weekly_report', 'curious', 'study', 'Your week in study', 'Your Sunday report is ready: what you lit, what dimmed and what to do next.'),
  ('nudge.trophy_close', 'motivated', 'study', 'Close to {trophy}', '{remaining} more to unlock {trophy}.'),
  ('nudge.social_new', 'lonely', 'social', 'New on your profile', '{social} in the last day.')
ON CONFLICT (key) DO NOTHING;

-- Default caps and odds live in code; a Setting row overrides them (Desk Settings). Not inserted here on purpose:
--   notify.daily_cap (1)                       planned nudge only while fewer non-exam alerts went out today
--   engagement.nudge_default_minute (450)       07:30 IST when the usual study hour is not learned yet
--   engagement.return_after_days (3)            "pick up where you left off" after this many days away
--   engagement.nudge_active_within_days (45)    no nudges to people away longer than this
--   engagement.surprise_chance_percent (10)     PROVISIONAL, founder to confirm (prize rule)
--   engagement.surprise_points ("5,10,15,20")   PROVISIONAL, founder to confirm; each capped at 50 by the firewall

-- ------------------------------------------------------------------ schedules (pg_cron + pg_net, needs 11_cron_jobs.sql)
DO $$
BEGIN
  IF to_regprocedure('public.heymey_run_job(text)') IS NULL THEN
    RAISE EXCEPTION 'Run 11_cron_jobs.sql first: public.heymey_run_job is missing';
  END IF;
END $$;

SELECT cron.unschedule(jobname) FROM cron.job
WHERE jobname IN ('heymey-study-reminders', 'heymey-notify-plan', 'heymey-engagement-refresh', 'heymey-engagement-refresh-2', 'heymey-analytics-rollup');

-- Nudge planner: each call serves the learners whose nudge time falls in the current 10-minute IST window (at most one
-- nudge per learner per IST day). Replaces heymey-study-reminders. Every 10 minutes, all day; quiet hours apply.
SELECT cron.schedule('heymey-notify-plan', '*/10 * * * *', $$SELECT public.heymey_run_job('notify-plan')$$);

-- Profile signals for learners active in the last day. 02:00 IST, then every 10 minutes until 02:50 (each call skips
-- learners already refreshed, so later calls carry on).
SELECT cron.schedule('heymey-engagement-refresh', '30,40,50 20 * * *', $$SELECT public.heymey_run_job('engagement-refresh')$$);
SELECT cron.schedule('heymey-engagement-refresh-2', '0,10,20 21 * * *', $$SELECT public.heymey_run_job('engagement-refresh')$$);

-- Analytics rollup: yesterday and today (IST). Hourly at :05.
SELECT cron.schedule('heymey-analytics-rollup', '5 * * * *', $$SELECT public.heymey_run_job('analytics-rollup')$$);

-- Raw analytics events older than 30 days are deleted by the existing cleanup job (heymey-cleanup).
-- Check: SELECT jobname, schedule, active FROM cron.job WHERE jobname LIKE 'heymey-%';
