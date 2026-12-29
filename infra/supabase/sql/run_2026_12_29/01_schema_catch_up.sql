-- 01_schema_catch_up.sql: the small table and setting files 052 to 083, joined in order (no content, no topics).
-- Run it once. Every part skips what already exists, so it is safe when some or all of them were run before.
-- Left out on purpose: 071 to 075 (content, not schema) and 077 (question clean-up; step 25 covers the priority exams).

-- ======== 052_r31_plan_limits.sql ========
-- 052_r31_plan_limits: the Free vs Pro limits as Desk settings (Admin > Settings > Plans and limits).
-- Run after 014. Safe to run again: existing rows are never overwritten, so a value changed in Desk stays.
-- What each key does: docs/r31/pro-policy.md. The same rows are in 014 for a clean rebuild.

BEGIN;

INSERT INTO "Setting" ("key", "value") VALUES
  ('limits.level_gate', '10'),
  ('limits.practice_daily_early', '30'),
  ('limits.practice_daily_later', '15'),
  ('limits.tracks_free', '1'),
  ('limits.tracks_pro', '3'),
  ('limits.free_pyq_years', '2'),
  ('limits.mistakes_free', '20'),
  ('limits.ai_doubt_free', '3'),
  ('limits.ai_doubt_pro', '30'),
  ('limits.squad_size_free', '10'),
  ('limits.squad_size_pro', '50'),
  ('limits.mocks_per_month_free', '1'),
  ('limits.stats_free_weeks', '2')
ON CONFLICT ("key") DO NOTHING;

-- Verification: expect 13.
SELECT count(*) AS limit_settings FROM "Setting" WHERE "key" LIKE 'limits.%';

COMMIT;


-- ======== 053_r31_mock_month_allowance.sql ========
-- 053_r31_mock_month_allowance: the free full mock allowance is now per exam per IST month (R31).
-- New allowance rows are keyed "M<YYYY-MM-01>:<examCode>#<n>". Old weekly rows ("W<Monday>#<n>") are left alone: they
-- never match a month key, so nothing is lost and nothing is double counted. The weekly setting is replaced by
-- limits.mocks_per_month_free. Safe to run again.

BEGIN;

INSERT INTO "Setting" ("key", "value") VALUES ('limits.mocks_per_month_free', '1')
ON CONFLICT ("key") DO NOTHING;
DELETE FROM "Setting" WHERE "key" = 'exam_hall.free_full_mocks_per_week';

-- Verification: expect 1 and 0.
SELECT
  (SELECT count(*) FROM "Setting" WHERE "key" = 'limits.mocks_per_month_free') AS monthly_setting,
  (SELECT count(*) FROM "Setting" WHERE "key" = 'exam_hall.free_full_mocks_per_week') AS old_weekly_setting;

COMMIT;


-- ======== 054_r31_ai_doubt_counter.sql ========
-- 054_r31_ai_doubt_counter: daily counter for AI doubt help (free 3 a day, Pro 25; Desk settings limits.ai_doubt_free and
-- limits.ai_doubt_pro). One row per learner per IST day, no personal data beyond the account id. The AI doubt route is not built
-- yet; this table lets it enforce its limit from day one. Rows older than 14 days are cleaned by the nightly cleanup.
-- Safe to run again. Run after 002.

BEGIN;

CREATE TABLE IF NOT EXISTS "AiDoubtDay" (
  "userId" UUID NOT NULL,
  "istDay" TEXT NOT NULL,
  "used" INTEGER NOT NULL DEFAULT 0,
  CONSTRAINT "AiDoubtDay_pkey" PRIMARY KEY ("userId", "istDay")
);

ALTER TABLE "AiDoubtDay" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON TABLE "AiDoubtDay" FROM anon, authenticated;
  END IF;
END $$;

-- Verification: expect 1 and 0 (the table exists and starts empty).
SELECT
  (SELECT count(*) FROM information_schema.tables WHERE table_name = 'AiDoubtDay') AS table_exists,
  (SELECT count(*) FROM "AiDoubtDay") AS rows;

