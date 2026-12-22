-- 009_constraints_functions: what the Prisma schema cannot express. Run after 008. Safe to run again.
-- The part between the BASELINE markers is copied word for word into the Prisma baseline migration by
-- tools/gen-supabase-sql.mjs, so `prisma migrate deploy` builds the same database. Edit here, then run the tool.

BEGIN;

-- BEGIN BASELINE
-- Partial unique indexes.
CREATE UNIQUE INDEX IF NOT EXISTS "Seat_one_active_per_user" ON "Seat" ("userId") WHERE "status" = 'active';
CREATE UNIQUE INDEX IF NOT EXISTS "BatchInvite_one_live_per_batch" ON "BatchInvite" ("batchId") WHERE "revokedAt" IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS "InstitutionAdmin_one_live" ON "InstitutionAdmin" ("institutionId", "userId") WHERE "revokedAt" IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS "SeatPlan_razorpay_order" ON "SeatPlan" ("paymentRef") WHERE "paidVia" = 'razorpay';

-- Check constraints.
DO $$ BEGIN
  ALTER TABLE "Product" ADD CONSTRAINT "Product_kind_check" CHECK ("kind" IN ('pro', 'exam_pass', 'sparks', 'pro_sub', 'track_addon'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "Product" ADD CONSTRAINT "Product_price_check" CHECK ("pricePaise" BETWEEN 100 AND 10000000);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "Subscription" ADD CONSTRAINT "Subscription_amount_check" CHECK ("amountPaise" > 0);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostReaction" ADD CONSTRAINT "PostReaction_type_check"
    CHECK ("type" IN ('like', 'support', 'love', 'insightful', 'funny', 'sad'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostUpload" ADD CONSTRAINT "PostUpload_limits_check"
    CHECK ("contentType" IN ('image/jpeg', 'image/png', 'image/webp') AND "bytes" > 0 AND "bytes" <= 5242880);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "PostImage" ADD CONSTRAINT "PostImage_position_check" CHECK ("position" BETWEEN 0 AND 3);
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "Topic" ADD CONSTRAINT "Topic_level_check" CHECK ("level" IN ('basics', 'core', 'advanced', 'practice'));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- The audit log is append-only: rows are never changed or removed. Any archive is a dump taken by the nightly backup.
CREATE OR REPLACE FUNCTION audit_log_append_only() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'AuditLog is append-only' USING ERRCODE = 'restrict_violation';
END;
$$;
DROP TRIGGER IF EXISTS audit_log_no_update ON "AuditLog";
CREATE TRIGGER audit_log_no_update BEFORE UPDATE OR DELETE ON "AuditLog"
  FOR EACH ROW EXECUTE FUNCTION audit_log_append_only();
DROP TRIGGER IF EXISTS audit_log_no_truncate ON "AuditLog";
CREATE TRIGGER audit_log_no_truncate BEFORE TRUNCATE ON "AuditLog"
  FOR EACH STATEMENT EXECUTE FUNCTION audit_log_append_only();

-- A new account gets a free avatar: position (hash of the user id) mod (number of free avatars), by key order.
CREATE OR REPLACE FUNCTION hm_default_avatar_key(uid UUID) RETURNS TEXT AS $$
  SELECT "key" FROM (
    SELECT "key", row_number() OVER (ORDER BY "key") - 1 AS n, count(*) OVER () AS c
    FROM "CosmeticItem" WHERE "kind" = 'avatar' AND "active" AND "unlockRule" = 'free'
  ) a
  WHERE a.n = abs(hashtext(uid::text)::bigint) % a.c
$$ LANGUAGE sql STABLE;

CREATE OR REPLACE FUNCTION hm_user_default_avatar() RETURNS trigger AS $$
BEGIN
  IF NEW."avatarKey" IS NULL THEN
    NEW."avatarKey" := hm_default_avatar_key(NEW."id");
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS "User_default_avatar" ON "User";
CREATE TRIGGER "User_default_avatar" BEFORE INSERT ON "User"
  FOR EACH ROW EXECUTE FUNCTION hm_user_default_avatar();
-- END BASELINE

COMMIT;

-- Verify: 7 checks, 4 partial indexes, 3 triggers.
SELECT
  (SELECT count(*) FROM pg_constraint WHERE contype = 'c' AND conname IN ('Product_kind_check', 'Product_price_check',
    'Subscription_amount_check', 'PostReaction_type_check', 'PostUpload_limits_check', 'PostImage_position_check',
    'Topic_level_check')) AS checks,
  (SELECT count(*) FROM pg_indexes WHERE schemaname = 'public' AND indexname IN ('Seat_one_active_per_user',
    'BatchInvite_one_live_per_batch', 'InstitutionAdmin_one_live', 'SeatPlan_razorpay_order')) AS partial_indexes,
  (SELECT count(*) FROM pg_trigger WHERE NOT tgisinternal AND tgname IN ('audit_log_no_update', 'audit_log_no_truncate',
    'User_default_avatar')) AS triggers;
