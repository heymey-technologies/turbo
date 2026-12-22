-- 10: products and runtime settings in the database (plan v2: "no static business values"). Run after 09.
-- Safe to run again: tables are created only if missing, and seed rows never overwrite what Desk has changed.
-- Prices below are the founder-approved proposal prices (integer paise, 18% GST included). After this runs, prices
-- change only in Desk Finance > Plans and prices (ADMIN, audited). The domain test billing.spec.ts checks these rows
-- match packages/domain/src/modules/billing/domain/catalogue.ts.

CREATE TABLE IF NOT EXISTS "Product" (
  "id"          TEXT         NOT NULL,
  "kind"        TEXT         NOT NULL,
  "title"       TEXT         NOT NULL,
  "description" TEXT         NOT NULL,
  "pricePaise"  INTEGER      NOT NULL,
  "days"        INTEGER,
  "sparks"      INTEGER,
  "badge"       TEXT,
  "active"      BOOLEAN      NOT NULL DEFAULT true,
  "sortOrder"   INTEGER      NOT NULL DEFAULT 0,
  "updatedBy"   UUID,
  "updatedAt"   TIMESTAMP(3) DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Product_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Product_kind_check" CHECK ("kind" IN ('pro', 'exam_pass', 'sparks')),
  CONSTRAINT "Product_price_check" CHECK ("pricePaise" BETWEEN 100 AND 10000000)
);

CREATE TABLE IF NOT EXISTS "Setting" (
  "key"       TEXT         NOT NULL,
  "value"     JSONB        NOT NULL,
  "updatedBy" UUID,
  "updatedAt" TIMESTAMP(3) DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Setting_pkey" PRIMARY KEY ("key")
);

ALTER TABLE "Product" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Setting" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "Product", "Setting" FROM anon, authenticated;

INSERT INTO "Product" ("id", "kind", "title", "description", "pricePaise", "days", "sparks", "badge", "sortOrder") VALUES
  ('pro_1m',     'pro',       'Pro for 1 month',   'Unlimited practice and mocks, full reports, AI doubt help, offline packs. Does not renew on its own.', 14900, 30,   NULL, NULL,         10),
  ('pro_3m',     'pro',       'Pro for 3 months',  'Everything in Pro for 90 days. Does not renew on its own.',                                           39900, 90,   NULL, NULL,         20),
  ('pro_12m',    'pro',       'Pro for 12 months', 'Everything in Pro for 365 days. Does not renew on its own.',                                          99900, 365,  NULL, 'Best value', 30),
  ('exam_pass',  'exam_pass', 'Exam Pass',         'Pro until your exam date, up to 12 months. Pay once.',                                                49900, 365,  NULL, NULL,         40),
  ('sparks_100', 'sparks',    '100 Sparks',        'For avatar frames, themes and Map skins. Cosmetic only.',                                             2900,  NULL, 100,  NULL,         50),
  ('sparks_300', 'sparks',    '300 Sparks',        'For avatar frames, themes and Map skins. Cosmetic only.',                                             7900,  NULL, 300,  NULL,         60),
  ('sparks_800', 'sparks',    '800 Sparks',        'For avatar frames, themes and Map skins. Cosmetic only.',                                             19900, NULL, 800,  NULL,         70)
ON CONFLICT ("id") DO NOTHING;

-- Settings rows are optional: a missing key uses the default in code (packages/domain/src/modules/liveops/application/settings.ts).
-- They are inserted so Desk shows a "last changed" trail from day one.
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
  ('billing.gst_note',            '"Prices include 18% GST. You get a receipt by email and in the app."'),
  ('billing.seller_name',         '""'),
  ('billing.seller_gstin',        '""'),
  ('billing.seller_address',      '""'),
  ('billing.seller_state',        '""'),
  ('billing.sac_code',            '"999293"'),
  ('institutions.seat_price_paise', '0'),
  ('institutions.invite_expiry_days', '30'),
  ('institutions.max_seats_per_plan', '10000'),
  ('rooms.stun_urls',             '"stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302,stun:stun.cloudflare.com:3478"'),
  ('rooms.turn_url',              '""'),
  ('rooms.turn_username',         '""'),
  ('rooms.turn_credential',       '""')
ON CONFLICT ("key") DO NOTHING;
