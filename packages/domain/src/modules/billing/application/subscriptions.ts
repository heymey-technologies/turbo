import { logGatewayFailure } from "./gateway-log.js";
import { DomainError } from "../../../shared/errors.js";
import { effectivePricePaise, isRecurring, planPeriodOf, type ProductDef } from "../domain/catalogue.js";
import {
  ENDED,
  LIVE,
  SUB_SOURCE,
  SUB_STATUSES,
  isUnknownId,
  type GatewaySubscription,
  type SubscriptionGateway,
  type SubscriptionRow,
  type SubscriptionStore,
  type SubPatch,
  type SubStatus,
} from "./subscription-model.js";
import { entitlementOf, grant, isLiveKey, mySubscription, type BillingDeps, type PurchaseRow } from "./payments.js";

/**
 * Pro (and the track add-on) by UPI Autopay or card mandate: Razorpay Subscriptions (plan v2 §7). The webhook is the
 * source of truth. Every successful charge becomes a Purchase keyed `sub:<paymentId>` and goes through the same `grant`
 * as a one-time order, so a charge is granted, invoiced and refunded exactly once, however often Razorpay repeats it.
 * A charge adds the product's days of access on top of any paid time, like a prepaid purchase.
 */

export * from "./subscription-model.js";

/** Five years of charges at most; the mandate ends there and the user subscribes again. */
const MAX_MONTHS = 60;
const SUB_RECONCILE_AFTER_MS = 6 * 3_600_000;
/** A checkout never finished is asked about for a week; after that nobody comes back to approve it. */
const CREATED_CHECK_MS = 7 * 86_400_000;

const statusOf = (s: string | undefined): SubStatus | null => (SUB_STATUSES.includes(s as SubStatus) ? (s as SubStatus) : null);
const fromUnix = (n: unknown): Date | null => (typeof n === "number" && n > 0 ? new Date(n * 1000) : null);

function need(d: BillingDeps): { subs: SubscriptionStore; gw: SubscriptionGateway } {
  if (!d.subs || !d.subGateway || !d.gateway.configured) {
    console.error("razorpay subscriptions not configured: set RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET in the API environment");
    throw new DomainError("PAYMENTS_NOT_SET_UP");
  }
  return { subs: d.subs, gw: d.subGateway };
}

const SYSTEM = { userId: null, role: "SYSTEM" } as const;

/**
 * The Razorpay plan for a product at one amount. A plan's amount can never change, so a promo price gets its own plan
 * (created on first use) and the normal price keeps its plan. Plans are stored per `<mode>:<amountPaise>`, so a
 * test-mode plan is never reused after the switch to live keys. RAZORPAY_PLAN_IDS pins one plan per product and is used
 * only while the product has no list price set and Razorpay confirms its amount and period; a pinned plan at another price
 * would charge money that `charge` then refuses to grant, so it is audited and skipped. The old single plan column still
 * serves the stored price. Two racing first calls may make two plans; either one works.
 */
