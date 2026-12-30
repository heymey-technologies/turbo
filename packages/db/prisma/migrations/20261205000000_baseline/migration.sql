-- Baseline (squashed 2026-12-05): the whole schema in one migration. Same database as infra/supabase/sql 001-009.
-- On a Supabase project built from those files, do not run this: mark it applied instead (see infra/supabase/sql/README.md):
--   pnpm --filter @heymey/db exec prisma migrate resolve --applied 20261205000000_baseline
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "EntitlementKind" AS ENUM ('pro', 'exam_pass', 'season_pass', 'track_addon');

-- CreateEnum
CREATE TYPE "PurchaseStore" AS ENUM ('google_play', 'app_store', 'razorpay', 'invoice');

-- CreateEnum
CREATE TYPE "QuestionKind" AS ENUM ('single_choice', 'multi_choice', 'numeric', 'descriptive');

-- CreateEnum
CREATE TYPE "SparksSource" AS ENUM ('purchase', 'milestone', 'spend', 'reversal');

-- CreateEnum
CREATE TYPE "MockKind" AS ENUM ('full', 'sectional', 'state_mock_sunday');

-- CreateEnum
CREATE TYPE "MockAttemptStatus" AS ENUM ('in_progress', 'submitted', 'expired');

-- CreateEnum
CREATE TYPE "PaperAnswerMode" AS ENUM ('objective_omr', 'objective_cbt', 'descriptive');

-- CreateEnum
CREATE TYPE "DateStatus" AS ENUM ('unknown', 'tentative', 'confirmed');

-- CreateEnum
CREATE TYPE "InstitutionType" AS ENUM ('school', 'college', 'coaching');

-- CreateEnum
CREATE TYPE "InstitutionStatus" AS ENUM ('active', 'suspended');

-- CreateEnum
CREATE TYPE "SeatPlanStatus" AS ENUM ('pending', 'active', 'cancelled');

-- CreateEnum
CREATE TYPE "SeatStatus" AS ENUM ('active', 'left', 'removed');

-- CreateEnum
CREATE TYPE "DimState" AS ENUM ('bright', 'dimming', 'dim');

-- CreateEnum
CREATE TYPE "CheckKind" AS ENUM ('lit', 'recall', 'relight', 'gold');

-- CreateEnum
CREATE TYPE "ActionSource" AS ENUM ('online', 'offline_sync');

-- CreateEnum
CREATE TYPE "PracticeMode" AS ENUM ('practice', 'pyq', 'mistakes', 'drill');

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('VISITOR', 'ASPIRANT', 'SUPPORTER', 'MENTOR', 'CREATOR', 'REVIEWER', 'PUBLISHER', 'INSTITUTION_ADMIN', 'SUPPORT_AGENT', 'MODERATOR', 'OPS', 'FINANCE', 'ADMIN', 'SYSTEM');

-- CreateTable
CREATE TABLE "IdempotencyRecord" (
    "scope" TEXT NOT NULL,
    "key" UUID NOT NULL,
    "requestHash" TEXT NOT NULL,
    "status" INTEGER NOT NULL,
    "body" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "IdempotencyRecord_pkey" PRIMARY KEY ("scope","key")
);

-- CreateTable
CREATE TABLE "WebhookEvent" (
    "source" TEXT NOT NULL,
    "eventId" TEXT NOT NULL,
    "receivedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'done',
    "leaseUntil" TIMESTAMP(3),

    CONSTRAINT "WebhookEvent_pkey" PRIMARY KEY ("source","eventId")
);

-- CreateTable
CREATE TABLE "SyncReceipt" (
    "clientActionId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "acceptedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "clientAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SyncReceipt_pkey" PRIMARY KEY ("clientActionId")
);

