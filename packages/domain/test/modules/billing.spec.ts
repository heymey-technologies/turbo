import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  CATALOGUE,
  DEFAULT_PRO_FEATURES,
  createBilling,
  type BillingStore,
  type PaymentGateway,
  type ProductDef,
  type PurchaseRow,
} from "../../src/modules/billing/index.js";

const U = "0199f5a0-0000-7000-8000-000000000001";
const ADMIN = { userId: "0199f5a0-0000-7000-8000-0000000000ad", role: "ADMIN" };

function fakeStore(): BillingStore & { catalogue: ProductDef[]; productReads: number; purchases: PurchaseRow[] } {
  const purchases: PurchaseRow[] = [];
  const s = {
    catalogue: CATALOGUE.map((p) => ({ ...p })),
    productReads: 0,
    purchases,
    async products() {
      s.productReads++;
      return s.catalogue.map((p) => ({ ...p }));
    },
    async updateProduct(id: string, patch: Partial<ProductDef>, by: string, at: Date) {
      const p = s.catalogue.find((x) => x.id === id);
      if (p) Object.assign(p, patch, { updatedBy: by, updatedAt: at });
    },
    async createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }) {
      const row: PurchaseRow = { id: `p${purchases.length}`, userId: p.userId, productId: p.productId, orderId: p.orderId, paymentId: null, amountPaise: p.amountPaise, status: "pending", createdAt: p.at, paidAt: null };
      purchases.push(row);
      return row;
    },
    byOrderId: async (o: string) => purchases.find((p) => p.orderId === o) ?? null,
    markPaid: async () => true,
    markFailed: async () => {},
    pendingBefore: async () => [],
    markRefunded: async () => true,
    markRefundedUnpaid: async () => false,
    extendEntitlement: async () => {},
    purchasesOf: async (u: string) => purchases.filter((p) => p.userId === u),
    entitlementsOf: async () => [],
    addEntitlement: async () => {},
    revokeBySource: async () => {},
    recent: async () => [],
    totals: async () => ({ paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 }),
  };
  return s;
}

const gateway: PaymentGateway & { amounts: number[] } = {
  configured: true,
  keyId: "rzp_test_x",
  amounts: [],
  async createOrder(a) {
    gateway.amounts.push(a.amountPaise);
    return { id: `order_${gateway.amounts.length}` };
  },
  fetchOrder: async () => ({ status: "created" as const, paymentId: null, amountPaise: 0, currency: "INR" }),
  verifyPayment: () => true,
  verifyWebhook: () => true,
};

function setup(proFeatures?: string) {
  const store = fakeStore();
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  const audit: { action: string; target?: string; before?: unknown; after?: unknown }[] = [];
  const billing = createBilling({
    store,
    sparks: { creditPurchase: async () => true, reversePurchase: async () => true, balance: async () => 0 },
    gateway,
    audit: { record: async (e) => void audit.push(e) },
    clock,
    live: false,
    settings: { int: async (_k, f) => f, text: async (k, f) => (k === "billing.price_note" ? "Price note from settings" : k === "billing.pro_features" && proFeatures !== undefined ? proFeatures : f) },
  });
  return { billing, store, clock, audit };
}

const buyer = { userId: U, email: "a@example.com", isGuest: false };

