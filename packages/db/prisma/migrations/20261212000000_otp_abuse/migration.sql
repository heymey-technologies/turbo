-- Blocks and refusal log for abuse of the email-code request (mirrors infra/supabase/sql/082; RLS is applied by 082).

CREATE TABLE IF NOT EXISTS "OtpAbuseBlock" (
    "subject" TEXT NOT NULL,
    "strikes" INTEGER NOT NULL DEFAULT 0,
    "blockedUntil" TIMESTAMP(3),
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "OtpAbuseBlock_pkey" PRIMARY KEY ("subject")
);

CREATE INDEX IF NOT EXISTS "OtpAbuseBlock_blockedUntil_idx" ON "OtpAbuseBlock"("blockedUntil");
CREATE INDEX IF NOT EXISTS "OtpAbuseBlock_updatedAt_idx" ON "OtpAbuseBlock"("updatedAt");

CREATE TABLE IF NOT EXISTS "OtpAbuseEvent" (
    "id" BIGSERIAL NOT NULL,
    "at" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "subjectKind" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "country" TEXT,

    CONSTRAINT "OtpAbuseEvent_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "OtpAbuseEvent_at_idx" ON "OtpAbuseEvent"("at");
CREATE INDEX IF NOT EXISTS "OtpAbuseEvent_reason_at_idx" ON "OtpAbuseEvent"("reason", "at");
