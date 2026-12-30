import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  CATALOGUE,
  RECURRING_SEED,
  createBilling,
  googlePlayFromEnv,
  type BillingStore,
  type EntitlementRow,
  type PaymentGateway,
  type PlayGateway,
  type PlayProductPurchase,
  type ProductDef,
  type PurchaseRow,
} from "../../src/modules/billing/index.js";

const U = "0199f5a0-0000-7000-8000-000000000001";
const OTHER = "0199f5a0-0000-7000-8000-000000000002";
const TOKEN = "play-token-0123456789";

function memStore() {
  const rows: PurchaseRow[] = [];
  const ents: (EntitlementRow & { userId: string })[] = [];
  const catalogue: ProductDef[] = [...CATALOGUE, ...RECURRING_SEED].map((p) => ({ ...p, active: true }));
  const store: BillingStore = {
    products: async () => catalogue.map((p) => ({ ...p })),
    updateProduct: async () => {},
    async createPending(p) {
      if (rows.some((r) => r.orderId === p.orderId)) throw new Error("unique violation");
      const row: PurchaseRow = { id: `p${rows.length}`, ...p, paymentId: null, status: "pending", createdAt: p.at, paidAt: null };
      rows.push(row);
      return row;
    },
    byOrderId: async (o) => rows.find((r) => r.orderId === o) ?? null,
    async markPaid(orderId, paymentId, at) {
      const r = rows.find((x) => x.orderId === orderId && x.status === "pending");
      if (!r) return false;
      Object.assign(r, { status: "paid", paymentId, paidAt: at });
      return true;
    },
    markFailed: async () => {},
    pendingBefore: async () => [],
    markRefunded: async () => false,
    markRefundedUnpaid: async () => false,
    extendEntitlement: async () => {},
    purchasesOf: async (u) => rows.filter((r) => r.userId === u),
    entitlementsOf: async (u) => ents.filter((e) => e.userId === u),
    addEntitlement: async (e) => void ents.push({ ...e, revokedAt: null }),
    revokeBySource: async () => {},
    recent: async () => [],
    totals: async () => ({ paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 }),
  };
  return { store, rows, ents };
}

const razorpay: PaymentGateway = {
  configured: false,
  keyId: "",
  createOrder: async () => ({ id: "x" }),
  fetchOrder: async () => ({ status: "created", paymentId: null, amountPaise: 0, currency: "INR" }),
  verifyPayment: () => false,
  verifyWebhook: () => false,
};

function fakePlay(p: Partial<PlayProductPurchase> | Error) {
  const consumed: string[] = [];
  const gateway: PlayGateway = {
    configured: true,
    productPurchase: async () => {
      if (p instanceof Error) throw p;
      return { orderId: "GPA.1111-2222-3333-44444", state: "purchased", accountId: U, consumed: false, ...p };
    },
    consume: async (_id, token) => void consumed.push(token),
  };
  return { gateway, consumed };
}

function setup(play: PlayGateway | undefined, playEnabled = true) {
  const mem = memStore();
  const credits: { userId: string; amount: number; ref: string }[] = [];
  const billing = createBilling({
    store: mem.store,
    sparks: {
      creditPurchase: async (userId, amount, ref) => {
        if (credits.some((c) => c.ref === ref)) return false;
        credits.push({ userId, amount, ref });
        return true;
      },
      reversePurchase: async () => true,
      balance: async () => 0,
    },
    gateway: razorpay,
    audit: { record: async () => {} },
    clock: new FakeClock(new Date("2026-12-01T10:00:00Z")),
    live: false,
    play,
    playEnabled,
  });
  return { billing, credits, ...mem };
}

describe("Google Play Billing verification", () => {
  it("is off unless the founder enables it and a gateway is configured", async () => {
    await expect(setup(fakePlay({}).gateway, false).billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
    await expect(setup(undefined).billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
  });

  it("grants a purchased Sparks pack once through the shared grant path, then consumes it", async () => {
    const play = fakePlay({});
    const { billing, credits, rows } = setup(play.gateway);
    expect((await billing.verifyPlay(U, "sparks_100", TOKEN)).status).toBe("paid");
    expect((await billing.verifyPlay(U, "sparks_100", TOKEN)).status).toBe("already_paid");
    expect(credits).toEqual([{ userId: U, amount: 100, ref: "play:GPA.1111-2222-3333-44444" }]);
    expect(rows[0]).toMatchObject({ orderId: "play:GPA.1111-2222-3333-44444", amountPaise: 2_900, status: "paid" });
    expect(play.consumed).toEqual([TOKEN, TOKEN]);
  });

  it("grants Pro time for a one-time Pro product", async () => {
    const { billing, ents } = setup(fakePlay({}).gateway);
    const r = await billing.verifyPlay(U, "pro_1m", TOKEN);
    expect(r.status).toBe("paid");
    expect(ents).toHaveLength(1);
    expect(ents[0]).toMatchObject({ kind: "pro", userId: U });
  });

  it("refuses a token bought by another account, or with no account tag", async () => {
    await expect(setup(fakePlay({ accountId: OTHER }).gateway).billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "ORDER_NOT_FOUND" });
    await expect(setup(fakePlay({ accountId: null }).gateway).billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "ORDER_NOT_FOUND" });
  });

  it("answers pending without granting, and refuses a cancelled purchase", async () => {
    const pending = setup(fakePlay({ state: "pending" }).gateway);
    expect((await pending.billing.verifyPlay(U, "sparks_100", TOKEN)).status).toBe("pending");
    expect(pending.credits).toHaveLength(0);
    await expect(setup(fakePlay({ state: "cancelled" }).gateway).billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "ORDER_NOT_FOUND" });
  });

  it("refuses recurring and unknown products before asking Google", async () => {
    const { billing } = setup(fakePlay(new Error("must not be called")).gateway);
    await expect(billing.verifyPlay(U, "pro_sub_1m", TOKEN)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(billing.verifyPlay(U, "nope", TOKEN)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("maps a Google error to PAYMENT_GATEWAY_ERROR; the env stub never grants", async () => {
    await expect(setup(fakePlay(new Error("503")).gateway).billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    const stub = googlePlayFromEnv({ GOOGLE_PLAY_SERVICE_ACCOUNT_JSON: '{"fixture":"not-a-real-key"}', GOOGLE_PLAY_PACKAGE_NAME: "app.heymey.heymey_mobile" });
    expect(stub.configured).toBe(true);
    expect(googlePlayFromEnv({}).configured).toBe(false);
    const { billing, credits } = setup(stub);
    await expect(billing.verifyPlay(U, "sparks_100", TOKEN)).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    expect(credits).toHaveLength(0);
  });
});
