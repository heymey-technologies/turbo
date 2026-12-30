import { createHmac } from "node:crypto";
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  CATALOGUE,
  RECURRING_SEED,
  createBilling,
  planIdsFromEnv,
  RazorpayGateway,
  type BillingStore,
  type EntitlementRow,
  type ProductDef,
  type PurchaseRow,
  type PurchaseStatus,
  type SubscriptionRow,
  type SubscriptionStore,
} from "../../src/modules/billing/index.js";

const WEBHOOK_SECRET = "whsec_test_subs_0123456789";
const KEY_SECRET = "key_secret_subs_0123456789";
const DAY = 86_400_000;

class MemStore implements BillingStore {
  catalogue: ProductDef[] = [...CATALOGUE, ...RECURRING_SEED].map((p) => ({ ...p, active: true }));
  rows: PurchaseRow[] = [];
  ents: (EntitlementRow & { userId: string })[] = [];
  async products() {
    return this.catalogue.map((p) => ({ ...p }));
  }
  async updateProduct(id: string, patch: Partial<ProductDef>) {
    Object.assign(this.catalogue.find((p) => p.id === id)!, patch);
  }
  async createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }) {
    if (this.rows.some((r) => r.orderId === p.orderId)) throw new Error("unique violation");
    const row: PurchaseRow = { id: `p${this.rows.length}`, ...p, paymentId: null, status: "pending", createdAt: p.at, paidAt: null };
    this.rows.push(row);
    return row;
  }
  byOrderId = async (orderId: string) => this.rows.find((r) => r.orderId === orderId) ?? null;
  async markPaid(orderId: string, paymentId: string, at: Date) {
    const r = this.rows.find((x) => x.orderId === orderId && (x.status === "pending" || x.status === "failed"));
    if (!r) return false;
    Object.assign(r, { status: "paid", paymentId, paidAt: at });
    return true;
  }
  pendingBefore = async (cutoff: Date, afterId: string | null, limit: number) =>
    this.rows.filter((r) => r.status === "pending" && r.createdAt < cutoff && (!afterId || r.id > afterId)).slice(0, limit);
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
  purchasesOf = async (userId: string) => this.rows.filter((r) => r.userId === userId);
  entitlementsOf = async (userId: string) => this.ents.filter((e) => e.userId === userId);
  async addEntitlement(e: { userId: string; kind: EntitlementRow["kind"]; startsAt: Date; endsAt: Date; source: string }) {
    this.ents.push({ ...e, revokedAt: null });
  }
  async revokeBySource(source: string, at: Date) {
    for (const e of this.ents) if (e.source === source && !e.revokedAt) e.revokedAt = at;
  }
  async markRefundedUnpaid(orderId: string, paymentId: string | null) {
    const r = this.rows.find((x) => x.orderId === orderId && (x.status === "pending" || x.status === "failed"));
    if (!r) return false;
    Object.assign(r, { status: "refunded", paymentId });
    return true;
  }
  async extendEntitlement(source: string, endsAt: Date) {
    for (const e of this.ents) if (e.source === source && !e.revokedAt && e.endsAt && e.endsAt < endsAt) e.endsAt = endsAt;
  }
  recent = async (f: { status: PurchaseStatus | null; limit: number }) => this.rows.slice(0, f.limit).map((r) => ({ ...r, email: null }));
  totals = async () => ({ paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 });
}

class MemSubs implements SubscriptionStore {
  constructor(private readonly products: MemStore) {}
  rows: SubscriptionRow[] = [];
  async setPlanId(productId: string, planId: string | null) {
    this.products.catalogue.find((p) => p.id === productId)!.razorpayPlanId = planId;
  }
  async setPlanFor(productId: string, key: string, planId: string) {
    const p = this.products.catalogue.find((x) => x.id === productId)!;
    p.razorpayPlans = { ...(p.razorpayPlans ?? {}), [key]: planId };
  }
  async createSubscription(r: Omit<SubscriptionRow, "id" | "updatedAt">) {
    const row: SubscriptionRow = { ...r, id: `0199f5a0-0000-7000-8000-00000000000${this.rows.length}`, updatedAt: r.createdAt };
    this.rows.push(row);
    return { ...row };
  }
  subscription = async (id: string) => (this.rows.find((s) => s.id === id) ? { ...this.rows.find((s) => s.id === id)! } : null);
  byRazorpayId = async (id: string) => (this.rows.find((s) => s.razorpaySubscriptionId === id) ? { ...this.rows.find((s) => s.razorpaySubscriptionId === id)! } : null);
  subscriptionsOf = async (u: string) => this.rows.filter((s) => s.userId === u).map((s) => ({ ...s }));
  async updateSubscription(id: string, patch: Partial<SubscriptionRow>, at: Date) {
    Object.assign(this.rows.find((s) => s.id === id)!, patch, { updatedAt: at });
  }
  stale = async (before: Date, limit: number, createdSince: Date) =>
    this.rows
      .filter((s) => !["cancelled", "completed", "expired"].includes(s.status) && (s.status !== "created" || s.createdAt >= createdSince) && s.updatedAt < before)
      .slice(0, limit);
}

/** A fake Razorpay over fetch: plans, subscriptions, payments, orders. Records every call. */
function fakeRazorpay() {
  const calls: { method: string; path: string; body: Record<string, unknown> | null }[] = [];
  const payments = new Map<string, { status: string; amount: number; currency: string }>();
  const subs = new Map<string, { status: string; current_end?: number; charge_at?: number }>();
  const plans = new Map<string, { period: string; interval: number; item: { amount: number; currency: string } }>();
  const invoices = new Map<string, { id: string; subscription_id: string; payment_id: string; status: string; billing_end?: number; paid_at?: number }>();
  /** Paths that answer with this status instead (a Razorpay outage or refusal). */
  const fail = new Map<string, { status: number; description?: string }>();
  let seq = 0;
  const fetcher = (async (url: string, init?: RequestInit) => {
    const path = String(url).replace("https://api.razorpay.com/v1", "");
    const method = init?.method ?? "GET";
    const body = init?.body ? (JSON.parse(String(init.body)) as Record<string, unknown>) : null;
    calls.push({ method, path, body });
    const ok = (b: unknown) => new Response(JSON.stringify(b), { status: 200 });
    const broken = fail.get(path);
    if (broken) return new Response(JSON.stringify({ error: { code: "BAD_REQUEST_ERROR", description: broken.description } }), { status: broken.status });
    if (path === "/plans") return ok({ id: `plan_${++seq}` });
    if (path.startsWith("/plans/")) return plans.has(path.slice(7)) ? ok(plans.get(path.slice(7))) : new Response("{}", { status: 404 });
    if (path.startsWith("/invoices?")) {
      const of = new URLSearchParams(path.slice(10)).get("subscription_id");
      return ok({ items: [...invoices.values()].filter((i) => i.subscription_id === of) });
    }
    if (path.startsWith("/invoices/")) return invoices.has(path.slice(10)) ? ok(invoices.get(path.slice(10))) : new Response("{}", { status: 404 });
    if (path === "/subscriptions") {
      const id = `sub_${++seq}`;
      subs.set(id, { status: "created" });
      return ok({ id });
    }
    if (path === "/orders") return ok({ id: `order_${++seq}` });
    let m = /^\/subscriptions\/([^/]+)\/cancel$/.exec(path);
    if (m) {
      const s = subs.get(m[1]!)!;
      if (body?.cancel_at_cycle_end === 0) s.status = "cancelled";
      return ok(s);
    }
    m = /^\/subscriptions\/([^/]+)$/.exec(path);
    if (m) return subs.has(m[1]!) ? ok(subs.get(m[1]!)) : new Response("{}", { status: 404 });
    m = /^\/payments\/([^/]+)$/.exec(path);
    if (m) return payments.has(m[1]!) ? ok(payments.get(m[1]!)) : new Response("{}", { status: 404 });
    return new Response("{}", { status: 404 });
  }) as unknown as typeof fetch;
  return { calls, payments, subs, plans, invoices, fail, fetcher };
}

