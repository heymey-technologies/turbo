-- 080_ai_usage_budget: AI guard layer persistence (Thoon). Safe to run again. Run after 079; no other file has to run first.
-- Run it BEFORE deploying the API that wires the AI guard layer (the API reads and writes these tables).
--
-- Serverless instances share no memory, so the AI gateway's counters, cache and abuse state live here (no Valkey):
--   "AiUsageDaily"    tokens, cost and request counts per UTC day, feature, model and pseudonym (HMAC of the user id,
--                     never the id, an email or any prompt text). Kept 90 days.
--   "AiBudgetCounter" budget and plan-limit counters. One atomic statement adds and checks the limit.
--   "AiAnswerCache"   answers to SHARED prompts (explanations, verifications). Never a learner's question.
--   "AiAbuseBlock"    a throttled or blocked pseudonym with the end time and a reason code.
--   "AiInFlightRun"   running agent loops, with a lease so a crashed run frees its slot.
-- Row Level Security is ON and anon and authenticated get no rights: the Data API stays shut, only the API's server role
-- reads and writes. The daily `cleanup` job removes expired rows. The account erasure job deletes a person's rows.

BEGIN;

CREATE TABLE IF NOT EXISTS "AiUsageDaily" (
    "day" TEXT NOT NULL,
    "task" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL DEFAULT '',
    "inputTokens" BIGINT NOT NULL DEFAULT 0,
    "outputTokens" BIGINT NOT NULL DEFAULT 0,
    "costMicroUsd" BIGINT NOT NULL DEFAULT 0,
    "requests" INTEGER NOT NULL DEFAULT 0,
    "failures" INTEGER NOT NULL DEFAULT 0,
    "cached" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "AiUsageDaily_pkey" PRIMARY KEY ("day","task","model","subjectId")
);

CREATE TABLE IF NOT EXISTS "AiBudgetCounter" (
    "key" TEXT NOT NULL,
    "scope" TEXT NOT NULL,
    "period" TEXT NOT NULL,
    "unit" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL DEFAULT '',
    "used" BIGINT NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiBudgetCounter_pkey" PRIMARY KEY ("key")
);

CREATE TABLE IF NOT EXISTS "AiAnswerCache" (
    "cacheKey" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAnswerCache_pkey" PRIMARY KEY ("cacheKey")
);

CREATE TABLE IF NOT EXISTS "AiAbuseBlock" (
    "subjectId" TEXT NOT NULL,
    "until" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseBlock_pkey" PRIMARY KEY ("subjectId")
);

CREATE TABLE IF NOT EXISTS "AiInFlightRun" (
    "runId" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL,
    "leaseUntil" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiInFlightRun_pkey" PRIMARY KEY ("runId")
);

CREATE INDEX IF NOT EXISTS "AiUsageDaily_subjectId_idx" ON "AiUsageDaily"("subjectId");
CREATE INDEX IF NOT EXISTS "AiBudgetCounter_expiresAt_idx" ON "AiBudgetCounter"("expiresAt");
CREATE INDEX IF NOT EXISTS "AiBudgetCounter_subjectId_idx" ON "AiBudgetCounter"("subjectId");
CREATE INDEX IF NOT EXISTS "AiAnswerCache_expiresAt_idx" ON "AiAnswerCache"("expiresAt");
CREATE INDEX IF NOT EXISTS "AiAbuseBlock_until_idx" ON "AiAbuseBlock"("until");
CREATE INDEX IF NOT EXISTS "AiInFlightRun_subjectId_leaseUntil_idx" ON "AiInFlightRun"("subjectId", "leaseUntil");
CREATE INDEX IF NOT EXISTS "AiInFlightRun_leaseUntil_idx" ON "AiInFlightRun"("leaseUntil");

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
      EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', t);
    END IF;
  END LOOP;
END $$;

COMMIT;

-- Verify: tables 5, tables_without_rls 0 (for these five), client_grants 0 (NULL off Supabase).
SELECT '080_ai_usage_budget' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename IN ('AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun')) AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename IN ('AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun')) AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name IN ('AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun')) AS client_grants;