COMMIT;


-- ======== 055_flame_dash.sql ========
-- 055: Flame Dash (R31). The daily 60-second course, one scored run per user per day, and the friends-board opt-in.
-- Safe to run again. Nothing here is personal data beyond a user id, a score and an opt-in flag.
--   FlameDashCourse : one shared course per (IST day, exam code), built on the first request and cached. It stores the right lane
--                     of every gate; the API never sends it to a client before the run is scored.
--   FlameDashRun    : one scored run per (user, day); the unique key is the replay guard and the idempotency record.
--   FlameDashPref   : the friends-board toggle. Off by default; a score shows only among mates who ALSO opted in.
BEGIN;

CREATE TABLE IF NOT EXISTS "FlameDashCourse" (
    "day" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "digest" TEXT NOT NULL,
    "gates" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "FlameDashCourse_pkey" PRIMARY KEY ("day","examCode")
);

CREATE TABLE IF NOT EXISTS "FlameDashRun" (
    "userId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "digest" TEXT NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL,
    "submittedAt" TIMESTAMP(3),
    "score" INTEGER NOT NULL DEFAULT 0,
    "correctCount" INTEGER NOT NULL DEFAULT 0,
    "totalGates" INTEGER NOT NULL DEFAULT 0,
    "bestCombo" INTEGER NOT NULL DEFAULT 0,
    "notCounted" BOOLEAN NOT NULL DEFAULT false,
    "pointsAwarded" INTEGER NOT NULL DEFAULT 0,
    "result" JSONB,
    CONSTRAINT "FlameDashRun_pkey" PRIMARY KEY ("userId","day"),
    CONSTRAINT "FlameDashRun_score_check" CHECK ("score" >= 0 AND "pointsAwarded" >= 0)
);
CREATE INDEX IF NOT EXISTS "FlameDashRun_day_examCode_score_idx" ON "FlameDashRun"("day", "examCode", "score" DESC);

CREATE TABLE IF NOT EXISTS "FlameDashPref" (
    "userId" UUID NOT NULL,
    "boardOptIn" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "FlameDashPref_pkey" PRIMARY KEY ("userId")
);

DO $$ BEGIN
  ALTER TABLE "FlameDashRun" ADD CONSTRAINT "FlameDashRun_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE "FlameDashPref" ADD CONSTRAINT "FlameDashPref_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Same posture as 012: RLS on, no rights for the app roles. Only the API (service connection) reads and writes.
ALTER TABLE "FlameDashCourse" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "FlameDashRun" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "FlameDashPref" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "FlameDashCourse", "FlameDashRun", "FlameDashPref" FROM anon, authenticated;

COMMIT;

SELECT count(*) AS tables_found FROM information_schema.tables
WHERE table_schema = 'public' AND table_name IN ('FlameDashCourse','FlameDashRun','FlameDashPref'); -- expect 3


-- ======== 056_flame_dash_settings.sql ========
-- 056: Flame Dash settings, editable in Desk (Settings). Safe to run again; existing values are kept.
-- Prizes are Points only. The code clamps finish_points to 0-50 and never awards Sparks or XP.
--   flame_dash.finish_points : Points for finishing a counted scored run (default 10)
--   flame_dash.min_gates     : fewest fitting questions needed to open a course (default 12, never below 12)
BEGIN;
INSERT INTO "Setting" ("key", "value") VALUES
  ('flame_dash.finish_points', '10'),
  ('flame_dash.min_gates',     '12')
ON CONFLICT ("key") DO NOTHING;
COMMIT;

SELECT "key", "value" FROM "Setting" WHERE "key" LIKE 'flame_dash.%' ORDER BY 1; -- expect 2 rows


-- ======== 059_cosmetic_pro_only.sql ========
-- 059_cosmetic_pro_only: a Pro-only flag on cosmetic items, used by avatar backgrounds. Safe to run again.
-- Pro items are free to learners who have Pro and are never priced, so nothing here is sold on its own (CLAUDE.md
-- section 5, rule 1). The API refuses to equip one without Pro (PRO_REQUIRED).
BEGIN;

