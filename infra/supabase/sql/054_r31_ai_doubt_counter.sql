-- 054_r31_ai_doubt_counter: daily counter for AI doubt help (free 3 a day, Pro 25; Desk settings limits.ai_doubt_free and
-- limits.ai_doubt_pro). One row per learner per IST day, no personal data beyond the account id. The AI doubt route is not built
-- yet; this table lets it enforce its limit from day one. Rows older than 14 days are cleaned by the nightly cleanup.
-- Safe to run again. Run after 002.

BEGIN;

CREATE TABLE IF NOT EXISTS "AiDoubtDay" (
  "userId" UUID NOT NULL,
  "istDay" TEXT NOT NULL,
  "used" INTEGER NOT NULL DEFAULT 0,
  CONSTRAINT "AiDoubtDay_pkey" PRIMARY KEY ("userId", "istDay")
);

ALTER TABLE "AiDoubtDay" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "AiDoubtDay" FROM anon, authenticated;
  END IF;
END $$;

-- Verification: expect 1 and 0 (the table exists and starts empty).
SELECT
  (SELECT count(*) FROM information_schema.tables WHERE table_name = 'AiDoubtDay') AS table_exists,
  (SELECT count(*) FROM "AiDoubtDay") AS rows;

COMMIT;