function harness(opts: { settings?: Record<string, number>; keyId?: string; live?: boolean; planIds?: Record<string, string> } = {}) {
  const store = new MemStore();
  const subs = new MemSubs(store);
  const rp = fakeRazorpay();
  const audits: { action: string; target: string }[] = [];
  const sparksCredits: string[] = [];
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  const gateway = new RazorpayGateway({ keyId: opts.keyId ?? "rzp_test_subs1234", keySecret: KEY_SECRET, webhookSecret: WEBHOOK_SECRET }, rp.fetcher);
  const billing = createBilling({
    store,
    subs,
    sparks: { creditPurchase: async (_u, _a, ref) => (sparksCredits.push(ref), true), reversePurchase: async () => true, balance: async () => 0 },
    gateway,
    audit: { record: async (e) => void audits.push(e) },
    clock,
    live: opts.live ?? false,
    ...(opts.planIds ? { planIds: opts.planIds } : {}),
    settings: { int: async (k, f) => opts.settings?.[k] ?? f, text: async (_k, f) => f },
  });
  return { billing, store, subs, rp, audits, sparksCredits, clock };
}

const U = { userId: "u1", email: "a@example.test", isGuest: false };
const V = { userId: "u2", email: "b@example.test", isGuest: false };
// nosemgrep: javascript.lang.security.audit.hardcoded-hmac-key.hardcoded-hmac-key -- dummy test fixture key
const sign = (body: string) => createHmac("sha256", WEBHOOK_SECRET).update(body).digest("hex");
// nosemgrep: javascript.lang.security.audit.hardcoded-hmac-key.hardcoded-hmac-key -- dummy test fixture key
const subSig = (paymentId: string, subId: string) => createHmac("sha256", KEY_SECRET).update(`${paymentId}|${subId}`).digest("hex");
const unix = (d: Date) => Math.floor(d.getTime() / 1000);

function chargedEvent(subId: string, paymentId: string, amount = 12_900, currency = "INR", currentEnd?: Date) {
  return JSON.stringify({
    event: "subscription.charged",
    payload: {
      subscription: { entity: { id: subId, status: "active", ...(currentEnd ? { current_end: unix(currentEnd), charge_at: unix(currentEnd) } : {}) } },
      payment: { entity: { id: paymentId, amount, currency, status: "captured", order_id: "order_rzp_internal" } },
    },
  });
}

async function subscribed(h: ReturnType<typeof harness>, productId = "pro_sub_1m", user = U) {
  return h.billing.createSubscription(user, productId);
}

const proEnds = (h: ReturnType<typeof harness>, userId = "u1") => h.store.ents.filter((e) => e.userId === userId && e.kind === "pro" && !e.revokedAt);

