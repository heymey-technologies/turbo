-- Append-only log of email send attempts for Desk "Email and OTP usage" (mirrors infra/supabase/sql/083; RLS is applied by 083).

CREATE TABLE IF NOT EXISTS "EmailSendLog" (
    "id" BIGSERIAL NOT NULL,
    "sentAt" TIMESTAMP(3) NOT NULL,
    "provider" TEXT NOT NULL,
    "purpose" TEXT NOT NULL,
    "outcome" TEXT NOT NULL,
    "errorCode" TEXT,
    "mailboxHash" TEXT,

    CONSTRAINT "EmailSendLog_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "EmailSendLog_sentAt_idx" ON "EmailSendLog"("sentAt");
CREATE INDEX IF NOT EXISTS "EmailSendLog_provider_sentAt_idx" ON "EmailSendLog"("provider", "sentAt");
