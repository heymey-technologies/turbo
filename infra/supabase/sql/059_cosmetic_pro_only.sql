-- 059_cosmetic_pro_only: a Pro-only flag on cosmetic items, used by avatar backgrounds. Safe to run again.
-- Pro items are free to learners who have Pro and are never priced, so nothing here is sold on its own (CLAUDE.md
-- section 5, rule 1). The API refuses to equip one without Pro (PRO_REQUIRED).
BEGIN;

ALTER TABLE "CosmeticItem" ADD COLUMN IF NOT EXISTS "proOnly" BOOLEAN NOT NULL DEFAULT false;

COMMIT;
