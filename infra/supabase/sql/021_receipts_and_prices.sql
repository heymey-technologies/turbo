-- 021_receipts_and_prices: brings a database built before 2 Dec 2026 up to the receipts and pricing change. A database
-- built from scratch with 001-020 already has all of this, and running it there changes nothing. Safe to run again.
--   1. Receipts replace GST invoices (HeyMey has no GSTIN): three new columns on "Invoice"; the old tax columns stay,
--      written as empty or zero from now on.
--   2. New billing settings (price note, seller registration, support email, self-serve refund rule).
--   3. Prices from docs/PRICING.md. A price is changed only while it still has the old seed value, so a price staff set
--      in Desk Finance is never overwritten. A changed recurring price clears its Razorpay plan (a plan's amount is fixed;
--      the next sale creates a new one).
BEGIN;

ALTER TABLE "Invoice" ADD COLUMN IF NOT EXISTS "paymentMethod" TEXT;
ALTER TABLE "Invoice" ADD COLUMN IF NOT EXISTS "periodStart" TIMESTAMP(3);
ALTER TABLE "Invoice" ADD COLUMN IF NOT EXISTS "periodEnd" TIMESTAMP(3);

INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.price_note',          '"The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and in the app."'),
  ('billing.seller_registration', '"MSME (Udyam) registration: UDYAM-TN-03-0218546"'),
  ('billing.support_email',       '"support@heymey.app"'),
  ('billing.refund_window_days',  '7'),
  ('billing.refund_max_mocks',    '3')
ON CONFLICT ("key") DO NOTHING;
-- No longer read by the app.
DELETE FROM "Setting" WHERE "key" IN ('billing.gst_note', 'billing.seller_gstin', 'billing.seller_address', 'billing.seller_state', 'billing.sac_code');
UPDATE "Setting" SET "value" = '"HeyMey Technologies"' WHERE "key" = 'billing.seller_name' AND "value" = '""';

UPDATE "Product" AS p
SET "pricePaise" = v.new_price,
    "razorpayPlanId" = CASE WHEN p."kind" IN ('pro_sub', 'track_addon') THEN NULL ELSE p."razorpayPlanId" END,
    "updatedAt" = now()
FROM (VALUES
  ('pro_1m', 14900, 12900), ('pro_3m', 39900, 33900), ('pro_12m', 99900, 84900), ('exam_pass', 49900, 42900),
  ('sparks_300', 7900, 6900), ('sparks_800', 19900, 16900),
  ('pro_sub_1m', 14900, 12900), ('pro_sub_3m', 39900, 33900), ('pro_sub_12m', 99900, 84900)
) AS v(id, old_price, new_price)
WHERE p."id" = v.id AND p."pricePaise" = v.old_price;

COMMIT;

-- Verification: three receipt columns, five settings, and the price list.
SELECT
  (SELECT count(*) FROM information_schema.columns WHERE table_name = 'Invoice' AND column_name IN ('paymentMethod', 'periodStart', 'periodEnd')) AS receipt_columns,
  (SELECT count(*) FROM "Setting" WHERE "key" IN ('billing.price_note', 'billing.seller_registration', 'billing.support_email', 'billing.refund_window_days', 'billing.refund_max_mocks')) AS receipt_settings,
  (SELECT string_agg("id" || '=' || "pricePaise", ', ' ORDER BY "sortOrder") FROM "Product") AS prices;
