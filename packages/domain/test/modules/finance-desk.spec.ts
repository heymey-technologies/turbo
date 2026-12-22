import { describe, expect, it } from "vitest";
import {
  paymentsCsv,
  reconcile,
  refundDecision,
  requestRefund,
  summarizeRevenue,
  type FinanceDeps,
  type FinanceDetail,
  type FinancePaymentRow,
} from "../../src/modules/billing/application/finance-desk.js";

const base = { status: "paid", productKind: "pro", paymentId: "pay_1", paidPaise: 11800, alreadyRefundedPaise: 0, reason: "duplicate_charge", amountPaise: null, actorIsAdmin: false } as const;

describe("refund rule", () => {
  it("refunds a double charge in full, and only in full", () => {
    expect(refundDecision(base)).toEqual({ ok: true, amountPaise: 11800 });
    expect(refundDecision({ ...base, amountPaise: 5000 })).toMatchObject({ ok: false });
  });
  it("blocks Sparks unless the law requires it", () => {
    expect(refundDecision({ ...base, productKind: "sparks" })).toMatchObject({ ok: false });
    expect(refundDecision({ ...base, productKind: "sparks", reason: "legal" })).toEqual({ ok: true, amountPaise: 11800 });
  });
  it("lets Finance send a goodwill refund of any amount up to what is left", () => {
    expect(refundDecision({ ...base, reason: "goodwill", amountPaise: 4000 })).toEqual({ ok: true, amountPaise: 4000 });
    expect(refundDecision({ ...base, reason: "goodwill" })).toEqual({ ok: true, amountPaise: 11800 });
    expect(refundDecision({ ...base, reason: "goodwill", productKind: "sparks" })).toMatchObject({ ok: false });
  });
  it("keeps reason other for an Admin", () => {
    expect(refundDecision({ ...base, reason: "other" })).toMatchObject({ ok: false });
    expect(refundDecision({ ...base, reason: "other", actorIsAdmin: true, amountPaise: 4000 })).toEqual({ ok: true, amountPaise: 4000 });
  });
  it("never refunds more than is left, or an unpaid payment", () => {
    expect(refundDecision({ ...base, reason: "legal", alreadyRefundedPaise: 10000, amountPaise: 2000 })).toMatchObject({ ok: false });
    expect(refundDecision({ ...base, status: "pending" })).toMatchObject({ ok: false });
    expect(refundDecision({ ...base, paymentId: null })).toMatchObject({ ok: false });
    expect(refundDecision({ ...base, alreadyRefundedPaise: 11800 })).toMatchObject({ ok: false });
  });
});

describe("revenue and CSV", () => {
  const rows: FinancePaymentRow[] = [
    { id: "1", userId: "u", email: null, productId: "pro_1m", productTitle: "Pro, 1 month", productKind: "pro", orderId: "order_1", paymentId: "pay_1", amountPaise: 11800, status: "paid", createdAt: new Date("2026-12-01T00:00:00Z"), paidAt: null, invoiceNumber: "HM/2026-27/000001", refundedPaise: 0 },
    { id: "2", userId: "u", email: null, productId: "pro_1m", productTitle: "Pro, 1 month", productKind: "pro", orderId: "order_2", paymentId: "pay_2", amountPaise: 11800, status: "refunded", createdAt: new Date("2026-12-01T00:00:00Z"), paidAt: null, invoiceNumber: null, refundedPaise: 11800 },
  ];
  it("sums revenue net of refunds, with no tax split", () => {
    const s = summarizeRevenue(rows);
    expect(s).toEqual({ grossPaise: 23600, refundedPaise: 11800, keptPaise: 11800, count: 2, lines: [{ productId: "pro_1m", title: "Pro, 1 month", count: 2, grossPaise: 23600, refundedPaise: 11800, keptPaise: 11800 }] });
  });
  it("writes a CSV with a header and plain-text cells", () => {
    const csv = paymentsCsv([{ ...rows[0]!, productTitle: "=SUM(1)" }]);
    const [head, line] = csv.trim().split("\r\n");
    expect(head).toBe("Date,Order,Payment,Product,Status,Amount (INR),Refunded (INR),Receipt");
    expect(head).not.toMatch(/GST/);
    expect(line).toContain("'=SUM(1)");
    expect(line).toContain("118.00,0.00,HM/2026-27/000001");
  });
});

