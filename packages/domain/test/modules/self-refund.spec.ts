import { describe, expect, it } from "vitest";
import { selfRefundCheck, type SelfRefundFacts } from "../../src/modules/billing/index.js";
import { U, V, buyer, captured, harness, refundEvent } from "./billing-harness.js";

const DAY = 24 * 60 * 60 * 1000;
const paidAt = new Date("2026-11-30T06:00:00Z");
const facts: SelfRefundFacts = {
  kind: "pro", status: "paid", paidAt, hasPaymentId: true, amountPaise: 12_900, now: new Date(paidAt.getTime() + DAY),
  windowDays: 7, isFirstPro: true, mocksTaken: 0, maxMocks: 3, sparksSpent: false, alreadyRefundedPaise: 0,
};

describe("the self-serve refund rule", () => {
  it("allows the first Pro purchase within 7 days with fewer than 3 mocks", () => {
    expect(selfRefundCheck(facts)).toEqual({ eligible: true, until: new Date(paidAt.getTime() + 7 * DAY) });
    expect(selfRefundCheck({ ...facts, kind: "pro_sub", mocksTaken: 2 }).eligible).toBe(true);
    expect(selfRefundCheck({ ...facts, kind: "exam_pass" }).eligible).toBe(true);
  });
  it("closes at exactly 7 days", () => {
    expect(selfRefundCheck({ ...facts, now: new Date(paidAt.getTime() + 7 * DAY - 1) }).eligible).toBe(true);
    expect(selfRefundCheck({ ...facts, now: new Date(paidAt.getTime() + 7 * DAY) })).toMatchObject({ eligible: false, reason: "Refunds are open for 7 days after the payment, and that time has passed." });
  });
  it("refuses at 3 mocks, a later Pro purchase, or when Exam Hall cannot answer", () => {
    expect(selfRefundCheck({ ...facts, mocksTaken: 3 })).toMatchObject({ eligible: false, reason: "You have started 3 full mock tests since buying Pro, so this purchase cannot be refunded." });
    expect(selfRefundCheck({ ...facts, isFirstPro: false })).toMatchObject({ eligible: false, reason: "Only your first Pro purchase can be refunded from the app." });
    expect(selfRefundCheck({ ...facts, mocksTaken: null }).eligible).toBe(false);
  });
  it("never refunds a Sparks pack from the app, spent or not", () => {
    const reason = "Sparks packs are delivered at once, so they cannot be refunded. If you were charged and did not get your Sparks, write to support.";
    expect(selfRefundCheck({ ...facts, kind: "sparks", isFirstPro: false })).toMatchObject({ eligible: false, reason });
    expect(selfRefundCheck({ ...facts, kind: "sparks", sparksSpent: true })).toMatchObject({ eligible: false, reason });
    expect(selfRefundCheck({ ...facts, kind: "sparks", sparksSpent: null })).toMatchObject({ eligible: false, reason });
  });
  it("never refunds the add-on, an unknown product, an unpaid or already refunding payment", () => {
    expect(selfRefundCheck({ ...facts, kind: "track_addon" }).eligible).toBe(false);
    expect(selfRefundCheck({ ...facts, kind: null }).eligible).toBe(false);
    expect(selfRefundCheck({ ...facts, status: "refunded" })).toMatchObject({ eligible: false, reason: "Only a completed payment can be refunded." });
    expect(selfRefundCheck({ ...facts, paidAt: null })).toEqual({ eligible: false, until: null, reason: "Only a completed payment can be refunded." });
    expect(selfRefundCheck({ ...facts, hasPaymentId: false }).eligible).toBe(false);
    expect(selfRefundCheck({ ...facts, alreadyRefundedPaise: 100 })).toMatchObject({ eligible: false, reason: "A refund for this payment has already started." });
  });
});