ALTER TABLE "CosmeticItem" ADD COLUMN IF NOT EXISTS "proOnly" BOOLEAN NOT NULL DEFAULT false;

COMMIT;


-- ======== 060_seed_cosmetics_r31.sql ========
-- 060_seed_cosmetics_r31: Pro avatar backgrounds, plus higher-tier frames and skins. Run after 018 and 059.
-- Safe to run again: rows already there are kept, so staff edits in Desk survive. Backgrounds and the two Pro frames
-- are Pro-only (free unlock rule, never priced). Legendary frame is bought with Sparks only. The collection column
-- of a background names its pattern: gradient, dots, waves, aurora, rays or grid.
-- Firewall: only unlockRule = 'sparks' items are sold for money. Games may never pay one out (FW-005).
BEGIN;

INSERT INTO "CosmeticItem"
  ("key", "kind", "name", "description", "rarity", "unlockRule", "priceSparks", "collection", "palette", "sortOrder", "proOnly")
VALUES
  ('bg_warm_dawn', 'background', 'Warm dawn', 'A soft amber sky behind your picture. Part of Pro.', 'common', 'free', NULL, 'gradient', ARRAY['#FFE2B0','#F59E0B']::text[], 300, true),
  ('bg_sea_glass', 'background', 'Sea glass', 'Cool teal that fades to mint. Part of Pro.', 'common', 'free', NULL, 'gradient', ARRAY['#BFE9E0','#2E8F8A']::text[], 310, true),
  ('bg_kolam_dots', 'background', 'Kolam dots', 'A quiet grid of dots like a doorstep kolam. Part of Pro.', 'rare', 'free', NULL, 'dots', ARRAY['#FFF4E0','#B5472B']::text[], 320, true),
  ('bg_monsoon_waves', 'background', 'Monsoon waves', 'Slow blue waves. Part of Pro.', 'rare', 'free', NULL, 'waves', ARRAY['#DCEBFA','#2563A8']::text[], 330, true),
  ('bg_night_study', 'background', 'Night study', 'A deep blue sky with soft rays of lamp light. Part of Pro.', 'epic', 'free', NULL, 'rays', ARRAY['#14213D','#F5C451']::text[], 340, true),
  ('bg_aurora_ink', 'background', 'Aurora ink', 'Slow green and blue light that drifts. Part of Pro.', 'epic', 'free', NULL, 'aurora', ARRAY['#0F2A3D','#3DDC97','#4F8CFF']::text[], 350, true),
  ('frame_lamp_crown', 'frame', 'Lamp crown', 'A gold ring with a slow shine and tiny sparks. Cosmetic only.', 'legendary', 'sparks', 150, NULL, ARRAY['#B8860B','#FFE08A','#FFF6D6']::text[], 75, false),
  ('frame_pro_ember', 'frame', 'Ember ring', 'A warm glowing ring. Part of Pro.', 'epic', 'free', NULL, NULL, ARRAY['#C2410C','#FDBA74']::text[], 76, true),
  ('skin_pro_gold_flame', 'skin', 'Gold flame lamp', 'A lamp with a bright gold flame. Part of Pro.', 'epic', 'free', NULL, NULL, ARRAY['#B8860B','#FFE08A']::text[], 135, true)
ON CONFLICT ("key") DO NOTHING;

COMMIT;


-- ======== 064_direct_chat_parity.sql ========
-- 064_direct_chat_parity: one-to-one chat gets the squad chat features (r32). Run after 038 and 041. Safe to run again.
-- DirectMessage: reply, forwarded flag, photo path (private chat-images bucket, direct/<chatId>/<id>), delete for everyone.
-- DirectChatMember: delivered and seen times for the ticks. DirectChat: one pinned message.
-- Reactions, stars and "delete for me" reuse the ChatMessageReaction, ChatMessageStar and ChatMessageHidden tables from
-- 041: they have no foreign key and message ids are unique across both kinds of chat.