async function planIdOf(d: BillingDeps, p: ProductDef, amountPaise: number): Promise<string> {
  const pinned = d.planIds?.[p.id];
  if (pinned && p.listPricePaise == null && (await pinnedPlanFits(d, p, amountPaise, pinned))) return pinned;
  const mode = isLiveKey(d.gateway.keyId) ? "live" : "test";
  const key = `${mode}:${amountPaise}`;
  const known = p.razorpayPlans?.[key];
  if (known) return known;
  const stored = p.razorpayPlanId;
  if (stored && amountPaise === p.pricePaise) {
    const [m, id] = stored.includes(":") ? stored.split(":", 2) : ["test", stored];
    if (m === mode && id) return id;
  }
  const { subs, gw } = need(d);
  const period = planPeriodOf(p.days);
  if (!period) throw new DomainError("VALIDATION_FAILED", { field: "productId", reason: "unsupported period" });
  let plan: { id: string };
  try {
    plan = await gw.createPlan({ ...period, amountPaise, name: p.title, description: p.description.slice(0, 200) });
  } catch (e) {
    logGatewayFailure("createPlan", e);
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  await subs.setPlanFor(p.id, key, plan.id);
  d.catalogue.invalidate();
  await d.audit.record({ actor: SYSTEM, action: "billing.plan_created", target: `product:${p.id}`, after: { razorpayPlanId: plan.id, mode, pricePaise: amountPaise } });
  return plan.id;
}

async function pinnedPlanFits(d: BillingDeps, p: ProductDef, amountPaise: number, planId: string): Promise<boolean> {
  const { gw } = need(d);
  const want = planPeriodOf(p.days);
  let plan: Awaited<ReturnType<SubscriptionGateway["fetchPlan"]>> | null = null;
  try {
    plan = await gw.fetchPlan(planId);
  } catch (e) {
    logGatewayFailure("fetchPlan", e);
    if (!isUnknownId(e)) throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  if (plan && plan.amountPaise === amountPaise && plan.currency === "INR" && plan.period === want?.period && plan.interval === want.interval) return true;
  await d.audit.record({ actor: SYSTEM, action: "billing.pinned_plan_mismatch", target: `product:${p.id}`, after: { planId, wantPaise: amountPaise, plan } });
  return false;
}

/** POST /v1/billing/subscriptions: a Razorpay subscription for a recurring product. Checkout then sets up the mandate. */
export async function createSubscription(d: BillingDeps, user: { userId: string; email: string | null; isGuest: boolean }, productId: string) {
  const { subs, gw } = need(d);
  if (!d.live && isLiveKey(d.gateway.keyId)) throw new DomainError("PAYMENTS_NOT_SET_UP");
  if ((await d.settings.int("billing.autopay_enabled", 1)) !== 1) throw new DomainError("PAYMENTS_NOT_SET_UP", { reason: "autopay_off" });
  if (user.isGuest || !user.email) throw new DomainError("GUEST_CANNOT_PAY");
  const product = (await d.catalogue.all()).find((p) => p.id === productId);
  if (!product?.active || !isRecurring(product.kind)) throw new DomainError("VALIDATION_FAILED", { field: "productId" });
  // The price is read once, here, and fixed on the subscription row and its plan: later changes never touch this checkout,
  // and the mandate renews at this amount.
  const price = effectivePricePaise(product, d.clock.now());
  const period = planPeriodOf(product.days);
  if (!period) throw new DomainError("VALIDATION_FAILED", { field: "productId", reason: "unsupported period" });
  const all = await d.catalogue.all();
  const kindOf = (id: string) => all.find((p) => p.id === id)?.kind;
  // A "created" row is a checkout that was closed before the mandate was set up. The same plan reuses it (so tapping
  // again after "Not now" works); another plan cancels it now. Stale ones (over an hour) are ignored. Anything that can
  // still charge blocks.
  const now = d.clock.now();
  const mine = (await subs.subscriptionsOf(user.userId)).filter((s) => LIVE.includes(s.status) && kindOf(s.productId) === product.kind);
  if (mine.some((s) => s.status !== "created")) throw new DomainError("SUBSCRIPTION_EXISTS");
  const unpaid = mine.filter((s) => now.getTime() - s.createdAt.getTime() <= 3_600_000);
  const reuse = unpaid.find((s) => s.productId === product.id && s.amountPaise === price);
  if (reuse) return checkoutView(d, reuse, product, user.email, price);
  for (const s of unpaid) {
    try {
      await gw.cancelSubscription(s.razorpaySubscriptionId, false);
    } catch {
      throw new DomainError("PAYMENT_GATEWAY_ERROR");
    }
    await subs.updateSubscription(s.id, { status: "cancelled", nextChargeAt: null }, now);
  }
  // The add-on extends Pro to more tracks; without Pro it would unlock nothing.
  if (product.kind === "track_addon" && (await entitlementOf(d, user.userId)) !== "pro") throw new DomainError("PRO_REQUIRED", { feature: "track_addon" });
  const planId = await planIdOf(d, product, price);
  let sub: { id: string };
  try {
    sub = await gw.createSubscription({
      planId,
      totalCount: Math.floor(MAX_MONTHS / period.months),
      notes: { userId: user.userId, productId: product.id },
      notifyEmail: user.email,
    });
  } catch (e) {
    logGatewayFailure("createSubscription", e);
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  const row = await subs.createSubscription({
    userId: user.userId,
    productId: product.id,
    razorpaySubscriptionId: sub.id,
    status: "created",
    amountPaise: price,
    currentPeriodEnd: null,
    nextChargeAt: null,
    cancelAtCycleEnd: false,
    createdAt: now,
  });
  await d.audit.record({ actor: { userId: user.userId, role: "USER" }, action: "billing.subscription_created", target: `subscription:${row.id}`, after: { productId: product.id, amountPaise: price } });
  return checkoutView(d, row, product, user.email, price);
}

function checkoutView(d: BillingDeps, row: SubscriptionRow, product: ProductDef, email: string, price: number) {
  return {
    id: row.id,
    subscriptionId: row.razorpaySubscriptionId,
    productId: product.id,
    amountPaise: price,
    currency: "INR" as const,
    keyId: d.gateway.keyId,
    name: "HeyMey",
    description: product.title,
    prefillEmail: email,
    mandateTerms: mandateTerms({ pricePaise: price, days: product.days }),
  };
}

/** The e-mandate terms shown before checkout (RBI e-mandate rules: amount, frequency, how to stop, pre-debit notice). */
export function mandateTerms(p: Pick<ProductDef, "pricePaise" | "days">): string {
  const rupees = (p.pricePaise / 100).toFixed(2).replace(/\.00$/, "");
  const every = p.days === 365 ? "every year" : p.days === 90 ? "every 3 months" : "every month";
  return (
    `You authorise HeyMey Technologies to charge Rs ${rupees} ${every} through UPI Autopay or your card until you stop it, ` +
    `for at most ${MAX_MONTHS / 12} years. Your bank or UPI app sends a pre-debit notice at least 24 hours before each charge. ` +
    `The amount stays Rs ${rupees} for as long as this subscription runs, even if our prices change later. ` +
    `Stop auto-renew any time in Subscription; the time you have paid for stays.`
  );
}

/** Records a checkout result. The signature proves the payment belongs to this subscription; granting needs it captured. */
export async function verifySubscription(d: BillingDeps, userId: string, id: string, paymentId: string, signature: string) {
  const { subs, gw } = need(d);
  const sub = await subs.subscription(id);
  if (!sub || sub.userId !== userId) throw new DomainError("NOT_FOUND");
  if (!gw.verifySubscriptionPayment(sub.razorpaySubscriptionId, paymentId, signature)) throw new DomainError("PAYMENT_SIGNATURE_INVALID");
  let granted = false;
  // The signature proves this payment belongs to this subscription and was made at checkout, so access is granted now
  // instead of waiting for the webhook (which stays the source of truth: the charge row is keyed by the payment, so
  // whichever of the two arrives second finds the row paid and changes nothing). A failed or refunded payment is the
  // only thing that holds access back. If Razorpay cannot be reached, the subscription's own price is what was charged.
  let payment: { status: string; amountPaise: number; currency: string } | null;
  try {
    payment = await gw.fetchPayment(paymentId);
  } catch {
    payment = null;
  }
  let cycleEnd: Date | null = null;
  try {
    const remote = await gw.fetchSubscription(sub.razorpaySubscriptionId);
    cycleEnd = remote.currentEnd;
    await sync(d, sub, remote);
  } catch {
    // The webhook and the reconcile job settle the status.
  }
  // Only a captured payment is money in hand. An authorized one, or one that cannot be read back, is recorded as pending
  // and the webhook or the reconcile job grants it when Razorpay reports it captured.
  if (!payment || payment.status === "captured" || payment.status === "authorized") {
    await charge(d, sub, paymentId, payment?.amountPaise ?? sub.amountPaise, payment?.currency ?? "INR", { via: "checkout", paymentId }, { grantNow: payment?.status === "captured", cycleEnd });
  }
  // Paid once the charge row is paid, whether this call or an earlier webhook granted it.
  if ((await d.store.byOrderId(`${SUB_SOURCE}${paymentId}`))?.status === "paid") granted = true;
  return { status: granted ? ("paid" as const) : ("processing" as const), subscription: await mySubscription(d, userId) };
}

/** One tap: no further charges. Paid time stays. Razorpay cancels at the end of the current cycle. */
export async function cancelSubscription(d: BillingDeps, userId: string, id: string) {
  const { subs, gw } = need(d);
  const sub = await subs.subscription(id);
  if (!sub || sub.userId !== userId) throw new DomainError("NOT_FOUND");
  if (!ENDED.includes(sub.status) && !sub.cancelAtCycleEnd) {
    // A mandate that never charged has no cycle to wait for, so it ends now.
    const atCycleEnd = sub.status === "active" || sub.status === "pending" || sub.status === "halted";
    let remote: GatewaySubscription;
    try {
      remote = await gw.cancelSubscription(sub.razorpaySubscriptionId, atCycleEnd);
    } catch {
      throw new DomainError("PAYMENT_GATEWAY_ERROR");
    }
    const status = statusOf(remote.status);
    await subs.updateSubscription(sub.id, { cancelAtCycleEnd: true, nextChargeAt: null, ...(status ? { status } : {}) }, d.clock.now());
    await d.audit.record({ actor: { userId, role: "USER" }, action: "billing.subscription_cancelled", target: `subscription:${sub.id}`, after: { atCycleEnd } });
  }
  return mySubscription(d, userId);
}

/**
 * Stops every mandate of a user now. `failed` counts those that may still charge; each is audited. Safe to repeat.
 */
export async function cancelAllFor(d: BillingDeps, userId: string): Promise<{ cancelled: number; failed: number }> {
  const out = { cancelled: 0, failed: 0 };
  if (!d.subs) return out;
  for (const s of await d.subs.subscriptionsOf(userId)) {
    if (ENDED.includes(s.status)) continue;
    if (!d.subGateway || !d.gateway.configured) {
      // Nobody to ask. A checkout never finished cannot charge; anything else may.
      if (s.status === "created") continue;
    } else {
      try {
        await d.subGateway.cancelSubscription(s.razorpaySubscriptionId, false);
        await d.subs.updateSubscription(s.id, { status: "cancelled", cancelAtCycleEnd: true, nextChargeAt: null }, d.clock.now());
        out.cancelled++;
        continue;
      } catch (e) {
        logGatewayFailure("cancelSubscription", e);
        if (await alreadyEnded(d, s)) continue;
      }
    }
    out.failed++;
    await d.audit.record({ actor: SYSTEM, action: "billing.subscription_cancel_failed", target: `subscription:${s.id}` });
  }
  return out;
}

/** After a refused cancel: true when Razorpay shows the mandate over, or (live keys only) has never heard of it. */
async function alreadyEnded(d: BillingDeps, s: SubscriptionRow): Promise<boolean> {
  if (!d.subs || !d.subGateway) return false;
  try {
    const remote = await d.subGateway.fetchSubscription(s.razorpaySubscriptionId);
    if (!ENDED.includes(remote.status as SubStatus)) return false;
    await sync(d, s, remote);
    return true;
  } catch (e) {
    // A subscription left over from test mode does not exist in the live account. With test keys the same answer could
    // hide a live mandate, so there it still counts as failed.
    if (!isUnknownId(e) || !isLiveKey(d.gateway.keyId)) return false;
    await d.subs.updateSubscription(s.id, { status: "cancelled", nextChargeAt: null }, d.clock.now());
    await d.audit.record({ actor: SYSTEM, action: "billing.subscription_not_found", target: `subscription:${s.id}` });
    return true;
  }
}

/** Account deletion: throws while any mandate may still charge, so the account stays due and the next run tries again. */
export async function cancelAllForDeletion(d: BillingDeps, userId: string): Promise<number> {
  const r = await cancelAllFor(d, userId);
  if (r.failed > 0) throw new DomainError("PAYMENT_GATEWAY_ERROR", { reason: "mandate not cancelled" });
  return r.cancelled;
}

async function sync(d: BillingDeps, sub: SubscriptionRow, remote: GatewaySubscription): Promise<void> {
  if (!d.subs) return;
  const status = statusOf(remote.status);
  const patch: SubPatch = {};
  if (status && status !== sub.status) patch.status = status;
  if (remote.currentEnd) patch.currentPeriodEnd = remote.currentEnd;
  patch.nextChargeAt = status && ENDED.includes(status) ? null : sub.cancelAtCycleEnd ? null : remote.chargeAt;
  await d.subs.updateSubscription(sub.id, patch, d.clock.now());
}

/**
 * One charge of a subscription. Only the subscription's own amount in INR is granted; anything else is audited and left
 * for staff. The Purchase row is keyed by the payment, so a replay finds the same row and `grant` does nothing twice.
 */
async function charge(d: BillingDeps, sub: SubscriptionRow, paymentId: string, amount: number | undefined, currency: string | undefined, raw: unknown, o: { grantNow?: boolean; cycleEnd?: Date | null } = {}): Promise<boolean> {
  if (amount !== sub.amountPaise || currency !== "INR") {
    await d.audit.record({ actor: SYSTEM, action: "billing.amount_mismatch", target: `subscription:${sub.id}`, after: { paymentId, amount: amount ?? null, currency: currency ?? null } });
    return false;
  }
  const key = `${SUB_SOURCE}${paymentId}`;
  let row: PurchaseRow | null = await d.store.byOrderId(key);
  if (!row) {
    try {
      row = await d.store.createPending({ userId: sub.userId, productId: sub.productId, orderId: key, amountPaise: sub.amountPaise, at: d.clock.now() });
    } catch {
      row = await d.store.byOrderId(key); // a concurrent delivery made it first
    }
  }
  if (!row || o.grantNow === false) return false;
  return grant(d, row, paymentId, raw, null, o.cycleEnd);
}

interface SubEvent {
  event?: string;
  payload?: {
    subscription?: { entity?: { id?: string; status?: string; current_end?: number; charge_at?: number } };
    payment?: { entity?: { id?: string; amount?: number; currency?: string; status?: string } };
  };
}

/** subscription.* webhooks. Unknown subscriptions are acknowledged and ignored. */
export async function handleSubscriptionEvent(d: BillingDeps, e: SubEvent): Promise<void> {
  const entity = e.payload?.subscription?.entity;
  if (!d.subs || !entity?.id) return;
  const sub = await d.subs.byRazorpayId(entity.id);
  if (!sub) return;
  await sync(d, sub, { status: entity.status ?? sub.status, currentEnd: fromUnix(entity.current_end), chargeAt: fromUnix(entity.charge_at) });
  const payment = e.payload?.payment?.entity;
  if (e.event === "subscription.charged" && payment?.id) {
    await charge(d, sub, payment.id, payment.amount, payment.currency, { via: "webhook", event: e.event, paymentId: payment.id }, { cycleEnd: fromUnix(entity.current_end) });
  }
}

/**
 * payment.captured for a subscription payment (it has no order of ours). Granted only when the subscription is ours;
 * subscription.charged for the same payment then finds the same row.
 */
export async function handleSubscriptionPayment(d: BillingDeps, p: { id: string; subscription_id?: string; amount?: number; currency?: string }): Promise<void> {
  if (!d.subs || !p.subscription_id) return;
  const sub = await d.subs.byRazorpayId(p.subscription_id);
  if (sub) await charge(d, sub, p.id, p.amount, p.currency, { via: "webhook", event: "payment.captured", paymentId: p.id });
}

/**
 * A refund of a subscription charge whose own event has not arrived: finds the subscription through Razorpay's invoice and
 * records the charge ungranted, so the refund sticks and the late charge event grants nothing.
 */
export async function recordRefundedCharge(
  d: BillingDeps,
  p: { id: string; subscription_id?: string; invoice_id?: string | null; amount?: number; currency?: string },
): Promise<PurchaseRow | null> {
  if (!d.subs || !d.subGateway) return null;
  const id = p.subscription_id ?? (p.invoice_id ? await d.subGateway.subscriptionOfInvoice(p.invoice_id) : null);
  const sub = id ? await d.subs.byRazorpayId(id) : null;
  if (!sub) return null;
  await charge(d, sub, p.id, p.amount, p.currency, null, { grantNow: false });
  return d.store.byOrderId(`${SUB_SOURCE}${p.id}`);
}

/**
 * Charges Razorpay shows as paid that we never granted (their webhook was lost) go through the same `charge` as the
 * webhook, so each is granted once. The newest one is passed again even when granted: that adds a cycle end or a receipt it
 * is missing. False when the time ran out.
 */
async function settleCharges(d: BillingDeps, gw: SubscriptionGateway, s: SubscriptionRow, out: { paid: number }, deadline: () => boolean): Promise<boolean> {
  const invoices = await gw.paidInvoices(s.razorpaySubscriptionId);
  for (const [i, inv] of invoices.entries()) {
    if (deadline()) return false;
    const row = await d.store.byOrderId(`${SUB_SOURCE}${inv.paymentId}`);
    const raw = { via: "reconcile", paymentId: inv.paymentId };
    if (row?.status === "refunded") continue;
    if (row?.status === "paid") {
      if (i === invoices.length - 1) await grant(d, row, inv.paymentId, raw, null, inv.cycleEnd);
      continue;
    }
    // The invoice stays "paid" after a refund, so the payment itself is asked.
    const p = await gw.fetchPayment(inv.paymentId);
    if (p.status === "captured" && (await charge(d, s, inv.paymentId, p.amountPaise, p.currency, raw, { cycleEnd: inv.cycleEnd }))) out.paid++;
  }
  return true;
}

/** Reconcile job: subscriptions with no news for 6 hours are read back from Razorpay, with the charges we missed. */
export async function reconcileSubscriptions(
  d: BillingDeps,
  opts: { limit: number; deadline: () => boolean },
): Promise<{ synced: number; paid: number; errors: number; done: boolean }> {
  const out = { synced: 0, paid: 0, errors: 0, done: true };
  if (!d.subs || !d.subGateway || !d.gateway.configured) return out;
  const now = d.clock.now().getTime();
  const rows = await d.subs.stale(new Date(now - SUB_RECONCILE_AFTER_MS), opts.limit, new Date(now - CREATED_CHECK_MS));
  for (const s of rows) {
    if (opts.deadline()) return { ...out, done: false };
    try {
      const remote = await d.subGateway.fetchSubscription(s.razorpaySubscriptionId);
      // Charges first: once the status is stored as ended, the subscription is not read again.
      if (remote.status !== "created" && !(await settleCharges(d, d.subGateway, s, out, opts.deadline))) return { ...out, done: false };
      await sync(d, s, remote);
      out.synced++;
    } catch (e) {
      logGatewayFailure("reconcile subscription", e);
      out.errors++;
      // To the back of the queue, so one that always fails (left over from test mode) never holds up the others.
      await d.subs.updateSubscription(s.id, {}, d.clock.now()).catch(() => undefined);
    }
  }
  return out;
}
