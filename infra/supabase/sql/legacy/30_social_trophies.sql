-- r22 social + trophies: follower lists, the in-app inbox, a social alert switch and the trophy catalogue.
-- Idempotent: safe to run again. The same statements live in packages/db/prisma/migrations/20261202000000_social_trophies.

-- Follower and following lists page newest first.
CREATE INDEX IF NOT EXISTS "Follow_followeeId_createdAt_idx" ON "Follow"("followeeId", "createdAt");
CREATE INDEX IF NOT EXISTS "Follow_followerId_createdAt_idx" ON "Follow"("followerId", "createdAt");
DROP INDEX IF EXISTS "Follow_followeeId_idx";

-- In-app inbox (new follower, ...). dedupeKey keeps each event to one row.
CREATE TABLE IF NOT EXISTS "UserNotice" (
  "id" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "kind" TEXT NOT NULL,
  "actorId" UUID,
  "title" TEXT NOT NULL,
  "body" TEXT NOT NULL,
  "dedupeKey" TEXT NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "readAt" TIMESTAMP(3),
  CONSTRAINT "UserNotice_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "UserNotice_dedupeKey_key" ON "UserNotice"("dedupeKey");
CREATE INDEX IF NOT EXISTS "UserNotice_userId_createdAt_idx" ON "UserNotice"("userId", "createdAt");
CREATE INDEX IF NOT EXISTS "UserNotice_actorId_idx" ON "UserNotice"("actorId");
ALTER TABLE "UserNotice" ENABLE ROW LEVEL SECURITY;

-- Alert settings: a switch for new-follower pushes.
ALTER TABLE "AlertPreference" ADD COLUMN IF NOT EXISTS "socialAlerts" BOOLEAN NOT NULL DEFAULT true;

-- Trophies: the catalogue is data; unlocks stay in "UserTrophy".
CREATE TABLE IF NOT EXISTS "TrophyDef" (
  "code" TEXT NOT NULL,
  "title" TEXT NOT NULL,
  "description" TEXT NOT NULL,
  "hint" TEXT NOT NULL,
  "tier" TEXT NOT NULL,
  "criteria" TEXT NOT NULL,
  "threshold" INTEGER NOT NULL,
  "rewardPoints" INTEGER NOT NULL DEFAULT 0,
  "sortOrder" INTEGER NOT NULL DEFAULT 0,
  "active" BOOLEAN NOT NULL DEFAULT true,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "TrophyDef_pkey" PRIMARY KEY ("code")
);
ALTER TABLE "TrophyDef" ENABLE ROW LEVEL SECURITY;

CREATE TABLE IF NOT EXISTS "UserMetric" (
  "userId" UUID NOT NULL,
  "key" TEXT NOT NULL,
  "value" INTEGER NOT NULL,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "UserMetric_pkey" PRIMARY KEY ("userId", "key")
);
ALTER TABLE "UserMetric" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "UserTrophy" ADD COLUMN IF NOT EXISTS "celebratedAt" TIMESTAMP(3);
-- Trophies earned before this release were already visible in the app; do not celebrate them again.
UPDATE "UserTrophy" SET "celebratedAt" = "earnedAt" WHERE "celebratedAt" IS NULL AND "earnedAt" < TIMESTAMP '2026-12-02 00:00:00';

-- The starting catalogue. Staff may change titles, thresholds and rewards later; existing rows are never overwritten.
INSERT INTO "TrophyDef" ("code", "title", "description", "hint", "tier", "criteria", "threshold", "rewardPoints", "sortOrder") VALUES
  ('first_lamp',      'First lamp lit',        'You lit your first lamp on the Study Map.',           'Pass a Lit check on any topic.',                          'bronze', 'lamps_lit',         1,  10,  10),
  ('first_gold',      'First Gold',            'A lamp of yours turned Gold.',                        'Keep a lit topic steady until it earns Gold.',            'silver', 'gold_lamps',        1,  25,  20),
  ('subject_lit',     'A whole subject lit',   'Every lamp in one subject is lit.',                   'Light every topic of one subject.',                       'silver', 'event',             1,  25,  30),
  ('first_mock',      'First mock finished',   'You finished a mock in the Exam Hall.',               'Answer at least one question in a mock and submit it.',   'bronze', 'mocks_finished',    1,  10,  40),
  ('five_study_days', 'Five study days',       'You studied on five different days.',                 'Study on five different days. They need not be in a row.', 'bronze', 'study_days',        5,  15,  50),
  ('study_days_7',    'A week of study',       'You studied on seven different days.',                'Study on seven different days.',                          'silver', 'study_days',        7,  20,  55),
  ('study_days_30',   'Thirty study days',     'You studied on thirty different days.',               'Study on thirty different days.',                         'gold',   'study_days',        30, 60,  58),
  ('lamps_10',        'Ten lamps lit',         'Ten lamps are lit on your Study Map.',                'Light ten topics.',                                       'silver', 'lamps_lit',         10, 25,  60),
  ('lamps_50',        'Fifty lamps lit',       'Fifty lamps are lit on your Study Map.',              'Light fifty topics.',                                     'gold',   'lamps_lit',         50, 50,  65),
  ('mocks_5',         'Five mocks finished',   'You finished five mocks.',                            'Finish five mocks.',                                      'silver', 'mocks_finished',    5,  25,  70),
  ('mock_score_60',   'A mock above 60%',      'You scored 60% or more in a mock.',                   'Score 60% or more in one mock.',                          'silver', 'best_mock_percent', 60, 25,  75),
  ('mock_score_80',   'A mock above 80%',      'You scored 80% or more in a mock.',                   'Score 80% or more in one mock.',                          'gold',   'best_mock_percent', 80, 50,  78),
  ('level_5',         'Level 5',               'You reached level 5.',                                'Earn XP from lessons, checks and mocks.',                 'silver', 'level',             5,  25,  80),
  ('first_post',      'First post',            'You shared your first post with other learners.',     'Write a post in the feed.',                               'bronze', 'posts',             1,  10,  90),
  ('followers_10',    'Ten followers',         'Ten learners follow you.',                            'Share useful posts. Learners choose to follow you.',      'silver', 'followers',         10, 25,  95),
  ('followers_50',    'Fifty followers',       'Fifty learners follow you.',                          'Share useful posts. Learners choose to follow you.',      'gold',   'followers',         50, 50,  98),
  ('first_referral',  'First friend invited',  'A friend you invited has started studying.',          'Invite a friend. It counts once they have studied on a few days.', 'bronze', 'referrals',  1,  20,  100),
  ('referrals_5',     'Five friends invited',  'Five friends you invited have started studying.',     'Invite friends who then study on a few days.',            'gold',   'referrals',         5,  50,  105),
  ('expo_challenge',  'Expo Challenge finished', 'You finished the Expo Challenge.',                  'Finish the Expo Challenge at the stall.',                 'bronze', 'event',             1,  0,   110)
ON CONFLICT ("code") DO NOTHING;