BEGIN;

ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "replyToId" UUID;
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "forwarded" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "imagePath" TEXT;
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "deletedAt" TIMESTAMP(3);
ALTER TABLE "DirectMessage" ADD COLUMN IF NOT EXISTS "deletedBy" UUID;

ALTER TABLE "DirectChatMember" ADD COLUMN IF NOT EXISTS "lastDeliveredAt" TIMESTAMP(3);
ALTER TABLE "DirectChatMember" ADD COLUMN IF NOT EXISTS "lastSeenReceiptAt" TIMESTAMP(3);

ALTER TABLE "DirectChat" ADD COLUMN IF NOT EXISTS "pinnedMessageId" UUID;

COMMIT;


-- ======== 065_direct_chat_image_index.sql ========
-- 065_direct_chat_image_index: lets the API check in one lookup that a chat photo was not already used (r32).
-- Run after 064. Safe to run again.

BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS "DirectMessage_imagePath_key" ON "DirectMessage"("imagePath") WHERE "imagePath" IS NOT NULL;

COMMIT;


-- ======== 066_comment_replies.sql ========
-- 066_comment_replies: threaded replies on post comments (r32). Run after 060. Safe to run again.
-- Replies are one level deep: "parentCommentId" always points at a top-level comment. Row level security stays on
-- (it was enabled for "PostComment" in 007 and 012); nothing here changes who can read or write through the API.

BEGIN;

ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "parentCommentId" UUID;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "replyToUserId" UUID;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "likeCount" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "PostComment" ADD COLUMN IF NOT EXISTS "replyCount" INTEGER NOT NULL DEFAULT 0;

CREATE INDEX IF NOT EXISTS "PostComment_parentCommentId_createdAt_idx" ON "PostComment"("parentCommentId", "createdAt");

ALTER TABLE "PostComment" ENABLE ROW LEVEL SECURITY;

COMMIT;

SELECT '066_comment_replies' AS file,
       (SELECT count(*) FROM information_schema.columns
         WHERE table_name = 'PostComment' AND column_name IN ('parentCommentId','replyToUserId','likeCount','replyCount')) AS columns_present_of_4,
       (SELECT relrowsecurity FROM pg_class WHERE relname = 'PostComment') AS rls_on;


-- ======== 067_comment_likes.sql ========
-- 067_comment_likes: one like per person per comment or reply (r32). Run after 066. Safe to run again.

BEGIN;

CREATE TABLE IF NOT EXISTS "PostCommentLike" (
    "commentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "PostCommentLike_pkey" PRIMARY KEY ("commentId","userId")
);

CREATE INDEX IF NOT EXISTS "PostCommentLike_userId_idx" ON "PostCommentLike"("userId");

ALTER TABLE "PostCommentLike" ENABLE ROW LEVEL SECURITY;

COMMIT;

SELECT '067_comment_likes' AS file,
       (SELECT count(*) FROM information_schema.tables WHERE table_name = 'PostCommentLike') AS table_present,
       (SELECT relrowsecurity FROM pg_class WHERE relname = 'PostCommentLike') AS rls_on;


-- ======== 068_product_promos.sql ========
-- 068_product_promos: real promotions on Product (Desk Finance). Run after 021. Safe to run again.
-- A promo is real only while "listPricePaise" is above "pricePaise" and "promoEndsAt" (if set) is in the future.
-- "razorpayPlans" holds one Razorpay plan per mode and amount ("test:12900" -> plan id), so a promo price gets its
-- own plan and the normal price keeps its plan. Existing subscriptions keep the amount they were created at.
BEGIN;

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

COMMIT;


-- ======== 069_squad_join_requests.sql ========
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


