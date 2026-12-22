-- 068_product_promos: real promotions on Product (Desk Finance). Run after 021. Safe to run again.
-- A promo is real only while "listPricePaise" is above "pricePaise" and "promoEndsAt" (if set) is in the future.
-- "razorpayPlans" holds one Razorpay plan per mode and amount ("test:12900" -> plan id), so a promo price gets its
-- own plan and the normal price keeps its plan. Existing subscriptions keep the amount they were created at.
BEGIN;

ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "razorpayPlans" jsonb NOT NULL DEFAULT '{}'::jsonb;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "listPricePaise" integer;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "promoLabel" text;
ALTER TABLE "Product" ADD COLUMN IF NOT EXISTS "promoEndsAt" timestamptz;

DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Product_promo_prices_check') THEN
    ALTER TABLE "Product" ADD CONSTRAINT "Product_promo_prices_check"
      CHECK ("listPricePaise" IS NULL OR "listPricePaise" > "pricePaise");
  END IF;
END $$;

COMMIT;
