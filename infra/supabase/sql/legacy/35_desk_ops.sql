-- r22 Desk operations: audit hardening, role permissions, staff disable, refunds, institution invites, seasonal challenges.
-- Safe to run again. Applied to staging and production by the migration of the same name; keep both in step.

-- 1. Audit log: richer rows and append-only guarantees.
ALTER TABLE "AuditLog" ADD COLUMN IF NOT EXISTS "ipHash" TEXT;
ALTER TABLE "AuditLog" ADD COLUMN IF NOT EXISTS "userAgent" TEXT;
ALTER TABLE "AuditLog" ADD COLUMN IF NOT EXISTS "severity" TEXT NOT NULL DEFAULT 'info';
ALTER TABLE "AuditLog" ADD COLUMN IF NOT EXISTS "entityType" TEXT;
ALTER TABLE "AuditLog" ADD COLUMN IF NOT EXISTS "entityId" TEXT;
CREATE INDEX IF NOT EXISTS "AuditLog_entityType_entityId_idx" ON "AuditLog"("entityType", "entityId");
CREATE INDEX IF NOT EXISTS "AuditLog_severity_at_idx" ON "AuditLog"("severity", "at");

-- Rows are never changed or removed. Retention: kept for the life of the product; any archive is a dump taken by the
-- nightly backup, never a delete here.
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

-- 2. Role permissions and disabled staff.
CREATE TABLE IF NOT EXISTS "RolePermission" (
  "role" "Role" NOT NULL,
  "permission" TEXT NOT NULL,
  "updatedBy" UUID,
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "RolePermission_pkey" PRIMARY KEY ("role", "permission")
);
CREATE TABLE IF NOT EXISTS "StaffAccess" (
  "userId" UUID NOT NULL,
  "disabledAt" TIMESTAMP(3) NOT NULL,
  "disabledBy" UUID NOT NULL,
  "reason" TEXT,
  CONSTRAINT "StaffAccess_pkey" PRIMARY KEY ("userId")
);
INSERT INTO "RolePermission" ("role", "permission") VALUES
  ('SUPPORT_AGENT', 'support.tickets'), ('SUPPORT_AGENT', 'codes.redeem'),
  ('MODERATOR', 'moderation.queue'), ('MODERATOR', 'feed.moderate'),
  ('REVIEWER', 'review.queue'), ('REVIEWER', 'papers.review'),
  ('PUBLISHER', 'studio.edit'), ('PUBLISHER', 'review.queue'), ('PUBLISHER', 'challenges.questions'),
  ('CREATOR', 'studio.edit'),
  ('OPS', 'ops.alerts'), ('OPS', 'ops.flags'), ('OPS', 'growth.view'), ('OPS', 'tracks.edit'), ('OPS', 'codes.redeem'),
  ('OPS', 'challenges.manage'), ('OPS', 'challenges.questions'),
  ('FINANCE', 'finance.view'), ('FINANCE', 'finance.export'), ('FINANCE', 'finance.refund'), ('FINANCE', 'growth.view'),
  ('INSTITUTION_ADMIN', 'institutions.own'),
  ('ADMIN', 'support.tickets'), ('ADMIN', 'moderation.queue'), ('ADMIN', 'feed.moderate'), ('ADMIN', 'review.queue'),
  ('ADMIN', 'papers.review'), ('ADMIN', 'studio.edit'), ('ADMIN', 'ops.alerts'), ('ADMIN', 'ops.flags'),
  ('ADMIN', 'growth.view'), ('ADMIN', 'tracks.edit'), ('ADMIN', 'finance.view'), ('ADMIN', 'finance.export'),
  ('ADMIN', 'finance.refund'), ('ADMIN', 'institutions.manage'), ('ADMIN', 'institutions.own'),
  ('ADMIN', 'staff.manage'), ('ADMIN', 'audit.view'), ('ADMIN', 'audit.export'), ('ADMIN', 'codes.redeem'),
  ('ADMIN', 'challenges.manage'), ('ADMIN', 'challenges.questions')
ON CONFLICT DO NOTHING;