-- ======== 070_paper_draft_cleanup.sql ========
-- 070: originals of pending paper drafts repaired by the model clean-up (services/papers/app/rewrite.py).
-- Safe to run more than once. One row per draft makes the job idempotent and lets staff undo it:
--   python -m app.cli cleanup-undo [--draft ID] [--exam CODE]
-- status: applied | unchanged | rejected_output | flagged_legacy_font | skipped_personal | undone
-- Only question text is stored; no personal data. correctOptionId is never read or written by the job.
CREATE TABLE IF NOT EXISTS "PaperDraftCleanup" (
  "draftId" UUID PRIMARY KEY REFERENCES "PaperQuestionDraft"("id") ON DELETE CASCADE,
  "status" TEXT NOT NULL,
  "model" TEXT NOT NULL DEFAULT '',
  "note" TEXT NOT NULL DEFAULT '',
  "originalStem" TEXT NOT NULL,
  "originalOptions" JSONB NOT NULL,
  "newStem" TEXT NOT NULL,
  "newOptions" JSONB NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "PaperDraftCleanup_status_idx" ON "PaperDraftCleanup" ("status");
ALTER TABLE "PaperDraftCleanup" ENABLE ROW LEVEL SECURITY;


-- ======== 076_webhook_events_rls_sweep.sql ========
-- 076_webhook_events_rls_sweep: security sweep (Kaaval). Safe to run again. Run after 075; no other file has to run first.
--
-- 1. "WebhookEvent": the ids of Razorpay webhook events already handled (header x-razorpay-event-id), so a replayed
--    delivery is skipped. The API writes a row only after the signature was verified and the event was processed.
--    Rows older than their "expiresAt" (30 days) are removed by the daily `cleanup` job.
-- 2. Row Level Security on EVERY table in "public", and no rights for anon and authenticated. This repeats the table
--    part of 012, so a table added by a later file (048 "TicketImage" had no RLS until 012 was run again) is closed
--    without anyone having to remember to re-run 012. The Data API stays shut: HeyMey reads and writes only through
--    its own API with the server role, which bypasses RLS. No policy is created here.
-- 3. The two papers coverage views run with the rights of whoever queries them (security_invoker), so a view can
--    never read around RLS if a grant is added by mistake later. Needs Postgres 15 or newer (Supabase has it); on an
--    older server the step is skipped.

BEGIN;

CREATE TABLE IF NOT EXISTS "WebhookEvent" (
    "source" TEXT NOT NULL,
    "eventId" TEXT NOT NULL,
    "receivedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "WebhookEvent_pkey" PRIMARY KEY ("source","eventId")
);

CREATE INDEX IF NOT EXISTS "WebhookEvent_expiresAt_idx" ON "WebhookEvent"("expiresAt");

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', r.tablename);
  END LOOP;
END $$;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM anon, authenticated;
    REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
    REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES    FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM anon, authenticated;
  END IF;
END $$;

DO $$
DECLARE v text;
BEGIN
  FOREACH v IN ARRAY ARRAY['PaperCoverage', 'PaperCoverageSource'] LOOP
    IF to_regclass(format('public.%I', v)) IS NOT NULL THEN
      BEGIN
        EXECUTE format('ALTER VIEW public.%I SET (security_invoker = true)', v);
      EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'security_invoker not set on %: %', v, SQLERRM;
      END;
    END IF;
  END LOOP;
END $$;

COMMIT;

-- Verify: tables_without_rls must be 0, client_table_grants must be 0 (NULL off Supabase), webhook_event_table true.
SELECT '076_webhook_events_rls_sweep' AS file,
       to_regclass('public."WebhookEvent"') IS NOT NULL AS webhook_event_table,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity) AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants
          WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated')) AS client_table_grants;


-- ======== 079_webhook_event_claim.sql ========
-- 079_webhook_event_claim: two identical Razorpay deliveries at the same instant can no longer both run. Safe to run
-- again. Run after 076. Run it BEFORE deploying the API that claims event ids (the API writes the two new columns).
--
-- "WebhookEvent" gets a state. The API now claims the event id (state 'processing', with a short lease) after the
-- signature check and before the handler runs, then marks it 'done'. A failed run deletes its claim so Razorpay's retry
-- works, and a claim whose lease ran out (the process died) can be taken over. Rows that exist today are 'done'.

