-- 055: Flame Dash (R31). The daily 60-second course, one scored run per user per day, and the friends-board opt-in.
-- Safe to run again. Nothing here is personal data beyond a user id, a score and an opt-in flag.
--   FlameDashCourse : one shared course per (IST day, exam code), built on the first request and cached. It stores the right lane
--                     of every gate; the API never sends it to a client before the run is scored.
--   FlameDashRun    : one scored run per (user, day); the unique key is the replay guard and the idempotency record.
--   FlameDashPref   : the friends-board toggle. Off by default; a score shows only among mates who ALSO opted in.
BEGIN;

CREATE TABLE IF NOT EXISTS "FlameDashCourse" (
    "day" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "digest" TEXT NOT NULL,
    "gates" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "FlameDashCourse_pkey" PRIMARY KEY ("day","examCode")
);

CREATE TABLE IF NOT EXISTS "FlameDashRun" (
    "userId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "digest" TEXT NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL,
    "submittedAt" TIMESTAMP(3),
    "score" INTEGER NOT NULL DEFAULT 0,
    "correctCount" INTEGER NOT NULL DEFAULT 0,
    "totalGates" INTEGER NOT NULL DEFAULT 0,
    "bestCombo" INTEGER NOT NULL DEFAULT 0,
    "notCounted" BOOLEAN NOT NULL DEFAULT false,
    "pointsAwarded" INTEGER NOT NULL DEFAULT 0,
    "result" JSONB,
    CONSTRAINT "FlameDashRun_pkey" PRIMARY KEY ("userId","day"),
    CONSTRAINT "FlameDashRun_score_check" CHECK ("score" >= 0 AND "pointsAwarded" >= 0)
);
CREATE INDEX IF NOT EXISTS "FlameDashRun_day_examCode_score_idx" ON "FlameDashRun"("day", "examCode", "score" DESC);

CREATE TABLE IF NOT EXISTS "FlameDashPref" (
    "userId" UUID NOT NULL,
    "boardOptIn" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "FlameDashPref_pkey" PRIMARY KEY ("userId")
);

DO $$ BEGIN
  ALTER TABLE "FlameDashRun" ADD CONSTRAINT "FlameDashRun_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "FlameDashPref" ADD CONSTRAINT "FlameDashPref_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Same posture as 012: RLS on, no rights for the app roles. Only the API (service connection) reads and writes.
ALTER TABLE "FlameDashCourse" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "FlameDashRun" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "FlameDashPref" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "FlameDashCourse", "FlameDashRun", "FlameDashPref" FROM anon, authenticated;

COMMIT;

SELECT count(*) AS tables_found FROM information_schema.tables
WHERE table_schema = 'public' AND table_name IN ('FlameDashCourse','FlameDashRun','FlameDashPref'); -- expect 3
