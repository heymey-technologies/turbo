import { FakeClock } from "@heymey/testing";
import {
  CATALOGUE,
  RECURRING_SEED,
  createBilling,
  invoiceNumber,
  type BillingStore,
  type EntitlementRow,
  type InvoiceStore,
  type PaymentGateway,
  type PurchaseRow,
  type RefundLog,
  type SubscriptionGateway,
  type SubscriptionRow,
  type SubscriptionStore,
} from "../../src/modules/billing/index.js";
import type { CreditNoteRecord, InvoiceRecord } from "../../src/modules/billing/domain/invoice.js";

export const U = "0199f5a0-0000-7000-8000-000000000001";
export const V = "0199f5a0-0000-7000-8000-000000000002";
export const SECRET = "x".repeat(40);
export const buyer = (userId = U) => ({ userId, email: "a@example.com", isGuest: false });
export const captured = (orderId: string, amount: number, pay = "pay_1", method?: string) =>
  JSON.stringify({ event: "payment.captured", payload: { payment: { entity: { id: pay, order_id: orderId, amount, currency: "INR", ...(method ? { method } : {}) } } } });
export const refundEvent = (orderId: string, o: { pay?: string; refunded?: number; notes?: Record<string, string> } = {}) =>
  JSON.stringify({
    event: "refund.processed",
    payload: {
      payment: { entity: { id: o.pay ?? "pay_1", order_id: orderId, ...(o.refunded !== undefined ? { amount_refunded: o.refunded } : {}) } },
      refund: { entity: { id: "rfnd_x", payment_id: o.pay ?? "pay_1", ...(o.notes ? { notes: o.notes } : {}) } },
    },
  });

