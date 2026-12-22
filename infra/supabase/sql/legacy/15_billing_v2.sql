-- 15: billing v2 (plan v2 §7): UPI Autopay subscriptions, the extra-tracks add-on, online seat plans, institutions-sweep.
-- Run after 14 (and after 11, which defines public.heymey_run_job). Safe to run again: every step checks first, seed rows
-- never overwrite what Desk has changed, and only the schedule below is replaced. No secret is written in this file.
-- The domain test billing-subscriptions.spec.ts checks the product rows match RECURRING_SEED in catalogue.ts.

-- Enum values (Prisma enums). Added outside any use in this file, so they work inside one transaction too.
ALTER TYPE "EntitlementKind" ADD VALUE IF NOT EXISTS 'track_addon';
ALTER TYPE "SeatPlanStatus" ADD VALUE IF NOT EXISTS 'pending' BEFORE 'active';

-- Product: recurring kinds and the cached Razorpay plan id (created through the Plans API on first sale).
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "razorpayPlanId" TEXT;
ALTER TABLE "Product" DROP CONSTRAINT IF EXISTS "Product_kind_check";
ALTER TABLE "Product" ADD CONSTRAINT "Product_kind_check" CHECK ("kind" IN ('pro', 'exam_pass', 'sparks', 'pro_sub', 'track_addon'));

-- Subscription: one row per Razorpay subscription. The webhook is the source of truth; charges are Purchase rows.
CREATE TABLE IF NOT EXISTS "Subscription" (
  "id"                     UUID         NOT NULL,
  "userId"                 UUID         NOT NULL,
  "productId"              TEXT         NOT NULL,
  "razorpaySubscriptionId" TEXT         NOT NULL,
  "status"                 TEXT         NOT NULL,
  "amountPaise"            INTEGER      NOT NULL,
  "currentPeriodEnd"       TIMESTAMP(3),
  "nextChargeAt"           TIMESTAMP(3),
  "cancelAtCycleEnd"       BOOLEAN      NOT NULL DEFAULT false,
  "createdAt"              TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt"              TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Subscription_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Subscription_amount_check" CHECK ("amountPaise" > 0)
);
CREATE UNIQUE INDEX IF NOT EXISTS "Subscription_razorpaySubscriptionId_key" ON "Subscription"("razorpaySubscriptionId");
CREATE INDEX IF NOT EXISTS "Subscription_userId_idx" ON "Subscription"("userId");
CREATE INDEX IF NOT EXISTS "Subscription_status_updatedAt_idx" ON "Subscription"("status", "updatedAt");
ALTER TABLE "Subscription" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "Subscription" FROM anon, authenticated;

-- One online seat plan per Razorpay order.
CREATE UNIQUE INDEX IF NOT EXISTS "SeatPlan_razorpay_order" ON "SeatPlan" ("paymentRef") WHERE "paidVia" = 'razorpay';

-- Recurring products. Pro autopay mirrors the prepaid Pro prices (founder to confirm in Desk). The add-on is seeded OFF:
-- turn it on in Desk together with the setting billing.track_addon_required = 1, never one without the other.
INSERT INTO "Product" ("id", "kind", "title", "description", "pricePaise", "days", "sparks", "badge", "sortOrder", "active") VALUES
  ('pro_sub_1m', 'pro_sub', 'Pro monthly, auto-renew', 'Everything in Pro. Renews every month by UPI Autopay or card until you stop it. Stop any time in one tap.', 14900, 30, NULL, NULL, 15, true),
  ('pro_sub_3m', 'pro_sub', 'Pro every 3 months, auto-renew', 'Everything in Pro. Renews every 3 months by UPI Autopay or card until you stop it.', 39900, 90, NULL, NULL, 25, true),
  ('pro_sub_12m', 'pro_sub', 'Pro yearly, auto-renew', 'Everything in Pro. Renews every year by UPI Autopay or card until you stop it.', 99900, 365, NULL, NULL, 35, true),
  ('track_addon_1m', 'track_addon', 'Extra tracks add-on', 'Pro readiness bars and trend on your 2nd and 3rd track, not only your main one. Renews monthly until you stop it.', 4900, 30, NULL, NULL, 45, false)
ON CONFLICT ("id") DO NOTHING;

INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.autopay_enabled',         '1'),
  ('billing.track_addon_required',    '0'),
  ('ai.lesson_drafts_enabled',        '0'),
  ('papers.publish_figures',          '0'),
  ('institutions.max_checkout_paise', '50000000'),
  ('billing.pre_debit_notice',        '"Before each auto-renew charge, your bank or UPI app sends you a pre-debit notice at least 24 hours ahead with the amount and date. Stop auto-renew here any time; the time you have paid for stays."')
ON CONFLICT ("key") DO NOTHING;

-- institutions-sweep: seats of plans that ended or were cancelled end, and their Pro with them.
-- 03:20 IST, and again 5 minutes later in case the first call stopped at its budget.
DO $$
BEGIN
  IF to_regprocedure('public.heymey_run_job(text)') IS NULL THEN
    RAISE EXCEPTION 'Run 11_cron_jobs.sql first: public.heymey_run_job is missing';
  END IF;
END $$;

SELECT cron.unschedule(jobname) FROM cron.job WHERE jobname = 'heymey-institutions-sweep';
SELECT cron.schedule('heymey-institutions-sweep', '50,55 21 * * *', $$SELECT public.heymey_run_job('institutions-sweep')$$);

-- Check: SELECT jobname, schedule, active FROM cron.job WHERE jobname = 'heymey-institutions-sweep';
-- Note: file 11 removes every "heymey-%" schedule when it is run, so after re-running 11, run 12 and this file again.