BEGIN;

ALTER TABLE "WebhookEvent" ADD COLUMN IF NOT EXISTS "status" TEXT NOT NULL DEFAULT 'done';
ALTER TABLE "WebhookEvent" ADD COLUMN IF NOT EXISTS "leaseUntil" TIMESTAMP(3);

COMMIT;


-- ======== 080_ai_usage_budget.sql ========
-- 080_ai_usage_budget: AI guard layer persistence (Thoon). Safe to run again. Run after 079; no other file has to run first.
-- Run it BEFORE deploying the API that wires the AI guard layer (the API reads and writes these tables).
--
-- Serverless instances share no memory, so the AI gateway's counters, cache and abuse state live here (no Valkey):
--   "AiUsageDaily"    tokens, cost and request counts per UTC day, feature, model and pseudonym (HMAC of the user id,
--                     never the id, an email or any prompt text). Kept 90 days.
--   "AiBudgetCounter" budget and plan-limit counters. One atomic statement adds and checks the limit.
--   "AiAnswerCache"   answers to SHARED prompts (explanations, verifications). Never a learner's question.
--   "AiAbuseBlock"    a throttled or blocked pseudonym with the end time and a reason code.
--   "AiInFlightRun"   running agent loops, with a lease so a crashed run frees its slot.
-- Row Level Security is ON and anon and authenticated get no rights: the Data API stays shut, only the API's server role
-- reads and writes. The daily `cleanup` job removes expired rows. The account erasure job deletes a person's rows.

BEGIN;

CREATE TABLE IF NOT EXISTS "AiUsageDaily" (
    "day" TEXT NOT NULL,
    "task" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL DEFAULT '',
    "inputTokens" BIGINT NOT NULL DEFAULT 0,
    "outputTokens" BIGINT NOT NULL DEFAULT 0,
    "costMicroUsd" BIGINT NOT NULL DEFAULT 0,
    "requests" INTEGER NOT NULL DEFAULT 0,
    "failures" INTEGER NOT NULL DEFAULT 0,
    "cached" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "AiUsageDaily_pkey" PRIMARY KEY ("day","task","model","subjectId")
);

CREATE TABLE IF NOT EXISTS "AiBudgetCounter" (
    "key" TEXT NOT NULL,
    "scope" TEXT NOT NULL,
    "period" TEXT NOT NULL,
    "unit" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL DEFAULT '',
    "used" BIGINT NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiBudgetCounter_pkey" PRIMARY KEY ("key")
);

CREATE TABLE IF NOT EXISTS "AiAnswerCache" (
    "cacheKey" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAnswerCache_pkey" PRIMARY KEY ("cacheKey")
);

CREATE TABLE IF NOT EXISTS "AiAbuseBlock" (
    "subjectId" TEXT NOT NULL,
    "until" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseBlock_pkey" PRIMARY KEY ("subjectId")
);

CREATE TABLE IF NOT EXISTS "AiInFlightRun" (
    "runId" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL,
    "leaseUntil" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiInFlightRun_pkey" PRIMARY KEY ("runId")
);

CREATE INDEX IF NOT EXISTS "AiUsageDaily_subjectId_idx" ON "AiUsageDaily"("subjectId");
CREATE INDEX IF NOT EXISTS "AiBudgetCounter_expiresAt_idx" ON "AiBudgetCounter"("expiresAt");
CREATE INDEX IF NOT EXISTS "AiBudgetCounter_subjectId_idx" ON "AiBudgetCounter"("subjectId");
CREATE INDEX IF NOT EXISTS "AiAnswerCache_expiresAt_idx" ON "AiAnswerCache"("expiresAt");
CREATE INDEX IF NOT EXISTS "AiAbuseBlock_until_idx" ON "AiAbuseBlock"("until");
CREATE INDEX IF NOT EXISTS "AiInFlightRun_subjectId_leaseUntil_idx" ON "AiInFlightRun"("subjectId", "leaseUntil");
CREATE INDEX IF NOT EXISTS "AiInFlightRun_leaseUntil_idx" ON "AiInFlightRun"("leaseUntil");

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
      EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', t);
    END IF;
  END LOOP;
