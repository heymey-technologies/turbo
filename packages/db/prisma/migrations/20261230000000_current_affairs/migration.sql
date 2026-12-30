-- Current affairs cards written by staff (mirrors infra/supabase/sql/run_2026_12_30/01_current_affairs.sql; RLS is applied there).

CREATE TABLE IF NOT EXISTS "CurrentAffairsCard" (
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

CREATE INDEX IF NOT EXISTS "CurrentAffairsCard_status_eventDate_id_idx" ON "CurrentAffairsCard"("status", "eventDate", "id");