describe("UPI Autopay subscriptions: creating", () => {
  it("creates the Razorpay plan once from the server price, then a bounded subscription with the email to notify", async () => {
    const h = harness();
    const c = await subscribed(h);
    await subscribed(h, "pro_sub_1m", V);
    const plans = h.rp.calls.filter((c) => c.path === "/plans");
    expect(plans).toHaveLength(1);
    expect(plans[0]!.body).toMatchObject({ period: "monthly", interval: 1, item: { amount: 12_900, currency: "INR" } });
    const created = h.rp.calls.filter((c) => c.path === "/subscriptions");
    expect(created[0]!.body).toMatchObject({ plan_id: "plan_1", total_count: 60, customer_notify: 1, notify_info: { notify_email: "a@example.test" }, notes: { userId: "u1", productId: "pro_sub_1m" } });
    expect(c).toMatchObject({ subscriptionId: "sub_2", amountPaise: 12_900, currency: "INR", keyId: "rzp_test_subs1234", prefillEmail: "a@example.test" });
    expect(c.mandateTerms).toContain("Rs 129");
    expect(c.mandateTerms).toContain("pre-debit notice");
    expect(h.store.catalogue.find((p) => p.id === "pro_sub_1m")!.razorpayPlans).toEqual({ "test:12900": "plan_1" });
  });

  it("a plan id from the environment wins and no plan is created", async () => {
    const h = harness({ planIds: { pro_sub_1m: "plan_env1" } });
    h.rp.plans.set("plan_env1", { period: "monthly", interval: 1, item: { amount: 12_900, currency: "INR" } });
    await subscribed(h);
    expect(h.rp.calls.filter((c) => c.path === "/plans")).toHaveLength(0);
    expect(h.rp.calls.find((c) => c.path === "/subscriptions")!.body).toMatchObject({ plan_id: "plan_env1" });
  });

  it("a test-mode plan is never reused with live keys: switching keys makes a live plan", async () => {
    const h = harness({ keyId: "rzp_live_abc12345", live: true });
    h.store.catalogue.find((p) => p.id === "pro_sub_1m")!.razorpayPlanId = "plan_old"; // legacy row, written in test mode
    await subscribed(h);
    expect(h.rp.calls.filter((c) => c.path === "/plans")).toHaveLength(1);
    expect(h.store.catalogue.find((p) => p.id === "pro_sub_1m")!.razorpayPlans).toEqual({ "live:12900": "plan_1" });
    await subscribed(h, "pro_sub_1m", V);
    expect(h.rp.calls.filter((c) => c.path === "/plans")).toHaveLength(1);
  });

  it("quarterly and yearly plans map to Razorpay periods with fewer charges", async () => {
    const h = harness();
    await subscribed(h, "pro_sub_3m");
    await subscribed(h, "pro_sub_12m", V);
    const plans = h.rp.calls.filter((c) => c.path === "/plans").map((c) => c.body);
    expect(plans[0]).toMatchObject({ period: "monthly", interval: 3 });
    expect(plans[1]).toMatchObject({ period: "yearly", interval: 1 });
    const counts = h.rp.calls.filter((c) => c.path === "/subscriptions").map((c) => c.body!.total_count);
    expect(counts).toEqual([20, 5]);
  });

  it("recurring products are never one-time orders, and one-time products are never subscriptions", async () => {
    const h = harness();
    await expect(h.billing.createOrder(U, "pro_sub_1m")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(h.billing.createSubscription(U, "pro_1m")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(h.billing.createSubscription(U, "sparks_100")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(h.billing.createOrder(U, "pro_1m")).resolves.toMatchObject({ amountPaise: 12_900 });
  });

  it("refuses guests, live keys while billing.live is off, the autopay switch off, and a second live subscription", async () => {
    await expect(harness().billing.createSubscription({ ...U, isGuest: true }, "pro_sub_1m")).rejects.toMatchObject({ code: "GUEST_CANNOT_PAY" });
    await expect(harness({ keyId: "rzp_live_abc12345" }).billing.createSubscription(U, "pro_sub_1m")).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
    await expect(harness({ settings: { "billing.autopay_enabled": 0 } }).billing.createSubscription(U, "pro_sub_1m")).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
    const h = harness();
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    await expect(subscribed(h, "pro_sub_12m")).rejects.toMatchObject({ code: "SUBSCRIPTION_EXISTS" });
    await h.billing.cancelSubscription("u1", c.id);
    h.subs.rows[0]!.status = "cancelled";
    await expect(subscribed(h, "pro_sub_12m")).resolves.toMatchObject({ amountPaise: 84_900 });
  });

  it("closing checkout and tapping again reuses the unpaid subscription instead of answering SUBSCRIPTION_EXISTS", async () => {
    const h = harness();
    const first = await subscribed(h);
    const again = await subscribed(h);
    expect(again).toMatchObject({ id: first.id, subscriptionId: first.subscriptionId });
    expect(h.rp.calls.filter((c) => c.path === "/subscriptions")).toHaveLength(1);
    expect(h.subs.rows).toHaveLength(1);
  });

  it("picking another plan after closing checkout cancels the unpaid one at once", async () => {
    const h = harness();
    const first = await subscribed(h);
    const other = await subscribed(h, "pro_sub_12m");
    expect(other.subscriptionId).not.toBe(first.subscriptionId);
    expect(h.rp.calls.find((c) => c.path === `/subscriptions/${first.subscriptionId}/cancel`)!.body).toEqual({ cancel_at_cycle_end: 0 });
    expect(h.subs.rows.find((r) => r.id === first.id)!.status).toBe("cancelled");
  });

  it("a price change on Desk makes the next sale use a new plan at the new amount; the old amount keeps its plan", async () => {
    const h = harness();
    await subscribed(h);
    await h.billing.updateProduct({ userId: "0199f5a0-0000-7000-8000-0000000000ad", role: "ADMIN" }, "pro_sub_1m", { pricePaise: 19_900, confirm: "pro_sub_1m" });
    await subscribed(h, "pro_sub_1m", V);
    expect(h.store.catalogue.find((p) => p.id === "pro_sub_1m")!.razorpayPlans).toEqual({ "test:12900": "plan_1", "test:19900": "plan_3" });
  });
});

describe("UPI Autopay subscriptions: charges", () => {
  it("checkout verify: a bad signature or another user's subscription is refused", async () => {
    const h = harness();
    const c = await subscribed(h);
    await expect(h.billing.verifySubscription("u1", c.id, "pay_1", "0".repeat(64))).rejects.toMatchObject({ code: "PAYMENT_SIGNATURE_INVALID" });
    await expect(h.billing.verifySubscription("u2", c.id, "pay_1", subSig("pay_1", c.subscriptionId))).rejects.toMatchObject({ code: "NOT_FOUND" });
    // An order signature (order|payment) is not a subscription signature (payment|subscription).
    // nosemgrep: javascript.lang.security.audit.hardcoded-hmac-key.hardcoded-hmac-key -- dummy test fixture key
    await expect(h.billing.verifySubscription("u1", c.id, "pay_1", createHmac("sha256", KEY_SECRET).update(`${c.subscriptionId}|pay_1`).digest("hex"))).rejects.toMatchObject({ code: "PAYMENT_SIGNATURE_INVALID" });
  });

  it("checkout verify grants a captured first charge once; a later webhook for it changes nothing", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.rp.payments.set("pay_1", { status: "captured", amount: 12_900, currency: "INR" });
    const end = new Date(h.clock.now().getTime() + 30 * DAY);
    h.rp.subs.set(c.subscriptionId, { status: "active", current_end: unix(end), charge_at: unix(end) });
    const r = await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    expect(r.status).toBe("paid");
    expect(r.subscription.plan).toBe("pro");
    expect(r.subscription.autopay[0]).toMatchObject({ status: "active", nextChargeAt: end.toISOString(), canCancel: true });
    const body = chargedEvent(c.subscriptionId, "pay_1", 12_900, "INR", end);
    await h.billing.webhook(body, sign(body));
    await h.billing.webhook(body, sign(body));
    expect(h.store.rows.filter((x) => x.orderId === "sub:pay_1")).toHaveLength(1);
    expect(proEnds(h)).toHaveLength(1);
    expect(h.audits.filter((a) => a.action === "billing.paid")).toHaveLength(1);
  });

  it("a verified checkout whose payment is only authorized grants nothing yet; the webhook then grants once", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.rp.payments.set("pay_1", { status: "authorized", amount: 12_900, currency: "INR" });
    h.rp.subs.set(c.subscriptionId, { status: "authenticated" });
    const r = await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    expect(r.status).toBe("processing");
    expect(proEnds(h)).toHaveLength(0);
    expect(h.store.rows.find((x) => x.orderId === "sub:pay_1")!.status).toBe("pending");
    const body = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(body, sign(body));
    await h.billing.webhook(body, sign(body));
    expect(proEnds(h)).toHaveLength(1);
    expect((await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId))).status).toBe("paid");
  });

  it("reconcile leaves an authorized charge pending, then grants it once Razorpay reports it captured", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.rp.payments.set("pay_1", { status: "authorized", amount: 12_900, currency: "INR" });
    await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    h.clock.advance(2 * 3_600_000);
    await h.billing.reconcile({ olderThanMs: 3_600_000, limit: 50, deadline: () => false });
    expect(h.store.rows.find((x) => x.orderId === "sub:pay_1")!.status).toBe("pending");
    expect(proEnds(h)).toHaveLength(0);
    h.rp.payments.set("pay_1", { status: "captured", amount: 12_900, currency: "INR" });
    const r = await h.billing.reconcile({ olderThanMs: 3_600_000, limit: 50, deadline: () => false });
    expect(r.paid).toBe(1);
    expect(proEnds(h)).toHaveLength(1);
  });

  it("a verified checkout whose payment cannot be read back answers processing and leaves the charge for the webhook or reconcile", async () => {
    const h = harness();
    const c = await subscribed(h);
    // No payment and no subscription state registered: the fake answers 404 for both.
    h.rp.subs.delete(c.subscriptionId);
    const r = await h.billing.verifySubscription("u1", c.id, "pay_9", subSig("pay_9", c.subscriptionId));
    expect(r.status).toBe("processing");
    expect(proEnds(h)).toHaveLength(0);
    expect(h.store.rows[0]).toMatchObject({ orderId: "sub:pay_9", amountPaise: 12_900, status: "pending" });
  });

  it("a failed payment grants nothing and answers processing", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.rp.payments.set("pay_1", { status: "failed", amount: 12_900, currency: "INR" });
    const r = await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    expect(r.status).toBe("processing");
    expect(proEnds(h)).toHaveLength(0);
  });

  it("webhook first, then checkout verify: one charge row, one entitlement, one audit", async () => {
    const h = harness();
    const c = await subscribed(h);
    const body = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(body, sign(body));
    h.rp.payments.set("pay_1", { status: "captured", amount: 12_900, currency: "INR" });
    const r = await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    expect(r.status).toBe("paid");
    expect(h.store.rows.filter((x) => x.orderId === "sub:pay_1")).toHaveLength(1);
    expect(proEnds(h)).toHaveLength(1);
    expect(h.audits.filter((a) => a.action === "billing.paid")).toHaveLength(1);
  });

  it("verify first, then webhook, then verify again: still one of everything", async () => {
    const h = harness();
    const c = await subscribed(h);
    await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    const body = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(body, sign(body));
    await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    expect(h.store.rows.filter((x) => x.orderId === "sub:pay_1")).toHaveLength(1);
    expect(proEnds(h)).toHaveLength(1);
    expect(h.audits.filter((a) => a.action === "billing.paid")).toHaveLength(1);
    expect(h.sparksCredits).toEqual([]);
  });

  it("each charge adds the product's days on top, exactly once, with no Sparks (firewall)", async () => {
    const h = harness();
    const c = await subscribed(h);
    const first = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(first, sign(first));
    await h.billing.webhook(first, sign(first));
    h.clock.advance(29 * DAY);
    const second = chargedEvent(c.subscriptionId, "pay_2");
    await h.billing.webhook(second, sign(second));
    const ents = proEnds(h);
    expect(ents.map((e) => e.source)).toEqual(["sub:pay_1", "sub:pay_2"]);
    expect(ents[1]!.endsAt!.getTime() - Date.parse("2026-11-30T06:00:00.000Z")).toBe(60 * DAY);
    expect(h.sparksCredits).toEqual([]);
    expect(h.store.rows.map((r) => r.amountPaise)).toEqual([12_900, 12_900]);
  });

  it("a charge for a different amount or currency is audited and grants nothing", async () => {
    const h = harness();
    const c = await subscribed(h);
    for (const body of [chargedEvent(c.subscriptionId, "pay_1", 100), chargedEvent(c.subscriptionId, "pay_2", 12_900, "USD")]) await h.billing.webhook(body, sign(body));
    expect(proEnds(h)).toHaveLength(0);
    expect(h.audits.filter((a) => a.action === "billing.amount_mismatch")).toHaveLength(2);
  });

  it("an unsigned webhook is refused; an unknown subscription is acknowledged and ignored", async () => {
    const h = harness();
    const body = chargedEvent("sub_unknown", "pay_1");
    await expect(h.billing.webhook(body, "0".repeat(64))).rejects.toMatchObject({ code: "WEBHOOK_UNAUTHORIZED" });
    await expect(h.billing.webhook(body, sign(body))).resolves.toEqual({ ok: true });
    expect(h.store.rows).toHaveLength(0);
  });

  it("payment.captured carrying the subscription grants once, and subscription.charged for it adds nothing", async () => {
    const h = harness();
    const c = await subscribed(h);
    const captured = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_9", subscription_id: c.subscriptionId, order_id: "order_rzp_internal", amount: 12_900, currency: "INR" } } } });
    await h.billing.webhook(captured, sign(captured));
    await h.billing.webhook(captured, sign(captured));
    const charged = chargedEvent(c.subscriptionId, "pay_9");
    await h.billing.webhook(charged, sign(charged));
    expect(proEnds(h)).toHaveLength(1);
  });

  it("a refunded charge loses exactly that charge's time", async () => {
    const h = harness();
    const c = await subscribed(h);
    for (const p of ["pay_1", "pay_2"]) {
      const b = chargedEvent(c.subscriptionId, p);
      await h.billing.webhook(b, sign(b));
    }
    const refund = JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: "pay_2", order_id: "order_rzp_internal" } }, refund: { entity: { id: "rfnd_1", payment_id: "pay_2" } } } });
    await h.billing.webhook(refund, sign(refund));
    await h.billing.webhook(refund, sign(refund));
    expect(proEnds(h).map((e) => e.source)).toEqual(["sub:pay_1"]);
    expect(h.store.rows.find((r) => r.orderId === "sub:pay_2")!.status).toBe("refunded");
    expect(h.audits.filter((a) => a.action === "billing.refunded")).toHaveLength(1);
  });

  it("halted, cancelled and completed events update the status; an ended one has no next charge", async () => {
    const h = harness();
    const c = await subscribed(h);
    const ev = (event: string, status: string) => JSON.stringify({ event, payload: { subscription: { entity: { id: c.subscriptionId, status, charge_at: unix(new Date("2027-01-01")) } } } });
    for (const [e, s] of [["subscription.authenticated", "authenticated"], ["subscription.activated", "active"], ["subscription.halted", "halted"]] as const) {
      const b = ev(e, s);
      await h.billing.webhook(b, sign(b));
      expect(h.subs.rows[0]!.status).toBe(s);
    }
    const done = ev("subscription.cancelled", "cancelled");
    await h.billing.webhook(done, sign(done));
    expect(h.subs.rows[0]).toMatchObject({ status: "cancelled", nextChargeAt: null });
    const view = await h.billing.subscription("u1");
    expect(view.autopay[0]).toMatchObject({ status: "cancelled", canCancel: false });
    expect(view.preDebitNotice).toMatch(/pre-debit notice/);
  });
});