END $$;

COMMIT;

-- Verify: tables 5, tables_without_rls 0 (for these five), client_grants 0 (NULL off Supabase).
SELECT '080_ai_usage_budget' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename IN ('AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun')) AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename IN ('AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun')) AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name IN ('AiUsageDaily', 'AiBudgetCounter', 'AiAnswerCache', 'AiAbuseBlock', 'AiInFlightRun')) AS client_grants;


-- ======== 081_ai_abuse_state.sql ========
-- 081_ai_abuse_state: shared abuse-detection counters for the AI guard layer (Thoon). Safe to run again. Run after 080.
-- Run it BEFORE deploying the API that reads it. If the table is missing the API fails open (no abuse counting) rather
-- than blocking learners, but the counters then stay per instance, so run this first.
--
-- "AiAbuseState" holds, per pseudonym (HMAC of the user id, never the id), the recent request times, hashes of
-- prompts (16 hex characters, never text), recent success flags and any block end time, as JSON. Rows expire a day
-- after the last write; the daily `cleanup` job removes them and the account erasure job deletes a person's row.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "AiAbuseState" (
    "subjectId" TEXT NOT NULL,
    "state" JSONB NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseState_pkey" PRIMARY KEY ("subjectId")
);

CREATE INDEX IF NOT EXISTS "AiAbuseState_expiresAt_idx" ON "AiAbuseState"("expiresAt");

ALTER TABLE public."AiAbuseState" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."AiAbuseState" FROM anon, authenticated;
  END IF;
END $$;

-- The Pro AI doubt limit is 30 a day (was seeded as 25). Only a row still at the old default is moved, so a number a
-- staff member typed in Desk is kept.
UPDATE "Setting" SET "value" = '30' WHERE "key" = 'limits.ai_doubt_pro' AND "value" = '25';

COMMIT;

-- Verify: tables 1, tables_without_rls 0, client_grants 0 (NULL off Supabase).
SELECT '081_ai_abuse_state' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename = 'AiAbuseState') AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename = 'AiAbuseState') AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name = 'AiAbuseState') AS client_grants;


-- ======== 082_otp_abuse.sql ========
-- 082_otp_abuse: blocks and an event log for abuse of the email-code request (docs/security/otp-abuse.md). Safe to run again.
-- Run it after 081 and BEFORE deploying the API that reads it. If a table is missing the API fails open: it keeps the
-- in-memory-free limits that live in "RateLimitCounter" and logs one warning, but it cannot block a client for hours.
--
-- "OtpAbuseBlock": one row per blocked client, keyed by an HMAC of the client address (never the address itself). It holds
-- how many times the client was blocked inside the last 7 days and when the current block ends. Blocks double each time.
-- "OtpAbuseEvent": append-only log of refusals: a reason code, what kind of subject (ip, range, device), the keyed hash,
-- and a coarse two-letter country from the edge header. No email, no IP address, no name. The daily `cleanup` job deletes
-- events after 30 days and blocks that have been idle for 7 days.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "OtpAbuseBlock" (
    "subject" TEXT NOT NULL,
    "strikes" INTEGER NOT NULL DEFAULT 0,
    "blockedUntil" TIMESTAMP(3),
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "OtpAbuseBlock_pkey" PRIMARY KEY ("subject")
);

CREATE INDEX IF NOT EXISTS "OtpAbuseBlock_blockedUntil_idx" ON "OtpAbuseBlock"("blockedUntil");
CREATE INDEX IF NOT EXISTS "OtpAbuseBlock_updatedAt_idx" ON "OtpAbuseBlock"("updatedAt");

