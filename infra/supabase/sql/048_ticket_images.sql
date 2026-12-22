-- 048_ticket_images: photos attached to Help requests (same DDL as 007, for projects that already ran 007).
-- Safe to run again. Run 047 (bucket) first, then this, then 012 again (RLS on the new table).
BEGIN;

CREATE TABLE IF NOT EXISTS "TicketImage" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "ticketId" UUID,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TicketImage_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX IF NOT EXISTS "TicketImage_path_key" ON "TicketImage"("path");
CREATE INDEX IF NOT EXISTS "TicketImage_ticketId_idx" ON "TicketImage"("ticketId");
CREATE INDEX IF NOT EXISTS "TicketImage_userId_createdAt_idx" ON "TicketImage"("userId", "createdAt");

COMMIT;

SELECT '048_ticket_images' AS file, to_regclass('public."TicketImage"') IS NOT NULL AS table_exists;
