-- Run once in Supabase SQL editor (production and staging). Safe to run again: every statement is idempotent.
-- Same SQL as these Prisma migrations, in order. Then mark them applied with: pnpm prisma migrate resolve --applied <name>
-- (or let `prisma migrate deploy` skip them, since the objects already exist).

-- ===== 20261129100000_studio_authors
-- BOLT-0127: Studio authorship and the reviewer's note on questions and lessons. Idempotent.
ALTER TABLE "Question" ADD COLUMN IF NOT EXISTS "createdBy" UUID;
ALTER TABLE "Question" ADD COLUMN IF NOT EXISTS "reviewNote" TEXT;
ALTER TABLE "Lesson" ADD COLUMN IF NOT EXISTS "createdBy" UUID;
ALTER TABLE "Lesson" ADD COLUMN IF NOT EXISTS "reviewNote" TEXT;
CREATE INDEX IF NOT EXISTS "Question_createdBy_status_idx" ON "Question"("createdBy", "status");
CREATE INDEX IF NOT EXISTS "Lesson_createdBy_status_idx" ON "Lesson"("createdBy", "status");

-- ===== 20261129110000_support_tickets
-- BOLT-0128: support tickets, messages and saved replies. Idempotent.
CREATE TABLE IF NOT EXISTS "Ticket" (
    "id" UUID NOT NULL,
    "number" SERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "subject" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "priority" TEXT NOT NULL DEFAULT 'normal',
    "status" TEXT NOT NULL DEFAULT 'waiting_on_us',
    "assigneeId" UUID,
    "firstReplyAt" TIMESTAMP(3),
    "solvedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Ticket_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Ticket_number_key" ON "Ticket"("number");
CREATE INDEX IF NOT EXISTS "Ticket_status_updatedAt_idx" ON "Ticket"("status", "updatedAt");
CREATE INDEX IF NOT EXISTS "Ticket_assigneeId_status_idx" ON "Ticket"("assigneeId", "status");
CREATE INDEX IF NOT EXISTS "Ticket_userId_createdAt_idx" ON "Ticket"("userId", "createdAt");

CREATE TABLE IF NOT EXISTS "TicketMessage" (
    "id" UUID NOT NULL,
    "ticketId" UUID NOT NULL,
    "authorId" UUID,
    "kind" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "TicketMessage_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "TicketMessage_ticketId_createdAt_idx" ON "TicketMessage"("ticketId", "createdAt");
DO $$ BEGIN
  ALTER TABLE "TicketMessage" ADD CONSTRAINT "TicketMessage_ticketId_fkey" FOREIGN KEY ("ticketId") REFERENCES "Ticket"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "SavedReply" (
    "id" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "createdBy" UUID,
    "usageCount" INTEGER NOT NULL DEFAULT 0,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "SavedReply_pkey" PRIMARY KEY ("id")
);

-- ===== 20261129120000_moderation
-- BOLT-0129: moderation cases, reports, sanctions and appeals. Idempotent.
CREATE TABLE IF NOT EXISTS "ModerationCase" (
    "id" UUID NOT NULL,
    "targetKind" TEXT NOT NULL,
    "targetId" TEXT NOT NULL,
    "targetUserId" UUID,
    "snapshot" TEXT NOT NULL,
    "context" JSONB,
    "squadName" TEXT,
    "status" TEXT NOT NULL DEFAULT 'waiting',
    "autoFlagged" BOOLEAN NOT NULL DEFAULT false,
    "reporterCount" INTEGER NOT NULL DEFAULT 0,
    "action" TEXT,
    "reasonShown" TEXT,
    "internalNote" TEXT,
    "decidedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "ModerationCase_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "ModerationCase_targetKind_targetId_key" ON "ModerationCase"("targetKind", "targetId");
CREATE INDEX IF NOT EXISTS "ModerationCase_status_autoFlagged_createdAt_idx" ON "ModerationCase"("status", "autoFlagged", "createdAt");
CREATE INDEX IF NOT EXISTS "ModerationCase_targetUserId_idx" ON "ModerationCase"("targetUserId");

CREATE TABLE IF NOT EXISTS "CaseReport" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "reporterId" UUID,
    "reason" TEXT NOT NULL,
    "note" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "CaseReport_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "CaseReport_caseId_reporterId_key" ON "CaseReport"("caseId", "reporterId");
DO $$ BEGIN
  ALTER TABLE "CaseReport" ADD CONSTRAINT "CaseReport_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "ModerationCase"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "Sanction" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "until" TIMESTAMP(3),
    "caseId" UUID,
    "createdBy" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "liftedAt" TIMESTAMP(3),
    "liftedBy" UUID,
    CONSTRAINT "Sanction_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "Sanction_userId_createdAt_idx" ON "Sanction"("userId", "createdAt");

CREATE TABLE IF NOT EXISTS "Appeal" (
    "id" UUID NOT NULL,
    "sanctionId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "message" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'open',
    "decidedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "note" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Appeal_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Appeal_sanctionId_key" ON "Appeal"("sanctionId");
CREATE INDEX IF NOT EXISTS "Appeal_status_createdAt_idx" ON "Appeal"("status", "createdAt");

-- ===== 20261129130000_exam_alert_drafts
-- BOLT-0130: Exam Alert drafts that need a second person to publish. Idempotent.
CREATE TABLE IF NOT EXISTS "ExamAlertDraft" (
    "id" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "officialUrl" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'waiting',
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "alertId" UUID,
    CONSTRAINT "ExamAlertDraft_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "ExamAlertDraft_status_createdAt_idx" ON "ExamAlertDraft"("status", "createdAt");

-- ===== 20261129140000_squads_focus
-- BOLT-0133/0134: squads (members, chat, nudges) and the Study Timer (sessions, planner, settings). Idempotent.
CREATE TABLE IF NOT EXISTS "Squad" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "examCode" TEXT NOT NULL,
    "district" TEXT,
    "language" TEXT NOT NULL DEFAULT 'en',
    "isOpen" BOOLEAN NOT NULL DEFAULT true,
    "inviteCode" TEXT NOT NULL,
    "capacity" INTEGER NOT NULL DEFAULT 30,
    "memberCount" INTEGER NOT NULL DEFAULT 0,
    "ownerId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Squad_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Squad_inviteCode_key" ON "Squad"("inviteCode");
CREATE INDEX IF NOT EXISTS "Squad_examCode_district_idx" ON "Squad"("examCode", "district");

CREATE TABLE IF NOT EXISTS "SquadMember" (
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "role" TEXT NOT NULL DEFAULT 'member',
    "showStudying" BOOLEAN NOT NULL DEFAULT true,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "SquadMember_pkey" PRIMARY KEY ("squadId", "userId")
);
CREATE INDEX IF NOT EXISTS "SquadMember_userId_idx" ON "SquadMember"("userId");
DO $$ BEGIN
  ALTER TABLE "SquadMember" ADD CONSTRAINT "SquadMember_squadId_fkey" FOREIGN KEY ("squadId") REFERENCES "Squad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "ChatMessage" (
    "id" UUID NOT NULL,
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "hiddenAt" TIMESTAMP(3),
    CONSTRAINT "ChatMessage_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "ChatMessage_squadId_createdAt_idx" ON "ChatMessage"("squadId", "createdAt");
DO $$ BEGIN
  ALTER TABLE "ChatMessage" ADD CONSTRAINT "ChatMessage_squadId_fkey" FOREIGN KEY ("squadId") REFERENCES "Squad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS "SquadNudge" (
    "id" UUID NOT NULL,
    "squadId" UUID NOT NULL,
    "fromUserId" UUID NOT NULL,
    "toUserId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "seenAt" TIMESTAMP(3),
    CONSTRAINT "SquadNudge_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "SquadNudge_toUserId_seenAt_idx" ON "SquadNudge"("toUserId", "seenAt");
CREATE INDEX IF NOT EXISTS "SquadNudge_fromUserId_toUserId_createdAt_idx" ON "SquadNudge"("fromUserId", "toUserId", "createdAt");

CREATE TABLE IF NOT EXISTS "FocusSession" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "subject" TEXT NOT NULL,
    "mode" TEXT NOT NULL,
    "plannedMinutes" INTEGER NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "endedAt" TIMESTAMP(3),
    "focusSeconds" INTEGER NOT NULL DEFAULT 0,
    "breakSeconds" INTEGER NOT NULL DEFAULT 0,
    "interruptions" INTEGER NOT NULL DEFAULT 0,
    "status" TEXT NOT NULL DEFAULT 'running',
    CONSTRAINT "FocusSession_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "FocusSession_userId_startedAt_idx" ON "FocusSession"("userId", "startedAt");
CREATE INDEX IF NOT EXISTS "FocusSession_status_startedAt_idx" ON "FocusSession"("status", "startedAt");

CREATE TABLE IF NOT EXISTS "StudyTask" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "subject" TEXT,
    "plannedMinutes" INTEGER,
    "done" BOOLEAN NOT NULL DEFAULT false,
    "doneAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "StudyTask_pkey" PRIMARY KEY ("id")
);
CREATE INDEX IF NOT EXISTS "StudyTask_userId_day_idx" ON "StudyTask"("userId", "day");

CREATE TABLE IF NOT EXISTS "FocusSettings" (
    "userId" UUID NOT NULL,
    "dailyGoalMinutes" INTEGER NOT NULL DEFAULT 120,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "FocusSettings_pkey" PRIMARY KEY ("userId")
);

-- ===== lock down the new tables (same as 03_security.sql): RLS on, no rights for anon / authenticated.
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', r.tablename);
  END LOOP;
END $$;

REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES    FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
