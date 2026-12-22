import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import { csvLine } from "../../audit/index.js";

/**
 * Desk Finance: payment list and detail, refunds, revenue, items that need attention, reconciliation and CSV export.
 * Roles are checked by the caller (FINANCE or ADMIN). Razorpay keys never reach this layer: refunds go through a gateway port.
 */
export const REFUND_REASONS = ["duplicate_charge", "not_delivered", "legal", "goodwill", "other"] as const;
/** Staff reasons, plus "self_serve" for a learner's own refund from the app (self-refund.ts). */
export type RefundReason = (typeof REFUND_REASONS)[number] | "self_serve";

export interface FinancePaymentRow {
  id: string;
  userId: string;
  email: string | null;
  productId: string;
  productTitle: string;
  productKind: string;
  orderId: string;
  paymentId: string | null;
  amountPaise: number | null;
  status: string;
  createdAt: Date;
  paidAt: Date | null;
  invoiceNumber: string | null;
  refundedPaise: number;
}

export interface FinanceListFilter {
  status: string | null;
  /** Product id prefix or exact id, e.g. "pro_". */
  plan: string | null;
  from: Date | null;
  to: Date | null;
  /** Rows older than this purchase id (newest-first keyset). */
  before: string | null;
  limit: number;
}

export interface RefundRow {
  id: string;
  amountPaise: number;
  reason: string;
  note: string;
  status: string;
  razorpayRefundId: string | null;
  error: string | null;
  createdAt: Date;
}

export interface FinanceDetail {
  payment: FinancePaymentRow;
  invoice: { id: string; number: string; totalPaise: number } | null;
  entitlement: { kind: string; startsAt: Date; endsAt: Date | null; revokedAt: Date | null } | null;
  subscription: { razorpaySubscriptionId: string; status: string } | null;
  refunds: RefundRow[];
}

export interface FinanceStore {
  list(f: FinanceListFilter): Promise<FinancePaymentRow[]>;
  detail(purchaseId: string): Promise<FinanceDetail | null>;
  /** Paid purchases between two instants, with what was refunded, for revenue and CSV. */
  paidBetween(from: Date, to: Date): Promise<FinancePaymentRow[]>;
  attention(now: Date): Promise<AttentionRow[]>;
  addRefund(r: { purchaseId: string; amountPaise: number; reason: RefundReason; note: string; requestedBy: string; at: Date }): Promise<string>;
  finishRefund(id: string, r: { status: "processed" | "failed"; razorpayRefundId: string | null; error: string | null }): Promise<void>;
  /** Pending and paid purchases with whether an entitlement exists for them, for reconciliation. */
  reconcileRows(from: Date, to: Date): Promise<ReconcileInput[]>;
}

export interface RefundGateway {
  readonly configured: boolean;
  refundPayment(a: { paymentId: string; amountPaise: number; notes: Record<string, string> }): Promise<{ id: string; status: string }>;
}

export interface AttentionRow {
  kind: "pending_stuck" | "failed_recent" | "refund_failed" | "paid_without_access" | "refunded_still_active";
  purchaseId: string;
  title: string;
  amountPaise: number | null;
  at: Date;
}

export interface ReconcileInput {
  purchaseId: string;
  status: string;
  productKind: string;
  orderId: string;
  hasEntitlement: boolean;
  entitlementRevoked: boolean;
  amountPaise: number | null;
  refundedPaise: number;
  createdAt: Date;
}

export interface RefundFacts {
  status: string;
  productKind: string;
  paymentId: string | null;
  paidPaise: number | null;
  alreadyRefundedPaise: number;
  reason: RefundReason;
  /** null = the whole remaining amount. */
  amountPaise: number | null;
  actorIsAdmin: boolean;
}

/**
 * Staff refunds (the learner's own 7-day refund needs no staff: self-refund.ts). Double charge or not delivered: full
 * refund, access ends. Goodwill: any amount up to what is left, and the learner keeps the time paid for. Sparks: only when
 * the law requires it (an unspent pack is refunded by the learner in the app). "other" stays Admin only. A partial refund
 * can never exceed what is left.
 */