describe("UPI Autopay subscriptions: stopping", () => {
  it("one tap stops auto-renew at the end of the paid cycle; only the owner can; repeating is harmless", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    h.rp.subs.set(c.subscriptionId, { status: "active" });
    await expect(h.billing.cancelSubscription("u2", c.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
    const view = await h.billing.cancelSubscription("u1", c.id);
    await h.billing.cancelSubscription("u1", c.id);
    const cancels = h.rp.calls.filter((x) => x.path.endsWith("/cancel"));
    expect(cancels).toHaveLength(1);
    expect(cancels[0]!.body).toEqual({ cancel_at_cycle_end: 1 });
    expect(view.autopay[0]).toMatchObject({ cancelAtCycleEnd: true, nextChargeAt: null, canCancel: false });
  });

  it("account deletion cancels every live mandate at once", async () => {
    const h = harness();
    await subscribed(h);
    h.subs.rows[0]!.status = "active";
    expect(await h.billing.cancelAllSubscriptions("u1")).toBe(1);
    expect(h.rp.calls.find((x) => x.path.endsWith("/cancel"))!.body).toEqual({ cancel_at_cycle_end: 0 });
    expect(h.subs.rows[0]!.status).toBe("cancelled");
    expect(await h.billing.cancelAllSubscriptions("u1")).toBe(0);
  });

  it("reconcile reads quiet subscriptions back from Razorpay", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    h.rp.subs.set(c.subscriptionId, { status: "halted" });
    h.clock.advance(7 * 3_600_000);
    const r = await h.billing.reconcile({ olderThanMs: 3_600_000, limit: 50, deadline: () => false });
    expect(r).toMatchObject({ subsSynced: 1, subErrors: 0 });
    expect(h.subs.rows[0]!.status).toBe("halted");
  });

  it("reconcile settles a charge row left pending by a crash, from the captured payment", async () => {
    const h = harness();
    const c = await subscribed(h);
    await h.store.createPending({ userId: "u1", productId: "pro_sub_1m", orderId: "sub:pay_7", amountPaise: 12_900, at: h.clock.now() });
    h.rp.payments.set("pay_7", { status: "captured", amount: 12_900, currency: "INR" });
    h.rp.subs.set(c.subscriptionId, { status: "active" });
    h.clock.advance(2 * 3_600_000);
    const r = await h.billing.reconcile({ olderThanMs: 3_600_000, limit: 50, deadline: () => false });
    expect(r.paid).toBe(1);
    expect(proEnds(h).map((e) => e.source)).toEqual(["sub:pay_7"]);
  });
});

describe("multi-track add-on", () => {
  it("needs Pro to buy, and gives Pro features on tracks 2 and 3 only once it is required", async () => {
    const h = harness({ settings: { "billing.track_addon_required": 1 } });
    await expect(h.billing.createSubscription(U, "track_addon_1m")).rejects.toMatchObject({ code: "PRO_REQUIRED" });
    const pro = await subscribed(h);
    const b1 = chargedEvent(pro.subscriptionId, "pay_1");
    await h.billing.webhook(b1, sign(b1));
    expect(await h.billing.proForTrack("u1", true)).toBe(true);
    expect(await h.billing.proForTrack("u1", false)).toBe(false);
    const addon = await h.billing.createSubscription(U, "track_addon_1m");
    expect(addon.amountPaise).toBe(4_900);
    const b2 = chargedEvent(addon.subscriptionId, "pay_2", 4_900);
    await h.billing.webhook(b2, sign(b2));
    expect(await h.billing.proForTrack("u1", false)).toBe(true);
    // The add-on is not Pro on its own.
    expect(h.store.ents.find((e) => e.source === "sub:pay_2")!.kind).toBe("track_addon");
    expect((await h.billing.subscription("u1")).addonUntil).not.toBeNull();
  });

  it("while the add-on is not required, Pro covers every track as before; free covers none", async () => {
    const h = harness();
    expect(await h.billing.proForTrack("u1", false)).toBe(false);
    const pro = await subscribed(h);
    const b = chargedEvent(pro.subscriptionId, "pay_1");
    await h.billing.webhook(b, sign(b));
    expect(await h.billing.proForTrack("u1", false)).toBe(true);
  });

  it("is seeded switched off", () => {
    expect(RECURRING_SEED.find((p) => p.kind === "track_addon")).toMatchObject({ active: false, pricePaise: 4_900, days: 30 });
  });
});

