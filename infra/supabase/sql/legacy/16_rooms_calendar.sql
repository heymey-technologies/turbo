-- Cam study rooms and calendar subscription feed (ADR 0016). From prisma migrate diff, made idempotent.
-- Run in the Supabase SQL editor AFTER a fresh backup (staging first). Safe to run twice.

-- CreateTable
CREATE TABLE IF NOT EXISTS "Room" (
    "id" UUID NOT NULL,
    "ownerId" UUID NOT NULL,
    "squadId" UUID,
    "title" TEXT NOT NULL,
    "maxPeople" INTEGER NOT NULL DEFAULT 6,
    "inviteCode" TEXT,
    "status" TEXT NOT NULL DEFAULT 'open',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "closedAt" TIMESTAMP(3),
    "closedBy" TEXT,

    CONSTRAINT "Room_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "RoomPeer" (
    "roomId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "leftAt" TIMESTAMP(3),
    "removed" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "RoomPeer_pkey" PRIMARY KEY ("roomId","userId")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "RoomSignal" (
    "id" UUID NOT NULL,
    "roomId" UUID NOT NULL,
    "fromUserId" UUID NOT NULL,
    "toUserId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "payload" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "consumedAt" TIMESTAMP(3),

    CONSTRAINT "RoomSignal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE IF NOT EXISTS "CalendarFeed" (
    "userId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CalendarFeed_pkey" PRIMARY KEY ("userId")
);

-- CreateIndex
CREATE UNIQUE INDEX IF NOT EXISTS "Room_inviteCode_key" ON "Room"("inviteCode");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "Room_status_endsAt_idx" ON "Room"("status", "endsAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "Room_squadId_status_idx" ON "Room"("squadId", "status");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "RoomPeer_userId_leftAt_idx" ON "RoomPeer"("userId", "leftAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "RoomSignal_roomId_toUserId_createdAt_idx" ON "RoomSignal"("roomId", "toUserId", "createdAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "RoomSignal_roomId_fromUserId_createdAt_idx" ON "RoomSignal"("roomId", "fromUserId", "createdAt");

-- CreateIndex
CREATE INDEX IF NOT EXISTS "RoomSignal_createdAt_idx" ON "RoomSignal"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX IF NOT EXISTS "CalendarFeed_tokenHash_key" ON "CalendarFeed"("tokenHash");


-- Row-level security: the API uses the service role; the public anon key must see nothing (signalling text, feed token hashes).
DO $$ DECLARE t text; BEGIN
  FOR t IN SELECT unnest(ARRAY['Room','RoomPeer','RoomSignal','CalendarFeed']) LOOP
    IF to_regclass(format('public.%I', t)) IS NOT NULL THEN EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t); END IF;
  END LOOP;
END $$;
REVOKE ALL ON "Room", "RoomPeer", "RoomSignal", "CalendarFeed" FROM anon, authenticated;

-- Settings (the code defaults apply even without these rows; the rows let Desk show and edit them). In Desk, `rooms.stun_urls` (comma separated, default
-- Google and Cloudflare public STUN) and, optionally, `rooms.turn_url`, `rooms.turn_username`, `rooms.turn_credential`
-- (blank by default; a TURN relay is only needed for strict NATs and is not free).
INSERT INTO "Setting" ("key", "value") VALUES
  ('rooms.stun_urls',       '"stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302,stun:stun.cloudflare.com:3478"'),
  ('rooms.turn_url',        '""'),
  ('rooms.turn_username',   '""'),
  ('rooms.turn_credential', '""')
ON CONFLICT ("key") DO NOTHING;