export function refundDecision(f: RefundFacts): { ok: true; amountPaise: number } | { ok: false; reason: string } {
  if (f.status !== "paid") return { ok: false, reason: "Only a paid payment can be refunded." };
  if (!f.paymentId) return { ok: false, reason: "This payment has no Razorpay payment id yet." };
  if (f.paidPaise === null || f.paidPaise <= 0) return { ok: false, reason: "This payment has no amount on record." };
  const left = f.paidPaise - f.alreadyRefundedPaise;
  if (left <= 0) return { ok: false, reason: "The whole amount is already refunded." };
  if (f.productKind === "sparks" && f.reason !== "legal") return { ok: false, reason: "Sparks are not refundable once added, unless the law requires it." };
  if (f.reason === "other" && !f.actorIsAdmin) return { ok: false, reason: "Only an Admin can refund for other reasons, because the founder has not set that rule yet." };
  const amount = f.amountPaise ?? left;
  if (!Number.isInteger(amount) || amount <= 0) return { ok: false, reason: "Enter an amount in whole paise above zero." };
  if (amount > left) return { ok: false, reason: "That is more than what is left to refund." };
  if ((f.reason === "duplicate_charge" || f.reason === "not_delivered") && amount !== left) {
    return { ok: false, reason: "A double charge or an undelivered purchase is refunded in full." };
  }
  return { ok: true, amountPaise: amount };
}

export interface ReconciliationReport {
  checked: number;
  matched: number;
  issues: { purchaseId: string; orderId: string; problem: "paid_without_access" | "refunded_still_active" | "pending_stuck" | "refund_amount_mismatch"; detail: string }[];
}

const STUCK_MS = 30 * 60 * 1000;
const ACCESS_KINDS = ["pro", "pro_sub", "exam_pass", "track_addon"];

/** Compares Razorpay records kept here with the access learners hold. The webhook is the source of truth for both. */
export function reconcile(rows: readonly ReconcileInput[], now: Date): ReconciliationReport {
  const issues: ReconciliationReport["issues"] = [];
  let matched = 0;
  for (const r of rows) {
    const base = { purchaseId: r.purchaseId, orderId: r.orderId };
    if (r.status === "paid" && ACCESS_KINDS.includes(r.productKind) && !r.hasEntitlement) {
      issues.push({ ...base, problem: "paid_without_access", detail: "Paid, but the learner has no access on record." });
    } else if (r.status === "refunded" && r.hasEntitlement && !r.entitlementRevoked && ACCESS_KINDS.includes(r.productKind)) {
      issues.push({ ...base, problem: "refunded_still_active", detail: "Refunded, but access is still active." });
    } else if (r.status === "pending" && now.getTime() - r.createdAt.getTime() > STUCK_MS) {
      issues.push({ ...base, problem: "pending_stuck", detail: "Waiting for Razorpay for more than 30 minutes." });
    } else if (r.status === "refunded" && r.amountPaise !== null && r.refundedPaise > r.amountPaise) {
      issues.push({ ...base, problem: "refund_amount_mismatch", detail: "Refund rows add up to more than the payment." });
    } else matched++;
  }
  return { checked: rows.length, matched, issues };
}

