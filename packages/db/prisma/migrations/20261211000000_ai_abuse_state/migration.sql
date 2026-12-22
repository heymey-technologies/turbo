-- Shared AI abuse-detection counters (mirrors infra/supabase/sql/081; RLS is applied by 081).

CREATE TABLE IF NOT EXISTS "AiAbuseState" (
    "subjectId" TEXT NOT NULL,
    "state" JSONB NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseState_pkey" PRIMARY KEY ("subjectId")
);

CREATE INDEX IF NOT EXISTS "AiAbuseState_expiresAt_idx" ON "AiAbuseState"("expiresAt");
