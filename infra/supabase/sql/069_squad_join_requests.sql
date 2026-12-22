-- 069_squad_join_requests: requests to join a squad that is not open. Run after the squads tables. Safe to run again.
BEGIN;

CREATE TABLE IF NOT EXISTS "SquadJoinRequest" (
  "squadId"   uuid NOT NULL,
  "userId"    uuid NOT NULL,
  "status"    text NOT NULL DEFAULT 'pending',
  "createdAt" timestamptz NOT NULL DEFAULT now(),
  "decidedAt" timestamptz,
  PRIMARY KEY ("squadId", "userId"),
  CONSTRAINT "SquadJoinRequest_status_check" CHECK ("status" IN ('pending', 'accepted', 'rejected'))
);
CREATE INDEX IF NOT EXISTS "SquadJoinRequest_squadId_status_idx" ON "SquadJoinRequest" ("squadId", "status");
ALTER TABLE "SquadJoinRequest" ENABLE ROW LEVEL SECURITY;

COMMIT;
