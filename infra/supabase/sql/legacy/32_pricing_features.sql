-- Pro screen (round 22): what Pro gives, one line each, edited in Desk Settings without a release.
-- Idempotent: running it again changes nothing, and a value edited in Desk is never overwritten.
-- Mirrors packages/db/prisma/migrations/20261202100000_pricing_features. Prices stay in "Product" (Desk Finance).

INSERT INTO "Setting" ("key", "value") VALUES
  ('billing.pro_features', '"Unlimited practice and full mock tests\nFull Sunday Report and readiness trend\nAI doubt help\nOffline study packs\nDetailed study statistics"')
ON CONFLICT ("key") DO NOTHING;
