-- Pro-only cosmetics (avatar backgrounds). Additive and safe to run again.
ALTER TABLE "CosmeticItem" ADD COLUMN IF NOT EXISTS "proOnly" BOOLEAN NOT NULL DEFAULT false;
