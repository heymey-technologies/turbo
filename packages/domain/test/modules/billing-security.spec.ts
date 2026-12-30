import { CATALOGUE } from "../../src/modules/billing/domain/catalogue.js";
import { createHmac } from "node:crypto";
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  createBilling,
  RazorpayGateway,
  type BillingStore,
  type EntitlementRow,
  type PurchaseRow,
  type PurchaseStatus,
} from "../../src/modules/billing/index.js";

const WEBHOOK_SECRET = "whsec_test_0123456789";
const KEY_SECRET = "key_secret_0123456789";

const credited = new Set<string>();
let orderSeq = 0; // Sparks credits are keyed by order id and shared across harnesses, so ids stay unique

class MemStore implements BillingStore {
  async products() {
    return [...CATALOGUE];
  }
  async updateProduct() {}
  rows: PurchaseRow[] = [];
  ents: (EntitlementRow & { userId: string })[] = [];
  async createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }) {
    const row: PurchaseRow = { id: `p${this.rows.length}`, ...p, paymentId: null, status: "pending", createdAt: p.at, paidAt: null };
    this.rows.push(row);
    return row;
  }
  async byOrderId(orderId: string) {
    return this.rows.find((r) => r.orderId === orderId) ?? null;
  }
  async markPaid(orderId: string, paymentId: string, at: Date) {
    const r = this.rows.find((x) => x.orderId === orderId && (x.status === "pending" || x.status === "failed"));
    if (!r) return false;
    Object.assign(r, { status: "paid", paymentId, paidAt: at });
    return true;
  }
  async pendingBefore(cutoff: Date, afterId: string | null, limit: number) {
    return this.rows.filter((r) => r.status === "pending" && r.createdAt < cutoff && (!afterId || r.id > afterId)).slice(0, limit);
  }
  async markFailed(orderId: string) {
    const r = this.rows.find((x) => x.orderId === orderId);
    if (r) r.status = "failed";
  }
  async markRefunded(orderId: string) {
    const r = this.rows.find((x) => x.orderId === orderId && x.status === "paid");
    if (!r) return false;
    r.status = "refunded";
    return true;
  }
  async markRefundedUnpaid(orderId: string, paymentId: string | null) {
    const r = this.rows.find((x) => x.orderId === orderId && (x.status === "pending" || x.status === "failed"));
    if (!r) return false;
    Object.assign(r, { status: "refunded", paymentId });
    return true;
  }
  async extendEntitlement() {}
  async purchasesOf(userId: string) {
    return this.rows.filter((r) => r.userId === userId);
  }
  async entitlementsOf(userId: string) {
    return this.ents.filter((e) => e.userId === userId);
  }
  async addEntitlement(e: { userId: string; kind: "pro" | "exam_pass"; startsAt: Date; endsAt: Date; source: string }) {
    this.ents.push({ ...e, revokedAt: null });
  }
  async revokeBySource(source: string, at: Date) {
    for (const e of this.ents) if (e.source === source) e.revokedAt = at;
  }
  async recent(f: { status: PurchaseStatus | null; limit: number }) {
    return this.rows.slice(0, f.limit).map((r) => ({ ...r, email: null }));
  }
  async totals() {
    return { paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 };
  }
}

function harness(opts: { keyId?: string; live?: boolean } = {}) {
  const store = new MemStore();
  const sparks = new Map<string, number>();
  const audits: { action: string }[] = [];
  const remote = new Map<string, { status: string; amount: number; currency: string; paymentId?: string }>();
  /** Razorpay's status of a payment; captured unless a test says otherwise, null = Razorpay does not answer. */
  const payments = new Map<string, string | null>();
  const clock = new FakeClock("2026-11-30T00:00:00.000Z");
  const gateway = new RazorpayGateway(
    { keyId: opts.keyId ?? "rzp_test_abc12345", keySecret: KEY_SECRET, webhookSecret: WEBHOOK_SECRET },
    (async (url: string) => {
      const pay = /\/payments\/([^/]+)$/.exec(String(url))?.[1];
      if (pay) {
        const status = payments.get(pay) === undefined ? "captured" : payments.get(pay);
        return status ? new Response(JSON.stringify({ status, method: "upi" }), { status: 200 }) : new Response("{}", { status: 500 });
      }
      const m = /\/orders\/([^/]+)(\/payments)?$/.exec(String(url));
      if (!m) return new Response(JSON.stringify({ id: `order_${++orderSeq}` }), { status: 200 });
      const o = remote.get(m[1]!);
      if (!o) return new Response("{}", { status: 404 });
      if (m[2]) return new Response(JSON.stringify({ items: o.paymentId ? [{ id: "pay_failed", status: "failed" }, { id: o.paymentId, status: "captured" }] : [] }), { status: 200 });
      return new Response(JSON.stringify({ status: o.status, amount: o.amount, currency: o.currency }), { status: 200 });
    }) as unknown as typeof fetch,
  );
  const reversed = new Set<string>();
  const billing = createBilling({
    store,
    sparks: {
      creditPurchase: async (u, a, ref) => (credited.has(ref) ? false : (credited.add(ref), sparks.set(u, (sparks.get(u) ?? 0) + a), true)),
      reversePurchase: async (u, a, ref) => (reversed.has(ref) ? false : (reversed.add(ref), sparks.set(u, (sparks.get(u) ?? 0) - a), true)),
      balance: async (u) => sparks.get(u) ?? 0,
    },
    gateway,
    audit: { record: async (e) => void audits.push(e) },
    clock,
    live: opts.live ?? false,
  });
  return { billing, store, sparks, audits, remote, clock, payments };
}