export function summarizeRevenue(rows: readonly Pick<FinancePaymentRow, "productId" | "productTitle" | "status" | "amountPaise" | "refundedPaise">[]) {
  const by = new Map<string, { productId: string; title: string; count: number; grossPaise: number; refundedPaise: number }>();
  for (const r of rows) {
    if (r.status !== "paid" && r.status !== "refunded") continue;
    const e = by.get(r.productId) ?? { productId: r.productId, title: r.productTitle, count: 0, grossPaise: 0, refundedPaise: 0 };
    e.count += 1;
    e.grossPaise += r.amountPaise ?? 0;
    e.refundedPaise += r.refundedPaise;
    by.set(r.productId, e);
  }
  const lines = [...by.values()].sort((a, b) => b.grossPaise - a.grossPaise);
  const gross = lines.reduce((s, l) => s + l.grossPaise, 0);
  const refunded = lines.reduce((s, l) => s + l.refundedPaise, 0);
  return {
    grossPaise: gross,
    refundedPaise: refunded,
    keptPaise: gross - refunded,
    count: lines.reduce((s, l) => s + l.count, 0),
    lines: lines.map((l) => ({ ...l, keptPaise: l.grossPaise - l.refundedPaise })),
  };
}

const rupees = (p: number | null) => (p === null ? "" : (p / 100).toFixed(2));

export function paymentsCsv(rows: readonly FinancePaymentRow[]): string {
  const head = csvLine(["Date", "Order", "Payment", "Product", "Status", "Amount (INR)", "Refunded (INR)", "Receipt"]);
  const body = rows.map((r) => csvLine([r.createdAt.toISOString(), r.orderId, r.paymentId, r.productTitle, r.status, rupees(r.amountPaise), rupees(r.refundedPaise), r.invoiceNumber]));
  return [head, ...body].join("\r\n") + "\r\n";
}

export interface FinanceDeps {
  store: FinanceStore;
  gateway: RefundGateway;
  audit: { record(e: { actor: Actor; action: string; target?: string; before?: unknown; after?: unknown }): Promise<void> };
  now: () => Date;
}

export async function requestRefund(
  d: FinanceDeps,
  actor: Actor,
  input: { purchaseId: string; amountPaise: number | null; reason: (typeof REFUND_REASONS)[number]; note: string },
  actorIsAdmin: boolean,
) {
  const detail = await d.store.detail(input.purchaseId);
  if (!detail) throw new DomainError("PAYMENT_NOT_FOUND");
  const p = detail.payment;
  const decision = refundDecision({
    status: p.status,
    productKind: p.productKind,
    paymentId: p.paymentId,
    paidPaise: p.amountPaise,
    alreadyRefundedPaise: detail.refunds.filter((r) => r.status !== "failed").reduce((s, r) => s + r.amountPaise, 0),
    reason: input.reason,
    amountPaise: input.amountPaise,
    actorIsAdmin,
  });
  if (!decision.ok) throw new DomainError("REFUND_NOT_ALLOWED", { reason: decision.reason });
  if (!d.gateway.configured || !p.paymentId) throw new DomainError("PAYMENTS_NOT_SET_UP");
  const at = d.now();
  const refundId = await d.store.addRefund({ purchaseId: p.id, amountPaise: decision.amountPaise, reason: input.reason, note: input.note, requestedBy: actor.userId ?? "", at });
  try {
    // Goodwill keeps access: the webhook reads keep_access and leaves the paid time in place.
    const notes: Record<string, string> = { purchase: p.id, reason: input.reason, ...(input.reason === "goodwill" ? { keep_access: "1" } : {}) };
    const r = await d.gateway.refundPayment({ paymentId: p.paymentId, amountPaise: decision.amountPaise, notes });
    await d.store.finishRefund(refundId, { status: "processed", razorpayRefundId: r.id, error: null });
    await d.audit.record({
      actor,
      action: "refund.request",
      target: `order:${p.orderId}`,
      before: { status: p.status, refundedPaise: p.refundedPaise },
      after: { amountPaise: decision.amountPaise, reason: input.reason, refundRef: r.id },
    });
    return { refundId, status: "processed" as const, amountPaise: decision.amountPaise };
  } catch {
    await d.store.finishRefund(refundId, { status: "failed", razorpayRefundId: null, error: "gateway_error" });
    await d.audit.record({ actor, action: "refund.failed", target: `order:${p.orderId}`, after: { amountPaise: decision.amountPaise, reason: input.reason } });
    throw new DomainError("REFUND_FAILED");
  }
}
