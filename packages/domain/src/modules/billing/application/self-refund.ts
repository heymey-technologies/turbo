import { DomainError } from "../../../shared/errors.js";
import type { ProductKind } from "../domain/catalogue.js";
import { applyRefund, mySubscription, type BillingDeps, type PurchaseRow } from "./payments.js";
import { cancelAllFor } from "./subscriptions.js";

/**
 * Self-serve refunds (founder decision 2026-12-02). No staff step:
 * - The learner's FIRST Pro purchase (one-time Pro, Pro auto-renew or Exam Pass) is refunded in full from the app within
 *   `billing.refund_window_days` (7) of the payment, if fewer than `billing.refund_max_mocks` (3) full mock tests were started
 *   since. Pro ends at once and auto-renew stops.
 * - A Sparks pack is NOT refundable from the app (founder decision 2026-12-06): it is delivered at once and Sparks are
 *   cosmetic credit. A genuine failure (charged but not credited, double charge) is fixed by support or Desk Finance.
 * - Anything else (later Pro purchases, after the window, the add-on, institute seats) is not refundable from the app.
 *   Auto-renew can be stopped any time and the time paid for stays.
 */
export const DAY_MS = 24 * 60 * 60 * 1000;
const PRO_KINDS: readonly ProductKind[] = ["pro", "pro_sub", "exam_pass"];

export interface SelfRefundFacts {
  kind: ProductKind | null;
  status: string;
  paidAt: Date | null;
  hasPaymentId: boolean;
  amountPaise: number | null;
  now: Date;
  windowDays: number;
  /** Pro kinds: no earlier Pro purchase was paid or refunded. */
  isFirstPro: boolean;
  /** Pro kinds: a later Pro purchase is paid. Its time starts after this one, so refunding this one would leave a gap. */
  laterPro?: boolean;
  /** Pro kinds: full mock tests started since the payment; null when Exam Hall could not say. */
  mocksTaken: number | null;
  maxMocks: number;
  /** Sparks: any Sparks spent since the payment; null when the ledger could not say. */
  sparksSpent: boolean | null;
  alreadyRefundedPaise: number;
}

export type SelfRefundCheck = { eligible: true; until: Date } | { eligible: false; until: Date | null; reason: string };

/** The rule, as a pure function. Reasons are shown to the learner as they are. */
export function selfRefundCheck(f: SelfRefundFacts): SelfRefundCheck {
  const until = f.paidAt ? new Date(f.paidAt.getTime() + f.windowDays * DAY_MS) : null;
  const no = (reason: string): SelfRefundCheck => ({ eligible: false, until, reason });
  if (f.status !== "paid" || !f.paidAt || !until || !f.hasPaymentId || !f.amountPaise) return no("Only a completed payment can be refunded.");
  if (f.alreadyRefundedPaise > 0) return no("A refund for this payment has already started.");
  if (f.kind === "sparks") return no("Sparks packs are delivered at once, so they cannot be refunded. If you were charged and did not get your Sparks, write to support.");
  if (!f.kind || !PRO_KINDS.includes(f.kind)) return no("This purchase cannot be refunded from the app. Write to support if something went wrong.");
  if (f.now.getTime() >= until.getTime()) return no(`Refunds are open for ${f.windowDays} days after the payment, and that time has passed.`);
  if (!f.isFirstPro) return no("Only your first Pro purchase can be refunded from the app.");
  if (f.laterPro) return no("You bought Pro again after this purchase, so it cannot be refunded from the app. Write to support if you need help.");
  if (f.mocksTaken === null) return no("Refunds from the app are not available right now. Write to support.");
  if (f.mocksTaken >= f.maxMocks) return no(`You have started ${f.mocksTaken} full mock tests since buying Pro, so this purchase cannot be refunded.`);
  return { eligible: true, until };
}

async function kindOf(d: BillingDeps, productId: string): Promise<ProductKind | null> {
  return (await d.catalogue.all()).find((p) => p.id === productId)?.kind ?? null;
}