CREATE TABLE IF NOT EXISTS "OtpAbuseEvent" (
    "id" BIGSERIAL NOT NULL,
    "at" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "subjectKind" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "country" TEXT,

    CONSTRAINT "OtpAbuseEvent_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "OtpAbuseEvent_at_idx" ON "OtpAbuseEvent"("at");
CREATE INDEX IF NOT EXISTS "OtpAbuseEvent_reason_at_idx" ON "OtpAbuseEvent"("reason", "at");

ALTER TABLE public."OtpAbuseBlock" ENABLE ROW LEVEL SECURITY;
ALTER TABLE public."OtpAbuseEvent" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."OtpAbuseBlock" FROM anon, authenticated;
    REVOKE ALL ON public."OtpAbuseEvent" FROM anon, authenticated;
    REVOKE ALL ON SEQUENCE public."OtpAbuseEvent_id_seq" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: tables 2, tables_without_rls 0, client_grants 0 (NULL off Supabase).
SELECT '082_otp_abuse' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename IN ('OtpAbuseBlock', 'OtpAbuseEvent')) AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename IN ('OtpAbuseBlock', 'OtpAbuseEvent')) AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name IN ('OtpAbuseBlock', 'OtpAbuseEvent')) AS client_grants;


-- ======== 083_email_send_log.sql ========
-- 083_email_send_log: one row per email send attempt, so Desk "Email and OTP usage" (ADMIN) can show how many go through Brevo and
-- through SMTP, what failed and why. Safe to run again.
-- Run it after 082 and BEFORE deploying the API that writes it. If the table is missing the API keeps sending mail exactly as
-- before (the write is best effort and logs one warning), and the Desk screen says "Recording starts after SQL 083 is run".
--
-- "EmailSendLog": append-only. provider brevo | smtp | resend | none, purpose login | password_reset | guardian | delete_account |
-- desk | other, outcome sent | failed | quota_exhausted | skipped, a short error code (an HTTP status like http_429, a transport
-- code like EAUTH, not_configured, send_failed) and optionally a 12-character keyed hash of the mailbox. NEVER the address,
-- the code or any message text. The daily `cleanup` job deletes rows after 30 days.
-- Row Level Security is ON and anon and authenticated get no rights: only the API's server role reads and writes.

BEGIN;

CREATE TABLE IF NOT EXISTS "EmailSendLog" (
    "id" BIGSERIAL NOT NULL,
    "sentAt" TIMESTAMP(3) NOT NULL,
    "provider" TEXT NOT NULL,
    "purpose" TEXT NOT NULL,
    "outcome" TEXT NOT NULL,
    "errorCode" TEXT,
    "mailboxHash" TEXT,

    CONSTRAINT "EmailSendLog_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "EmailSendLog_sentAt_idx" ON "EmailSendLog"("sentAt");
CREATE INDEX IF NOT EXISTS "EmailSendLog_provider_sentAt_idx" ON "EmailSendLog"("provider", "sentAt");

ALTER TABLE public."EmailSendLog" ENABLE ROW LEVEL SECURITY;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
    REVOKE ALL ON public."EmailSendLog" FROM anon, authenticated;
    REVOKE ALL ON SEQUENCE public."EmailSendLog_id_seq" FROM anon, authenticated;
  END IF;
END $$;

COMMIT;

-- Verify: tables 1, tables_without_rls 0, client_grants 0 (NULL off Supabase).
SELECT '083_email_send_log' AS file,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND tablename = 'EmailSendLog') AS tables,
       (SELECT count(*) FROM pg_tables WHERE schemaname = 'public' AND NOT rowsecurity AND tablename = 'EmailSendLog') AS tables_without_rls,
       (SELECT count(*) FROM information_schema.role_table_grants WHERE table_schema = 'public' AND grantee IN ('anon', 'authenticated') AND table_name = 'EmailSendLog') AS client_grants;


SELECT 'schema catch-up finished' AS result;
