-- Daily chest (plan v2 section 5). Idempotent: safe to run again.
-- The chest needs no table: a prize is one PointsLedger row with the unique idempotency key
-- game:daily_chest:<userId>:<IST day>, so one chest per user per IST day is enforced by the existing unique index.
-- This file only seeds the public odds setting for databases that ran 10_dynamic_config.sql before it existed.
INSERT INTO "Setting" ("key", "value") VALUES
  ('chest.odds',                  '"[{\"points\":5,\"weight\":50},{\"points\":10,\"weight\":30},{\"points\":20,\"weight\":15},{\"points\":50,\"weight\":5}]"')
ON CONFLICT ("key") DO NOTHING;