-- 3. Refunds asked of Razorpay by staff.
CREATE TABLE IF NOT EXISTS "Refund" (
  "id" UUID NOT NULL,
  "purchaseId" UUID NOT NULL,
  "razorpayRefundId" TEXT,
  "amountPaise" INTEGER NOT NULL,
  "reason" TEXT NOT NULL,
  "note" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'requested',
  "error" TEXT,
  "requestedBy" UUID NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Refund_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "Refund_purchaseId_idx" ON "Refund"("purchaseId");
CREATE INDEX IF NOT EXISTS "Refund_status_createdAt_idx" ON "Refund"("status", "createdAt");

-- 4. Institution invitations (only a hash of the link token is kept).
CREATE TABLE IF NOT EXISTS "InstitutionInvite" (
  "id" UUID NOT NULL,
  "institutionId" UUID NOT NULL,
  "email" TEXT NOT NULL,
  "contactName" TEXT,
  "role" TEXT NOT NULL,
  "tokenHash" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'invited',
  "invitedBy" UUID NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "expiresAt" TIMESTAMP(3) NOT NULL,
  "lastSentAt" TIMESTAMP(3),
  "sendCount" INTEGER NOT NULL DEFAULT 1,
  "acceptedAt" TIMESTAMP(3),
  "acceptedBy" UUID,
  CONSTRAINT "InstitutionInvite_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "InstitutionInvite_tokenHash_key" ON "InstitutionInvite"("tokenHash");
CREATE INDEX IF NOT EXISTS "InstitutionInvite_institutionId_status_idx" ON "InstitutionInvite"("institutionId", "status");
CREATE INDEX IF NOT EXISTS "InstitutionInvite_email_status_idx" ON "InstitutionInvite"("email", "status");

-- 5. Seasonal challenges. The existing Expo Challenge becomes the first season.
CREATE TABLE IF NOT EXISTS "Challenge" (
  "id" UUID NOT NULL,
  "slug" TEXT NOT NULL,
  "name" TEXT NOT NULL,
  "venueTag" TEXT NOT NULL,
  "setName" TEXT NOT NULL,
  "startsAt" TIMESTAMP(3) NOT NULL,
  "endsAt" TIMESTAMP(3) NOT NULL,
  "passPercent" INTEGER NOT NULL DEFAULT 60,
  "questionCount" INTEGER NOT NULL DEFAULT 10,
  "timeLimitSeconds" INTEGER NOT NULL DEFAULT 200,
  "blockScreenshots" BOOLEAN NOT NULL DEFAULT true,
  "maxLeaves" INTEGER NOT NULL DEFAULT 1,
  "codePrefix" TEXT NOT NULL,
  "status" TEXT NOT NULL DEFAULT 'draft',
  "perExamSets" BOOLEAN NOT NULL DEFAULT false,
  "createdBy" UUID,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Challenge_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Challenge_slug_key" ON "Challenge"("slug");
CREATE UNIQUE INDEX IF NOT EXISTS "Challenge_setName_key" ON "Challenge"("setName");
CREATE INDEX IF NOT EXISTS "Challenge_status_startsAt_idx" ON "Challenge"("status", "startsAt");

INSERT INTO "Challenge" ("id", "slug", "name", "venueTag", "setName", "startsAt", "endsAt", "passPercent", "questionCount",
  "timeLimitSeconds", "blockScreenshots", "maxLeaves", "codePrefix", "status", "perExamSets")
VALUES ('019a0000-0000-7000-8000-000000000e01', 'expo-challenge', 'Expo Challenge', 'expo', 'expo-challenge-1',
  '2026-11-27 00:00:00', '2027-12-31 00:00:00', 60, 10, 200, true, 1, 'HM', 'live', true)
ON CONFLICT DO NOTHING;

ALTER TABLE "ExpoChallenge" ADD COLUMN IF NOT EXISTS "challengeId" UUID;
UPDATE "ExpoChallenge" SET "challengeId" = '019a0000-0000-7000-8000-000000000e01' WHERE "challengeId" IS NULL;
CREATE INDEX IF NOT EXISTS "ExpoChallenge_challengeId_idx" ON "ExpoChallenge"("challengeId");

-- Sticker codes: one per person per challenge (was one per person for the whole stall).
ALTER TABLE "StickerCode" ADD COLUMN IF NOT EXISTS "id" UUID DEFAULT gen_random_uuid();
UPDATE "StickerCode" SET "id" = gen_random_uuid() WHERE "id" IS NULL;
ALTER TABLE "StickerCode" ALTER COLUMN "id" SET NOT NULL;
ALTER TABLE "StickerCode" ADD COLUMN IF NOT EXISTS "challengeId" UUID;
UPDATE "StickerCode" SET "challengeId" = '019a0000-0000-7000-8000-000000000e01' WHERE "challengeId" IS NULL;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'StickerCode_pkey' AND conrelid = '"StickerCode"'::regclass
             AND (SELECT count(*) FROM unnest(conkey)) = 1
             AND (SELECT attname FROM pg_attribute WHERE attrelid = conrelid AND attnum = conkey[1]) = 'userId') THEN
    ALTER TABLE "StickerCode" DROP CONSTRAINT "StickerCode_pkey";
    ALTER TABLE "StickerCode" ADD CONSTRAINT "StickerCode_pkey" PRIMARY KEY ("id");
  END IF;
END $$;
CREATE UNIQUE INDEX IF NOT EXISTS "StickerCode_userId_challengeId_key" ON "StickerCode"("userId", "challengeId");