describe("refund from the app", () => {
  it("refunds the first Pro in full through Razorpay, ends Pro at once and issues a refund receipt", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    expect(await h.billing.isPro(U)).toBe(true);
    const sub = await h.billing.subscription(U);
    expect(sub.purchases[0]!.refund).toEqual({ eligible: true, until: "2026-12-07T06:00:00.000Z", reason: null });
    const r = await h.billing.selfRefund(U, p.id);
    expect(r).toMatchObject({ status: "refunded", amountPaise: 12_900 });
    expect(h.refundCalls).toEqual([{ paymentId: p.paymentId, amountPaise: 12_900, notes: { purchase: p.id, reason: "self_serve" } }]);
    expect(h.refundRows).toMatchObject([{ reason: "self_serve", status: "processed", amountPaise: 12_900 }]);
    expect(await h.billing.isPro(U)).toBe(false);
    expect(h.cns).toHaveLength(1);
    expect(r.subscription.purchases[0]).toMatchObject({ status: "refunded", refund: null });
    // The webhook that follows changes nothing more.
    await h.billing.webhook(refundEvent(p.orderId, { pay: p.paymentId! }), "sig");
    expect(h.cns).toHaveLength(1);
    expect(h.audits.filter((a) => a.action === "billing.refunded")).toHaveLength(1);
  });

  it("refuses a second request and someone else's purchase", async () => {
    const h = harness();
    const first = await h.buy("pro_1m");
    await expect(h.billing.selfRefund(V, first.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await h.billing.selfRefund(U, first.id);
    await expect(h.billing.selfRefund(U, first.id)).rejects.toMatchObject({ code: "REFUND_NOT_ALLOWED" });
    expect(h.refundCalls).toHaveLength(1);
  });

  it("refuses a later Pro purchase, and the first once Pro was bought again (no gap in paid time)", async () => {
    const h = harness();
    const first = await h.buy("pro_1m");
    h.clock.advance(DAY);
    const second = await h.buy("pro_1m");
    await expect(h.billing.selfRefund(U, second.id)).rejects.toMatchObject({ code: "REFUND_NOT_ALLOWED", details: { reason: "Only your first Pro purchase can be refunded from the app." } });
    await expect(h.billing.selfRefund(U, first.id)).rejects.toMatchObject({ details: { reason: "You bought Pro again after this purchase, so it cannot be refunded from the app. Write to support if you need help." } });
    expect(h.refundCalls).toEqual([]);
  });

  it("a refunded first purchase still counts: a later purchase is never a new first", async () => {
    const h = harness();
    const first = await h.buy("pro_1m");
    await h.billing.selfRefund(U, first.id);
    const again = await h.buy("pro_1m");
    await expect(h.billing.selfRefund(U, again.id)).rejects.toMatchObject({ details: { reason: "Only your first Pro purchase can be refunded from the app." } });
  });

  it("refuses after 7 days and after 3 mocks, without calling Razorpay", async () => {
    const late = harness();
    const p = await late.buy("pro_1m");
    late.clock.advance(7 * DAY);
    await expect(late.billing.selfRefund(U, p.id)).rejects.toMatchObject({ code: "REFUND_NOT_ALLOWED" });
    expect((await late.billing.subscription(U)).purchases[0]!.refund).toBeNull();
    const busy = harness({ mocks: 3 });
    const q = await busy.buy("pro_1m");
    expect((await busy.billing.subscription(U)).purchases[0]!.refund).toMatchObject({ eligible: false });
    await expect(busy.billing.selfRefund(U, q.id)).rejects.toMatchObject({ code: "REFUND_NOT_ALLOWED" });
    expect([...late.refundCalls, ...busy.refundCalls]).toEqual([]);
  });

  it("follows the window and mock limit set in Desk", async () => {
    const h = harness({ ints: { "billing.refund_window_days": 2, "billing.refund_max_mocks": 1 }, mocks: 0 });
    const p = await h.buy("pro_1m");
    h.clock.advance(2 * DAY);
    await expect(h.billing.selfRefund(U, p.id)).rejects.toMatchObject({ details: { reason: "Refunds are open for 2 days after the payment, and that time has passed." } });
  });

  it("is off without Exam Hall's mock count or without refund keys", async () => {
    const noMocks = harness({ mocks: null });
    const p = await noMocks.buy("pro_1m");
    await expect(noMocks.billing.selfRefund(U, p.id)).rejects.toMatchObject({ code: "REFUND_NOT_ALLOWED" });
    const noKeys = harness({ refundsOn: false });
    const q = await noKeys.buy("pro_1m");
    expect((await noKeys.billing.subscription(U)).purchases[0]!.refund).toBeNull();
    await expect(noKeys.billing.selfRefund(U, q.id)).rejects.toMatchObject({ code: "PAYMENTS_NOT_SET_UP" });
  });

  it("keeps Pro and records the failure when Razorpay refuses", async () => {
    const h = harness({ refundFails: true });
    const p = await h.buy("pro_1m");
    await expect(h.billing.selfRefund(U, p.id)).rejects.toMatchObject({ code: "REFUND_FAILED" });
    expect(h.refundRows).toMatchObject([{ status: "failed" }]);
    expect(await h.billing.isPro(U)).toBe(true);
    // A failed attempt does not block a retry.
    expect((await h.billing.subscription(U)).purchases[0]!.refund).toMatchObject({ eligible: true });
  });

  it("refuses a Sparks pack and leaves the Sparks in place", async () => {
    const h = harness();
    const p = await h.buy("sparks_100");
    await expect(h.billing.selfRefund(U, p.id)).rejects.toMatchObject({ details: { reason: expect.stringContaining("cannot be refunded") } });
    expect(h.sparks.ledger.map((l) => l.delta)).toEqual([100]);
  });

  it("stops auto-renew when the refunded first Pro was an auto-renew charge", async () => {
    const h = harness();
    await h.billing.createSubscription({ userId: U, email: "a@example.com", isGuest: false }, "pro_sub_1m");
    h.subRows[0]!.status = "active";
    const body = JSON.stringify({ event: "subscription.charged", payload: { subscription: { entity: { id: "sub_rzp_1", status: "active" } }, payment: { entity: { id: "pay_s1", subscription_id: "sub_rzp_1", amount: 12_900, currency: "INR" } } } });
    await h.billing.webhook(body, "sig");
    const charge = h.purchases.find((p) => p.productId === "pro_sub_1m")!;
    expect(charge.status).toBe("paid");
    await h.billing.selfRefund(U, charge.id);
    expect(h.cancelled).toEqual(["sub_rzp_1"]);
    expect(h.subRows[0]!.status).toBe("cancelled");
    expect(await h.billing.isPro(U)).toBe(false);
  });
});

describe("refunds by webhook", () => {
  it("a partial refund keeps Pro and the purchase stays paid", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(refundEvent(p.orderId, { pay: p.paymentId!, refunded: 5_000 }), "sig");
    expect(await h.billing.isPro(U)).toBe(true);
    expect(h.purchases[0]!.status).toBe("paid");
    expect(h.audits.map((a) => a.action)).toContain("billing.partial_refund");
  });

  it("a full goodwill refund keeps the time paid for", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(refundEvent(p.orderId, { pay: p.paymentId!, refunded: 12_900, notes: { keep_access: "1" } }), "sig");
    expect(h.purchases[0]!.status).toBe("refunded");
    expect(await h.billing.isPro(U)).toBe(true);
    expect(h.cns).toHaveLength(1);
  });

  it("a full refund without notes ends Pro", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(refundEvent(p.orderId, { pay: p.paymentId!, refunded: 12_900 }), "sig");
    expect(await h.billing.isPro(U)).toBe(false);
  });
});

