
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

