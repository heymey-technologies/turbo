-- AI usage, budget, cache, abuse and in-flight tables (mirrors infra/supabase/sql/080; RLS is applied by 012 and 080).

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