describe("reconciliation", () => {
  const now = new Date("2026-12-01T12:00:00Z");
  const r = (o: object) => ({ purchaseId: "p", status: "paid", productKind: "pro", orderId: "o", hasEntitlement: true, entitlementRevoked: false, amountPaise: 100, refundedPaise: 0, createdAt: new Date("2026-12-01T00:00:00Z"), ...o });
  it("finds paid without access, refunded still active and stuck pending", () => {
    const rep = reconcile([r({}), r({ hasEntitlement: false }), r({ status: "refunded" }), r({ status: "pending" }), r({ status: "refunded", entitlementRevoked: true })], now);
    expect(rep.checked).toBe(5);
    expect(rep.matched).toBe(2);
    expect(rep.issues.map((i) => i.problem)).toEqual(["paid_without_access", "refunded_still_active", "pending_stuck"]);
  });
  it("does not expect access for Sparks", () => {
    expect(reconcile([r({ productKind: "sparks", hasEntitlement: false })], now).issues).toEqual([]);
  });
});

describe("requestRefund", () => {
  const detail = (o: Partial<FinanceDetail["payment"]> = {}): FinanceDetail => ({
    payment: { id: "p1", userId: "u", email: null, productId: "pro_1m", productTitle: "Pro", productKind: "pro", orderId: "order_1", paymentId: "pay_1", amountPaise: 11800, status: "paid", createdAt: new Date(), paidAt: null, invoiceNumber: null, refundedPaise: 0, ...o },
    invoice: null, entitlement: null, subscription: null, refunds: [],
  });
  function harness(gwFails = false, det = detail()) {
    const log: string[] = [];
    const audits: unknown[] = [];
    const deps: FinanceDeps = {
      store: {
        detail: async () => det,
        addRefund: async () => "r1",
        finishRefund: async (_id: string, r: { status: string }) => void log.push(r.status),
      } as unknown as FinanceDeps["store"],
      gateway: {
        configured: true,
        refundPayment: async () => {
          if (gwFails) throw new Error("boom with key secret");
          return { id: "rfnd_1", status: "processed" };
        },
      },
      audit: { record: async (e) => void audits.push(e) },
      now: () => new Date("2026-12-01T00:00:00Z"),
    };
    return { deps, log, audits };
  }
  const actor = { userId: "staff", role: "FINANCE" };
  it("refunds through the gateway and audits", async () => {
    const h = harness();
    const r = await requestRefund(h.deps, actor, { purchaseId: "p1", amountPaise: null, reason: "duplicate_charge", note: "charged twice" }, false);
    expect(r).toEqual({ refundId: "r1", status: "processed", amountPaise: 11800 });
    expect(h.log).toEqual(["processed"]);
    expect(h.audits).toMatchObject([{ action: "refund.request", target: "order:order_1", after: { amountPaise: 11800, reason: "duplicate_charge", refundRef: "rfnd_1" } }]);
  });
  it("records a failed refund without leaking the gateway message", async () => {
    const h = harness(true);
    await expect(requestRefund(h.deps, actor, { purchaseId: "p1", amountPaise: null, reason: "legal", note: "x" }, false)).rejects.toMatchObject({ code: "REFUND_FAILED" });
    expect(h.log).toEqual(["failed"]);
    expect(JSON.stringify(h.audits)).not.toMatch(/secret/);
  });
  it("marks a goodwill refund so the learner keeps the time paid for", async () => {
    const h = harness();
    const calls: Record<string, string>[] = [];
    h.deps.gateway.refundPayment = async (a) => {
      calls.push(a.notes);
      return { id: "rfnd_2", status: "processed" };
    };
    await requestRefund(h.deps, actor, { purchaseId: "p1", amountPaise: 2000, reason: "goodwill", note: "app was down" }, false);
    expect(calls).toEqual([{ purchase: "p1", reason: "goodwill", keep_access: "1" }]);
  });
  it("refuses what the rule refuses and never calls Razorpay", async () => {
    const h = harness(false, detail({ productKind: "sparks" }));
    await expect(requestRefund(h.deps, actor, { purchaseId: "p1", amountPaise: null, reason: "not_delivered", note: "x" }, false)).rejects.toMatchObject({ code: "REFUND_NOT_ALLOWED" });
    expect(h.log).toEqual([]);
  });
});
