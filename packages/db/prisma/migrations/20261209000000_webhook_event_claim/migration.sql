-- Webhook event claim state (mirrors infra/supabase/sql/079).

ALTER TABLE "WebhookEvent" ADD COLUMN IF NOT EXISTS "status" TEXT NOT NULL DEFAULT 'done';
ALTER TABLE "WebhookEvent" ADD COLUMN IF NOT EXISTS "leaseUntil" TIMESTAMP(3);