/** Gathers the facts for one of the user's purchases. `all` is the user's purchase list (newest first or any order). */
export async function checkPurchase(d: BillingDeps, row: PurchaseRow, all: PurchaseRow[]): Promise<SelfRefundCheck> {
  const now = d.clock.now();
  const [windowDays, maxMocks, kind, kinds] = await Promise.all([
    d.settings.int("billing.refund_window_days", 7),
    d.settings.int("billing.refund_max_mocks", 3),
    kindOf(d, row.productId),
    d.catalogue.all().then((ps) => new Map(ps.map((p) => [p.id, p.kind]))),
  ]);
  const base = { kind, status: row.status, paidAt: row.paidAt, hasPaymentId: !!row.paymentId, amountPaise: row.amountPaise, now, windowDays, maxMocks };
  // Cheap checks first, so a purchase outside the window costs no extra query.
  const pre = selfRefundCheck({ ...base, isFirstPro: true, mocksTaken: 0, sparksSpent: false, alreadyRefundedPaise: 0 });
  if (!pre.eligible) return pre;
  const isPro = kind !== "sparks";
  // Order by payment time; two payments in the same millisecond fall back to the row id (uuid v7, so creation order).
  const key = (p: PurchaseRow) => `${String((p.paidAt ?? p.createdAt).getTime()).padStart(15, "0")}|${p.id}`;
  const otherPro = all.filter((p) => p.id !== row.id && (p.status === "paid" || p.status === "refunded") && PRO_KINDS.includes(kinds.get(p.productId) as ProductKind));
  const isFirstPro = !isPro || !otherPro.some((p) => key(p) < key(row));
  const laterPro = isPro && otherPro.some((p) => p.status === "paid" && key(p) > key(row));
  const since = row.paidAt as Date;
  const [mocksTaken, sparksSpent, alreadyRefundedPaise] = await Promise.all([
    isPro && d.mocksSince ? d.mocksSince(row.userId, since) : Promise.resolve(isPro ? null : 0),
    !isPro && d.sparks.spentSince ? d.sparks.spentSince(row.userId, since) : Promise.resolve(isPro ? false : null),
    d.refundLog ? d.refundLog.refundedPaise(row.id) : Promise.resolve(0),
  ]);
  return selfRefundCheck({ ...base, isFirstPro, laterPro, mocksTaken, sparksSpent, alreadyRefundedPaise });
}

/** Self-serve refunds need the refund gateway and the refund table; without them nothing is offered. */
export const selfRefundsOn = (d: BillingDeps) => !!d.refunds?.configured && !!d.refundLog;

/** Refund state for every purchase on the receipts list: null when no self-serve refund applies. */
export async function refundStates(d: BillingDeps, rows: PurchaseRow[]): Promise<Map<string, { eligible: boolean; until: string | null; reason: string | null }>> {
  const out = new Map<string, { eligible: boolean; until: string | null; reason: string | null }>();
  if (!selfRefundsOn(d)) return out;
  const windowDays = await d.settings.int("billing.refund_window_days", 7);
  const now = d.clock.now().getTime();
  for (const r of rows) {
    // Only recent paid purchases are worth a line; older ones show nothing.
    if (r.status !== "paid" || !r.paidAt || now - r.paidAt.getTime() >= windowDays * DAY_MS) continue;
    const c = await checkPurchase(d, r, rows);
    out.set(r.id, { eligible: c.eligible, until: c.until ? c.until.toISOString() : null, reason: c.eligible ? null : c.reason });
  }
  return out;
}

/**
 * The learner's own refund, in full, through Razorpay, then applied at once: Pro ends (and auto-renew stops) or the
 * Sparks go back. The webhook that follows finds the purchase already refunded and does nothing more.
 */
export async function requestSelfRefund(d: BillingDeps, userId: string, purchaseId: string) {
  if (!selfRefundsOn(d) || !d.refunds || !d.refundLog) throw new DomainError("PAYMENTS_NOT_SET_UP");
  const all = await d.store.purchasesOf(userId, 100);
  const row = all.find((p) => p.id === purchaseId);
  // Not found and not yours look the same.
  if (!row) throw new DomainError("NOT_FOUND");
  const check = await checkPurchase(d, row, all);
  if (!check.eligible) throw new DomainError("REFUND_NOT_ALLOWED", { reason: check.reason });
  const amountPaise = row.amountPaise as number;
  const at = d.clock.now();
  const refundId = await d.refundLog.addRefund({ purchaseId: row.id, amountPaise, reason: "self_serve", note: "Requested by the learner in the app", requestedBy: userId, at });
  let refundRef: string;
  try {
    refundRef = (await d.refunds.refundPayment({ paymentId: row.paymentId as string, amountPaise, notes: { purchase: row.id, reason: "self_serve" } })).id;
  } catch {
    await d.refundLog.finishRefund(refundId, { status: "failed", razorpayRefundId: null, error: "gateway_error" });
    await d.audit.record({ actor: { userId, role: "USER" }, action: "refund.self_failed", target: `order:${row.orderId}` });
    throw new DomainError("REFUND_FAILED");
  }
  await d.refundLog.finishRefund(refundId, { status: "processed", razorpayRefundId: refundRef, error: null });
  await d.audit.record({ actor: { userId, role: "USER" }, action: "refund.self", target: `order:${row.orderId}`, after: { amountPaise, refundRef } });
  await applyRefund(d, row, { keepAccess: false });
  if ((await kindOf(d, row.productId)) === "pro_sub") await cancelAllFor(d, userId);
  return { status: "refunded" as const, amountPaise, subscription: await mySubscription(d, userId) };
}