const user = { userId: "u1", email: "a@example.test", isGuest: false };
// nosemgrep: javascript.lang.security.audit.hardcoded-hmac-key.hardcoded-hmac-key -- dummy test fixture key
const sign = (body: string) => createHmac("sha256", WEBHOOK_SECRET).update(body).digest("hex");
// nosemgrep: javascript.lang.security.audit.hardcoded-hmac-key.hardcoded-hmac-key -- dummy test fixture key
const checkoutSig = (o: string, p: string) => createHmac("sha256", KEY_SECRET).update(`${o}|${p}`).digest("hex");

describe("billing security", () => {
  it("live Razorpay keys cannot take money while BILLING_LIVE is off", async () => {
    const h = harness({ keyId: "rzp_live_abc12345", live: false });
    await expect(h.billing.createOrder(user, "pro_1m")).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
    const on = harness({ keyId: "rzp_live_abc12345", live: true });
    await expect(on.billing.createOrder(user, "pro_1m")).resolves.toMatchObject({ amountPaise: 12_900 });
  });

  it("test keys keep working with BILLING_LIVE off", async () => {
    const h = harness();
    await expect(h.billing.createOrder(user, "sparks_100")).resolves.toMatchObject({ amountPaise: 2_900 });
  });

  it("a signed webhook whose amount differs from the order grants nothing", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "sparks_800");
    const body = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId, amount: 100, currency: "INR" } } } });
    await h.billing.webhook(body, sign(body));
    expect(h.sparks.get("u1") ?? 0).toBe(0);
    expect(h.audits.some((a) => a.action === "billing.amount_mismatch")).toBe(true);
    expect(h.store.rows[0]!.status).toBe("pending");
  });

  it("the full amount grants once, even when the webhook is replayed", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "sparks_100");
    const body = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId, amount: 2_900, currency: "INR" } } } });
    await h.billing.webhook(body, sign(body));
    await h.billing.webhook(body, sign(body));
    expect(h.sparks.get("u1")).toBe(100);
  });

  describe("reconcile job", () => {
    const run = (h: ReturnType<typeof harness>, extra: { deadline?: () => boolean; limit?: number } = {}) =>
      h.billing.reconcile({ olderThanMs: 3_600_000, limit: extra.limit ?? 50, deadline: extra.deadline ?? (() => false) });

    it("grants an order Razorpay says is paid, once, and leaves recent orders alone", async () => {
      const h = harness();
      const old = await h.billing.createOrder(user, "sparks_100");
      h.clock.advance(2 * 3_600_000);
      const fresh = await h.billing.createOrder(user, "sparks_100");
      h.remote.set(old.orderId, { status: "paid", amount: 2_900, currency: "INR", paymentId: "pay_ok" });
      h.remote.set(fresh.orderId, { status: "paid", amount: 2_900, currency: "INR", paymentId: "pay_ok2" });
      expect(await run(h)).toEqual({ checked: 1, paid: 1, failed: 0, mismatched: 0, errors: 0, done: true, subsSynced: 0, subErrors: 0 });
      expect(h.sparks.get("u1")).toBe(100);
      expect(h.store.rows.map((r) => r.status)).toEqual(["paid", "pending"]);
      expect(await run(h)).toMatchObject({ checked: 0, paid: 0 });
      expect(h.sparks.get("u1")).toBe(100);
    });

    it("marks an order that was never paid as failed; a late webhook can still pay it", async () => {
      const h = harness();
      const o = await h.billing.createOrder(user, "sparks_100");
      h.remote.set(o.orderId, { status: "attempted", amount: 2_900, currency: "INR" });
      h.clock.advance(2 * 3_600_000);
      expect(await run(h)).toMatchObject({ checked: 1, failed: 1 });
      expect(h.store.rows[0]!.status).toBe("failed");
      const body = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_late", order_id: o.orderId, amount: 2_900, currency: "INR" } } } });
      await h.billing.webhook(body, sign(body));
      expect(h.sparks.get("u1")).toBe(100);
    });

    it("a paid order whose amount differs is audited and not granted; a gateway error is counted and the rest go on", async () => {
      const h = harness();
      const a = await h.billing.createOrder(user, "sparks_100");
      const b = await h.billing.createOrder(user, "sparks_100");
      const c = await h.billing.createOrder(user, "sparks_100");
      h.remote.set(a.orderId, { status: "paid", amount: 100, currency: "INR", paymentId: "pay_a" });
      h.remote.set(c.orderId, { status: "paid", amount: 2_900, currency: "INR", paymentId: "pay_c" }); // b is unknown: 404
      h.clock.advance(2 * 3_600_000);
      expect(await run(h)).toEqual({ checked: 3, paid: 1, failed: 0, mismatched: 1, errors: 1, done: true, subsSynced: 0, subErrors: 0 });
      expect(h.audits.some((x) => x.action === "billing.amount_mismatch")).toBe(true);
      expect(h.sparks.get("u1")).toBe(100);
      expect(b.orderId).toBeTruthy();
    });

    it("pages through more than one page and stops at the deadline", async () => {
      const h = harness();
      for (let i = 0; i < 3; i++) {
        const o = await h.billing.createOrder(user, "sparks_100");
        h.remote.set(o.orderId, { status: "created", amount: 2_900, currency: "INR" });
      }
      h.clock.advance(2 * 3_600_000);
      expect(await run(h, { limit: 2 })).toMatchObject({ checked: 3, failed: 3, done: true });
      const h2 = harness();
      for (let i = 0; i < 3; i++) await h2.billing.createOrder(user, "sparks_100");
      h2.clock.advance(2 * 3_600_000);
      let calls = 0;
      expect(await run(h2, { deadline: () => ++calls > 1 })).toMatchObject({ checked: 1, done: false });
    });
  });

  it("an unsigned or wrongly signed webhook is rejected", async () => {
    const h = harness();
    await expect(h.billing.webhook("{}", "0".repeat(64))).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
  });

  it("another user cannot verify someone else's order", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "pro_1m");
    await expect(h.billing.verify("u2", o.orderId, "pay_1", checkoutSig(o.orderId, "pay_1"))).rejects.toMatchObject({ code: "ORDER_NOT_FOUND" });
    await expect(h.billing.verify("u1", o.orderId, "pay_1", "f".repeat(64))).rejects.toMatchObject({ code: "PAYMENT_SIGNATURE_INVALID" });
  });

  it("a refund revokes the Pro it bought", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "pro_1m");
    await h.billing.verify("u1", o.orderId, "pay_1", checkoutSig(o.orderId, "pay_1"));
    expect(await h.billing.isPro("u1")).toBe(true);
    const body = JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId } } } });
    await h.billing.webhook(body, sign(body));
    expect(await h.billing.isPro("u1")).toBe(false);
  });
});

