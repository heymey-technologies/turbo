-- 13: GST invoices and credit notes. Run after 10 (and after 02: it needs "Purchase"). Safe to run again.
-- Numbers come from "DocumentCounter", bumped in the same transaction as the document row (packages/domain billing).
-- The new settings keys (billing.seller_*, billing.sac_code) are seeded in 10_dynamic_config.sql; run its INSERT again
-- on an existing database, it only adds missing rows.

CREATE TABLE IF NOT EXISTS "Invoice" (
  "id"            UUID         NOT NULL,
  "purchaseId"    UUID         NOT NULL,
  "userId"        UUID         NOT NULL,
  "fy"            TEXT         NOT NULL,
  "seq"           INTEGER      NOT NULL,
  "number"        TEXT         NOT NULL,
  "issuedAt"      TIMESTAMP(3) NOT NULL,
  "sellerName"    TEXT         NOT NULL,
  "sellerGstin"   TEXT         NOT NULL,
  "sellerAddress" TEXT         NOT NULL,
  "sellerState"   TEXT         NOT NULL,
  "buyerName"     TEXT,
  "buyerEmail"    TEXT,
  "buyerState"    TEXT,
  "title"         TEXT         NOT NULL,
  "sac"           TEXT         NOT NULL,
  "gstRatePct"    INTEGER      NOT NULL,
  "totalPaise"    INTEGER      NOT NULL,
  "taxablePaise"  INTEGER      NOT NULL,
  "cgstPaise"     INTEGER      NOT NULL,
  "sgstPaise"     INTEGER      NOT NULL,
  "igstPaise"     INTEGER      NOT NULL,
  "paymentRef"    TEXT,
  CONSTRAINT "Invoice_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX IF NOT EXISTS "Invoice_purchaseId_key" ON "Invoice" ("purchaseId");
CREATE UNIQUE INDEX IF NOT EXISTS "Invoice_number_key" ON "Invoice" ("number");
CREATE UNIQUE INDEX IF NOT EXISTS "Invoice_fy_seq_key" ON "Invoice" ("fy", "seq");
CREATE INDEX IF NOT EXISTS "Invoice_userId_issuedAt_idx" ON "Invoice" ("userId", "issuedAt");

CREATE TABLE IF NOT EXISTS "CreditNote" (
  "id"           UUID         NOT NULL,
  "invoiceId"    UUID         NOT NULL,
  "fy"           TEXT         NOT NULL,
  "seq"          INTEGER      NOT NULL,
  "number"       TEXT         NOT NULL,
  "issuedAt"     TIMESTAMP(3) NOT NULL,
  "totalPaise"   INTEGER      NOT NULL,
  "taxablePaise" INTEGER      NOT NULL,
  "cgstPaise"    INTEGER      NOT NULL,
  "sgstPaise"    INTEGER      NOT NULL,
  "igstPaise"    INTEGER      NOT NULL,
  CONSTRAINT "CreditNote_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "CreditNote_invoiceId_fkey" FOREIGN KEY ("invoiceId") REFERENCES "Invoice" ("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS "CreditNote_invoiceId_key" ON "CreditNote" ("invoiceId");
CREATE UNIQUE INDEX IF NOT EXISTS "CreditNote_number_key" ON "CreditNote" ("number");
CREATE UNIQUE INDEX IF NOT EXISTS "CreditNote_fy_seq_key" ON "CreditNote" ("fy", "seq");

CREATE TABLE IF NOT EXISTS "DocumentCounter" (
  "series" TEXT    NOT NULL,
  "last"   INTEGER NOT NULL DEFAULT 0,
  CONSTRAINT "DocumentCounter_pkey" PRIMARY KEY ("series")
);

ALTER TABLE "Invoice" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "CreditNote" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "DocumentCounter" ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON "Invoice", "CreditNote", "DocumentCounter" FROM anon, authenticated;
