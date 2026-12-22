-- 079_webhook_event_claim: two identical Razorpay deliveries at the same instant can no longer both run. Safe to run
-- again. Run after 076. Run it BEFORE deploying the API that claims event ids (the API writes the two new columns).
--
-- "WebhookEvent" gets a state. The API now claims the event id (state 'processing', with a short lease) after the
-- signature check and before the handler runs, then marks it 'done'. A failed run deletes its claim so Razorpay's retry
-- works, and a claim whose lease ran out (the process died) can be taken over. Rows that exist today are 'done'.

BEGIN;

ALTER TABLE "WebhookEvent" ADD COLUMN IF NOT EXISTS "status" TEXT NOT NULL DEFAULT 'done';
ALTER TABLE "WebhookEvent" ADD COLUMN IF NOT EXISTS "leaseUntil" TIMESTAMP(3);

COMMIT;