/** In-memory billing with receipts, refunds and subscriptions. Nothing touches the network. */
export function harness(o: { settings?: Record<string, string>; ints?: Record<string, number>; mocks?: number | null; refundsOn?: boolean; refundFails?: boolean; mailFails?: boolean } = {}) {
  const purchases: PurchaseRow[] = [];
  const ents: (EntitlementRow & { userId: string })[] = [];
  const audits: { action: string; after?: unknown }[] = [];
  const store: BillingStore = {
    products: async () => [...CATALOGUE, ...RECURRING_SEED].map((p) => ({ ...p })),
    updateProduct: async () => {},
    createPending: async (p) => {
      const row: PurchaseRow = { id: `0199f5a0-2222-7000-8000-${String(purchases.length + 1).padStart(12, "0")}`, userId: p.userId, productId: p.productId, orderId: p.orderId, paymentId: null, amountPaise: p.amountPaise, status: "pending", createdAt: p.at, paidAt: null };
      purchases.push(row);
      return row;
    },
    byOrderId: async (id) => {
      const r = purchases.find((p) => p.orderId === id);
      return r ? { ...r } : null;
    },
    markPaid: async (id, pay, at) => {
      const r = purchases.find((p) => p.orderId === id);
      if (!r || (r.status !== "pending" && r.status !== "failed")) return false;
      Object.assign(r, { status: "paid", paymentId: pay, paidAt: at });
      return true;
    },
    markFailed: async () => {},
    pendingBefore: async () => [],
    markRefunded: async (id) => {
      const r = purchases.find((p) => p.orderId === id);
      if (!r || r.status !== "paid") return false;
      r.status = "refunded";
      return true;
    },
    markRefundedUnpaid: async (id, paymentId) => {
      const r = purchases.find((p) => p.orderId === id);
      if (!r || (r.status !== "pending" && r.status !== "failed")) return false;
      Object.assign(r, { status: "refunded", paymentId });
      return true;
    },
    extendEntitlement: async () => {},
    purchasesOf: async (u) => purchases.filter((p) => p.userId === u).map((p) => ({ ...p })),
    entitlementsOf: async (u) => ents.filter((e) => e.userId === u),
    addEntitlement: async (e) => void ents.push({ ...e, revokedAt: null }),
    revokeBySource: async (source, at) => {
      for (const e of ents) if (e.source === source && !e.revokedAt) e.revokedAt = at;
    },
    recent: async () => purchases.map((p) => ({ ...p, email: null })),
    totals: async () => ({ paidPaise: 0, paidCount: 0, todayPaise: 0, todayCount: 0 }),
  };
  const invs: InvoiceRecord[] = [];
  const cns: CreditNoteRecord[] = [];
  const counters = new Map<string, number>();
  const next = (series: string) => {
    const n = (counters.get(series) ?? 0) + 1;
    counters.set(series, n);
    return n;
  };
  const invoiceStore: InvoiceStore = {
    byPurchase: async (id) => invs.find((i) => i.purchaseId === id) ?? null,
    byId: async (id) => invs.find((i) => i.id === id) ?? null,
    listOf: async (u) => invs.filter((i) => i.userId === u),
    create: async (d) => {
      const seq = next(`INV-${d.fy}`);
      const rec = { ...d, id: `0199f5a0-1111-7000-8000-${String(seq).padStart(12, "0")}`, seq, number: invoiceNumber(d.fy, seq) };
      invs.push(rec);
      return rec;
    },
    creditNoteOf: async (id) => cns.find((c) => c.invoiceId === id) ?? null,
    createCreditNote: async (inv, at) => {
      const seq = next(`CN-${inv.fy}`);
      const rec: CreditNoteRecord = { id: `cn${seq}`, invoiceId: inv.id, fy: inv.fy, seq, number: `HM/CN/${inv.fy}/${String(seq).padStart(6, "0")}`, issuedAt: at, totalPaise: inv.totalPaise };
      cns.push(rec);
      return rec;
    },
    numbersFor: async (ids) => new Map(invs.filter((i) => ids.includes(i.purchaseId)).map((i) => [i.purchaseId, i.number])),
    buyerOf: async () => ({ name: "Asha <b>", email: "a@example.com" }),
  };
  let orderN = 0;
  const gateway: PaymentGateway = {
    configured: true,
    keyId: "rzp_test_x",
    createOrder: async () => ({ id: `order_${++orderN}` }),
    fetchOrder: async () => ({ status: "created", paymentId: null, amountPaise: 0, currency: "INR" }),
    verifyPayment: () => true,
    verifyWebhook: () => true,
  };
  const refundCalls: { paymentId: string; amountPaise: number; notes: Record<string, string> }[] = [];
  const refunds = {
    configured: o.refundsOn ?? true,
    refundPayment: async (a: { paymentId: string; amountPaise: number; notes: Record<string, string> }) => {
      refundCalls.push(a);
      if (o.refundFails) throw new Error("gateway down");
      return { id: `rfnd_${refundCalls.length}`, status: "processed" };
    },
  };
  const refundRows: { id: string; purchaseId: string; amountPaise: number; reason: string; status: string }[] = [];
  const refundLog: RefundLog = {
    addRefund: async (r) => {
      const id = `r${refundRows.length + 1}`;
      refundRows.push({ id, purchaseId: r.purchaseId, amountPaise: r.amountPaise, reason: r.reason, status: "requested" });
      return id;
    },
    finishRefund: async (id, r) => void (refundRows.find((x) => x.id === id)!.status = r.status),
    refundedPaise: async (pid) => refundRows.filter((r) => r.purchaseId === pid && r.status !== "failed").reduce((s, r) => s + r.amountPaise, 0),
  };
  const sparks = { ledger: [] as { userId: string; delta: number; kind: string; at: Date; ref?: string }[] };
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  const subRows: SubscriptionRow[] = [];
  const subs: SubscriptionStore = {
    setPlanId: async () => {},
    setPlanFor: async () => {},
    createSubscription: async (r) => {
      const row = { ...r, id: `s${subRows.length + 1}`, updatedAt: r.createdAt };
      subRows.push(row);
      return row;
    },
    subscription: async (id) => subRows.find((s) => s.id === id) ?? null,
    byRazorpayId: async (id) => subRows.find((s) => s.razorpaySubscriptionId === id) ?? null,
    subscriptionsOf: async (u) => subRows.filter((s) => s.userId === u),
    updateSubscription: async (id, patch) => void Object.assign(subRows.find((s) => s.id === id)!, patch),
    stale: async () => [],
  };
  const cancelled: string[] = [];
  const subGateway: SubscriptionGateway = {
    createPlan: async () => ({ id: "plan_1" }),
    createSubscription: async () => ({ id: "sub_rzp_1" }),
    fetchSubscription: async () => ({ status: "active", currentEnd: null, chargeAt: null }),
    cancelSubscription: async (id) => {
      cancelled.push(id);
      return { status: "cancelled", currentEnd: null, chargeAt: null };
    },
    fetchPlan: async () => ({ period: "monthly", interval: 1, amountPaise: 0, currency: "INR" }),
    paidInvoices: async () => [],
    subscriptionOfInvoice: async () => null,
    verifySubscriptionPayment: () => true,
    fetchPayment: async () => ({ status: "captured", amountPaise: 0, currency: "INR", method: "card" }),
  };
  const mail: { to: string; subject: string; text: string; html: string }[] = [];
  const mocks = o.mocks === undefined ? 0 : o.mocks;
  const billing = createBilling({
    store,
    sparks: {
      creditPurchase: async (userId, amount) => sparks.ledger.push({ userId, delta: amount, kind: "purchase", at: clock.now() }) > 0,
      // Idempotent per payment reference, like the real wallet.
      reversePurchase: async (userId, amount, ref) => {
        if (sparks.ledger.some((l) => l.kind === "reversal" && l.ref === ref)) return false;
        sparks.ledger.push({ userId, delta: -amount, kind: "reversal", at: clock.now(), ref });
        return true;
      },
      balance: async (userId) => sparks.ledger.filter((l) => l.userId === userId).reduce((s, l) => s + l.delta, 0),
      spentSince: async (userId, since) => sparks.ledger.some((l) => l.userId === userId && l.kind === "spend" && l.at >= since),
    },
    gateway,
    audit: { record: async (e) => void audits.push({ action: e.action, after: e.after }) },
    clock,
    live: false,
    settings: { int: async (k, f) => o.ints?.[k] ?? f, text: async (k, f) => o.settings?.[k] ?? f },
    invoiceStore,
    invoiceLinkSecret: SECRET,
    refunds,
    refundLog,
    subs,
    subGateway,
    ...(mocks === null ? {} : { mocksSince: async () => mocks }),
    mailer: {
      send: async (m) => {
        if (o.mailFails) throw new Error("smtp down");
        mail.push(m);
      },
    },
  });
  /** Buys a product with Razorpay and settles it by webhook. */
  async function buy(productId: string, userId = U, pay = `pay_${purchases.length + 1}`) {
    const order = await billing.createOrder(buyer(userId), productId);
    await billing.webhook(captured(order.orderId, order.amountPaise, pay), "sig");
    return purchases.find((p) => p.orderId === order.orderId)!;
  }
  return { billing, purchases, ents, invs, cns, clock, audits, refundCalls, refundRows, sparks, subRows, cancelled, mail, buy };
}

export const disputeEvent = (event: "payment.dispute.created" | "payment.dispute.lost" | "payment.dispute.won", orderId: string, pay = "pay_1") =>
  JSON.stringify({
    event,
    payload: {
      payment: { entity: { id: pay, order_id: orderId, amount: 10000, currency: "INR" } },
      dispute: { entity: { id: "disp_1", payment_id: pay, amount: 10000, reason_code: "chargeback" } },
    },
  });