describe("product catalogue from the database", () => {
  it("lists active products in sort order, with the price note from settings", async () => {
    const { billing, store } = setup();
    store.catalogue.find((p) => p.id === "pro_3m")!.active = false;
    const list = await billing.products();
    expect(list.items.map((p) => p.id)).toEqual(["pro_1m", "pro_12m", "exam_pass", "sparks_100", "sparks_300", "sparks_800"]);
    expect(list.priceNote).toBe("Price note from settings");
  });

  it("lists what Pro gives from the pro_features setting, one per line, and falls back to the code default", async () => {
    expect((await setup().billing.products()).proFeatures).toEqual(DEFAULT_PRO_FEATURES);
    const custom = await setup("  Unlimited mocks \n\nAI doubt help\n   \n").billing.products();
    expect(custom.proFeatures).toEqual(["Unlimited mocks", "AI doubt help"]);
    const many = await setup(Array.from({ length: 12 }, (_, i) => `Feature ${i}`).join("\n")).billing.products();
    expect(many.proFeatures).toHaveLength(8);
  });

  it("an order takes its amount from the stored price", async () => {
    const { billing, store } = setup();
    store.catalogue.find((p) => p.id === "pro_1m")!.pricePaise = 12_300;
    const order = await billing.createOrder(buyer, "pro_1m");
    expect(order.amountPaise).toBe(12_300);
    expect(gateway.amounts.at(-1)).toBe(12_300);
    expect(store.purchases.at(-1)?.amountPaise).toBe(12_300);
  });

  it("a switched-off or unknown product cannot be bought", async () => {
    const { billing, store } = setup();
    store.catalogue.find((p) => p.id === "sparks_100")!.active = false;
    await expect(billing.createOrder(buyer, "sparks_100")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(billing.createOrder(buyer, "pro_99m")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("reads the catalogue at most once a minute", async () => {
    const { billing, store, clock } = setup();
    await billing.products();
    await billing.products();
    expect(store.productReads).toBe(1);
    clock.advance(60_000);
    await billing.products();
    expect(store.productReads).toBe(2);
  });
});

describe("Desk: plans and prices", () => {
  it("an admin edits a title and switches a product off without a confirmation; it is audited", async () => {
    const { billing, audit } = setup();
    await billing.updateProduct(ADMIN, "pro_3m", { title: "Pro, 3 months", active: false });
    const desk = await billing.deskProducts();
    expect(desk.items.find((p) => p.id === "pro_3m")).toMatchObject({ title: "Pro, 3 months", active: false, updatedBy: ADMIN.userId });
    expect(audit.at(-1)).toMatchObject({ action: "billing.product_updated", target: "product:pro_3m", before: { title: "Pro for 3 months", active: true }, after: { title: "Pro, 3 months", active: false } });
    expect((await billing.products()).items.some((p) => p.id === "pro_3m")).toBe(false);
  });

  it("a price change needs the product code typed to confirm, and applies to the next order at once", async () => {
    const { billing } = setup();
    await billing.products();
    await expect(billing.updateProduct(ADMIN, "pro_1m", { pricePaise: 19_900 })).rejects.toMatchObject({ code: "PRICE_CONFIRMATION_REQUIRED" });
    await expect(billing.updateProduct(ADMIN, "pro_1m", { pricePaise: 19_900, confirm: "pro_3m" })).rejects.toMatchObject({ code: "PRICE_CONFIRMATION_REQUIRED" });
    await billing.updateProduct(ADMIN, "pro_1m", { pricePaise: 19_900, confirm: "pro_1m" });
    expect((await billing.createOrder(buyer, "pro_1m")).amountPaise).toBe(19_900);
  });

  it("refuses non-admins, unknown products and prices outside 1 to 1,00,000 rupees", async () => {
    const { billing } = setup();
    await expect(billing.updateProduct({ userId: ADMIN.userId, role: "FINANCE" }, "pro_1m", { title: "x" })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(billing.updateProduct(ADMIN, "nope", { title: "x" })).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(billing.updateProduct(ADMIN, "pro_1m", { pricePaise: 50, confirm: "pro_1m" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(billing.updateProduct(ADMIN, "pro_1m", { pricePaise: 10_000_001, confirm: "pro_1m" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("seed SQL", () => {
  it("infra/supabase/sql/014_seed_settings.sql seeds exactly the catalogue in code", async () => {
    const { readFileSync } = await import("node:fs");
    const sql = readFileSync(new URL("../../../../infra/supabase/sql/014_seed_settings.sql", import.meta.url), "utf8");
    const rows = [...sql.matchAll(/^\s*\('([a-z0-9_]+)',\s*'(\w+)',\s*'([^']*)',\s*'([^']*)',\s*(\d+),\s*(\w+),\s*(\w+),\s*(NULL|'[^']*'),\s*(\d+)\)/gm)];
    const seeded = rows.map((m) => ({
      id: m[1], kind: m[2], title: m[3], description: m[4], pricePaise: Number(m[5]),
      days: m[6] === "NULL" ? null : Number(m[6]), sparks: m[7] === "NULL" ? null : Number(m[7]),
      badge: m[8] === "NULL" ? null : m[8]!.slice(1, -1), sortOrder: Number(m[9]),
    }));
    expect(seeded).toEqual(CATALOGUE.map(({ active: _a, updatedBy: _b, updatedAt: _c, ...p }) => p));
  });
});
