-- r22 Desk content bolt: source facts, paper review trail, Desk notices and tours. Safe to run again.
ALTER TABLE "Source" ADD COLUMN IF NOT EXISTS "answerKeySource" TEXT;
ALTER TABLE "Source" ADD COLUMN IF NOT EXISTS "retrievedAt" TIMESTAMP(3);

ALTER TABLE "PastPaper" ADD COLUMN IF NOT EXISTS "reviewedBy" UUID;
ALTER TABLE "PastPaper" ADD COLUMN IF NOT EXISTS "reviewedAt" TIMESTAMP(3);

CREATE TABLE IF NOT EXISTS "DeskNotification" (
  "id" UUID NOT NULL,
  "dedupeKey" TEXT NOT NULL,
  "type" TEXT NOT NULL,
  "title" TEXT NOT NULL,
  "body" TEXT NOT NULL,
  "section" TEXT NOT NULL,
  "count" INTEGER NOT NULL DEFAULT 0,
  "roles" TEXT[],
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "DeskNotification_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "DeskNotification_dedupeKey_key" ON "DeskNotification"("dedupeKey");
CREATE INDEX IF NOT EXISTS "DeskNotification_createdAt_idx" ON "DeskNotification"("createdAt");
CREATE INDEX IF NOT EXISTS "DeskNotification_type_createdAt_idx" ON "DeskNotification"("type", "createdAt");

CREATE TABLE IF NOT EXISTS "DeskNotificationRead" (
  "userId" UUID NOT NULL,
  "notificationId" UUID NOT NULL,
  "readAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "DeskNotificationRead_pkey" PRIMARY KEY ("userId", "notificationId")
);
CREATE INDEX IF NOT EXISTS "DeskNotificationRead_userId_idx" ON "DeskNotificationRead"("userId");

CREATE TABLE IF NOT EXISTS "DeskTourSeen" (
  "userId" UUID NOT NULL,
  "tour" TEXT NOT NULL,
  "seenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "DeskTourSeen_pkey" PRIMARY KEY ("userId", "tour")
);