describe("one-time checkout grants only money that was captured", () => {
  it.each([["authorized"], ["failed"], [null]])("payment %s: nothing is granted, and the webhook still can", async (status) => {
    const h = harness();
    const o = await h.billing.createOrder(user, "pro_1m");
    h.payments.set("pay_1", status);
    await expect(h.billing.verify("u1", o.orderId, "pay_1", checkoutSig(o.orderId, "pay_1"))).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    expect(h.store.ents).toHaveLength(0);
    expect(h.store.rows[0]!.status).toBe("pending");
    const body = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", order_id: o.orderId, amount: o.amountPaise, currency: "INR" } } } });
    await h.billing.webhook(body, sign(body));
    // Already settled by the webhook: the app's check answers without asking Razorpay again.
    expect((await h.billing.verify("u1", o.orderId, "pay_1", checkoutSig(o.orderId, "pay_1"))).status).toBe("already_paid");
    expect(h.store.ents).toHaveLength(1);
  });
});

describe("Razorpay Standard Checkout audit", () => {
  it("an order below the 100 paise Razorpay minimum is refused before any gateway call", async () => {
    const h = harness();
    h.store.products = async () => CATALOGUE.map((c) => (c.id === "sparks_100" ? { ...c, pricePaise: 99 } : c));
    await expect(h.billing.createOrder(user, "sparks_100")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect(h.store.rows).toHaveLength(0);
  });

  it("a gateway 401, 400 or 500 becomes PAYMENT_GATEWAY_ERROR with no pending row and no key material in the error", async () => {
    for (const status of [401, 400, 500]) {
      const store = new MemStore();
      const gw = new RazorpayGateway({ keyId: "rzp_test_abc12345", keySecret: KEY_SECRET, webhookSecret: WEBHOOK_SECRET }, (async () => new Response("{}", { status })) as unknown as typeof fetch);
      const b = createBilling({ store, sparks: { creditPurchase: async () => true, reversePurchase: async () => true, balance: async () => 0 }, gateway: gw, audit: { record: async () => {} }, clock: new FakeClock("2026-11-30T00:00:00.000Z"), live: false });
      const err = await b.createOrder(user, "pro_1m").catch((e: Error) => e);
      expect(err).toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
      expect(JSON.stringify(err)).not.toContain(KEY_SECRET);
      expect(store.rows).toHaveLength(0);
    }
  });

  it("the checkout signature is HMAC-SHA256 of order_id|payment_id, compared in constant time, and needs the key secret", () => {
    const gw = new RazorpayGateway({ keyId: "rzp_test_abc12345", keySecret: KEY_SECRET });
    expect(gw.verifyPayment("order_1", "pay_1", checkoutSig("order_1", "pay_1"))).toBe(true);
    expect(gw.verifyPayment("order_1", "pay_2", checkoutSig("order_1", "pay_1"))).toBe(false);
    expect(gw.verifyPayment("order_1", "pay_1", "short")).toBe(false);
    expect(new RazorpayGateway({ keyId: "rzp_test_abc12345" }).verifyPayment("order_1", "pay_1", checkoutSig("order_1", "pay_1"))).toBe(false);
  });

  it("the order response carries the public key id and never the secret", async () => {
    const h = harness();
    const o = await h.billing.createOrder(user, "pro_1m");
    expect(o.keyId).toBe("rzp_test_abc12345");
    expect(JSON.stringify(o)).not.toContain(KEY_SECRET);
  });
});

describe("Pro entitlement works for any user", () => {
  const people = ["0199f5a0-1111-7000-8000-00000000000a", "0199f5a0-1111-7000-8000-00000000000b", "some-other-uuid"].map((id, i) => ({ userId: id, email: `learner${i}@example.test`, isGuest: false }));

  it("each buyer gets Pro for exactly the days they paid for; everyone else stays free", async () => {
    const h = harness();
    expect(await Promise.all(people.map((p) => h.billing.isPro(p.userId)))).toEqual([false, false, false]);
    const [a, b] = people as [typeof people[0], typeof people[0]];
    for (const [who, product] of [[a, "pro_1m"], [b, "pro_12m"]] as const) {
      const o = await h.billing.createOrder(who, product);
      await h.billing.verify(who.userId, o.orderId, `pay_${who.userId}`, checkoutSig(o.orderId, `pay_${who.userId}`));
    }
    expect(await Promise.all(people.map((p) => h.billing.isPro(p.userId)))).toEqual([true, true, false]);
    expect((await h.billing.subscription(a.userId)).plan).toBe("pro");
    expect((await h.billing.subscription(people[2]!.userId)).plan).toBe("free");
    const ends = await Promise.all([a, b].map(async (p) => new Date((await h.billing.subscription(p.userId)).proUntil as string).getTime()));
    const day = 24 * 3_600_000;
    expect(Math.round((ends[0]! - h.clock.now().getTime()) / day)).toBe(30);
    expect(Math.round((ends[1]! - h.clock.now().getTime()) / day)).toBe(365);
  });

  it("Pro lapses on its own at the end date and a refund removes only the refunded buyer's Pro", async () => {
    const h = harness();
    const [a, b] = people as [typeof people[0], typeof people[0]];
    const orders = [];
    for (const who of [a, b]) {
      const o = await h.billing.createOrder(who, "pro_1m");
      await h.billing.verify(who.userId, o.orderId, `pay_${who.userId}`, checkoutSig(o.orderId, `pay_${who.userId}`));
      orders.push(o);
    }
    const body = JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: `pay_${a.userId}`, order_id: orders[0]!.orderId } } } });
    await h.billing.webhook(body, sign(body));
    expect(await h.billing.isPro(a.userId)).toBe(false);
    expect(await h.billing.isPro(b.userId)).toBe(true);
    h.clock.advance(31 * 24 * 3_600_000);
    expect(await h.billing.isPro(b.userId)).toBe(false);
  });
});