describe("institute seat-plan orders", () => {
  it("activates the institution's plan, never Pro for the buyer, and refunds cancel it", async () => {
    const h = harness();
    const paid: string[] = [];
    const refunded: string[] = [];
    h.billing.setSeatPlanHooks({ paid: async (o) => (paid.push(o), { title: "Institute seat plan: 10 seats", buyerName: "Anna College" }), refunded: async (o) => void refunded.push(o) });
    const o = await h.billing.createSeatOrder({ userId: "ia1", email: "ia@anna.test", institutionId: "inst1", amountPaise: 100_000, description: "10 seats" });
    expect(h.rp.calls.find((c) => c.path === "/orders")!.body).toMatchObject({ amount: 100_000, notes: { productId: "seat_plan", institutionId: "inst1" } });
    const cap = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_s", order_id: o.orderId, amount: 100_000, currency: "INR" } } } });
    await h.billing.webhook(cap, sign(cap));
    await h.billing.webhook(cap, sign(cap));
    expect(paid).toEqual([o.orderId, o.orderId]);
    expect(h.store.ents).toHaveLength(0);
    expect(h.sparksCredits).toEqual([]);
    const wrong = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_t", order_id: o.orderId, amount: 1, currency: "INR" } } } });
    await h.billing.webhook(wrong, sign(wrong));
    const refund = JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: "pay_s", order_id: o.orderId } } } });
    await h.billing.webhook(refund, sign(refund));
    expect(refunded).toEqual([o.orderId]);
  });

  it("without the institutions hook a paid seat order fails loudly so Razorpay retries", async () => {
    const h = harness();
    const o = await h.billing.createSeatOrder({ userId: "ia1", email: "ia@anna.test", institutionId: "inst1", amountPaise: 100_000, description: "10 seats" });
    const cap = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_s", order_id: o.orderId, amount: 100_000, currency: "INR" } } } });
    await expect(h.billing.webhook(cap, sign(cap))).rejects.toMatchObject({ code: "INTERNAL_ERROR" });
  });

  it("needs an email and a real amount", async () => {
    const h = harness();
    await expect(h.billing.createSeatOrder({ userId: "ia1", email: null, institutionId: "i", amountPaise: 100_000, description: "x" })).rejects.toMatchObject({ code: "GUEST_CANNOT_PAY" });
    await expect(h.billing.createSeatOrder({ userId: "ia1", email: "a@b.test", institutionId: "i", amountPaise: 1.5, description: "x" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("seed SQL 15", () => {
  it("infra/supabase/sql/014_seed_settings.sql seeds exactly RECURRING_SEED", async () => {
    const { readFileSync } = await import("node:fs");
    const sql = readFileSync(new URL("../../../../infra/supabase/sql/014_seed_settings.sql", import.meta.url), "utf8");
    const rows = [...sql.matchAll(/^\s*\('([a-z0-9_]+)',\s*'(\w+)',\s*'([^']*)',\s*'([^']*)',\s*(\d+),\s*(\w+),\s*(\w+),\s*(NULL|'[^']*'),\s*(\d+),\s*(true|false)\)/gm)];
    const seeded = rows.map((m) => ({
      id: m[1], kind: m[2], title: m[3], description: m[4], pricePaise: Number(m[5]),
      days: m[6] === "NULL" ? null : Number(m[6]), sparks: m[7] === "NULL" ? null : Number(m[7]),
      badge: m[8] === "NULL" ? null : m[8]!.slice(1, -1), sortOrder: Number(m[9]), active: m[10] === "true",
    }));
    expect(seeded).toEqual(RECURRING_SEED.map(({ updatedBy: _b, updatedAt: _c, ...p }) => p));
  });
});

describe("RAZORPAY_PLAN_IDS", () => {
  it("parses product=plan pairs and drops anything that is not a plan id", () => {
    expect(planIdsFromEnv(" pro_sub_1m=plan_Abc1 , pro_sub_3m=nope,=plan_x,pro_sub_12m=plan_Z9")).toEqual({ pro_sub_1m: "plan_Abc1", pro_sub_12m: "plan_Z9" });
    expect(planIdsFromEnv(undefined)).toEqual({});
  });
});

const ADMIN = { userId: "0199f5a0-0000-7000-8000-0000000000ad", role: "ADMIN" } as const;
const HOUR = 3_600_000;
const later = (h: ReturnType<typeof harness>, ms: number) => new Date(h.clock.now().getTime() + ms);
const promo = (h: ReturnType<typeof harness>, id: string, o: { list?: number; price?: number; ms?: number | null; label?: string | null } = {}) =>
  h.billing.setPromo(ADMIN, id, {
    listPricePaise: o.list ?? 12_900,
    pricePaise: o.price ?? 9_900,
    label: o.label === undefined ? "Launch price" : o.label,
    endsAt: o.ms === null ? null : later(h, o.ms ?? 48 * HOUR),
    confirm: id,
  });
const shown = async (h: ReturnType<typeof harness>, id: string) => (await h.billing.products()).items.find((p) => p.id === id)!;

describe("real promos: what is shown", () => {
  it("shows no promo, no list price and no timer when none is set", async () => {
    const h = harness();
    const p = await shown(h, "pro_sub_1m");
    expect(p).toMatchObject({ pricePaise: 12_900, promo: null, perMonthPaise: 12_900 });
  });

  it("an active promo shows the list price, percent off computed from the two prices, the label and the end time", async () => {
    const h = harness();
    await promo(h, "pro_sub_3m", { list: 33_900, price: 25_000, label: " Launch price " });
    const p = await shown(h, "pro_sub_3m");
    expect(p.pricePaise).toBe(25_000);
    expect(p.promo).toEqual({ listPricePaise: 33_900, percentOff: 26, label: "Launch price", endsAt: later(h, 48 * HOUR).toISOString(), listPerMonthPaise: 11_300 });
    expect(p.perMonthPaise).toBe(8_333);
  });

  it("a promo with no end time is shown with endsAt null", async () => {
    const h = harness();
    await promo(h, "sparks_100", { list: 2_900, price: 2_400, ms: null });
    expect((await shown(h, "sparks_100")).promo).toMatchObject({ percentOff: 17, endsAt: null });
  });

  it("the end instant itself is over: price returns to the list price, promo hidden", async () => {
    const h = harness();
    await promo(h, "pro_1m", { ms: 2 * HOUR });
    h.clock.advance(2 * HOUR - 1);
    expect((await shown(h, "pro_1m")).promo).not.toBeNull();
    h.clock.advance(1);
    const p = await shown(h, "pro_1m");
    expect(p.promo).toBeNull();
    expect(p.pricePaise).toBe(12_900);
  });

  it("serverNow is the server clock", async () => {
    const h = harness();
    expect((await h.billing.products()).serverNow).toBe(h.clock.now().toISOString());
  });

  it("Desk sees the stored price, the effective price and whether the promo is active", async () => {
    const h = harness();
    await promo(h, "pro_1m", { ms: HOUR });
    let row = (await h.billing.deskProducts()).items.find((p) => p.id === "pro_1m")!;
    expect(row).toMatchObject({ pricePaise: 9_900, effectivePricePaise: 9_900, listPricePaise: 12_900, promoActive: true });
    h.clock.advance(HOUR);
    row = (await h.billing.deskProducts()).items.find((p) => p.id === "pro_1m")!;
    expect(row).toMatchObject({ pricePaise: 9_900, effectivePricePaise: 12_900, promoActive: false });
  });
});

describe("real promos: Desk validation and audit", () => {
  const bad = (h: ReturnType<typeof harness>, o: Parameters<typeof promo>[2], field: string) =>
    expect(promo(h, "pro_1m", o)).rejects.toMatchObject({ code: "VALIDATION_FAILED", details: expect.objectContaining({ field }) });

  it("rejects a list price that is not higher than the current price", async () => {
    const h = harness();
    await bad(h, { list: 9_900, price: 9_900 }, "listPricePaise");
    await bad(h, { list: 8_000, price: 9_900 }, "listPricePaise");
  });

  it("rejects a discount under 1%, a past end time, a long label and out-of-range prices", async () => {
    const h = harness();
    await bad(h, { list: 12_900, price: 12_899 }, "pricePaise");
    await bad(h, { ms: 0 }, "endsAt");
    await bad(h, { ms: -HOUR }, "endsAt");
    await bad(h, { label: "x".repeat(31) }, "label");
    await bad(h, { price: 50 }, "pricePaise");
    await bad(h, { list: 10_000_001 }, "listPricePaise");
    await bad(h, { price: 99.5 }, "pricePaise");
  });

  it("needs ADMIN, the product code typed back, and a real product", async () => {
    const h = harness();
    await expect(h.billing.setPromo({ userId: "u9", role: "FINANCE" }, "pro_1m", { listPricePaise: 12_900, pricePaise: 9_900, label: null, endsAt: null, confirm: "pro_1m" })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(h.billing.setPromo(ADMIN, "pro_1m", { listPricePaise: 12_900, pricePaise: 9_900, label: null, endsAt: null })).rejects.toMatchObject({ code: "PRICE_CONFIRMATION_REQUIRED" });
    await expect(h.billing.setPromo(ADMIN, "nope", { listPricePaise: 12_900, pricePaise: 9_900, label: null, endsAt: null, confirm: "nope" })).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(h.billing.endPromo({ userId: "u9", role: "FINANCE" }, "pro_1m")).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(h.billing.endPromo(ADMIN, "nope")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("every promo start and end is audited with before and after", async () => {
    const h = harness();
    await promo(h, "pro_1m");
    await h.billing.endPromo(ADMIN, "pro_1m");
    expect(h.audits.map((a) => a.action)).toEqual(["billing.promo_set", "billing.promo_ended"]);
  });

  it("one click ends a promo: back to the list price, no promo fields left; ending twice is refused", async () => {
    const h = harness();
    await promo(h, "pro_1m");
    const r = await h.billing.endPromo(ADMIN, "pro_1m");
    expect(r).toMatchObject({ pricePaise: 12_900, listPricePaise: null, promoLabel: null, promoEndsAt: null, promoActive: false });
    expect((await shown(h, "pro_1m")).promo).toBeNull();
    await expect(h.billing.endPromo(ADMIN, "pro_1m")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("the plain price editor refuses while a promo is set", async () => {
    const h = harness();
    await promo(h, "pro_1m");
    await expect(h.billing.updateProduct(ADMIN, "pro_1m", { pricePaise: 11_900, confirm: "pro_1m" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });
});

describe("real promos: what Razorpay charges", () => {
  it("a one-time order charges the promo price while it runs and the list price after it ends", async () => {
    const h = harness();
    await promo(h, "pro_1m", { ms: HOUR });
    const a = await h.billing.createOrder(U, "pro_1m");
    expect(a.amountPaise).toBe(9_900);
    expect(h.rp.calls.filter((c) => c.path === "/orders").at(-1)!.body).toMatchObject({ amount: 9_900 });
    h.clock.advance(HOUR);
    const b = await h.billing.createOrder(U, "pro_1m");
    expect(b.amountPaise).toBe(12_900);
    expect(h.store.rows.find((r) => r.orderId === b.orderId)!.amountPaise).toBe(12_900);
  });

  it("a checkout already started keeps its price when the promo ends or changes, and is granted at that amount", async () => {
    const h = harness();
    await promo(h, "pro_1m", { ms: HOUR });
    const o = await h.billing.createOrder(U, "pro_1m");
    await h.billing.endPromo(ADMIN, "pro_1m");
    expect(h.store.rows.find((r) => r.orderId === o.orderId)!.amountPaise).toBe(9_900);
    const raw = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_p1", order_id: o.orderId, amount: 9_900, currency: "INR" } } } });
    await h.billing.webhook(raw, sign(raw));
    expect(h.store.rows.find((r) => r.orderId === o.orderId)).toMatchObject({ status: "paid", amountPaise: 9_900 });
    expect(proEnds(h)).toHaveLength(1);
  });

  it("a payment of the list price against a promo order is not granted (amount must match what was shown)", async () => {
    const h = harness();
    await promo(h, "pro_1m");
    const o = await h.billing.createOrder(U, "pro_1m");
    const raw = JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_p2", order_id: o.orderId, amount: 12_900, currency: "INR" } } } });
    await h.billing.webhook(raw, sign(raw));
    expect(h.store.rows.find((r) => r.orderId === o.orderId)!.status).not.toBe("paid");
    expect(proEnds(h)).toHaveLength(0);
  });

  it("a promo price gets its own Razorpay plan and the normal price keeps its plan", async () => {
    const h = harness();
    await subscribed(h); // 12 900, plan_1
    await promo(h, "pro_sub_1m");
    await subscribed(h, "pro_sub_1m", V); // 9 900, new plan
    expect(h.rp.calls.filter((c) => c.path === "/plans").map((c) => (c.body as { item: { amount: number } }).item.amount)).toEqual([12_900, 9_900]);
    expect(h.store.catalogue.find((p) => p.id === "pro_sub_1m")!.razorpayPlans).toEqual({ "test:12900": "plan_1", "test:9900": "plan_3" });
    await h.billing.endPromo(ADMIN, "pro_sub_1m");
    await subscribed(h, "pro_sub_1m", { userId: "u3", email: "c@example.test", isGuest: false });
    expect(h.rp.calls.filter((c) => c.path === "/plans")).toHaveLength(2); // back on plan_1, nothing new
    expect(h.rp.calls.filter((c) => c.path === "/subscriptions").at(-1)!.body).toMatchObject({ plan_id: "plan_1" });
  });

  it("the second buyer at the same promo price reuses the promo plan", async () => {
    const h = harness();
    await promo(h, "pro_sub_1m");
    await subscribed(h);
    await subscribed(h, "pro_sub_1m", V);
    expect(h.rp.calls.filter((c) => c.path === "/plans")).toHaveLength(1);
  });

  it("subscription checkout, row, mandate terms and audit all carry the price actually charged", async () => {
    const h = harness();
    await promo(h, "pro_sub_1m");
    const c = await subscribed(h);
    expect(c.amountPaise).toBe(9_900);
    expect(c.mandateTerms).toContain("Rs 99 every month");
    expect(c.mandateTerms).toContain("stays Rs 99 for as long as this subscription runs");
    expect(h.subs.rows[0]!.amountPaise).toBe(9_900);
    expect(h.audits.find((a) => a.action === "billing.subscription_created")).toBeTruthy();
  });

  it("an existing subscriber keeps the price they subscribed at: a renewal at it is granted when the price changes, and a different amount is not", async () => {
    const h = harness();
    const c = await subscribed(h); // subscribed at 12 900
    await promo(h, "pro_sub_1m", { price: 9_900 });
    const ok = chargedEvent(c.subscriptionId, "pay_r1", 12_900);
    await h.billing.webhook(ok, sign(ok));
    expect(h.subs.rows[0]!.amountPaise).toBe(12_900);
    expect(proEnds(h)).toHaveLength(1);
    const odd = chargedEvent(c.subscriptionId, "pay_r2", 9_900);
    await h.billing.webhook(odd, sign(odd));
    expect(proEnds(h)).toHaveLength(1);
  });

  it("a subscription checkout left open at the old price is replaced when the price has changed", async () => {
    const h = harness();
    const first = await subscribed(h);
    await promo(h, "pro_sub_1m");
    const second = await subscribed(h);
    expect(second.subscriptionId).not.toBe(first.subscriptionId);
    expect(second.amountPaise).toBe(9_900);
    expect(h.subs.rows.find((r) => r.id === first.id)!.status).toBe("cancelled");
  });

  it("a pinned environment plan is used only while the product has no promo set", async () => {
    const h = harness({ planIds: { pro_sub_1m: "plan_env1" } });
    h.rp.plans.set("plan_env1", { period: "monthly", interval: 1, item: { amount: 12_900, currency: "INR" } });
    await subscribed(h);
    expect(h.rp.calls.find((c) => c.path === "/subscriptions")!.body).toMatchObject({ plan_id: "plan_env1" });
    await promo(h, "pro_sub_1m");
    await subscribed(h, "pro_sub_1m", V);
    expect(h.rp.calls.filter((c) => c.path === "/subscriptions").at(-1)!.body).not.toMatchObject({ plan_id: "plan_env1" });
  });
});

describe("a refunded or lost subscription charge stops the mandate", () => {
  const cancelCalls = (h: ReturnType<typeof harness>, sid: string) => h.rp.calls.filter((c) => c.path === `/subscriptions/${sid}/cancel`);
  const refundBody = (pay: string, notes?: Record<string, string>) =>
    JSON.stringify({ event: "refund.processed", payload: { payment: { entity: { id: pay, order_id: "order_rzp_internal" } }, refund: { entity: { id: "rfnd_1", payment_id: pay, ...(notes ? { notes } : {}) } } } });
  const disputeBody = (pay: string) =>
    JSON.stringify({ event: "payment.dispute.lost", payload: { payment: { entity: { id: pay, order_id: "order_rzp_internal" } }, dispute: { entity: { id: "disp_1", payment_id: pay } } } });

  async function charged(h: ReturnType<typeof harness>) {
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    const b = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(b, sign(b));
    return c;
  }

  it("dispute lost: Pro ends and the Razorpay subscription is cancelled", async () => {
    const h = harness();
    const c = await charged(h);
    const b = disputeBody("pay_1");
    await h.billing.webhook(b, sign(b));
    expect(proEnds(h)).toHaveLength(0);
    expect(cancelCalls(h, c.subscriptionId)).toHaveLength(1);
    expect(h.subs.rows[0]!.status).toBe("cancelled");
  });

  it("Desk refund without keep_access cancels the subscription; a repeat does not cancel twice", async () => {
    const h = harness();
    const c = await charged(h);
    const b = refundBody("pay_1");
    await h.billing.webhook(b, sign(b));
    await h.billing.webhook(b, sign(b));
    expect(cancelCalls(h, c.subscriptionId)).toHaveLength(1);
  });

  it("Desk refund with keep_access keeps the mandate and the time", async () => {
    const h = harness();
    const c = await charged(h);
    const b = refundBody("pay_1", { keep_access: "1" });
    await h.billing.webhook(b, sign(b));
    expect(cancelCalls(h, c.subscriptionId)).toHaveLength(0);
    expect(h.subs.rows[0]!.status).toBe("active");
  });
});

describe("a paid period ends with Razorpay's cycle, plus a short grace", () => {
  const at = (iso: string) => new Date(iso);
  const run = async (h: ReturnType<typeof harness>, body: string) => h.billing.webhook(body, sign(body));

  it("a 31-day month leaves no gap before the next charge", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.clock.set("2027-01-05T06:00:00.000Z");
    await run(h, chargedEvent(c.subscriptionId, "pay_1", 12_900, "INR", at("2027-02-05T06:00:00.000Z")));
    expect(proEnds(h)[0]!.endsAt!.toISOString()).toBe("2027-02-07T06:00:00.000Z");
    h.clock.set("2027-02-06T00:00:00.000Z");
    expect((await h.billing.subscription("u1")).plan).toBe("pro");
  });

  it("the grace does not add up: after two years of monthly charges Pro still ends within days of the last cycle", async () => {
    const h = harness();
    const c = await subscribed(h);
    for (let m = 0; m < 24; m++) {
      h.clock.set(new Date(Date.UTC(2027, m, 5, 6)).toISOString());
      const cycleEnd = new Date(Date.UTC(2027, m + 1, 5, 6));
      await run(h, chargedEvent(c.subscriptionId, `pay_${m}`, 12_900, "INR", cycleEnd));
      const last = Math.max(...proEnds(h).map((e) => e.endsAt!.getTime()));
      expect(last - cycleEnd.getTime()).toBeGreaterThanOrEqual(2 * DAY);
      expect(last - cycleEnd.getTime()).toBeLessThanOrEqual(4 * DAY);
    }
  });

  it("payment.captured first, then subscription.charged with the cycle end: one entitlement, extended once", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.clock.set("2027-01-05T06:00:00.000Z");
    await run(h, JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: "pay_1", subscription_id: c.subscriptionId, amount: 12_900, currency: "INR" } } } }));
    expect(proEnds(h)[0]!.endsAt!.toISOString()).toBe("2027-02-04T06:00:00.000Z");
    const charged = chargedEvent(c.subscriptionId, "pay_1", 12_900, "INR", at("2027-02-05T06:00:00.000Z"));
    await run(h, charged);
    await run(h, charged);
    expect(proEnds(h).map((e) => e.endsAt!.toISOString())).toEqual(["2027-02-07T06:00:00.000Z"]);
  });

  it("repeating the checkout check of an old payment in a later cycle cannot stretch it", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.clock.set("2027-01-05T06:00:00.000Z");
    await run(h, chargedEvent(c.subscriptionId, "pay_1", 12_900, "INR", at("2027-02-05T06:00:00.000Z")));
    h.rp.payments.set("pay_1", { status: "captured", amount: 12_900, currency: "INR" });
    h.rp.subs.set(c.subscriptionId, { status: "active", current_end: unix(at("2027-06-05T06:00:00.000Z")) });
    await h.billing.verifySubscription("u1", c.id, "pay_1", subSig("pay_1", c.subscriptionId));
    expect(proEnds(h)[0]!.endsAt!.toISOString()).toBe("2027-02-07T06:00:00.000Z");
  });

  it("a third purchase queues after the second instead of overlapping it", async () => {
    const h = harness();
    const c = await subscribed(h);
    for (const p of ["pay_1", "pay_2", "pay_3"]) await run(h, chargedEvent(c.subscriptionId, p));
    expect(Math.max(...proEnds(h).map((e) => e.endsAt!.getTime())) - h.clock.now().getTime()).toBe(90 * DAY);
  });
});

describe("reconcile finds charges whose webhook never came", () => {
  const go = (h: ReturnType<typeof harness>, deadline = () => false) => h.billing.reconcile({ olderThanMs: 3_600_000, limit: 50, deadline });
  const paidInvoice = (h: ReturnType<typeof harness>, sub: string, pay: string, end: string, status = "captured") => {
    h.rp.invoices.set(`inv_${pay}`, { id: `inv_${pay}`, subscription_id: sub, payment_id: pay, status: "paid", billing_end: unix(new Date(end)), paid_at: h.rp.invoices.size + 1 });
    h.rp.payments.set(pay, { status, amount: 12_900, currency: "INR" });
  };

  it("a missed renewal is granted once, however often the job runs", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.clock.set("2027-01-05T06:00:00.000Z");
    paidInvoice(h, c.subscriptionId, "pay_1", "2027-02-05T06:00:00.000Z");
    const first = chargedEvent(c.subscriptionId, "pay_1", 12_900, "INR", new Date("2027-02-05T06:00:00.000Z"));
    await h.billing.webhook(first, sign(first));
    h.clock.set("2027-02-05T20:00:00.000Z");
    h.rp.subs.set(c.subscriptionId, { status: "active", current_end: unix(new Date("2027-03-05T06:00:00.000Z")) });
    paidInvoice(h, c.subscriptionId, "pay_2", "2027-03-05T06:00:00.000Z");
    expect(await go(h)).toMatchObject({ paid: 1, subsSynced: 1, subErrors: 0, done: true });
    h.clock.advance(DAY);
    expect(await go(h)).toMatchObject({ paid: 0 });
    expect(proEnds(h).map((e) => e.source)).toEqual(["sub:pay_1", "sub:pay_2"]);
    h.clock.set("2027-03-06T00:00:00.000Z");
    expect((await h.billing.subscription("u1")).plan).toBe("pro");
  });

  it("a charge granted before the cycle end was known is extended to it", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.clock.set("2027-01-05T06:00:00.000Z");
    const b = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(b, sign(b));
    paidInvoice(h, c.subscriptionId, "pay_1", "2027-02-05T06:00:00.000Z");
    h.rp.subs.set(c.subscriptionId, { status: "active" });
    h.clock.advance(DAY);
    expect(await go(h)).toMatchObject({ paid: 0, subErrors: 0 });
    expect(proEnds(h).map((e) => e.endsAt!.toISOString())).toEqual(["2027-02-07T06:00:00.000Z"]);
  });

  it("a mandate finished while the app was closed is found from its created row, up to a week later", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.rp.subs.set(c.subscriptionId, { status: "active" });
    paidInvoice(h, c.subscriptionId, "pay_1", "2026-12-31T06:00:00.000Z");
    h.clock.advance(7 * 3_600_000);
    expect(await go(h)).toMatchObject({ paid: 1 });
    expect(h.subs.rows[0]!.status).toBe("active");
    const old = harness();
    await subscribed(old);
    old.clock.advance(8 * DAY);
    const before = old.rp.calls.length;
    await go(old);
    expect(old.rp.calls).toHaveLength(before);
  });

  it("a charge that was refunded since is not granted", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.rp.subs.set(c.subscriptionId, { status: "active" });
    paidInvoice(h, c.subscriptionId, "pay_1", "2026-12-31T06:00:00.000Z", "refunded");
    h.clock.advance(7 * 3_600_000);
    expect(await go(h)).toMatchObject({ paid: 0, subErrors: 0 });
    expect(proEnds(h)).toHaveLength(0);
  });

  it("stops at the deadline and says so, and one failing subscription goes to the back of the queue", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    h.clock.advance(7 * 3_600_000);
    expect(await go(h, () => true)).toMatchObject({ subsSynced: 0, done: false });
    h.rp.fail.set(`/subscriptions/${c.subscriptionId}`, { status: 500 });
    expect(await go(h)).toMatchObject({ subErrors: 1 });
    expect(h.subs.rows[0]!.updatedAt).toEqual(h.clock.now());
  });
});

describe("account deletion never leaves a mandate behind", () => {
  async function active(o: Parameters<typeof harness>[0] = {}) {
    const h = harness(o);
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    return { h, cancel: `/subscriptions/${c.subscriptionId}/cancel`, read: `/subscriptions/${c.subscriptionId}`, id: c.subscriptionId };
  }

  it("a failed cancel is audited and thrown, so the account stays due; the next run finishes it", async () => {
    const { h, cancel, id } = await active();
    h.rp.subs.set(id, { status: "active" });
    h.rp.fail.set(cancel, { status: 500 });
    await expect(h.billing.cancelAllSubscriptions("u1")).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    expect(h.audits.map((a) => a.action)).toContain("billing.subscription_cancel_failed");
    expect(h.subs.rows[0]!.status).toBe("active");
    h.rp.fail.clear();
    expect(await h.billing.cancelAllSubscriptions("u1")).toBe(1);
  });

  it("a mandate Razorpay already ended does not block the deletion", async () => {
    const { h, cancel, id } = await active();
    h.rp.fail.set(cancel, { status: 400, description: "Subscription is not cancellable in cancelled status." });
    h.rp.subs.set(id, { status: "cancelled" });
    expect(await h.billing.cancelAllSubscriptions("u1")).toBe(0);
    expect(h.subs.rows[0]!.status).toBe("cancelled");
  });

  it("a test-mode subscription unknown to the live account is audited and does not block; under test keys, or with refused keys, it does", async () => {
    const gone = { status: 400, description: "The id provided does not exist" };
    const live = await active({ keyId: "rzp_live_subs1234", live: true });
    live.h.rp.fail.set(live.cancel, gone).set(live.read, gone);
    expect(await live.h.billing.cancelAllSubscriptions("u1")).toBe(0);
    expect(live.h.audits.map((a) => a.action)).toContain("billing.subscription_not_found");
    const test = await active();
    test.h.rp.fail.set(test.cancel, gone).set(test.read, gone);
    await expect(test.h.billing.cancelAllSubscriptions("u1")).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    const refused = await active({ keyId: "rzp_live_subs1234", live: true });
    refused.h.rp.fail.set(refused.cancel, { status: 401 }).set(refused.read, { status: 401 });
    await expect(refused.h.billing.cancelAllSubscriptions("u1")).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
  });

  it("without Razorpay keys: no subscriptions or only an unfinished checkout deletes, a running mandate stays due", async () => {
    const h = harness({ keyId: "" });
    expect(await h.billing.cancelAllSubscriptions("u1")).toBe(0);
    const row = { userId: "u1", productId: "pro_sub_1m", razorpaySubscriptionId: "sub_x", amountPaise: 12_900, currentPeriodEnd: null, nextChargeAt: null, cancelAtCycleEnd: false, createdAt: h.clock.now() };
    await h.subs.createSubscription({ ...row, status: "created" });
    expect(await h.billing.cancelAllSubscriptions("u1")).toBe(0);
    h.subs.rows[0]!.status = "active";
    await expect(h.billing.cancelAllSubscriptions("u1")).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    expect(h.rp.calls).toHaveLength(0);
  });
});

describe("a pinned plan that does not match what is sold", () => {
  it.each([
    ["another amount", { period: "monthly", interval: 1, item: { amount: 9_900, currency: "INR" } }],
    ["another period", { period: "monthly", interval: 3, item: { amount: 12_900, currency: "INR" } }],
    ["no such plan", null],
  ])("%s: audited, and the sale uses a plan at the price shown", async (_name, plan) => {
    const h = harness({ planIds: { pro_sub_1m: "plan_env1" } });
    if (plan) h.rp.plans.set("plan_env1", plan);
    await subscribed(h);
    expect(h.rp.calls.find((c) => c.path === "/subscriptions")!.body).not.toMatchObject({ plan_id: "plan_env1" });
    expect(h.rp.calls.find((c) => c.path === "/plans")!.body).toMatchObject({ item: { amount: 12_900 } });
    expect(h.audits.map((a) => a.action)).toContain("billing.pinned_plan_mismatch");
  });

  it("Razorpay not answering stops the sale before anything is created", async () => {
    const h = harness({ planIds: { pro_sub_1m: "plan_env1" } });
    h.rp.fail.set("/plans/plan_env1", { status: 500 });
    await expect(subscribed(h)).rejects.toMatchObject({ code: "PAYMENT_GATEWAY_ERROR" });
    expect(h.subs.rows).toHaveLength(0);
  });
});

describe("a subscription charge refunded before its charge event arrived", () => {
  it("is never granted by the late event, and the mandate stops", async () => {
    const h = harness();
    const c = await subscribed(h);
    h.subs.rows[0]!.status = "active";
    h.rp.invoices.set("inv_1", { id: "inv_1", subscription_id: c.subscriptionId, payment_id: "pay_1", status: "paid" });
    for (const event of ["refund.created", "refund.processed"]) {
      const b = JSON.stringify({ event, payload: { payment: { entity: { id: "pay_1", order_id: "order_rzp_internal", invoice_id: "inv_1", amount: 12_900, currency: "INR", amount_refunded: 12_900 } }, refund: { entity: { id: "rfnd_1", payment_id: "pay_1", amount: 12_900 } } } });
      await h.billing.webhook(b, sign(b));
    }
    const late = chargedEvent(c.subscriptionId, "pay_1");
    await h.billing.webhook(late, sign(late));
    expect(proEnds(h)).toHaveLength(0);
    expect(h.store.rows).toMatchObject([{ orderId: "sub:pay_1", status: "refunded" }]);
    expect(h.rp.calls.filter((x) => x.path.endsWith("/cancel"))).toHaveLength(1);
  });
});
