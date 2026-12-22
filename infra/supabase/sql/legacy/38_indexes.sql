-- 38_indexes.sql (R22): index for the one hot query the 60-second badge poll runs without one. Idempotent.
-- The unread notice count filters by user and unread state (prisma-notifications.ts, unreadNotices).
-- Mirrored as the Prisma migration 20261203100000_hot_indexes and as @@index in notifications.prisma.
CREATE INDEX IF NOT EXISTS "UserNotice_userId_readAt_idx" ON "UserNotice"("userId", "readAt");
