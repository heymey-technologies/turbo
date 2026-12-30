import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { CATALOGUE, createBilling, type BillingStore, type EntitlementRow, type PaymentGateway, type PurchaseRow } from "../../src/modules/billing/index.js";

const U = "0199f5a0-0000-7000-8000-000000000001";
const DAY = 86_400_000;

function setup() {
  const purchases: PurchaseRow[] = [];
  const ents: (EntitlementRow & { userId: string })[] = [];
  const store: BillingStore = {
    products: async () => CATALOGUE.map((p) => ({ ...p })),
    updateProduct: async () => {},
    createPending: async (p) => {
      const row: PurchaseRow = { id: `p${purchases.length}`, userId: p.userId, productId: p.productId, orderId: p.orderId, paymentId: null, amountPaise: p.amountPaise, status: "pending", createdAt: p.at, paidAt: null };
      purchases.push(row);
      return row;
    },
    byOrderId: async (o) => purchases.find((p) => p.orderId === o) ?? null,
    markPaid: async (o, pay, at) => {
      const p = purchases.find((x) => x.orderId === o)!;
      if (p.status === "paid") return false;
      Object.assign(p, { status: "paid", paymentId: pay, paidAt: at });
      return true;
    },
    markFailed: async () => {},
    pendingBefore: async () => [],
    markRefunded: async () => true,
    markRefundedUnpaid: async () => false,
    extendEntitlement: async () => {},
    purchasesOf: async (u) => purchases.filter((p) => p.userId === u),
    entitlementsOf: async (u) => ents.filter((e) => e.userId === u),
    addEntitlement: async (e) => void ents.push({ ...e, revokedAt: null }),
    revokeBySource: async (s, at) => {
      for (const e of ents) if (e.source === s && !e.revokedAt) e.revokedAt = at;
    },
    recent: async () => [],
    totals: async () => ({ paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 }),
  };
  const gateway: PaymentGateway = {
    configured: true,
    keyId: "rzp_test_x",
    createOrder: async () => ({ id: "order_1" }),
    fetchOrder: async () => ({ status: "created", paymentId: null, amountPaise: 0, currency: "INR" }),
    verifyPayment: () => true,
    verifyWebhook: () => true,
  };
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  const billing = createBilling({
    store,
    sparks: { creditPurchase: async () => true, reversePurchase: async () => true, balance: async () => 0 },
    gateway,
    audit: { record: async () => {} },
    clock,
    live: false,
  });
  return { billing, ents, clock };
}

describe("seat entitlements", () => {
  it("grants Pro until the plan ends, from source seat:<id>", async () => {
    const { billing, ents, clock } = setup();
    const endsAt = new Date(clock.now().getTime() + 90 * DAY);
    await billing.grantSeat({ userId: U, seatId: "s1", endsAt });
    expect(await billing.isPro(U)).toBe(true);
    expect(ents).toHaveLength(1);
    expect(ents[0]).toMatchObject({ kind: "pro", source: "seat:s1", endsAt });
  });

  it("is idempotent: granting the same seat twice adds one entitlement", async () => {
    const { billing, ents, clock } = setup();
    const endsAt = new Date(clock.now().getTime() + 30 * DAY);
    await billing.grantSeat({ userId: U, seatId: "s1", endsAt });
    await billing.grantSeat({ userId: U, seatId: "s1", endsAt });
    expect(ents).toHaveLength(1);
  });

  it("refuses an end date in the past", async () => {
    const { billing, clock } = setup();
    await expect(billing.grantSeat({ userId: U, seatId: "s1", endsAt: new Date(clock.now().getTime() - 1) })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("revoking ends Pro at once, only for that seat, and twice is harmless", async () => {
    const { billing, clock } = setup();
    const endsAt = new Date(clock.now().getTime() + 30 * DAY);
    await billing.grantSeat({ userId: U, seatId: "s1", endsAt });
    await billing.revokeSeat("s2");
    expect(await billing.isPro(U)).toBe(true);
    await billing.revokeSeat("s1");
    await billing.revokeSeat("s1");
    expect(await billing.isPro(U)).toBe(false);
  });

  it("Pro expires on its own when the plan ends", async () => {
    const { billing, clock } = setup();
    await billing.grantSeat({ userId: U, seatId: "s1", endsAt: new Date(clock.now().getTime() + DAY) });
    clock.advance(2 * DAY);
    expect(await billing.isPro(U)).toBe(false);
  });

  it("a purchase made during a seat starts now, so removing the seat never leaves the buyer with a gap", async () => {
    const { billing, ents, clock } = setup();
    await billing.grantSeat({ userId: U, seatId: "s1", endsAt: new Date(clock.now().getTime() + 90 * DAY) });
    const order = await billing.createOrder({ userId: U, email: "a@example.com", isGuest: false }, "pro_1m");
    await billing.verify(U, order.orderId, "pay_1", "sig");
    const bought = ents.find((e) => e.source === "order_1")!;
    expect(bought.startsAt.getTime()).toBe(clock.now().getTime());
    await billing.revokeSeat("s1");
    expect(await billing.isPro(U)).toBe(true);
  });
});