describe("a refund that arrives before the capture event", () => {
  it.each([["pro_1m"], ["sparks_100"]])("%s: the late capture grants nothing, and nothing never given is taken back", async (productId) => {
    const h = harness();
    const o = await h.billing.createOrder(buyer(), productId);
    await h.billing.webhook(refundEvent(o.orderId), "sig");
    await h.billing.webhook(refundEvent(o.orderId), "sig");
    await h.billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    expect(h.purchases[0]).toMatchObject({ status: "refunded", paymentId: "pay_1", paidAt: null });
    expect(h.ents).toHaveLength(0);
    expect(h.sparks.ledger).toHaveLength(0);
    expect(h.cns).toHaveLength(0);
    expect(h.refundCalls).toHaveLength(0);
  });
});

describe("duplicate payments", () => {
  it("sends a second payment on a paid order straight back, once per event, and grants nothing more", async () => {
    const h = harness();
    const p = await h.buy("pro_1m", U, "pay_1");
    await h.billing.webhook(captured(p.orderId, 12_900, "pay_2"), "sig");
    expect(h.refundCalls).toEqual([{ paymentId: "pay_2", amountPaise: 12_900, notes: { order: p.orderId, reason: "duplicate_charge" } }]);
    expect(h.ents).toHaveLength(1);
    expect(h.invs).toHaveLength(1);
    expect(h.audits.map((a) => a.action)).toContain("billing.duplicate_refunded");
    // Razorpay's refund event for the duplicate must not touch the real purchase.
    await h.billing.webhook(refundEvent(p.orderId, { pay: "pay_2", refunded: 12_900 }), "sig");
    expect(h.purchases[0]!.status).toBe("paid");
    expect(await h.billing.isPro(U)).toBe(true);
  });

  it("audits for staff when refunds are not set up, and when Razorpay refuses", async () => {
    const off = harness({ refundsOn: false });
    const p = await off.buy("pro_1m", U, "pay_1");
    await off.billing.webhook(captured(p.orderId, 12_900, "pay_2"), "sig");
    expect(off.audits.map((a) => a.action)).toContain("billing.duplicate_payment");
    const fails = harness({ refundFails: true });
    const q = await fails.buy("pro_1m", U, "pay_1");
    await fails.billing.webhook(captured(q.orderId, 12_900, "pay_2"), "sig");
    expect(fails.audits.map((a) => a.action)).toContain("billing.duplicate_refund_failed");
  });
});