-- CreateTable
CREATE TABLE "RateLimitCounter" (
    "key" TEXT NOT NULL,
    "count" INTEGER NOT NULL,
    "resetAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "RateLimitCounter_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "OneTimeToken" (
    "jti" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "OneTimeToken_pkey" PRIMARY KEY ("jti")
);

-- CreateTable
CREATE TABLE "JobQueueItem" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "queue" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "jobId" TEXT,
    "data" JSONB NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "runAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lockedUntil" TIMESTAMP(3),
    "lastError" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "JobQueueItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EmailSendCount" (
    "provider" TEXT NOT NULL,
    "dayKey" TEXT NOT NULL,
    "count" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "EmailSendCount_pkey" PRIMARY KEY ("provider","dayKey")
);

-- CreateTable
CREATE TABLE "EmailSendLog" (
    "id" BIGSERIAL NOT NULL,
    "sentAt" TIMESTAMP(3) NOT NULL,
    "provider" TEXT NOT NULL,
    "purpose" TEXT NOT NULL,
    "outcome" TEXT NOT NULL,
    "errorCode" TEXT,
    "mailboxHash" TEXT,

    CONSTRAINT "EmailSendLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AiUsageDaily" (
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

-- CreateTable
CREATE TABLE "AiBudgetCounter" (
    "key" TEXT NOT NULL,
    "scope" TEXT NOT NULL,
    "period" TEXT NOT NULL,
    "unit" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL DEFAULT '',
    "used" BIGINT NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiBudgetCounter_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "AiAnswerCache" (
    "cacheKey" TEXT NOT NULL,
    "text" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAnswerCache_pkey" PRIMARY KEY ("cacheKey")
);

-- CreateTable
CREATE TABLE "AiAbuseBlock" (
    "subjectId" TEXT NOT NULL,
    "until" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseBlock_pkey" PRIMARY KEY ("subjectId")
);

-- CreateTable
CREATE TABLE "AiAbuseState" (
    "subjectId" TEXT NOT NULL,
    "state" JSONB NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiAbuseState_pkey" PRIMARY KEY ("subjectId")
);

-- CreateTable
CREATE TABLE "AiInFlightRun" (
    "runId" TEXT NOT NULL,
    "subjectId" TEXT NOT NULL,
    "leaseUntil" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AiInFlightRun_pkey" PRIMARY KEY ("runId")
);

-- CreateTable
CREATE TABLE "AnalyticsEvent" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "props" JSONB,
    "at" TIMESTAMP(3) NOT NULL,
    "istDay" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AnalyticsEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AnalyticsActiveDay" (
    "userId" UUID NOT NULL,
    "istDay" TEXT NOT NULL,
    "sessions" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "AnalyticsActiveDay_pkey" PRIMARY KEY ("userId","istDay")
);

-- CreateTable
CREATE TABLE "AnalyticsCohort" (
    "userId" UUID NOT NULL,
    "firstDay" TEXT NOT NULL,

    CONSTRAINT "AnalyticsCohort_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "AnalyticsDaily" (
    "istDay" TEXT NOT NULL,
    "metric" TEXT NOT NULL,
    "key" TEXT NOT NULL DEFAULT '',
    "value" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AnalyticsDaily_pkey" PRIMARY KEY ("istDay","metric","key")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" BIGSERIAL NOT NULL,
    "at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "actorId" UUID,
    "actorRole" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "target" TEXT,
    "before" JSONB,
    "after" JSONB,
    "ip" TEXT,
    "requestId" TEXT,
    "ipHash" TEXT,
    "userAgent" TEXT,
    "severity" TEXT NOT NULL DEFAULT 'info',
    "entityType" TEXT,
    "entityId" TEXT,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "OtpCode" (
    "id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "purpose" TEXT NOT NULL DEFAULT 'login',
    "codeHash" TEXT NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "usedAt" TIMESTAMP(3),
    "lockedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "requestIp" TEXT,

    CONSTRAINT "OtpCode_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "OtpAbuseBlock" (
    "subject" TEXT NOT NULL,
    "strikes" INTEGER NOT NULL DEFAULT 0,
    "blockedUntil" TIMESTAMP(3),
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "OtpAbuseBlock_pkey" PRIMARY KEY ("subject")
);

-- CreateTable
CREATE TABLE "OtpAbuseEvent" (
    "id" BIGSERIAL NOT NULL,
    "at" TIMESTAMP(3) NOT NULL,
    "reason" TEXT NOT NULL,
    "subjectKind" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "country" TEXT,

    CONSTRAINT "OtpAbuseEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Device" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "platform" TEXT NOT NULL,
    "attestation" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Device_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Session" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "deviceId" UUID NOT NULL,
    "isDesk" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "revokedAt" TIMESTAMP(3),
    "revokedReason" TEXT,

    CONSTRAINT "Session_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RefreshToken" (
    "id" UUID NOT NULL,
    "sessionId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "usedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "RefreshToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TwoFactor" (
    "userId" UUID NOT NULL,
    "secretEnc" TEXT NOT NULL,
    "confirmedAt" TIMESTAMP(3),
    "lastUsedStep" BIGINT,
    "failedAttempts" INTEGER NOT NULL DEFAULT 0,
    "lockedUntil" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TwoFactor_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "PasswordCredential" (
    "userId" UUID NOT NULL,
    "hash" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PasswordCredential_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "Passkey" (
    "id" TEXT NOT NULL,
    "userId" UUID NOT NULL,
    "publicKey" TEXT NOT NULL,
    "counter" BIGINT NOT NULL DEFAULT 0,
    "transports" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "deviceType" TEXT,
    "backedUp" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" TIMESTAMP(3),

    CONSTRAINT "Passkey_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PasskeyChallenge" (
    "id" UUID NOT NULL,
    "challenge" TEXT NOT NULL,
    "userId" UUID,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PasskeyChallenge_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Purchase" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "store" "PurchaseStore" NOT NULL,
    "productId" TEXT NOT NULL,
    "storeTxnId" TEXT NOT NULL,
    "paymentId" TEXT,
    "status" TEXT NOT NULL,
    "amountPaise" INTEGER,
    "rawPayload" JSONB NOT NULL,
    "verifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Purchase_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Entitlement" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "kind" "EntitlementKind" NOT NULL,
    "examId" UUID,
    "startsAt" TIMESTAMP(3) NOT NULL,
    "endsAt" TIMESTAMP(3),
    "source" TEXT NOT NULL,
    "revokedAt" TIMESTAMP(3),

    CONSTRAINT "Entitlement_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Product" (
    "id" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "pricePaise" INTEGER NOT NULL,
    "days" INTEGER,
    "sparks" INTEGER,
    "badge" TEXT,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "updatedBy" UUID,
    "updatedAt" TIMESTAMP(3) DEFAULT CURRENT_TIMESTAMP,
    "razorpayPlanId" TEXT,
    "razorpayPlans" JSONB NOT NULL DEFAULT '{}',
    "listPricePaise" INTEGER,
    "promoLabel" TEXT,
    "promoEndsAt" TIMESTAMP(3),

    CONSTRAINT "Product_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Subscription" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "productId" TEXT NOT NULL,
    "razorpaySubscriptionId" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "amountPaise" INTEGER NOT NULL,
    "currentPeriodEnd" TIMESTAMP(3),
    "nextChargeAt" TIMESTAMP(3),
    "cancelAtCycleEnd" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Subscription_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Invoice" (
    "id" UUID NOT NULL,
    "purchaseId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "fy" TEXT NOT NULL,
    "seq" INTEGER NOT NULL,
    "number" TEXT NOT NULL,
    "issuedAt" TIMESTAMP(3) NOT NULL,
    "sellerName" TEXT NOT NULL,
    "sellerGstin" TEXT NOT NULL,
    "sellerAddress" TEXT NOT NULL,
    "sellerState" TEXT NOT NULL,
    "buyerName" TEXT,
    "buyerEmail" TEXT,
    "buyerState" TEXT,
    "title" TEXT NOT NULL,
    "sac" TEXT NOT NULL,
    "gstRatePct" INTEGER NOT NULL,
    "totalPaise" INTEGER NOT NULL,
    "taxablePaise" INTEGER NOT NULL,
    "cgstPaise" INTEGER NOT NULL,
    "sgstPaise" INTEGER NOT NULL,
    "igstPaise" INTEGER NOT NULL,
    "paymentRef" TEXT,
    "paymentMethod" TEXT,
    "periodStart" TIMESTAMP(3),
    "periodEnd" TIMESTAMP(3),

    CONSTRAINT "Invoice_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CreditNote" (
    "id" UUID NOT NULL,
    "invoiceId" UUID NOT NULL,
    "fy" TEXT NOT NULL,
    "seq" INTEGER NOT NULL,
    "number" TEXT NOT NULL,
    "issuedAt" TIMESTAMP(3) NOT NULL,
    "totalPaise" INTEGER NOT NULL,
    "taxablePaise" INTEGER NOT NULL,
    "cgstPaise" INTEGER NOT NULL,
    "sgstPaise" INTEGER NOT NULL,
    "igstPaise" INTEGER NOT NULL,

    CONSTRAINT "CreditNote_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DocumentCounter" (
    "series" TEXT NOT NULL,
    "last" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "DocumentCounter_pkey" PRIMARY KEY ("series")
);

-- CreateTable
CREATE TABLE "Refund" (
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

-- CreateTable
CREATE TABLE "AiDoubtDay" (
    "userId" UUID NOT NULL,
    "istDay" TEXT NOT NULL,
    "used" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "AiDoubtDay_pkey" PRIMARY KEY ("userId","istDay")
);

-- CreateTable
CREATE TABLE "Lesson" (
    "id" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "bodyMarkdown" TEXT NOT NULL,
    "readingMinutes" INTEGER NOT NULL,
    "sourceCitation" TEXT NOT NULL,
    "sourceUrl" TEXT,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "reviewedBy" UUID,
    "publishedAt" TIMESTAMP(3),
    "createdBy" UUID,
    "reviewNote" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Lesson_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Source" (
    "id" UUID NOT NULL,
    "citation" TEXT NOT NULL,
    "url" TEXT,
    "kind" TEXT NOT NULL,
    "setName" TEXT,
    "answerKeySource" TEXT,
    "retrievedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Source_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Question" (
    "id" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "kind" "QuestionKind" NOT NULL DEFAULT 'single_choice',
    "language" TEXT NOT NULL DEFAULT 'en',
    "difficulty" INTEGER NOT NULL DEFAULT 3,
    "currentVersion" INTEGER NOT NULL DEFAULT 1,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "pyqExamCode" TEXT,
    "pyqPaperCode" TEXT,
    "pyqYear" INTEGER,
    "pyqNumber" INTEGER,
    "createdBy" UUID,
    "reviewNote" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Question_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuestionVersion" (
    "id" UUID NOT NULL,
    "questionId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "stem" TEXT NOT NULL,
    "imageUrl" TEXT,
    "imageAlt" TEXT,
    "options" JSONB NOT NULL,
    "correctOptionIds" TEXT[],
    "explanationMarkdown" TEXT NOT NULL,
    "whyWrong" JSONB,
    "affectedNote" TEXT,
    "sourceId" UUID,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "reviewedBy" UUID,
    "publishedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "QuestionVersion_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Correction" (
    "id" UUID NOT NULL,
    "questionId" UUID NOT NULL,
    "fromVersion" INTEGER NOT NULL,
    "toVersion" INTEGER NOT NULL,
    "summary" TEXT NOT NULL,
    "publishedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Correction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "QuestionReport" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "questionId" UUID NOT NULL,
    "questionVersion" INTEGER NOT NULL,
    "reason" TEXT NOT NULL,
    "note" TEXT,
    "status" TEXT NOT NULL DEFAULT 'received',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "QuestionReport_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ContentPack" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "subjectCode" TEXT,
    "version" INTEGER NOT NULL,
    "url" TEXT NOT NULL,
    "sha256" TEXT NOT NULL,
    "sizeBytes" INTEGER NOT NULL,
    "tier" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "publishedAt" TIMESTAMP(3),

    CONSTRAINT "ContentPack_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PastPaper" (
    "id" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "year" INTEGER,
    "kind" TEXT NOT NULL,
    "language" TEXT,
    "sourceUrl" TEXT NOT NULL,
    "sourcePage" TEXT NOT NULL,
    "fileUrl" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "sha256" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'hidden',
    "reviewedBy" UUID,
    "reviewedAt" TIMESTAMP(3),
    "fetchedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PastPaper_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PaperQuestionDraft" (
    "id" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "year" INTEGER,
    "questionNo" INTEGER NOT NULL,
    "stem" TEXT NOT NULL,
    "options" JSONB NOT NULL,
    "correctOptionId" TEXT,
    "answerKeySource" TEXT,
    "sourceUrl" TEXT NOT NULL,
    "sourceTitle" TEXT NOT NULL,
    "retrievedAt" TIMESTAMP(3) NOT NULL,
    "imageUrls" TEXT[],
    "status" TEXT NOT NULL DEFAULT 'pending',
    "reviewedBy" UUID,
    "reviewedAt" TIMESTAMP(3),
    "reviewNote" TEXT,
    "kind" TEXT NOT NULL DEFAULT 'single_choice',
    "marks" DOUBLE PRECISION,
    "parts" JSONB,
    "suggestedAnswer" TEXT,
    "suggestedAnswerSource" TEXT,
    "questionId" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PaperQuestionDraft_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SparksLedger" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "delta" INTEGER NOT NULL,
    "source" "SparksSource" NOT NULL,
    "reference" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "SparksLedger_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PointsLedger" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "delta" INTEGER NOT NULL,
    "reason" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PointsLedger_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TrophyLedger" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "seasonId" UUID NOT NULL,
    "delta" INTEGER NOT NULL,
    "reason" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TrophyLedger_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "XpAward" (
    "id" BIGSERIAL NOT NULL,
    "userId" UUID NOT NULL,
    "amount" INTEGER NOT NULL,
    "reason" TEXT NOT NULL,
    "sourceKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "XpAward_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserTrophy" (
    "userId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "earnedAt" TIMESTAMP(3) NOT NULL,
    "celebratedAt" TIMESTAMP(3),

    CONSTRAINT "UserTrophy_pkey" PRIMARY KEY ("userId","code")
);

-- CreateTable
CREATE TABLE "LeaderboardOptIn" (
    "userId" UUID NOT NULL,
    "optIn" BOOLEAN NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "LeaderboardOptIn_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "TrophyDef" (
    "code" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "hint" TEXT NOT NULL,
    "tier" TEXT NOT NULL,
    "criteria" TEXT NOT NULL,
    "threshold" INTEGER NOT NULL,
    "rewardPoints" INTEGER NOT NULL DEFAULT 0,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TrophyDef_pkey" PRIMARY KEY ("code")
);

-- CreateTable
CREATE TABLE "UserMetric" (
    "userId" UUID NOT NULL,
    "key" TEXT NOT NULL,
    "value" INTEGER NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserMetric_pkey" PRIMARY KEY ("userId","key")
);

-- CreateTable
CREATE TABLE "CosmeticItem" (
    "key" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT NOT NULL DEFAULT '',
    "rarity" TEXT NOT NULL DEFAULT 'common',
    "unlockRule" TEXT NOT NULL DEFAULT 'free',
    "pricePoints" INTEGER,
    "priceSparks" INTEGER,
    "minLevel" INTEGER,
    "trophyCode" TEXT,
    "seasonTag" TEXT,
    "collection" TEXT,
    "artworkUrl" TEXT,
    "bundledAsset" TEXT,
    "palette" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "proOnly" BOOLEAN NOT NULL DEFAULT false,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CosmeticItem_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "UserCosmetic" (
    "userId" UUID NOT NULL,
    "itemKey" TEXT NOT NULL,
    "source" TEXT NOT NULL,
    "acquiredAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserCosmetic_pkey" PRIMARY KEY ("userId","itemKey")
);

-- CreateTable
CREATE TABLE "UserEquipped" (
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "itemKey" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserEquipped_pkey" PRIMARY KEY ("userId","kind")
);

-- CreateTable
CREATE TABLE "NotifyTemplate" (
    "key" TEXT NOT NULL,
    "trigger" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" UUID,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "NotifyTemplate_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "EngagementProfile" (
    "userId" UUID NOT NULL,
    "notifyMinute" INTEGER,
    "preferredSessionMinutes" INTEGER,
    "activeHours" INTEGER[],
    "weakTopicIds" UUID[],
    "favouriteSubjectIds" UUID[],
    "lastActiveAt" TIMESTAMP(3),
    "minor" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EngagementProfile_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "Milestone" (
    "userId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "points" INTEGER NOT NULL DEFAULT 0,
    "at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Milestone_pkey" PRIMARY KEY ("userId","code")
);

-- CreateTable
CREATE TABLE "Mock" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "paperId" UUID NOT NULL,
    "schemeVersion" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "kind" "MockKind" NOT NULL,
    "sections" JSONB NOT NULL,
    "opensAt" TIMESTAMP(3),
    "lateJoinUntil" TIMESTAMP(3),
    "closesAt" TIMESTAMP(3),
    "rankPublishAt" TIMESTAMP(3),
    "free" BOOLEAN NOT NULL DEFAULT false,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Mock_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MockAttempt" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "mockId" UUID NOT NULL,
    "mode" TEXT NOT NULL,
    "status" "MockAttemptStatus" NOT NULL DEFAULT 'in_progress',
    "startedAt" TIMESTAMP(3) NOT NULL,
    "deadlineAt" TIMESTAMP(3) NOT NULL,
    "submittedAt" TIMESTAMP(3),
    "ranked" BOOLEAN NOT NULL DEFAULT false,
    "schemeVersion" INTEGER NOT NULL,
    "istMonth" TEXT NOT NULL,
    "scoreNum" INTEGER,
    "scoreDen" INTEGER,
    "correct" INTEGER,
    "wrong" INTEGER,
    "unanswered" INTEGER,
    "sectionResults" JSONB,

    CONSTRAINT "MockAttempt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MockAnswer" (
    "attemptId" UUID NOT NULL,
    "questionId" UUID NOT NULL,
    "chosenOptionIds" TEXT[],
    "markedForReview" BOOLEAN NOT NULL DEFAULT false,
    "savedAt" TIMESTAMP(3) NOT NULL,
    "clientAt" TIMESTAMP(3) NOT NULL,
    "timeSpentSeconds" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "MockAnswer_pkey" PRIMARY KEY ("attemptId","questionId")
);

-- CreateTable
CREATE TABLE "MockAllowanceUse" (
    "userId" UUID NOT NULL,
    "istMonth" TEXT NOT NULL,
    "attemptId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "MockAllowanceUse_pkey" PRIMARY KEY ("userId","istMonth")
);

-- CreateTable
CREATE TABLE "MockRank" (
    "mockId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "rank" INTEGER NOT NULL,
    "percentile" INTEGER NOT NULL,
    "candidates" INTEGER NOT NULL,
    "publishedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "MockRank_pkey" PRIMARY KEY ("mockId","userId")
);

-- CreateTable
CREATE TABLE "Exam" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "conductingBody" TEXT NOT NULL,
    "level" TEXT NOT NULL,
    "minQualification" TEXT NOT NULL,
    "fullPrep" BOOLEAN NOT NULL DEFAULT false,
    "category" TEXT NOT NULL DEFAULT 'government',
    "audience" TEXT NOT NULL DEFAULT 'adult',
    "sortOrder" INTEGER NOT NULL DEFAULT 100,
    "description" TEXT NOT NULL,
    "stages" TEXT[],
    "patternMode" TEXT NOT NULL,
    "patternQuestions" INTEGER,
    "patternMinutes" INTEGER,
    "negativeMarking" BOOLEAN NOT NULL DEFAULT false,
    "officialUrl" TEXT NOT NULL,
    "notificationUrl" TEXT,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "sourceUrl" TEXT NOT NULL,
    "verifiedBy" UUID,
    "verifiedAt" TIMESTAMP(3),
    "lastCheckedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "familyId" UUID,

    CONSTRAINT "Exam_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EligibilityRule" (
    "id" UUID NOT NULL,
    "examId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "ageAsOf" DATE NOT NULL,
    "minAge" INTEGER NOT NULL,
    "maxAgeByCommunity" JSONB NOT NULL,
    "relaxationYears" JSONB NOT NULL,
    "qualifications" TEXT[],
    "degreeSubjects" TEXT[],
    "pstmNote" TEXT,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "sourceUrl" TEXT NOT NULL,
    "verifiedBy" UUID,
    "verifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "EligibilityRule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserExamChoice" (
    "userId" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "isMain" BOOLEAN NOT NULL,
    "attemptCycleId" UUID,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "UserExamChoice_pkey" PRIMARY KEY ("userId","examCode")
);

-- CreateTable
CREATE TABLE "ExamFamily" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "rankScope" TEXT NOT NULL,
    "rankTitles" JSONB NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "sourceUrl" TEXT NOT NULL,
    "verifiedBy" UUID,
    "verifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ExamFamily_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExamStage" (
    "id" UUID NOT NULL,
    "examId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "ExamStage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Paper" (
    "id" UUID NOT NULL,
    "stageId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "answerMode" "PaperAnswerMode" NOT NULL,
    "contentLanguage" TEXT NOT NULL DEFAULT 'en',
    "qualifyingOnly" BOOLEAN NOT NULL DEFAULT false,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "sourceUrl" TEXT NOT NULL,
    "verifiedBy" UUID,
    "verifiedAt" TIMESTAMP(3),

    CONSTRAINT "Paper_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MarkingScheme" (
    "id" UUID NOT NULL,
    "paperId" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "durationMinutes" INTEGER NOT NULL,
    "totalQuestions" INTEGER NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'draft',
    "sourceUrl" TEXT NOT NULL,
    "verifiedBy" UUID,
    "verifiedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "MarkingScheme_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PaperSection" (
    "id" UUID NOT NULL,
    "schemeId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "questionCount" INTEGER NOT NULL,
    "attemptLimit" INTEGER,
    "correctMarksNum" INTEGER NOT NULL,
    "correctMarksDen" INTEGER NOT NULL DEFAULT 1,
    "wrongPenaltyNum" INTEGER NOT NULL DEFAULT 0,
    "wrongPenaltyDen" INTEGER NOT NULL DEFAULT 1,
    "sectionMinutes" INTEGER,
    "topicPrefixes" TEXT[] DEFAULT ARRAY[]::TEXT[],

    CONSTRAINT "PaperSection_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExamAttemptCycle" (
    "id" UUID NOT NULL,
    "examId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'expected',
    "stageDates" JSONB NOT NULL,
    "sourceUrl" TEXT NOT NULL,
    "verifiedBy" UUID,
    "verifiedAt" TIMESTAMP(3),
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ExamAttemptCycle_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExamWatchChange" (
    "id" UUID NOT NULL,
    "watchUuid" UUID NOT NULL,
    "changeId" TEXT NOT NULL,
    "watchUrl" TEXT NOT NULL,
    "title" TEXT,
    "diffSummary" TEXT,
    "receivedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "reviewedBy" UUID,
    "reviewedAt" TIMESTAMP(3),
    "reviewNote" TEXT,
    "alertId" UUID,

    CONSTRAINT "ExamWatchChange_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExamAlert" (
    "id" UUID NOT NULL,
    "examId" UUID NOT NULL,
    "changeId" UUID,
    "kind" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "officialUrl" TEXT NOT NULL,
    "publishedBy" UUID NOT NULL,
    "publishedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ExamAlert_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExamAlertDraft" (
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

-- CreateTable
CREATE TABLE "CurrentAffairsCard" (
    "id" UUID NOT NULL,
    "title" TEXT NOT NULL,
    "summary" TEXT NOT NULL,
    "sourceName" TEXT NOT NULL,
    "sourceUrl" TEXT NOT NULL,
    "eventDate" DATE NOT NULL,
    "category" TEXT NOT NULL,
    "examCodes" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "status" TEXT NOT NULL DEFAULT 'draft',
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "publishedBy" UUID,
    "publishedAt" TIMESTAMP(3),

    CONSTRAINT "CurrentAffairsCard_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Post" (
    "id" UUID NOT NULL,
    "authorId" UUID NOT NULL,
    "trackCode" TEXT,
    "kind" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "imageUrl" TEXT,
    "repostOfId" UUID,
    "likeCount" INTEGER NOT NULL DEFAULT 0,
    "commentCount" INTEGER NOT NULL DEFAULT 0,
    "repostCount" INTEGER NOT NULL DEFAULT 0,
    "viewerCount" INTEGER NOT NULL DEFAULT 0,
    "hiddenAt" TIMESTAMP(3),
    "editedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Post_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PostComment" (
    "id" UUID NOT NULL,
    "postId" UUID NOT NULL,
    "authorId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "hiddenAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "parentCommentId" UUID,
    "replyToUserId" UUID,
    "likeCount" INTEGER NOT NULL DEFAULT 0,
    "replyCount" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "PostComment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PostCommentLike" (
    "commentId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostCommentLike_pkey" PRIMARY KEY ("commentId","userId")
);

-- CreateTable
CREATE TABLE "PostLike" (
    "postId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostLike_pkey" PRIMARY KEY ("postId","userId")
);

-- CreateTable
CREATE TABLE "PostSave" (
    "postId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostSave_pkey" PRIMARY KEY ("postId","userId")
);

-- CreateTable
CREATE TABLE "Follow" (
    "followerId" UUID NOT NULL,
    "followeeId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Follow_pkey" PRIMARY KEY ("followerId","followeeId")
);

-- CreateTable
CREATE TABLE "PostReaction" (
    "postId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "type" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PostReaction_pkey" PRIMARY KEY ("postId","userId")
);

-- CreateTable
CREATE TABLE "PostUpload" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "usedAt" TIMESTAMP(3),
    "postId" UUID,

    CONSTRAINT "PostUpload_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PostImage" (
    "id" UUID NOT NULL,
    "postId" UUID NOT NULL,
    "position" INTEGER NOT NULL,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,

    CONSTRAINT "PostImage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PostView" (
    "postId" UUID NOT NULL,
    "viewerId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostView_pkey" PRIMARY KEY ("postId","viewerId","day")
);

-- CreateTable
CREATE TABLE "UserSocial" (
    "userId" UUID NOT NULL,
    "bio" TEXT NOT NULL DEFAULT '',
    "isPrivate" BOOLEAN NOT NULL DEFAULT false,
    "allowDmFromAnyone" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserSocial_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "FollowRequest" (
    "requesterId" UUID NOT NULL,
    "targetId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "FollowRequest_pkey" PRIMARY KEY ("requesterId","targetId")
);

-- CreateTable
CREATE TABLE "PostBoost" (
    "id" UUID NOT NULL,
    "postId" UUID NOT NULL,
    "authorId" UUID NOT NULL,
    "trackCode" TEXT,
    "sparks" INTEGER NOT NULL,
    "startsAt" TIMESTAMP(3) NOT NULL,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "refundedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PostBoost_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "FocusSession" (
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

-- CreateTable
CREATE TABLE "StudyTask" (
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

-- CreateTable
CREATE TABLE "FocusSettings" (
    "userId" UUID NOT NULL,
    "dailyGoalMinutes" INTEGER NOT NULL DEFAULT 120,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "FocusSettings_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "Room" (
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
CREATE TABLE "RoomPeer" (
    "roomId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "leftAt" TIMESTAMP(3),
    "removed" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "RoomPeer_pkey" PRIMARY KEY ("roomId","userId")
);

-- CreateTable
CREATE TABLE "RoomSignal" (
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
CREATE TABLE "CalendarFeed" (
    "userId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CalendarFeed_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "DistractingApp" (
    "packageName" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "defaultBlocked" BOOLEAN NOT NULL DEFAULT true,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "updatedBy" TEXT,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DistractingApp_pkey" PRIMARY KEY ("packageName")
);

-- CreateTable
CREATE TABLE "OddsConfig" (
    "id" UUID NOT NULL,
    "game" TEXT NOT NULL,
    "version" INTEGER NOT NULL,
    "table" JSONB NOT NULL,
    "publishedBy" UUID NOT NULL,
    "publishedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "OddsConfig_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GameResult" (
    "id" UUID NOT NULL,
    "game" TEXT NOT NULL,
    "matchId" UUID,
    "userId" UUID NOT NULL,
    "ranked" BOOLEAN NOT NULL,
    "vsBot" BOOLEAN NOT NULL DEFAULT false,
    "outcome" JSONB NOT NULL,
    "oddsVersion" INTEGER,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "GameResult_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DailySpin" (
    "userId" UUID NOT NULL,
    "day" TEXT NOT NULL,
    "prizeId" TEXT NOT NULL,
    "amount" INTEGER NOT NULL,
    "roll" INTEGER NOT NULL,
    "oddsVersion" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "DailySpin_pkey" PRIMARY KEY ("userId","day")
);

-- CreateTable
CREATE TABLE "ConfidenceDuel" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "questions" JSONB NOT NULL,
    "startedAt" TIMESTAMP(3) NOT NULL,
    "submittedAt" TIMESTAMP(3),
    "pointsAwarded" INTEGER NOT NULL DEFAULT 0,
    "result" JSONB,

    CONSTRAINT "ConfidenceDuel_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GuardianRequest" (
    "id" UUID NOT NULL,
    "ref" TEXT NOT NULL,
    "secretHash" TEXT NOT NULL,
    "pairingHash" TEXT NOT NULL,
    "guardianEmailHash" TEXT NOT NULL,
    "dateOfBirth" DATE NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "lockedAt" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'pending',
    "approvedGuardianId" UUID,
    "approvedAt" TIMESTAMP(3),
    "consentVersion" TEXT,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSentAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sendCount" INTEGER NOT NULL DEFAULT 1,

    CONSTRAINT "GuardianRequest_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GuardianLink" (
    "id" UUID NOT NULL,
    "guardianId" UUID NOT NULL,
    "childId" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "consentVersion" TEXT NOT NULL,
    "consentedAt" TIMESTAMP(3) NOT NULL,
    "pausedAt" TIMESTAMP(3),
    "revokedAt" TIMESTAMP(3),
    "revokedBy" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "GuardianLink_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Institution" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "type" "InstitutionType" NOT NULL,
    "contactName" TEXT NOT NULL,
    "contactEmail" TEXT NOT NULL,
    "contactPhone" TEXT,
    "status" "InstitutionStatus" NOT NULL DEFAULT 'active',
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Institution_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InstitutionAdmin" (
    "id" UUID NOT NULL,
    "institutionId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "grantedBy" UUID NOT NULL,
    "grantedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMP(3),

    CONSTRAINT "InstitutionAdmin_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Batch" (
    "id" UUID NOT NULL,
    "institutionId" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "examCode" TEXT NOT NULL,
    "examDate" DATE,
    "archivedAt" TIMESTAMP(3),
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Batch_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "BatchInvite" (
    "id" UUID NOT NULL,
    "batchId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3),
    "revokedAt" TIMESTAMP(3),
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "BatchInvite_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SeatPlan" (
    "id" UUID NOT NULL,
    "institutionId" UUID NOT NULL,
    "seats" INTEGER NOT NULL,
    "startsAt" TIMESTAMP(3) NOT NULL,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "pricePaise" INTEGER NOT NULL,
    "status" "SeatPlanStatus" NOT NULL DEFAULT 'active',
    "paidVia" TEXT NOT NULL,
    "paymentRef" TEXT,
    "createdBy" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "cancelledAt" TIMESTAMP(3),

    CONSTRAINT "SeatPlan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Seat" (
    "id" UUID NOT NULL,
    "institutionId" UUID NOT NULL,
    "batchId" UUID NOT NULL,
    "planId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "status" "SeatStatus" NOT NULL DEFAULT 'active',
    "consentAt" TIMESTAMP(3) NOT NULL,
    "consentVersion" TEXT NOT NULL,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "endedAt" TIMESTAMP(3),
    "endedBy" UUID,
    "endReason" TEXT,

    CONSTRAINT "Seat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "InstitutionInvite" (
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

-- CreateTable
CREATE TABLE "FeatureFlag" (
    "key" TEXT NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT false,
    "rules" JSONB,
    "updatedBy" UUID NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "FeatureFlag_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "EmergencySwitch" (
    "key" TEXT NOT NULL,
    "on" BOOLEAN NOT NULL DEFAULT false,
    "reason" TEXT,
    "updatedBy" UUID NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EmergencySwitch_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "Setting" (
    "key" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "updatedBy" UUID,
    "updatedAt" TIMESTAMP(3) DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Setting_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "DeskNotification" (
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

-- CreateTable
CREATE TABLE "DeskNotificationRead" (
    "userId" UUID NOT NULL,
    "notificationId" UUID NOT NULL,
    "readAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DeskNotificationRead_pkey" PRIMARY KEY ("userId","notificationId")
);

-- CreateTable
CREATE TABLE "DeskTourSeen" (
    "userId" UUID NOT NULL,
    "tour" TEXT NOT NULL,
    "seenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DeskTourSeen_pkey" PRIMARY KEY ("userId","tour")
);

-- CreateTable
CREATE TABLE "Challenge" (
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

-- CreateTable
CREATE TABLE "UserTopicState" (
    "userId" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "litAt" TIMESTAMP(3),
    "steadyLevel" INTEGER NOT NULL DEFAULT 0,
    "goldAt" TIMESTAMP(3),
    "nextDueAt" TIMESTAMP(3),
    "dimState" "DimState" NOT NULL DEFAULT 'bright',
    "shieldUntil" TIMESTAMP(3),
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "lessonCompletedAt" TIMESTAMP(3),
    "steadyEarnedAt" TIMESTAMP(3),
    "dimSince" TIMESTAMP(3),
    "lastCheckAt" TIMESTAMP(3),
    "rowVersion" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "UserTopicState_pkey" PRIMARY KEY ("userId","topicId")
);

-- CreateTable
CREATE TABLE "TopicCheck" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "kind" "CheckKind" NOT NULL,
    "questionIds" UUID[],
    "passMark" INTEGER NOT NULL,
    "issuedAt" TIMESTAMP(3) NOT NULL,
    "deadlineAt" TIMESTAMP(3),
    "submittedAt" TIMESTAMP(3),
    "correct" INTEGER,
    "passed" BOOLEAN,
    "source" "ActionSource" NOT NULL DEFAULT 'online',
    "configVersion" TEXT NOT NULL,

    CONSTRAINT "TopicCheck_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RingEvent" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "at" TIMESTAMP(3) NOT NULL,
    "source" "ActionSource" NOT NULL,
    "clientActionId" UUID,
    "checkId" UUID,
    "details" JSONB,

    CONSTRAINT "RingEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserRank" (
    "userId" UUID NOT NULL,
    "familyCode" TEXT,
    "level" INTEGER NOT NULL,
    "xp" INTEGER NOT NULL,
    "configVersion" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserRank_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "ModerationCase" (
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

-- CreateTable
CREATE TABLE "CaseReport" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "reporterId" UUID,
    "reason" TEXT NOT NULL,
    "note" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CaseReport_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Sanction" (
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

-- CreateTable
CREATE TABLE "Appeal" (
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

-- CreateTable
CREATE TABLE "PushToken" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "deviceId" TEXT NOT NULL,
    "platform" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" TIMESTAMP(3) NOT NULL,
    "revokedAt" TIMESTAMP(3),

    CONSTRAINT "PushToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AlertPreference" (
    "userId" UUID NOT NULL,
    "studyReminders" BOOLEAN NOT NULL DEFAULT true,
    "examAlerts" BOOLEAN NOT NULL DEFAULT true,
    "offers" BOOLEAN NOT NULL DEFAULT false,
    "socialAlerts" BOOLEAN NOT NULL DEFAULT true,
    "quietEnabled" BOOLEAN NOT NULL DEFAULT true,
    "quietStartMinute" INTEGER NOT NULL,
    "quietEndMinute" INTEGER NOT NULL,
    "morningAlertMinute" INTEGER NOT NULL,
    "dailyLimit" INTEGER NOT NULL DEFAULT 3,
    "nudgeFrequency" TEXT NOT NULL DEFAULT 'daily',
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "AlertPreference_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "SendLog" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "category" TEXT NOT NULL,
    "templateKey" TEXT NOT NULL,
    "dedupeKey" TEXT NOT NULL,
    "istDay" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sentAt" TIMESTAMP(3),
    "title" TEXT,
    "body" TEXT,
    "route" TEXT,
    "openedAt" TIMESTAMP(3),

    CONSTRAINT "SendLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "BadgeSeen" (
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "seenAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "BadgeSeen_pkey" PRIMARY KEY ("userId","kind")
);

-- CreateTable
CREATE TABLE "UserNotice" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "actorId" UUID,
    "route" TEXT,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "dedupeKey" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "readAt" TIMESTAMP(3),

    CONSTRAINT "UserNotice_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Plan" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "weekdayMinutes" INTEGER NOT NULL,
    "weekendMinutes" INTEGER NOT NULL,
    "pocketMinutes" INTEGER NOT NULL DEFAULT 10,
    "balance" INTEGER NOT NULL DEFAULT 0,
    "starterPathUntil" TEXT,
    "stretch" TEXT NOT NULL DEFAULT 'normal',
    "lastActiveIstDay" TEXT,
    "lastRebalancedAt" TIMESTAMP(3),
    "configVersion" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Plan_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PlanExam" (
    "planId" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "attemptCycleId" UUID,
    "examDate" DATE,
    "priority" INTEGER NOT NULL,

    CONSTRAINT "PlanExam_pkey" PRIMARY KEY ("planId","examCode")
);

-- CreateTable
CREATE TABLE "PlanItem" (
    "id" UUID NOT NULL,
    "planId" UUID NOT NULL,
    "istDay" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "examCode" TEXT,
    "topicId" UUID,
    "title" TEXT NOT NULL,
    "minutes" INTEGER NOT NULL,
    "order" INTEGER NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "doneAt" TIMESTAMP(3),

    CONSTRAINT "PlanItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StudyLog" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "topicId" UUID,
    "minutes" INTEGER NOT NULL DEFAULT 0,
    "at" TIMESTAMP(3) NOT NULL,
    "istDay" TEXT NOT NULL,
    "source" TEXT NOT NULL,
    "clientActionId" UUID,
    "details" JSONB,

    CONSTRAINT "StudyLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PracticeSession" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "mode" "PracticeMode" NOT NULL,
    "examCode" TEXT NOT NULL,
    "subjectCode" TEXT,
    "topicId" UUID,
    "drillId" UUID,
    "questionIds" UUID[],
    "startedAt" TIMESTAMP(3) NOT NULL,
    "closedAt" TIMESTAMP(3),

    CONSTRAINT "PracticeSession_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PracticeAnswer" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "clientActionId" UUID NOT NULL,
    "sessionId" UUID,
    "questionId" UUID NOT NULL,
    "questionVersion" INTEGER NOT NULL,
    "topicId" UUID NOT NULL,
    "mode" "PracticeMode" NOT NULL,
    "chosenOptionIds" TEXT[],
    "correct" BOOLEAN NOT NULL,
    "timeMs" INTEGER NOT NULL,
    "confidence" TEXT,
    "answeredAt" TIMESTAMP(3) NOT NULL,
    "istDay" TEXT NOT NULL,
    "countsToLimit" BOOLEAN NOT NULL,
    "studyLogOnly" BOOLEAN NOT NULL DEFAULT false,
    "source" TEXT NOT NULL DEFAULT 'online',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PracticeAnswer_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PracticeDayCounter" (
    "userId" UUID NOT NULL,
    "istDay" TEXT NOT NULL,
    "counted" INTEGER NOT NULL DEFAULT 0,
    "limitSheetShown" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "PracticeDayCounter_pkey" PRIMARY KEY ("userId","istDay")
);

-- CreateTable
CREATE TABLE "MistakeTally" (
    "userId" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "wrongCount" INTEGER NOT NULL DEFAULT 0,
    "windowStart" TIMESTAMP(3) NOT NULL,
    "lastWrongAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "MistakeTally_pkey" PRIMARY KEY ("userId","topicId")
);

-- CreateTable
CREATE TABLE "ConceptDrill" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "reason" TEXT NOT NULL,
    "questionIds" UUID[],
    "status" TEXT NOT NULL DEFAULT 'open',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ConceptDrill_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ExpoChallenge" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "questionIds" UUID[],
    "createdAt" TIMESTAMP(3) NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "submittedAt" TIMESTAMP(3),
    "score" INTEGER,
    "leftApp" INTEGER,
    "screenCaptures" INTEGER,
    "challengeId" UUID,

    CONSTRAINT "ExpoChallenge_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StickerCode" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "challengeId" UUID,
    "code" TEXT NOT NULL,
    "reason" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL,
    "redeemedAt" TIMESTAMP(3),
    "redeemedBy" UUID,

    CONSTRAINT "StickerCode_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ReadinessSnapshot" (
    "userId" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "istDay" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "coverage" INTEGER,
    "memory" INTEGER,
    "examPerformance" INTEGER,
    "speed" INTEGER,
    "litPct" INTEGER NOT NULL,
    "steadyPct" INTEGER NOT NULL,
    "goldPct" INTEGER NOT NULL,
    "configVersion" TEXT NOT NULL,
    "computedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ReadinessSnapshot_pkey" PRIMARY KEY ("userId","examCode","istDay")
);

-- CreateTable
CREATE TABLE "SundayReport" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "weekStart" TEXT NOT NULL,
    "tier" TEXT NOT NULL,
    "body" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "sentAt" TIMESTAMP(3),

    CONSTRAINT "SundayReport_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ReferralCode" (
    "userId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ReferralCode_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "Referral" (
    "id" UUID NOT NULL,
    "referrerId" UUID NOT NULL,
    "inviteeId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "claimedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "qualifiedAt" TIMESTAMP(3),
    "inviteeRewardedAt" TIMESTAMP(3),
    "referrerRewardedAt" TIMESTAMP(3),
    "referrerRewardMonth" TEXT,

    CONSTRAINT "Referral_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RoleAssignment" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "role" "Role" NOT NULL,
    "scopeId" UUID,
    "grantedBy" UUID NOT NULL,
    "grantedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMP(3),

    CONSTRAINT "RoleAssignment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ApprovalRequest" (
    "id" UUID NOT NULL,
    "action" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "requestedBy" UUID NOT NULL,
    "approvedBy" UUID,
    "decidedAt" TIMESTAMP(3),
    "status" TEXT NOT NULL DEFAULT 'pending',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ApprovalRequest_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RolePermission" (
    "role" "Role" NOT NULL,
    "permission" TEXT NOT NULL,
    "updatedBy" UUID,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "RolePermission_pkey" PRIMARY KEY ("role","permission")
);

-- CreateTable
CREATE TABLE "StaffAccess" (
    "userId" UUID NOT NULL,
    "disabledAt" TIMESTAMP(3) NOT NULL,
    "disabledBy" UUID NOT NULL,
    "reason" TEXT,

    CONSTRAINT "StaffAccess_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "Squad" (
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
    "iconKey" TEXT NOT NULL DEFAULT 'lamp',
    "pinnedMessageId" UUID,

    CONSTRAINT "Squad_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SquadJoinRequest" (
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'pending',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "decidedAt" TIMESTAMP(3),

    CONSTRAINT "SquadJoinRequest_pkey" PRIMARY KEY ("squadId","userId")
);

-- CreateTable
CREATE TABLE "SquadMember" (
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "role" TEXT NOT NULL DEFAULT 'member',
    "showStudying" BOOLEAN NOT NULL DEFAULT true,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastReadAt" TIMESTAMP(3),
    "mutedAt" TIMESTAMP(3),
    "lastDeliveredAt" TIMESTAMP(3),
    "lastSeenReceiptAt" TIMESTAMP(3),

    CONSTRAINT "SquadMember_pkey" PRIMARY KEY ("squadId","userId")
);

-- CreateTable
CREATE TABLE "ChatMessage" (
    "id" UUID NOT NULL,
    "squadId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "hiddenAt" TIMESTAMP(3),
    "kind" TEXT NOT NULL DEFAULT 'text',
    "replyToId" UUID,
    "forwarded" BOOLEAN NOT NULL DEFAULT false,
    "imagePath" TEXT,
    "shareType" TEXT,
    "shareId" TEXT,
    "shareTitle" TEXT,
    "shareSubtitle" TEXT,
    "deletedAt" TIMESTAMP(3),
    "deletedBy" UUID,

    CONSTRAINT "ChatMessage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ChatMessageReaction" (
    "messageId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "emoji" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ChatMessageReaction_pkey" PRIMARY KEY ("messageId","userId")
);

-- CreateTable
CREATE TABLE "ChatMessageStar" (
    "messageId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ChatMessageStar_pkey" PRIMARY KEY ("messageId","userId")
);

-- CreateTable
CREATE TABLE "ChatMessageHidden" (
    "messageId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ChatMessageHidden_pkey" PRIMARY KEY ("messageId","userId")
);

-- CreateTable
CREATE TABLE "ChatPrivacy" (
    "userId" UUID NOT NULL,
    "lastSeenAt" TIMESTAMP(3),
    "lastSeenVisibility" TEXT NOT NULL DEFAULT 'contacts',
    "readReceipts" BOOLEAN NOT NULL DEFAULT true,
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ChatPrivacy_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "SquadNudge" (
    "id" UUID NOT NULL,
    "squadId" UUID NOT NULL,
    "fromUserId" UUID NOT NULL,
    "toUserId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "seenAt" TIMESTAMP(3),

    CONSTRAINT "SquadNudge_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DirectChat" (
    "id" UUID NOT NULL,
    "userLow" UUID NOT NULL,
    "userHigh" UUID NOT NULL,
    "disappearSeconds" INTEGER NOT NULL DEFAULT 604800,
    "lastMessageAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "pinnedMessageId" UUID,

    CONSTRAINT "DirectChat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DirectChatMember" (
    "chatId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "mutedAt" TIMESTAMP(3),
    "clearedAt" TIMESTAMP(3),
    "lastReadAt" TIMESTAMP(3),
    "lastDeliveredAt" TIMESTAMP(3),
    "lastSeenReceiptAt" TIMESTAMP(3),

    CONSTRAINT "DirectChatMember_pkey" PRIMARY KEY ("chatId","userId")
);

-- CreateTable
CREATE TABLE "DirectMessage" (
    "id" UUID NOT NULL,
    "chatId" UUID NOT NULL,
    "senderId" UUID NOT NULL,
    "ciphertext" BYTEA NOT NULL,
    "nonce" BYTEA NOT NULL,
    "keyVersion" INTEGER NOT NULL DEFAULT 1,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3),
    "hiddenAt" TIMESTAMP(3),
    "replyToId" UUID,
    "forwarded" BOOLEAN NOT NULL DEFAULT false,
    "imagePath" TEXT,
    "deletedAt" TIMESTAMP(3),
    "deletedBy" UUID,

    CONSTRAINT "DirectMessage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Ticket" (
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

-- CreateTable
CREATE TABLE "TicketMessage" (
    "id" UUID NOT NULL,
    "ticketId" UUID NOT NULL,
    "authorId" UUID,
    "kind" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TicketMessage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SavedReply" (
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

-- CreateTable
CREATE TABLE "TicketImage" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "ticketId" UUID,
    "path" TEXT NOT NULL,
    "contentType" TEXT NOT NULL,
    "bytes" INTEGER NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TicketImage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Subject" (
    "id" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "order" INTEGER NOT NULL,

    CONSTRAINT "Subject_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Topic" (
    "id" UUID NOT NULL,
    "subjectId" UUID NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "order" INTEGER NOT NULL,
    "level" TEXT NOT NULL DEFAULT 'core',
    "retiredAt" TIMESTAMP(3),

    CONSTRAINT "Topic_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TopicExamTag" (
    "topicId" UUID NOT NULL,
    "examCode" TEXT NOT NULL,
    "priority" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "TopicExamTag_pkey" PRIMARY KEY ("topicId","examCode")
);

-- CreateTable
CREATE TABLE "TextbookRef" (
    "id" UUID NOT NULL,
    "topicId" UUID NOT NULL,
    "book" TEXT NOT NULL,
    "classLevel" INTEGER,
    "chapter" TEXT,
    "pages" TEXT,
    "url" TEXT,

    CONSTRAINT "TextbookRef_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "GlossaryTerm" (
    "id" UUID NOT NULL,
    "term" TEXT NOT NULL,
    "meaning" TEXT NOT NULL,

    CONSTRAINT "GlossaryTerm_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "User" (
    "id" UUID NOT NULL,
    "email" TEXT,
    "isGuest" BOOLEAN NOT NULL DEFAULT false,
    "nickname" TEXT,
    "avatarId" INTEGER,
    "avatarKey" TEXT,
    "district" TEXT,
    "calmMode" BOOLEAN NOT NULL DEFAULT false,
    "liteMode" BOOLEAN,
    "hideFromLeaderboards" BOOLEAN NOT NULL DEFAULT false,
    "minorUntil" DATE,
    "pausedByGuardianAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "deletionRequestedAt" TIMESTAMP(3),
    "deletedAt" TIMESTAMP(3),

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserProfile" (
    "userId" UUID NOT NULL,
    "dateOfBirth" DATE NOT NULL,
    "qualification" TEXT NOT NULL,
    "degreeSubject" TEXT,
    "community" TEXT,
    "pstm" BOOLEAN,
    "specialCategories" TEXT[],
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserProfile_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "Consent" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "purpose" TEXT NOT NULL,
    "granted" BOOLEAN NOT NULL,
    "noticeVersion" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Consent_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "IdempotencyRecord_expiresAt_idx" ON "IdempotencyRecord"("expiresAt");

-- CreateIndex
CREATE INDEX "WebhookEvent_expiresAt_idx" ON "WebhookEvent"("expiresAt");

-- CreateIndex
CREATE INDEX "SyncReceipt_userId_acceptedAt_idx" ON "SyncReceipt"("userId", "acceptedAt");

-- CreateIndex
CREATE INDEX "RateLimitCounter_resetAt_idx" ON "RateLimitCounter"("resetAt");

-- CreateIndex
CREATE INDEX "OneTimeToken_expiresAt_idx" ON "OneTimeToken"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "JobQueueItem_jobId_key" ON "JobQueueItem"("jobId");

-- CreateIndex
CREATE INDEX "JobQueueItem_queue_status_runAt_idx" ON "JobQueueItem"("queue", "status", "runAt");

-- CreateIndex
CREATE INDEX "EmailSendLog_sentAt_idx" ON "EmailSendLog"("sentAt");

-- CreateIndex
CREATE INDEX "EmailSendLog_provider_sentAt_idx" ON "EmailSendLog"("provider", "sentAt");

-- CreateIndex
CREATE INDEX "AiUsageDaily_subjectId_idx" ON "AiUsageDaily"("subjectId");

-- CreateIndex
CREATE INDEX "AiBudgetCounter_expiresAt_idx" ON "AiBudgetCounter"("expiresAt");

-- CreateIndex
CREATE INDEX "AiBudgetCounter_subjectId_idx" ON "AiBudgetCounter"("subjectId");

-- CreateIndex
CREATE INDEX "AiAnswerCache_expiresAt_idx" ON "AiAnswerCache"("expiresAt");

-- CreateIndex
CREATE INDEX "AiAbuseBlock_until_idx" ON "AiAbuseBlock"("until");

-- CreateIndex
CREATE INDEX "AiAbuseState_expiresAt_idx" ON "AiAbuseState"("expiresAt");

-- CreateIndex
CREATE INDEX "AiInFlightRun_subjectId_leaseUntil_idx" ON "AiInFlightRun"("subjectId", "leaseUntil");

-- CreateIndex
CREATE INDEX "AiInFlightRun_leaseUntil_idx" ON "AiInFlightRun"("leaseUntil");

-- CreateIndex
CREATE INDEX "AnalyticsEvent_createdAt_idx" ON "AnalyticsEvent"("createdAt");

-- CreateIndex
CREATE INDEX "AnalyticsEvent_istDay_name_idx" ON "AnalyticsEvent"("istDay", "name");

-- CreateIndex
CREATE INDEX "AnalyticsEvent_userId_idx" ON "AnalyticsEvent"("userId");

-- CreateIndex
CREATE INDEX "AnalyticsActiveDay_istDay_idx" ON "AnalyticsActiveDay"("istDay");

-- CreateIndex
CREATE INDEX "AnalyticsCohort_firstDay_idx" ON "AnalyticsCohort"("firstDay");

-- CreateIndex
CREATE INDEX "AuditLog_entityType_entityId_idx" ON "AuditLog"("entityType", "entityId");

-- CreateIndex
CREATE INDEX "AuditLog_severity_at_idx" ON "AuditLog"("severity", "at");

-- CreateIndex
CREATE INDEX "AuditLog_actorId_at_idx" ON "AuditLog"("actorId", "at");

-- CreateIndex
CREATE INDEX "AuditLog_action_at_idx" ON "AuditLog"("action", "at");

-- CreateIndex
CREATE INDEX "OtpCode_email_purpose_createdAt_idx" ON "OtpCode"("email", "purpose", "createdAt");

-- CreateIndex
CREATE INDEX "OtpCode_expiresAt_idx" ON "OtpCode"("expiresAt");

-- CreateIndex
CREATE INDEX "OtpAbuseBlock_blockedUntil_idx" ON "OtpAbuseBlock"("blockedUntil");

-- CreateIndex
CREATE INDEX "OtpAbuseBlock_updatedAt_idx" ON "OtpAbuseBlock"("updatedAt");

-- CreateIndex
CREATE INDEX "OtpAbuseEvent_at_idx" ON "OtpAbuseEvent"("at");

-- CreateIndex
CREATE INDEX "OtpAbuseEvent_reason_at_idx" ON "OtpAbuseEvent"("reason", "at");

-- CreateIndex
CREATE INDEX "Device_userId_idx" ON "Device"("userId");

-- CreateIndex
CREATE INDEX "Session_userId_idx" ON "Session"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "RefreshToken_tokenHash_key" ON "RefreshToken"("tokenHash");

-- CreateIndex
CREATE INDEX "RefreshToken_sessionId_idx" ON "RefreshToken"("sessionId");

-- CreateIndex
CREATE INDEX "Passkey_userId_idx" ON "Passkey"("userId");

-- CreateIndex
CREATE INDEX "PasskeyChallenge_expiresAt_idx" ON "PasskeyChallenge"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "Purchase_storeTxnId_key" ON "Purchase"("storeTxnId");

-- CreateIndex
CREATE INDEX "Purchase_userId_idx" ON "Purchase"("userId");

-- CreateIndex
CREATE INDEX "Entitlement_userId_kind_idx" ON "Entitlement"("userId", "kind");

-- CreateIndex
CREATE UNIQUE INDEX "Subscription_razorpaySubscriptionId_key" ON "Subscription"("razorpaySubscriptionId");

-- CreateIndex
CREATE INDEX "Subscription_userId_idx" ON "Subscription"("userId");

-- CreateIndex
CREATE INDEX "Subscription_status_updatedAt_idx" ON "Subscription"("status", "updatedAt");

-- CreateIndex
CREATE UNIQUE INDEX "Invoice_purchaseId_key" ON "Invoice"("purchaseId");

-- CreateIndex
CREATE UNIQUE INDEX "Invoice_number_key" ON "Invoice"("number");

-- CreateIndex
CREATE INDEX "Invoice_userId_issuedAt_idx" ON "Invoice"("userId", "issuedAt");

-- CreateIndex
CREATE UNIQUE INDEX "Invoice_fy_seq_key" ON "Invoice"("fy", "seq");

-- CreateIndex
CREATE UNIQUE INDEX "CreditNote_invoiceId_key" ON "CreditNote"("invoiceId");

-- CreateIndex
CREATE UNIQUE INDEX "CreditNote_number_key" ON "CreditNote"("number");

-- CreateIndex
CREATE UNIQUE INDEX "CreditNote_fy_seq_key" ON "CreditNote"("fy", "seq");

-- CreateIndex
CREATE INDEX "Refund_purchaseId_idx" ON "Refund"("purchaseId");

-- CreateIndex
CREATE INDEX "Refund_status_createdAt_idx" ON "Refund"("status", "createdAt");

-- CreateIndex
CREATE INDEX "Lesson_createdBy_status_idx" ON "Lesson"("createdBy", "status");

-- CreateIndex
CREATE INDEX "Lesson_topicId_status_idx" ON "Lesson"("topicId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Lesson_topicId_version_key" ON "Lesson"("topicId", "version");

-- CreateIndex
CREATE UNIQUE INDEX "Source_setName_key" ON "Source"("setName");

-- CreateIndex
CREATE INDEX "Question_topicId_status_difficulty_idx" ON "Question"("topicId", "status", "difficulty");

-- CreateIndex
CREATE INDEX "Question_pyqExamCode_pyqYear_status_idx" ON "Question"("pyqExamCode", "pyqYear", "status");

-- CreateIndex
CREATE INDEX "Question_createdBy_status_idx" ON "Question"("createdBy", "status");

-- CreateIndex
CREATE UNIQUE INDEX "QuestionVersion_questionId_version_key" ON "QuestionVersion"("questionId", "version");

-- CreateIndex
CREATE INDEX "Correction_questionId_idx" ON "Correction"("questionId");

-- CreateIndex
CREATE INDEX "QuestionReport_questionId_status_idx" ON "QuestionReport"("questionId", "status");

-- CreateIndex
CREATE INDEX "QuestionReport_userId_createdAt_idx" ON "QuestionReport"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "ContentPack_examCode_status_idx" ON "ContentPack"("examCode", "status");

-- CreateIndex
CREATE UNIQUE INDEX "ContentPack_code_version_key" ON "ContentPack"("code", "version");

-- CreateIndex
CREATE UNIQUE INDEX "PastPaper_sourceUrl_key" ON "PastPaper"("sourceUrl");

-- CreateIndex
CREATE INDEX "PastPaper_status_examCode_year_idx" ON "PastPaper"("status", "examCode", "year");

-- CreateIndex
CREATE UNIQUE INDEX "PaperQuestionDraft_questionId_key" ON "PaperQuestionDraft"("questionId");

-- CreateIndex
CREATE INDEX "PaperQuestionDraft_status_examCode_year_idx" ON "PaperQuestionDraft"("status", "examCode", "year");

-- CreateIndex
CREATE UNIQUE INDEX "PaperQuestionDraft_sourceUrl_questionNo_key" ON "PaperQuestionDraft"("sourceUrl", "questionNo");

-- CreateIndex
CREATE UNIQUE INDEX "SparksLedger_idempotencyKey_key" ON "SparksLedger"("idempotencyKey");

-- CreateIndex
CREATE INDEX "SparksLedger_userId_createdAt_idx" ON "SparksLedger"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "PointsLedger_idempotencyKey_key" ON "PointsLedger"("idempotencyKey");

-- CreateIndex
CREATE INDEX "PointsLedger_userId_createdAt_idx" ON "PointsLedger"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "TrophyLedger_idempotencyKey_key" ON "TrophyLedger"("idempotencyKey");

-- CreateIndex
CREATE INDEX "TrophyLedger_userId_seasonId_idx" ON "TrophyLedger"("userId", "seasonId");

-- CreateIndex
CREATE INDEX "XpAward_createdAt_idx" ON "XpAward"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "XpAward_userId_sourceKey_key" ON "XpAward"("userId", "sourceKey");

-- CreateIndex
CREATE INDEX "CosmeticItem_kind_active_sortOrder_idx" ON "CosmeticItem"("kind", "active", "sortOrder");

-- CreateIndex
CREATE INDEX "UserCosmetic_itemKey_idx" ON "UserCosmetic"("itemKey");

-- CreateIndex
CREATE INDEX "EngagementProfile_notifyMinute_lastActiveAt_idx" ON "EngagementProfile"("notifyMinute", "lastActiveAt");

-- CreateIndex
CREATE UNIQUE INDEX "Mock_code_key" ON "Mock"("code");

-- CreateIndex
CREATE INDEX "Mock_examCode_status_idx" ON "Mock"("examCode", "status");

-- CreateIndex
CREATE INDEX "Mock_kind_opensAt_idx" ON "Mock"("kind", "opensAt");

-- CreateIndex
CREATE INDEX "MockAttempt_userId_startedAt_idx" ON "MockAttempt"("userId", "startedAt");

-- CreateIndex
CREATE INDEX "MockAttempt_mockId_ranked_status_idx" ON "MockAttempt"("mockId", "ranked", "status");

-- CreateIndex
CREATE UNIQUE INDEX "MockAllowanceUse_attemptId_key" ON "MockAllowanceUse"("attemptId");

-- CreateIndex
CREATE INDEX "MockRank_mockId_rank_idx" ON "MockRank"("mockId", "rank");

-- CreateIndex
CREATE UNIQUE INDEX "Exam_code_key" ON "Exam"("code");

-- CreateIndex
CREATE UNIQUE INDEX "EligibilityRule_examId_version_key" ON "EligibilityRule"("examId", "version");

-- CreateIndex
CREATE INDEX "UserExamChoice_userId_idx" ON "UserExamChoice"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "ExamFamily_code_key" ON "ExamFamily"("code");

-- CreateIndex
CREATE UNIQUE INDEX "ExamStage_examId_code_key" ON "ExamStage"("examId", "code");

-- CreateIndex
CREATE UNIQUE INDEX "Paper_stageId_code_key" ON "Paper"("stageId", "code");

-- CreateIndex
CREATE UNIQUE INDEX "MarkingScheme_paperId_version_key" ON "MarkingScheme"("paperId", "version");

-- CreateIndex
CREATE UNIQUE INDEX "PaperSection_schemeId_code_key" ON "PaperSection"("schemeId", "code");

-- CreateIndex
CREATE UNIQUE INDEX "ExamAttemptCycle_examId_code_key" ON "ExamAttemptCycle"("examId", "code");

-- CreateIndex
CREATE INDEX "ExamWatchChange_status_receivedAt_idx" ON "ExamWatchChange"("status", "receivedAt");

-- CreateIndex
CREATE UNIQUE INDEX "ExamWatchChange_watchUuid_changeId_key" ON "ExamWatchChange"("watchUuid", "changeId");

-- CreateIndex
CREATE UNIQUE INDEX "ExamAlert_changeId_key" ON "ExamAlert"("changeId");

-- CreateIndex
CREATE INDEX "ExamAlert_examId_publishedAt_idx" ON "ExamAlert"("examId", "publishedAt");

-- CreateIndex
CREATE INDEX "ExamAlertDraft_status_createdAt_idx" ON "ExamAlertDraft"("status", "createdAt");

-- CreateIndex
CREATE INDEX "CurrentAffairsCard_status_eventDate_id_idx" ON "CurrentAffairsCard"("status", "eventDate", "id");

-- CreateIndex
CREATE INDEX "Post_createdAt_idx" ON "Post"("createdAt");

-- CreateIndex
CREATE INDEX "Post_trackCode_createdAt_idx" ON "Post"("trackCode", "createdAt");

-- CreateIndex
CREATE INDEX "Post_authorId_createdAt_idx" ON "Post"("authorId", "createdAt");

-- CreateIndex
CREATE INDEX "PostComment_postId_createdAt_idx" ON "PostComment"("postId", "createdAt");

-- CreateIndex
CREATE INDEX "PostComment_parentCommentId_createdAt_idx" ON "PostComment"("parentCommentId", "createdAt");

-- CreateIndex
CREATE INDEX "PostCommentLike_userId_idx" ON "PostCommentLike"("userId");

-- CreateIndex
CREATE INDEX "PostLike_userId_idx" ON "PostLike"("userId");

-- CreateIndex
CREATE INDEX "PostSave_userId_createdAt_idx" ON "PostSave"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "Follow_followeeId_createdAt_idx" ON "Follow"("followeeId", "createdAt");

-- CreateIndex
CREATE INDEX "Follow_followerId_createdAt_idx" ON "Follow"("followerId", "createdAt");

-- CreateIndex
CREATE INDEX "PostReaction_postId_type_idx" ON "PostReaction"("postId", "type");

-- CreateIndex
CREATE INDEX "PostReaction_userId_idx" ON "PostReaction"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "PostUpload_path_key" ON "PostUpload"("path");

-- CreateIndex
CREATE INDEX "PostUpload_userId_createdAt_idx" ON "PostUpload"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "PostImage_path_key" ON "PostImage"("path");

-- CreateIndex
CREATE INDEX "PostImage_postId_position_idx" ON "PostImage"("postId", "position");

-- CreateIndex
CREATE INDEX "PostView_viewerId_idx" ON "PostView"("viewerId");

-- CreateIndex
CREATE INDEX "FollowRequest_targetId_createdAt_idx" ON "FollowRequest"("targetId", "createdAt");

-- CreateIndex
CREATE INDEX "PostBoost_postId_endsAt_idx" ON "PostBoost"("postId", "endsAt");

-- CreateIndex
CREATE INDEX "PostBoost_trackCode_endsAt_idx" ON "PostBoost"("trackCode", "endsAt");

-- CreateIndex
CREATE INDEX "PostBoost_authorId_endsAt_idx" ON "PostBoost"("authorId", "endsAt");

-- CreateIndex
CREATE INDEX "FocusSession_userId_startedAt_idx" ON "FocusSession"("userId", "startedAt");

-- CreateIndex
CREATE INDEX "FocusSession_status_startedAt_idx" ON "FocusSession"("status", "startedAt");

-- CreateIndex
CREATE INDEX "StudyTask_userId_day_idx" ON "StudyTask"("userId", "day");

-- CreateIndex
CREATE UNIQUE INDEX "Room_inviteCode_key" ON "Room"("inviteCode");

-- CreateIndex
CREATE INDEX "Room_status_endsAt_idx" ON "Room"("status", "endsAt");

-- CreateIndex
CREATE INDEX "Room_squadId_status_idx" ON "Room"("squadId", "status");

-- CreateIndex
CREATE INDEX "RoomPeer_userId_leftAt_idx" ON "RoomPeer"("userId", "leftAt");

-- CreateIndex
CREATE INDEX "RoomSignal_roomId_toUserId_createdAt_idx" ON "RoomSignal"("roomId", "toUserId", "createdAt");

-- CreateIndex
CREATE INDEX "RoomSignal_roomId_fromUserId_createdAt_idx" ON "RoomSignal"("roomId", "fromUserId", "createdAt");

-- CreateIndex
CREATE INDEX "RoomSignal_createdAt_idx" ON "RoomSignal"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "CalendarFeed_tokenHash_key" ON "CalendarFeed"("tokenHash");

-- CreateIndex
CREATE INDEX "DistractingApp_active_idx" ON "DistractingApp"("active");

-- CreateIndex
CREATE UNIQUE INDEX "OddsConfig_game_version_key" ON "OddsConfig"("game", "version");

-- CreateIndex
CREATE INDEX "GameResult_userId_game_createdAt_idx" ON "GameResult"("userId", "game", "createdAt");

-- CreateIndex
CREATE INDEX "ConfidenceDuel_userId_submittedAt_idx" ON "ConfidenceDuel"("userId", "submittedAt");

-- CreateIndex
CREATE UNIQUE INDEX "GuardianRequest_ref_key" ON "GuardianRequest"("ref");

-- CreateIndex
CREATE INDEX "GuardianRequest_expiresAt_idx" ON "GuardianRequest"("expiresAt");

-- CreateIndex
CREATE INDEX "GuardianRequest_guardianEmailHash_createdAt_idx" ON "GuardianRequest"("guardianEmailHash", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "GuardianLink_childId_key" ON "GuardianLink"("childId");

-- CreateIndex
CREATE INDEX "GuardianLink_guardianId_status_idx" ON "GuardianLink"("guardianId", "status");

-- CreateIndex
CREATE INDEX "InstitutionAdmin_userId_revokedAt_idx" ON "InstitutionAdmin"("userId", "revokedAt");

-- CreateIndex
CREATE INDEX "InstitutionAdmin_institutionId_revokedAt_idx" ON "InstitutionAdmin"("institutionId", "revokedAt");

-- CreateIndex
CREATE INDEX "Batch_institutionId_archivedAt_idx" ON "Batch"("institutionId", "archivedAt");

-- CreateIndex
CREATE UNIQUE INDEX "BatchInvite_code_key" ON "BatchInvite"("code");

-- CreateIndex
CREATE INDEX "BatchInvite_batchId_revokedAt_idx" ON "BatchInvite"("batchId", "revokedAt");

-- CreateIndex
CREATE INDEX "SeatPlan_institutionId_status_idx" ON "SeatPlan"("institutionId", "status");

-- CreateIndex
CREATE INDEX "Seat_institutionId_status_idx" ON "Seat"("institutionId", "status");

-- CreateIndex
CREATE INDEX "Seat_userId_status_idx" ON "Seat"("userId", "status");

-- CreateIndex
CREATE INDEX "Seat_batchId_status_idx" ON "Seat"("batchId", "status");

-- CreateIndex
CREATE INDEX "Seat_planId_status_idx" ON "Seat"("planId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "InstitutionInvite_tokenHash_key" ON "InstitutionInvite"("tokenHash");

-- CreateIndex
CREATE INDEX "InstitutionInvite_institutionId_status_idx" ON "InstitutionInvite"("institutionId", "status");

-- CreateIndex
CREATE INDEX "InstitutionInvite_email_status_idx" ON "InstitutionInvite"("email", "status");

-- CreateIndex
CREATE UNIQUE INDEX "DeskNotification_dedupeKey_key" ON "DeskNotification"("dedupeKey");

-- CreateIndex
CREATE INDEX "DeskNotification_createdAt_idx" ON "DeskNotification"("createdAt");

-- CreateIndex
CREATE INDEX "DeskNotification_type_createdAt_idx" ON "DeskNotification"("type", "createdAt");

-- CreateIndex
CREATE INDEX "DeskNotificationRead_userId_idx" ON "DeskNotificationRead"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "Challenge_slug_key" ON "Challenge"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "Challenge_setName_key" ON "Challenge"("setName");

-- CreateIndex
CREATE INDEX "Challenge_status_startsAt_idx" ON "Challenge"("status", "startsAt");

-- CreateIndex
CREATE INDEX "UserTopicState_nextDueAt_idx" ON "UserTopicState"("nextDueAt");

-- CreateIndex
CREATE INDEX "UserTopicState_userId_updatedAt_idx" ON "UserTopicState"("userId", "updatedAt");

-- CreateIndex
CREATE INDEX "UserTopicState_dimState_dimSince_idx" ON "UserTopicState"("dimState", "dimSince");

-- CreateIndex
CREATE INDEX "TopicCheck_userId_topicId_issuedAt_idx" ON "TopicCheck"("userId", "topicId", "issuedAt");

-- CreateIndex
CREATE INDEX "RingEvent_userId_at_idx" ON "RingEvent"("userId", "at");

-- CreateIndex
CREATE INDEX "RingEvent_userId_topicId_at_idx" ON "RingEvent"("userId", "topicId", "at");

-- CreateIndex
CREATE UNIQUE INDEX "RingEvent_userId_clientActionId_key" ON "RingEvent"("userId", "clientActionId");

-- CreateIndex
CREATE INDEX "ModerationCase_status_autoFlagged_createdAt_idx" ON "ModerationCase"("status", "autoFlagged", "createdAt");

-- CreateIndex
CREATE INDEX "ModerationCase_targetUserId_idx" ON "ModerationCase"("targetUserId");

-- CreateIndex
CREATE UNIQUE INDEX "ModerationCase_targetKind_targetId_key" ON "ModerationCase"("targetKind", "targetId");

-- CreateIndex
CREATE UNIQUE INDEX "CaseReport_caseId_reporterId_key" ON "CaseReport"("caseId", "reporterId");

-- CreateIndex
CREATE INDEX "Sanction_userId_createdAt_idx" ON "Sanction"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Appeal_sanctionId_key" ON "Appeal"("sanctionId");

-- CreateIndex
CREATE INDEX "Appeal_status_createdAt_idx" ON "Appeal"("status", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "PushToken_token_key" ON "PushToken"("token");

-- CreateIndex
CREATE UNIQUE INDEX "PushToken_userId_deviceId_key" ON "PushToken"("userId", "deviceId");

-- CreateIndex
CREATE UNIQUE INDEX "SendLog_dedupeKey_key" ON "SendLog"("dedupeKey");

-- CreateIndex
CREATE INDEX "SendLog_userId_istDay_category_idx" ON "SendLog"("userId", "istDay", "category");

-- CreateIndex
CREATE INDEX "SendLog_userId_createdAt_idx" ON "SendLog"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "SendLog_istDay_templateKey_idx" ON "SendLog"("istDay", "templateKey");

-- CreateIndex
CREATE UNIQUE INDEX "UserNotice_dedupeKey_key" ON "UserNotice"("dedupeKey");

-- CreateIndex
CREATE INDEX "UserNotice_userId_createdAt_idx" ON "UserNotice"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "UserNotice_actorId_idx" ON "UserNotice"("actorId");

-- CreateIndex
CREATE INDEX "UserNotice_userId_readAt_idx" ON "UserNotice"("userId", "readAt");

-- CreateIndex
CREATE UNIQUE INDEX "Plan_userId_key" ON "Plan"("userId");

-- CreateIndex
CREATE INDEX "PlanItem_planId_istDay_idx" ON "PlanItem"("planId", "istDay");

-- CreateIndex
CREATE INDEX "StudyLog_userId_istDay_idx" ON "StudyLog"("userId", "istDay");

-- CreateIndex
CREATE UNIQUE INDEX "StudyLog_userId_clientActionId_key" ON "StudyLog"("userId", "clientActionId");

-- CreateIndex
CREATE INDEX "PracticeSession_userId_startedAt_idx" ON "PracticeSession"("userId", "startedAt");

-- CreateIndex
CREATE INDEX "PracticeAnswer_userId_istDay_idx" ON "PracticeAnswer"("userId", "istDay");

-- CreateIndex
CREATE INDEX "PracticeAnswer_userId_correct_answeredAt_idx" ON "PracticeAnswer"("userId", "correct", "answeredAt");

-- CreateIndex
CREATE INDEX "PracticeAnswer_userId_topicId_idx" ON "PracticeAnswer"("userId", "topicId");

-- CreateIndex
CREATE UNIQUE INDEX "PracticeAnswer_userId_clientActionId_key" ON "PracticeAnswer"("userId", "clientActionId");

-- CreateIndex
CREATE INDEX "ConceptDrill_userId_status_idx" ON "ConceptDrill"("userId", "status");

-- CreateIndex
CREATE INDEX "ExpoChallenge_userId_createdAt_idx" ON "ExpoChallenge"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "ExpoChallenge_challengeId_idx" ON "ExpoChallenge"("challengeId");

-- CreateIndex
CREATE UNIQUE INDEX "StickerCode_code_key" ON "StickerCode"("code");

-- CreateIndex
CREATE UNIQUE INDEX "StickerCode_userId_challengeId_key" ON "StickerCode"("userId", "challengeId");

-- CreateIndex
CREATE INDEX "SundayReport_userId_createdAt_idx" ON "SundayReport"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "SundayReport_userId_weekStart_key" ON "SundayReport"("userId", "weekStart");

-- CreateIndex
CREATE UNIQUE INDEX "ReferralCode_code_key" ON "ReferralCode"("code");

-- CreateIndex
CREATE UNIQUE INDEX "Referral_inviteeId_key" ON "Referral"("inviteeId");

-- CreateIndex
CREATE INDEX "Referral_referrerId_claimedAt_idx" ON "Referral"("referrerId", "claimedAt");

-- CreateIndex
CREATE INDEX "Referral_referrerId_referrerRewardMonth_idx" ON "Referral"("referrerId", "referrerRewardMonth");

-- CreateIndex
CREATE INDEX "RoleAssignment_userId_role_idx" ON "RoleAssignment"("userId", "role");

-- CreateIndex
CREATE UNIQUE INDEX "Squad_inviteCode_key" ON "Squad"("inviteCode");

-- CreateIndex
CREATE INDEX "Squad_examCode_district_idx" ON "Squad"("examCode", "district");

-- CreateIndex
CREATE INDEX "SquadJoinRequest_squadId_status_idx" ON "SquadJoinRequest"("squadId", "status");

-- CreateIndex
CREATE INDEX "SquadMember_userId_idx" ON "SquadMember"("userId");

-- CreateIndex
CREATE INDEX "ChatMessage_squadId_createdAt_idx" ON "ChatMessage"("squadId", "createdAt");

-- CreateIndex
CREATE INDEX "ChatMessageStar_userId_createdAt_idx" ON "ChatMessageStar"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "ChatMessageHidden_userId_idx" ON "ChatMessageHidden"("userId");

-- CreateIndex
CREATE INDEX "SquadNudge_toUserId_seenAt_idx" ON "SquadNudge"("toUserId", "seenAt");

-- CreateIndex
CREATE INDEX "SquadNudge_fromUserId_toUserId_createdAt_idx" ON "SquadNudge"("fromUserId", "toUserId", "createdAt");

-- CreateIndex
CREATE INDEX "DirectChat_userHigh_idx" ON "DirectChat"("userHigh");

-- CreateIndex
CREATE UNIQUE INDEX "DirectChat_userLow_userHigh_key" ON "DirectChat"("userLow", "userHigh");

-- CreateIndex
CREATE INDEX "DirectChatMember_userId_idx" ON "DirectChatMember"("userId");

-- CreateIndex
CREATE INDEX "DirectMessage_chatId_createdAt_idx" ON "DirectMessage"("chatId", "createdAt");

-- CreateIndex
CREATE INDEX "DirectMessage_expiresAt_idx" ON "DirectMessage"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "Ticket_number_key" ON "Ticket"("number");

-- CreateIndex
CREATE INDEX "Ticket_status_updatedAt_idx" ON "Ticket"("status", "updatedAt");

-- CreateIndex
CREATE INDEX "Ticket_assigneeId_status_idx" ON "Ticket"("assigneeId", "status");

-- CreateIndex
CREATE INDEX "Ticket_userId_createdAt_idx" ON "Ticket"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "TicketMessage_ticketId_createdAt_idx" ON "TicketMessage"("ticketId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "TicketImage_path_key" ON "TicketImage"("path");

-- CreateIndex
CREATE INDEX "TicketImage_ticketId_idx" ON "TicketImage"("ticketId");

-- CreateIndex
CREATE INDEX "TicketImage_userId_createdAt_idx" ON "TicketImage"("userId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "Subject_code_key" ON "Subject"("code");

-- CreateIndex
CREATE UNIQUE INDEX "Topic_code_key" ON "Topic"("code");

-- CreateIndex
CREATE INDEX "Topic_subjectId_order_idx" ON "Topic"("subjectId", "order");

-- CreateIndex
CREATE INDEX "TopicExamTag_examCode_idx" ON "TopicExamTag"("examCode");

-- CreateIndex
CREATE INDEX "TextbookRef_topicId_idx" ON "TextbookRef"("topicId");

-- CreateIndex
CREATE UNIQUE INDEX "GlossaryTerm_term_key" ON "GlossaryTerm"("term");

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE INDEX "Consent_userId_purpose_createdAt_idx" ON "Consent"("userId", "purpose", "createdAt");

-- AddForeignKey
ALTER TABLE "Session" ADD CONSTRAINT "Session_deviceId_fkey" FOREIGN KEY ("deviceId") REFERENCES "Device"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RefreshToken" ADD CONSTRAINT "RefreshToken_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES "Session"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CreditNote" ADD CONSTRAINT "CreditNote_invoiceId_fkey" FOREIGN KEY ("invoiceId") REFERENCES "Invoice"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "QuestionVersion" ADD CONSTRAINT "QuestionVersion_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "Question"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MockAttempt" ADD CONSTRAINT "MockAttempt_mockId_fkey" FOREIGN KEY ("mockId") REFERENCES "Mock"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MockAnswer" ADD CONSTRAINT "MockAnswer_attemptId_fkey" FOREIGN KEY ("attemptId") REFERENCES "MockAttempt"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Exam" ADD CONSTRAINT "Exam_familyId_fkey" FOREIGN KEY ("familyId") REFERENCES "ExamFamily"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EligibilityRule" ADD CONSTRAINT "EligibilityRule_examId_fkey" FOREIGN KEY ("examId") REFERENCES "Exam"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExamStage" ADD CONSTRAINT "ExamStage_examId_fkey" FOREIGN KEY ("examId") REFERENCES "Exam"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Paper" ADD CONSTRAINT "Paper_stageId_fkey" FOREIGN KEY ("stageId") REFERENCES "ExamStage"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MarkingScheme" ADD CONSTRAINT "MarkingScheme_paperId_fkey" FOREIGN KEY ("paperId") REFERENCES "Paper"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PaperSection" ADD CONSTRAINT "PaperSection_schemeId_fkey" FOREIGN KEY ("schemeId") REFERENCES "MarkingScheme"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExamAttemptCycle" ADD CONSTRAINT "ExamAttemptCycle_examId_fkey" FOREIGN KEY ("examId") REFERENCES "Exam"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ExamAlert" ADD CONSTRAINT "ExamAlert_examId_fkey" FOREIGN KEY ("examId") REFERENCES "Exam"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "InstitutionAdmin" ADD CONSTRAINT "InstitutionAdmin_institutionId_fkey" FOREIGN KEY ("institutionId") REFERENCES "Institution"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Batch" ADD CONSTRAINT "Batch_institutionId_fkey" FOREIGN KEY ("institutionId") REFERENCES "Institution"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "BatchInvite" ADD CONSTRAINT "BatchInvite_batchId_fkey" FOREIGN KEY ("batchId") REFERENCES "Batch"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SeatPlan" ADD CONSTRAINT "SeatPlan_institutionId_fkey" FOREIGN KEY ("institutionId") REFERENCES "Institution"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Seat" ADD CONSTRAINT "Seat_batchId_fkey" FOREIGN KEY ("batchId") REFERENCES "Batch"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Seat" ADD CONSTRAINT "Seat_planId_fkey" FOREIGN KEY ("planId") REFERENCES "SeatPlan"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CaseReport" ADD CONSTRAINT "CaseReport_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "ModerationCase"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlanExam" ADD CONSTRAINT "PlanExam_planId_fkey" FOREIGN KEY ("planId") REFERENCES "Plan"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PlanItem" ADD CONSTRAINT "PlanItem_planId_fkey" FOREIGN KEY ("planId") REFERENCES "Plan"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SquadMember" ADD CONSTRAINT "SquadMember_squadId_fkey" FOREIGN KEY ("squadId") REFERENCES "Squad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ChatMessage" ADD CONSTRAINT "ChatMessage_squadId_fkey" FOREIGN KEY ("squadId") REFERENCES "Squad"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "TicketMessage" ADD CONSTRAINT "TicketMessage_ticketId_fkey" FOREIGN KEY ("ticketId") REFERENCES "Ticket"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Topic" ADD CONSTRAINT "Topic_subjectId_fkey" FOREIGN KEY ("subjectId") REFERENCES "Subject"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "TopicExamTag" ADD CONSTRAINT "TopicExamTag_topicId_fkey" FOREIGN KEY ("topicId") REFERENCES "Topic"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "TextbookRef" ADD CONSTRAINT "TextbookRef_topicId_fkey" FOREIGN KEY ("topicId") REFERENCES "Topic"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UserProfile" ADD CONSTRAINT "UserProfile_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Consent" ADD CONSTRAINT "Consent_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- What the Prisma schema cannot express (infra/supabase/sql/009_constraints_functions.sql).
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

-- Reference rows the app needs to start (the ones the squashed migrations carried), copied from seed files 014,
-- 018 and 019 so a database built by `prisma migrate deploy` (CI, local) behaves like one built from the SQL files.
INSERT INTO "Setting" ("key", "value") VALUES
  ('referrals.reward_points',     '100'),
  ('referrals.days_to_qualify',   '3'),
  ('referrals.monthly_cap',       '20'),
  ('referrals.claim_window_days', '14'),
  ('economy.check_in_points',     '10'),
  ('economy.check_in_xp',         '5'),
  ('chest.odds',                  '"[{\"points\":5,\"weight\":50},{\"points\":10,\"weight\":30},{\"points\":20,\"weight\":15},{\"points\":50,\"weight\":5}]"'),
  ('feed.post_max_length',        '1500'),
  ('feed.comment_max_length',     '600'),
  ('limits.level_gate',                '10'),
  ('limits.practice_daily_early',      '30'),
  ('limits.practice_daily_later',      '15'),
  ('limits.tracks_free',               '1'),
  ('limits.tracks_pro',                '3'),
  ('limits.free_pyq_years',            '2'),
  ('limits.mistakes_free',             '20'),
  ('limits.ai_doubt_free',             '3'),
  ('limits.ai_doubt_pro',              '30'),
  ('limits.squad_size_free',           '10'),
  ('limits.squad_size_pro',            '50'),
  ('boost.enabled',               '0'),
  ('boost.cost_sparks',           '50'),
  ('boost.hours',                 '24'),
  ('boost.max_live_slots',        '2'),
  ('billing.price_note',          '"The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and in the app."'),
  ('billing.seller_name',         '"HeyMey Technologies"'),
  ('billing.seller_registration', '"MSME (Udyam) registration: UDYAM-TN-03-0218546"'),
  ('billing.support_email',       '"support@heymey.app"'),
  ('billing.refund_window_days',  '7'),
  ('billing.refund_max_mocks',    '3'),
  ('institutions.seat_price_paise', '0'),
  ('institutions.invite_expiry_days', '30'),
  ('institutions.max_seats_per_plan', '10000'),
  ('rooms.stun_urls',             '"stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302,stun:stun.cloudflare.com:3478"'),
  ('rooms.turn_url',              '""'),
  ('rooms.turn_username',         '""'),
  ('rooms.turn_credential',       '""')
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.autopay_enabled',         '1'),
  ('billing.track_addon_required',    '0'),
  ('ai.lesson_drafts_enabled',        '0'),
  ('papers.publish_figures',          '0'),
  ('institutions.max_checkout_paise', '50000000'),
  ('billing.pre_debit_notice',        '"Before each auto-renew charge, your bank or UPI app sends you a pre-debit notice at least 24 hours ahead with the amount and date. Stop auto-renew here any time; the time you have paid for stays."')
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "Setting" ("key", "value") VALUES
  ('app.android.soft_update', '1'),
  ('app.android.min_build', '0'),
  ('app.android.min_version', '"0.0.0"'),
  ('app.android.release_notes', '"Fixes and small improvements."'),
  ('app.play.latest_build', '0'),
  ('app.play.min_build', '0')
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "Setting" ("key", "value") VALUES
  ('limits.mocks_per_month_free', '1'),
  ('limits.stats_free_weeks', '2')
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "Setting" ("key", "value") VALUES
  ('exam_hall.mock_target_full', '10'),
  ('exam_hall.mock_target_sectional', '5'),
  ('exam_hall.mock_free_full', '2'),
  ('exam_hall.mock_mix_easy', '20'),
  ('exam_hall.mock_mix_medium', '50'),
  ('exam_hall.mock_mix_hard', '30')
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.pro_features', '"Unlimited practice and full mock tests\nFull Sunday Report and readiness trend\nAI doubt help\nOffline study packs\nDetailed study statistics"')
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "TrophyDef" ("code", "title", "description", "hint", "tier", "criteria", "threshold", "rewardPoints", "sortOrder") VALUES
  ('first_lamp',      'First lamp lit',        'You lit your first lamp on the Study Map.',           'Pass a Lit check on any topic.',                          'bronze', 'lamps_lit',         1,  10,  10),
  ('first_gold',      'First Gold',            'A lamp of yours turned Gold.',                        'Keep a lit topic steady until it earns Gold.',            'silver', 'gold_lamps',        1,  25,  20),
  ('subject_lit',     'A whole subject lit',   'Every lamp in one subject is lit.',                   'Light every topic of one subject.',                       'silver', 'event',             1,  25,  30),
  ('first_mock',      'First mock finished',   'You finished a mock in the Exam Hall.',               'Answer at least one question in a mock and submit it.',   'bronze', 'mocks_finished',    1,  10,  40),
  ('five_study_days', 'Five study days',       'You studied on five different days.',                 'Study on five different days. They need not be in a row.', 'bronze', 'study_days',        5,  15,  50),
  ('study_days_7',    'A week of study',       'You studied on seven different days.',                'Study on seven different days.',                          'silver', 'study_days',        7,  20,  55),
  ('study_days_30',   'Thirty study days',     'You studied on thirty different days.',               'Study on thirty different days.',                         'gold',   'study_days',        30, 60,  58),
  ('lamps_10',        'Ten lamps lit',         'Ten lamps are lit on your Study Map.',                'Light ten topics.',                                       'silver', 'lamps_lit',         10, 25,  60),
  ('lamps_50',        'Fifty lamps lit',       'Fifty lamps are lit on your Study Map.',              'Light fifty topics.',                                     'gold',   'lamps_lit',         50, 50,  65),
  ('mocks_5',         'Five mocks finished',   'You finished five mocks.',                            'Finish five mocks.',                                      'silver', 'mocks_finished',    5,  25,  70),
  ('mock_score_60',   'A mock above 60%',      'You scored 60% or more in a mock.',                   'Score 60% or more in one mock.',                          'silver', 'best_mock_percent', 60, 25,  75),
  ('mock_score_80',   'A mock above 80%',      'You scored 80% or more in a mock.',                   'Score 80% or more in one mock.',                          'gold',   'best_mock_percent', 80, 50,  78),
  ('level_5',         'Level 5',               'You reached level 5.',                                'Earn XP from lessons, checks and mocks.',                 'silver', 'level',             5,  25,  80),
  ('first_post',      'First post',            'You shared your first post with other learners.',     'Write a post in the feed.',                               'bronze', 'posts',             1,  10,  90),
  ('followers_10',    'Ten followers',         'Ten learners follow you.',                            'Share useful posts. Learners choose to follow you.',      'silver', 'followers',         10, 25,  95),
  ('followers_50',    'Fifty followers',       'Fifty learners follow you.',                          'Share useful posts. Learners choose to follow you.',      'gold',   'followers',         50, 50,  98),
  ('first_referral',  'First friend invited',  'A friend you invited has started studying.',          'Invite a friend. It counts once they have studied on a few days.', 'bronze', 'referrals',  1,  20,  100),
  ('referrals_5',     'Five friends invited',  'Five friends you invited have started studying.',     'Invite friends who then study on a few days.',            'gold',   'referrals',         5,  50,  105),
  ('expo_challenge',  'Expo Challenge finished', 'You finished the Expo Challenge.',                  'Finish the Expo Challenge at the stall.',                 'bronze', 'event',             1,  0,   110)
ON CONFLICT ("code") DO NOTHING;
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
INSERT INTO "Challenge" ("id", "slug", "name", "venueTag", "setName", "startsAt", "endsAt", "passPercent", "questionCount",
  "timeLimitSeconds", "blockScreenshots", "maxLeaves", "codePrefix", "status", "perExamSets")
VALUES ('019a0000-0000-7000-8000-000000000e01', 'expo-challenge', 'Expo Challenge', 'expo', 'expo-challenge-1',
  '2026-11-27 00:00:00', '2027-12-31 00:00:00', 60, 10, 200, true, 1, 'HM', 'live', true)
ON CONFLICT DO NOTHING;
INSERT INTO "CosmeticItem"
  ("key", "kind", "name", "description", "rarity", "unlockRule", "pricePoints", "priceSparks", "minLevel", "trophyCode", "seasonTag", "collection", "bundledAsset", "palette", "sortOrder")
VALUES
  ('f_backwards_cap_wavy', 'avatar', 'Backwards cap wavy', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/backwards_cap_wavy.webp', ARRAY[]::text[], 1),
  ('f_braids_diya', 'avatar', 'Braids diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/braids_diya.webp', ARRAY[]::text[], 2),
  ('f_braids_diya_deep', 'avatar', 'Braids diya deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/braids_diya_deep.webp', ARRAY[]::text[], 3),
  ('f_cornrows_diya', 'avatar', 'Cornrows diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/cornrows_diya.webp', ARRAY[]::text[], 4),
  ('f_double_puffs_headphones', 'avatar', 'Double puffs headphones', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/double_puffs_headphones.webp', ARRAY[]::text[], 5),
  ('f_double_puffs_jacket', 'avatar', 'Double puffs jacket', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/double_puffs_jacket.webp', ARRAY[]::text[], 6),
  ('f_glasses_bob', 'avatar', 'Glasses bob', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/glasses_bob.webp', ARRAY[]::text[], 7),
  ('f_glasses_bob_deep', 'avatar', 'Glasses bob deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/glasses_bob_deep.webp', ARRAY[]::text[], 8),
  ('f_hair_bun_vest', 'avatar', 'Hair bun vest', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/hair_bun_vest.webp', ARRAY[]::text[], 9),
  ('f_hair_bun_vest_deep', 'avatar', 'Hair bun vest deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/hair_bun_vest_deep.webp', ARRAY[]::text[], 10),
  ('f_ponytail_dark', 'avatar', 'Ponytail dark', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/ponytail_dark.webp', ARRAY[]::text[], 11),
  ('f_ponytail_light', 'avatar', 'Ponytail light', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/ponytail_light.webp', ARRAY[]::text[], 12),
  ('f_wavy_blonde', 'avatar', 'Wavy blonde', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/wavy_blonde.webp', ARRAY[]::text[], 13),
  ('f_wavy_ginger', 'avatar', 'Wavy ginger', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'female', 'female/wavy_ginger.webp', ARRAY[]::text[], 14),
  ('m_backwards_cap_deep', 'avatar', 'Backwards cap deep', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/backwards_cap_deep.webp', ARRAY[]::text[], 15),
  ('m_backwards_cap_headphones', 'avatar', 'Backwards cap headphones', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/backwards_cap_headphones.webp', ARRAY[]::text[], 16),
  ('m_beanie_shaggy', 'avatar', 'Beanie shaggy', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/beanie_shaggy.webp', ARRAY[]::text[], 17),
  ('m_beanie_short', 'avatar', 'Beanie short', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/beanie_short.webp', ARRAY[]::text[], 18),
  ('m_blonde_undercut', 'avatar', 'Blonde undercut', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/blonde_undercut.webp', ARRAY[]::text[], 19),
  ('m_curly_black_diya', 'avatar', 'Curly black diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/curly_black_diya.webp', ARRAY[]::text[], 20),
  ('m_curly_brown_diya', 'avatar', 'Curly brown diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/curly_brown_diya.webp', ARRAY[]::text[], 21),
  ('m_curtain_headband_diya', 'avatar', 'Curtain headband diya', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/curtain_headband_diya.webp', ARRAY[]::text[], 22),
  ('m_glasses_parted', 'avatar', 'Glasses parted', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/glasses_parted.webp', ARRAY[]::text[], 23),
  ('m_messy_dark', 'avatar', 'Messy dark', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/messy_dark.webp', ARRAY[]::text[], 24),
  ('m_short_braids_vest', 'avatar', 'Short braids vest', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/short_braids_vest.webp', ARRAY[]::text[], 25),
  ('m_short_brown', 'avatar', 'Short brown', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/short_brown.webp', ARRAY[]::text[], 26),
  ('m_side_part_vest', 'avatar', 'Side part vest', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/side_part_vest.webp', ARRAY[]::text[], 27),
  ('m_wavy_parted_sweater', 'avatar', 'Wavy parted sweater', '', 'common', 'free', NULL, NULL, NULL, NULL, NULL, 'male', 'male/wavy_parted_sweater.webp', ARRAY[]::text[], 28),
  ('frame_amber_ring', 'frame', 'Amber ring', 'The plain ring every profile starts with.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#F59E0B','#FFD36E']::text[], 10),
  ('frame_neem_leaf', 'frame', 'Neem leaf', 'A green ring that wraps your picture like leaves.', 'common', 'points', 150, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#2F7D4F','#9BD3A8']::text[], 20),
  ('frame_kolam', 'frame', 'Kolam', 'A white and rust ring drawn like a doorstep kolam.', 'rare', 'points', 300, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#B5472B','#F6E7D4','#B5472B']::text[], 30),
  ('frame_monsoon', 'frame', 'Monsoon blue', 'A cool ring for learners who reach level 5.', 'rare', 'xp_level', NULL, NULL, 5, NULL, NULL, NULL, NULL, ARRAY['#2563A8','#8EC5F2']::text[], 40),
  ('frame_first_lamp', 'frame', 'First lamp', 'Given for lighting your first lamp.', 'rare', 'trophy', NULL, NULL, NULL, 'first_lamp', NULL, NULL, NULL, ARRAY['#F59E0B','#FFF1C2','#F59E0B']::text[], 50),
  ('frame_gold_lamp', 'frame', 'Gold lamp', 'Given for earning your first Gold.', 'epic', 'trophy', NULL, NULL, NULL, 'first_gold', NULL, NULL, NULL, ARRAY['#B8860B','#FFE08A','#B8860B']::text[], 60),
  ('frame_midnight_oil', 'frame', 'Midnight oil', 'A deep blue and gold ring. Cosmetic only.', 'epic', 'sparks', NULL, 40, NULL, NULL, NULL, NULL, NULL, ARRAY['#1E2A5A','#F5C451']::text[], 70),
  ('frame_season_one', 'frame', 'Season one ring', 'Comes with the Season Pass when the first season opens.', 'epic', 'season_pass', NULL, NULL, NULL, NULL, 'season-1', NULL, NULL, ARRAY['#7A3E1D','#F2B66B']::text[], 80),
  ('skin_brass_lamp', 'skin', 'Brass lamp', 'The lamp every Study Map starts with.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#C98A1B','#FFD36E']::text[], 90),
  ('skin_clay_diya', 'skin', 'Clay diya', 'A small clay lamp with a warm, low flame.', 'common', 'points', 250, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#B5602B','#FFB36B']::text[], 100),
  ('skin_paper_lantern', 'skin', 'Paper lantern', 'A soft lantern that glows in cream and rose.', 'rare', 'points', 500, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#E8A0A0','#FFF3E0']::text[], 110),
  ('skin_firefly_jar', 'skin', 'Firefly jar', 'Reach level 10 to light your lamps like a jar of fireflies.', 'rare', 'xp_level', NULL, NULL, 10, NULL, NULL, NULL, NULL, ARRAY['#9ACD32','#F4F8C4']::text[], 120),
  ('skin_glass_oil', 'skin', 'Glass oil lamp', 'A clear glass lamp with a steady blue-gold flame. Cosmetic only.', 'epic', 'sparks', NULL, 60, NULL, NULL, NULL, NULL, NULL, ARRAY['#5BA8D6','#FFE08A']::text[], 130),
  ('theme_warm_paper', 'theme', 'Warm paper', 'The standard HeyMey look.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#FFF8EC','#F59E0B']::text[], 140),
  ('theme_filter_coffee', 'theme', 'Filter coffee', 'Browns and cream, easy on the eyes at night.', 'common', 'points', 300, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#4A3224','#E8D5B7']::text[], 150),
  ('theme_marina_dusk', 'theme', 'Marina dusk', 'Soft blues that fade to orange.', 'rare', 'points', 600, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#33507A','#F2A65A']::text[], 160),
  ('theme_midnight_ink', 'theme', 'Midnight ink', 'A near-black theme with ink-blue accents. Cosmetic only.', 'epic', 'sparks', NULL, 50, NULL, NULL, NULL, NULL, NULL, ARRAY['#0F1626','#6C8CD5']::text[], 170),
  ('theme_pongal_harvest', 'theme', 'Pongal harvest', 'A harvest-gold theme that comes with the Season Pass.', 'epic', 'season_pass', NULL, NULL, NULL, NULL, 'season-1', NULL, NULL, ARRAY['#F2C14E','#8C4A1F']::text[], 180),
  ('map_standard', 'map_skin', 'Standard map', 'The Study Map as it first appears.', 'common', 'free', NULL, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#FFF8EC','#E9C46A']::text[], 190),
  ('map_hill_station', 'map_skin', 'Hill station', 'Misty green paths between your lamps.', 'rare', 'points', 400, NULL, NULL, NULL, NULL, NULL, NULL, ARRAY['#5E8C61','#DDE8D5']::text[], 200),
  ('map_old_library', 'map_skin', 'Old library', 'Shelves and warm wood. Given after five study days.', 'rare', 'trophy', NULL, NULL, NULL, 'five_study_days', NULL, NULL, NULL, ARRAY['#7B4F2C','#F3E2C7']::text[], 210),
  ('map_delta_fields', 'map_skin', 'Delta fields', 'Green rice fields and channels. Reach level 8.', 'rare', 'xp_level', NULL, NULL, 8, NULL, NULL, NULL, NULL, ARRAY['#6FA84A','#F3F0C2']::text[], 220),
  ('map_night_harbour', 'map_skin', 'Night harbour', 'A calm harbour at night, with lamps on the water. Cosmetic only.', 'epic', 'sparks', NULL, 80, NULL, NULL, NULL, NULL, NULL, ARRAY['#14213D','#FCA311']::text[], 230)
ON CONFLICT ("key") DO NOTHING;
INSERT INTO "DistractingApp" ("packageName", "name", "category", "defaultBlocked") VALUES
  ('com.instagram.android', 'Instagram', 'social', true),
  ('com.instagram.lite', 'Instagram Lite', 'social', true),
  ('com.instagram.barcelona', 'Threads', 'social', true),
  ('com.facebook.katana', 'Facebook', 'social', true),
  ('com.facebook.lite', 'Facebook Lite', 'social', true),
  ('com.snapchat.android', 'Snapchat', 'social', true),
  ('com.twitter.android', 'X', 'social', true),
  ('com.reddit.frontpage', 'Reddit', 'social', true),
  ('com.pinterest', 'Pinterest', 'social', true),
  ('in.mohalla.sharechat', 'ShareChat', 'social', true),
  ('in.mohalla.video', 'Moj', 'social', true),
  ('com.eterno.shortvideos', 'Josh', 'social', true),
  ('com.tumblr', 'Tumblr', 'social', true),
  ('com.google.android.youtube', 'YouTube', 'video', true),
  ('com.netflix.mediaclient', 'Netflix', 'video', true),
  ('in.startv.hotstar', 'JioHotstar', 'video', true),
  ('com.amazon.avod.thirdpartyclient', 'Prime Video', 'video', true),
  ('com.mxtech.videoplayer.ad', 'MX Player', 'video', true),
  ('com.graymatrix.did', 'ZEE5', 'video', true),
  ('com.sonyliv', 'Sony LIV', 'video', true),
  ('tv.twitch.android.app', 'Twitch', 'video', true),
  ('com.dts.freefireth', 'Free Fire', 'games', true),
  ('com.dts.freefiremax', 'Free Fire MAX', 'games', true),
  ('com.pubg.imobile', 'BGMI', 'games', true),
  ('com.supercell.clashofclans', 'Clash of Clans', 'games', true),
  ('com.supercell.clashroyale', 'Clash Royale', 'games', true),
  ('com.supercell.brawlstars', 'Brawl Stars', 'games', true),
  ('com.king.candycrushsaga', 'Candy Crush Saga', 'games', true),
  ('com.ludo.king', 'Ludo King', 'games', true),
  ('com.activision.callofduty.shooter', 'Call of Duty: Mobile', 'games', true),
  ('com.kiloo.subwaysurf', 'Subway Surfers', 'games', true),
  ('com.mojang.minecraftpe', 'Minecraft', 'games', true),
  ('com.roblox.client', 'Roblox', 'games', true),
  ('com.miniclip.eightballpool', '8 Ball Pool', 'games', true),
  ('com.flipkart.android', 'Flipkart', 'shopping', true),
  ('in.amazon.mShop.android.shopping', 'Amazon', 'shopping', true),
  ('com.myntra.android', 'Myntra', 'shopping', true),
  ('com.meesho.supply', 'Meesho', 'shopping', true),
  ('com.ril.ajio', 'AJIO', 'shopping', true),
  ('com.whatsapp', 'WhatsApp', 'chat', false),
  ('com.whatsapp.w4b', 'WhatsApp Business', 'chat', false),
  ('org.telegram.messenger', 'Telegram', 'chat', false),
  ('com.discord', 'Discord', 'chat', false),
  ('com.facebook.orca', 'Messenger', 'chat', false)
ON CONFLICT ("packageName") DO NOTHING;
