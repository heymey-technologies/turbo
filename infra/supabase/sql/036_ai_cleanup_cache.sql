-- 036: tables for the AI question clean-up (services/papers/app/cleanup.py). Safe to run more than once.
--   AiVerdictCache  one verdict per content hash, so the same question is never judged twice
--   AiUsageDay      tokens used per UTC day and model: the cost log and the daily budget check
-- Setting `ai.daily_token_budget` caps tokens per UTC day (env AI_DAILY_TOKEN_BUDGET overrides it). 0 switches the model step off.
-- No personal data is stored: only question text hashes, verdicts and counters.
CREATE TABLE IF NOT EXISTS "AiVerdictCache" (
  "key" TEXT PRIMARY KEY,
  "verdict" JSONB NOT NULL,
  "model" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "AiUsageDay" (
  "day" DATE NOT NULL,
  "model" TEXT NOT NULL,
  "promptTokens" BIGINT NOT NULL DEFAULT 0,
  "completionTokens" BIGINT NOT NULL DEFAULT 0,
  "calls" INTEGER NOT NULL DEFAULT 0,
  CONSTRAINT "AiUsageDay_pkey" PRIMARY KEY ("day", "model")
);

ALTER TABLE "AiVerdictCache" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "AiUsageDay" ENABLE ROW LEVEL SECURITY;

INSERT INTO "Setting" ("key", "value") VALUES ('ai.daily_token_budget', '200000') ON CONFLICT ("key") DO NOTHING;
