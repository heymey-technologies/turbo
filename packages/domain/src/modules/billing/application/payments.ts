import { logGatewayFailure } from "./gateway-log.js";
import { DomainError } from "../../../shared/errors.js";
import type { Actor, Clock, SettingsPort } from "../../../shared/index.js";
import { issueCreditNote, issueInvoice, type InvoiceDeps } from "./invoices.js";
import { DEFAULT_PRO_FEATURES, PRICE_NOTE, PROMO_LABEL_MAX, effectivePricePaise, percentOffOf, perMonthPaise, promoOf, type PromoInput, PRICE_MAX_PAISE, PRO_FEATURES_MAX, PRICE_MIN_PAISE, SEAT_PLAN_PRODUCT, isRecurring, type ProductDef, type ProductPatch } from "../domain/catalogue.js";
import { SUB_SOURCE, subscriptionView, type SubscriptionGateway, type SubscriptionStore } from "./subscription-model.js";
import type { RefundGateway, RefundReason } from "./finance-desk.js";

export type EntitlementKind = "pro" | "exam_pass" | "track_addon";

/** Institutions answer for seat-plan orders (billing never reads their tables). Registered by the composition root. */
export interface SeatPlanHooks {
  /** The order was paid: activate the plan. Idempotent. Null when no plan has this order. */
  paid(orderId: string): Promise<{ title: string; buyerName: string } | null>;
  /** The payment was refunded: cancel the plan and end its seats. Idempotent. */
  refunded(orderId: string): Promise<void>;
}

const DAY_MS = 24 * 60 * 60 * 1000;

/** Access kept after a subscription cycle ends, while the next charge clears. AWAITING THE FOUNDER'S DECISION: 2 days is the proposal. */
export const RENEWAL_GRACE_MS = 2 * DAY_MS;
/** A calendar month, quarter or year is at most this much longer than the product's days (31 vs 30, 92 vs 90, 366 vs 365). */
const CYCLE_SLACK_MS = 3 * DAY_MS;

export type PurchaseStatus = "pending" | "paid" | "refunded" | "failed";

export interface PurchaseRow {
  id: string;
  userId: string;
  productId: string;
  orderId: string;
  paymentId: string | null;
  amountPaise: number | null;
  status: PurchaseStatus;
  createdAt: Date;
  paidAt: Date | null;
}

export interface EntitlementRow {
  kind: EntitlementKind;
  startsAt: Date;
  endsAt: Date | null;
  revokedAt: Date | null;
  source: string;
}

export interface BillingStore {
  /** Every product, switched off ones included (old orders still need their product). */
  products(): Promise<ProductDef[]>;
  updateProduct(id: string, patch: Omit<ProductPatch, "confirm">, by: string, at: Date): Promise<void>;
  createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }): Promise<PurchaseRow>;
  byOrderId(orderId: string): Promise<PurchaseRow | null>;
  /** pending|failed -> paid. Returns false when it was already paid (a repeat), so grants happen once. */
  markPaid(orderId: string, paymentId: string, at: Date, raw: unknown): Promise<boolean>;
  markFailed(orderId: string, raw: unknown): Promise<void>;
  /** Reconcile job: pending purchases created before `cutoff`, oldest first, keyset by row id. */
  pendingBefore(cutoff: Date, afterId: string | null, limit: number): Promise<PurchaseRow[]>;
  /** paid -> refunded. False if not paid or already refunded. */
  markRefunded(orderId: string, at: Date, raw: unknown): Promise<boolean>;
  /** pending|failed -> refunded: the money went back before it was ever granted. `paidAt` stays null. */
  markRefundedUnpaid(orderId: string, paymentId: string | null, raw: unknown): Promise<boolean>;
  purchasesOf(userId: string, limit: number): Promise<PurchaseRow[]>;
  entitlementsOf(userId: string): Promise<EntitlementRow[]>;
  /** Moves the end of a live entitlement later, never earlier. */
  extendEntitlement(source: string, endsAt: Date): Promise<void>;
  addEntitlement(e: { userId: string; kind: EntitlementKind; startsAt: Date; endsAt: Date; source: string }): Promise<void>;
  revokeBySource(source: string, at: Date): Promise<void>;
  recent(f: { status: PurchaseStatus | null; limit: number }): Promise<(PurchaseRow & { email: string | null })[]>;
  totals(since: Date): Promise<{ paidPaise: number; paidCount: number; todayPaise: number; todayCount: number }>;
}

/** Razorpay, behind a port so tests never call the network. */
export interface PaymentGateway {
  readonly configured: boolean;
  readonly keyId: string;
  createOrder(a: { amountPaise: number; receipt: string; notes: Record<string, string> }): Promise<{ id: string }>;
  /** The gateway's own view of an order, for reconciliation. `paymentId` is the captured payment, when there is one. */
  fetchOrder(orderId: string): Promise<{ status: "created" | "attempted" | "paid"; paymentId: string | null; amountPaise: number; currency: string }>;
  /** HMAC-SHA256(orderId + "|" + paymentId, key secret) === signature, compared in constant time. */
  verifyPayment(orderId: string, paymentId: string, signature: string): boolean;
  /** HMAC-SHA256(raw body, webhook secret) === signature. */
  verifyWebhook(rawBody: string, signature: string): boolean;
}

export interface RefundState {
  eligible: boolean;
  until: string | null;
  reason: string | null;
}

export interface RefundLog {
  addRefund(r: { purchaseId: string; amountPaise: number; reason: RefundReason; note: string; requestedBy: string; at: Date }): Promise<string>;
  finishRefund(id: string, r: { status: "processed" | "failed"; razorpayRefundId: string | null; error: string | null }): Promise<void>;
  /** Sum of refunds that did not fail, in paise. */
  refundedPaise(purchaseId: string): Promise<number>;
}

export interface BillingDeps {
  store: BillingStore;
  gateway: PaymentGateway;
  sparks: {
    creditPurchase(userId: string, amount: number, ref: string): Promise<boolean>;
    reversePurchase(userId: string, amount: number, ref: string): Promise<boolean>;
    balance(userId: string): Promise<number>;
    /** True when the user spent any Sparks at or after `since`. Absent: Sparks self-serve refunds are off. */
    spentSince?(userId: string, since: Date): Promise<boolean>;
  };
  /** The user's nearest exam date, for the Exam Pass. Null when none is set. */
  examDateOf(userId: string): Promise<Date | null>;
  audit: { record(e: { actor: { userId: string | null; role: string }; action: string; target: string; before?: unknown; after?: unknown }): Promise<void> };
  clock: Clock;
  live: boolean;
  /** The product table, cached briefly by the composition root; `invalidate` drops the cache after a Desk edit. */
  catalogue: { all(): Promise<ProductDef[]>; invalidate(): void };
  settings: SettingsPort;
  /** Payment receipts. Absent in tests that do not care about them. */
  invoicing?: InvoiceDeps;
  /** Razorpay refunds (self-serve refunds, duplicate payments). Absent: nothing is refunded automatically. */
  refunds?: RefundGateway;
  /** The Refund table, shared with Desk Finance. Absent: self-serve refunds are off. */
  refundLog?: RefundLog;
  /** Full mock tests the learner started since a moment (Exam Hall answers it). Absent: Pro self-serve refunds are off. */
  mocksSince?: (userId: string, since: Date) => Promise<number>;
  /** Self-serve refund state per purchase (self-refund.ts, set by the composition root to avoid an import cycle). */
  refundStatesOf?: (rows: PurchaseRow[]) => Promise<Map<string, RefundState>>;
  /** Razorpay subscriptions (UPI Autopay). Absent: subscription routes answer PAYMENTS_NOT_SET_UP. */
  subs?: SubscriptionStore;
  subGateway?: SubscriptionGateway;
  /** productId -> Razorpay plan id for this environment (RAZORPAY_PLAN_IDS). Wins over the stored plan. */
  planIds?: Record<string, string>;
  /** Seat-plan orders (institutions). Absent: such an order is never granted. */
  seatPlans?: SeatPlanHooks;
}

/** Razorpay live keys start with rzp_live_; test keys with rzp_test_. */
export const isLiveKey = (keyId: string) => keyId.startsWith("rzp_live_");

const publicProduct = (p: ProductDef, now: Date) => {
  const promo = promoOf(p, now);
  const price = effectivePricePaise(p, now);
  return {
    id: p.id,
    kind: p.kind,
    title: p.title,
    description: p.description,
    /** The price charged now. */
    pricePaise: price,
    days: p.days,
    sparks: p.sparks,
    badge: p.badge,
    recurring: isRecurring(p.kind),
    perMonthPaise: perMonthPaise(price, p.days),
    /** Set only while a real promo runs; every figure is derived from the two stored prices. */
    promo: promo
      ? { listPricePaise: promo.listPricePaise, percentOff: promo.percentOff, label: promo.label, endsAt: promo.endsAt ? promo.endsAt.toISOString() : null, listPerMonthPaise: perMonthPaise(promo.listPricePaise, p.days) }
      : null,
  };
};

const sorted = (rows: ProductDef[]) => [...rows].sort((a, b) => a.sortOrder - b.sortOrder || a.id.localeCompare(b.id));

async function productOf(d: BillingDeps, id: string): Promise<ProductDef | undefined> {
  return (await d.catalogue.all()).find((p) => p.id === id);
}

export async function listProducts(d: BillingDeps) {
  const [rows, priceNote, features] = await Promise.all([
    d.catalogue.all(),
    d.settings.text("billing.price_note", PRICE_NOTE),
    d.settings.text("billing.pro_features", DEFAULT_PRO_FEATURES.join("\n")),
  ]);
  return {
    items: sorted(rows.filter((p) => p.active)).map((p) => publicProduct(p, d.clock.now())),
    /** Server time, so the client counts down against the real clock and not a device clock. */
    serverNow: d.clock.now().toISOString(),
    currency: "INR" as const,
    priceNote,
    /** What Pro gives, from the `billing.pro_features` setting (one per line), so Desk can edit it without a release. */
    proFeatures: features.split("\n").map((l) => l.trim()).filter(Boolean).slice(0, PRO_FEATURES_MAX),
    live: d.live,
  };
}

/** Desk Finance: every product with its state. */
export async function deskProducts(d: BillingDeps) {
  const [rows, priceNote] = await Promise.all([d.store.products(), d.settings.text("billing.price_note", PRICE_NOTE)]);
  return {
    items: sorted(rows).map((p) => ({
      ...publicProduct(p, d.clock.now()),
      /** Desk shows the stored current price; `effectivePricePaise` is what is charged now. */
      pricePaise: p.pricePaise,
      effectivePricePaise: effectivePricePaise(p, d.clock.now()),
      listPricePaise: p.listPricePaise ?? null,
      promoLabel: p.promoLabel ?? null,
      promoEndsAt: p.promoEndsAt ?? null,
      promoActive: promoOf(p, d.clock.now()) !== null,
      active: p.active,
      sortOrder: p.sortOrder,
      updatedBy: p.updatedBy,
      updatedAt: p.updatedAt,
      razorpayPlanId: p.razorpayPlanId ?? null,
    })),
    priceNote,
  };
}

/** ADMIN edits a product. A price change needs the product id typed back. Audited with before and after. */
export async function updateProduct(d: BillingDeps, actor: Actor, id: string, patch: ProductPatch) {
  if (actor.role !== "ADMIN" || !actor.userId) throw new DomainError("FORBIDDEN");
  const current = (await d.store.products()).find((p) => p.id === id);
  if (!current) throw new DomainError("NOT_FOUND");
  const { confirm, ...change } = patch;
  if (change.title !== undefined && !change.title.trim()) throw new DomainError("VALIDATION_FAILED", { field: "title" });
  if (change.description !== undefined && !change.description.trim()) throw new DomainError("VALIDATION_FAILED", { field: "description" });
  if (change.pricePaise !== undefined && change.pricePaise !== current.pricePaise) {
    const p = change.pricePaise;
    if (!Number.isInteger(p) || p < PRICE_MIN_PAISE || p > PRICE_MAX_PAISE) throw new DomainError("VALIDATION_FAILED", { field: "pricePaise" });
    if (confirm !== id) throw new DomainError("PRICE_CONFIRMATION_REQUIRED");
    // With a promo set, the current price is part of it: change it in the promo editor or end the promo first.
    if (current.listPricePaise != null) throw new DomainError("VALIDATION_FAILED", { field: "pricePaise", reason: "end the promo first" });
  }
  const clean: Omit<ProductPatch, "confirm"> = {
    ...(change.title !== undefined ? { title: change.title.trim() } : {}),
    ...(change.description !== undefined ? { description: change.description.trim() } : {}),
    ...(change.pricePaise !== undefined ? { pricePaise: change.pricePaise } : {}),
    ...(change.badge !== undefined ? { badge: change.badge?.trim() || null } : {}),
    ...(change.active !== undefined ? { active: change.active } : {}),
  };
  const keys = Object.keys(clean) as (keyof typeof clean)[];
  if (keys.length === 0) throw new DomainError("VALIDATION_FAILED", { field: "patch" });
  await d.store.updateProduct(id, clean, actor.userId, d.clock.now());
  // A Razorpay plan's amount is fixed: a new price needs a new plan. Running subscriptions keep their own amount.
  if (clean.pricePaise !== undefined && clean.pricePaise !== current.pricePaise && current.razorpayPlanId) await d.subs?.setPlanId(id, null);
  d.catalogue.invalidate();
  await d.audit.record({
    actor,
    action: "billing.product_updated",
    target: `product:${id}`,
    before: Object.fromEntries(keys.map((k) => [k, current[k]])),
    after: clean,
  });
  const updated = (await deskProducts(d)).items.find((p) => p.id === id);
  if (!updated) throw new DomainError("NOT_FOUND");
  return updated;
}

const promoFields = ["pricePaise", "listPricePaise", "promoLabel", "promoEndsAt"] as const;

async function writePromo(d: BillingDeps, actor: Actor & { userId: string }, current: ProductDef, change: Pick<ProductPatch, "pricePaise" | "listPricePaise" | "promoLabel" | "promoEndsAt">, action: string) {
  await d.store.updateProduct(current.id, change, actor.userId, d.clock.now());
  d.catalogue.invalidate();
  await d.audit.record({
    actor,
    action,
    target: `product:${current.id}`,
    before: Object.fromEntries(promoFields.map((k) => [k, current[k] ?? null])),
    after: change,
  });
  const updated = (await deskProducts(d)).items.find((p) => p.id === current.id);
  if (!updated) throw new DomainError("NOT_FOUND");
  return updated;
}

/**
 * ADMIN starts or changes a real promo: the original price, the current price, an optional label and an optional end
 * time. The list price must be higher by at least 1%, and the end time must be ahead. Needs the product id typed back.
 * Orders and subscriptions already created keep their amount; new ones read the price when they are created.
 */
export async function setPromo(d: BillingDeps, actor: Actor, id: string, input: PromoInput) {
  if (actor.role !== "ADMIN" || !actor.userId) throw new DomainError("FORBIDDEN");
  const current = (await d.store.products()).find((p) => p.id === id);
  if (!current) throw new DomainError("NOT_FOUND");
  const bad = (field: string, reason?: string) => new DomainError("VALIDATION_FAILED", { field, ...(reason ? { reason } : {}) });
  const inRange = (n: number) => Number.isInteger(n) && n >= PRICE_MIN_PAISE && n <= PRICE_MAX_PAISE;
  if (!inRange(input.listPricePaise)) throw bad("listPricePaise");
  if (!inRange(input.pricePaise)) throw bad("pricePaise");
  if (!(input.listPricePaise > input.pricePaise)) throw bad("listPricePaise", "list price must be higher than the current price");
  if (percentOffOf(input.listPricePaise, input.pricePaise) < 1) throw bad("pricePaise", "a promo must be at least 1% off");
  if (input.endsAt && !(input.endsAt.getTime() > d.clock.now().getTime())) throw bad("endsAt", "end time must be in the future");
  const label = input.label?.trim() || null;
  if (label && label.length > PROMO_LABEL_MAX) throw bad("label");
  if (input.confirm !== id) throw new DomainError("PRICE_CONFIRMATION_REQUIRED");
  return writePromo(d, actor as Actor & { userId: string }, current, { pricePaise: input.pricePaise, listPricePaise: input.listPricePaise, promoLabel: label, promoEndsAt: input.endsAt }, "billing.promo_set");
}

/** ADMIN ends a promo now: the product goes back to its list price, with no promo fields left. One click, audited. */
export async function endPromo(d: BillingDeps, actor: Actor, id: string) {
  if (actor.role !== "ADMIN" || !actor.userId) throw new DomainError("FORBIDDEN");
  const current = (await d.store.products()).find((p) => p.id === id);
  if (!current) throw new DomainError("NOT_FOUND");
  if (current.listPricePaise == null) throw new DomainError("VALIDATION_FAILED", { field: "promo", reason: "no promo to end" });
  const back = Math.max(current.listPricePaise, current.pricePaise);
  return writePromo(d, actor as Actor & { userId: string }, current, { pricePaise: back, listPricePaise: null, promoLabel: null, promoEndsAt: null }, "billing.promo_ended");
}

/** Pro (or Exam Pass) is active now; the latest end date wins. The track add-on is not Pro. */
export function proUntil(rows: EntitlementRow[], now: Date): Date | null {
  return activeUntil(rows.filter((e) => e.kind !== "track_addon"), now);
}

/** The multi-track add-on is active now. */
export function addonUntil(rows: EntitlementRow[], now: Date): Date | null {
  return activeUntil(rows.filter((e) => e.kind === "track_addon"), now);
}

function activeUntil(rows: EntitlementRow[], now: Date): Date | null {
  let until: Date | null = null;
  for (const e of rows) {
    if (e.revokedAt || e.startsAt > now) continue;
    if (!e.endsAt || e.endsAt <= now) continue;
    if (!until || e.endsAt > until) until = e.endsAt;
  }
  return until;
}

/** Entitlement source prefix for institute seats: `seat:<seatId>` (institutions module, plan v2 Phase 8). */
export const SEAT_SOURCE = "seat:";

/**
 * Pro for an institute seat, until the seat plan ends. Idempotent by source, so a retry or a repair pass never adds a
 * second row. The institutions module calls this only after it has checked the seat on the server.
 */
export async function grantSeat(d: BillingDeps, g: { userId: string; seatId: string; endsAt: Date }): Promise<void> {
  const now = d.clock.now();
  if (!(g.endsAt > now) || !g.seatId) throw new DomainError("VALIDATION_FAILED", { reason: "seat end date must be in the future" });
  const source = `${SEAT_SOURCE}${g.seatId}`;
  const existing = (await d.store.entitlementsOf(g.userId)).some((e) => e.source === source && !e.revokedAt);
  if (!existing) await d.store.addEntitlement({ userId: g.userId, kind: "pro", startsAt: now, endsAt: g.endsAt, source });
}

/** Ends the seat's Pro now. Safe to repeat and safe for an unknown seat. Other Pro the user has bought is untouched. */
export async function revokeSeat(d: BillingDeps, seatId: string): Promise<void> {
  await d.store.revokeBySource(`${SEAT_SOURCE}${seatId}`, d.clock.now());
}

export async function entitlementOf(d: BillingDeps, userId: string): Promise<"free" | "pro"> {
  return proUntil(await d.store.entitlementsOf(userId), d.clock.now()) ? "pro" : "free";
}

/**
 * Pro features on one of the user's tracks. The main track needs Pro. Tracks 2 and 3 need Pro plus the add-on, but only
 * once the founder turns on `billing.track_addon_required` (default off: Pro covers every track, as before).
 */
export async function proForTrack(d: BillingDeps, userId: string, isMain: boolean): Promise<boolean> {
  const now = d.clock.now();
  const rows = await d.store.entitlementsOf(userId);
  if (!proUntil(rows, now)) return false;
  if (isMain || (await d.settings.int("billing.track_addon_required", 0)) !== 1) return true;
  return addonUntil(rows, now) !== null;
}

/** Shown on the Subscription screen under every auto-renewing plan (RBI e-mandate pre-debit notice). */
export const PRE_DEBIT_NOTICE =
  "Before each auto-renew charge, your bank or UPI app sends you a pre-debit notice at least 24 hours ahead with the amount and date. Stop auto-renew here any time; the time you have paid for stays.";

export async function mySubscription(d: BillingDeps, userId: string) {
  const now = d.clock.now();
  const [ents, purchases, sparks, titles, subs, preDebitNotice] = await Promise.all([
    d.store.entitlementsOf(userId),
    d.store.purchasesOf(userId, 50),
    d.sparks.balance(userId),
    titlesOf(d),
    d.subs ? d.subs.subscriptionsOf(userId) : Promise.resolve([]),
    d.settings.text("billing.pre_debit_notice", PRE_DEBIT_NOTICE),
  ]);
  const until = proUntil(ents, now);
  const addon = addonUntil(ents, now);
  const refunds = d.refundStatesOf ? await d.refundStatesOf(purchases) : new Map<string, RefundState>();
  return {
    plan: until ? ("pro" as const) : ("free" as const),
    proUntil: until ? until.toISOString() : null,
    addonUntil: addon ? addon.toISOString() : null,
    sparks,
    purchases: purchases.map((p) => ({ ...view(p, titles), refund: refunds.get(p.id) ?? null })),
    // "created" rows are checkouts never finished: nothing to show or stop.
    autopay: subs.filter((s) => s.status !== "created").map((s) => subscriptionView(s, titles)),
    preDebitNotice,
  };
}


async function titlesOf(d: BillingDeps): Promise<Map<string, string>> {
  return new Map((await d.catalogue.all()).map((p) => [p.id, p.title]));
}

export function view(p: PurchaseRow, titles: Map<string, string>) {
  return {
    id: p.id,
    productId: p.productId,
    title: titles.get(p.productId) ?? p.productId,
    amountPaise: p.amountPaise,
    status: p.status,
    createdAt: p.createdAt.toISOString(),
    paidAt: p.paidAt ? p.paidAt.toISOString() : null,
    paymentRef: p.paymentId,
  };
}

export async function createOrder(
  d: BillingDeps,
  user: { userId: string; email: string | null; isGuest: boolean },
  productId: string,
) {
  if (!d.gateway.configured) {
    console.error("razorpay not configured: set RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET in the API environment");
    throw new DomainError("PAYMENTS_NOT_SET_UP");
  }
  // BILLING_LIVE is the founder's switch: live keys never take real money while it is off.
  if (!d.live && isLiveKey(d.gateway.keyId)) throw new DomainError("PAYMENTS_NOT_SET_UP");
  if (user.isGuest || !user.email) throw new DomainError("GUEST_CANNOT_PAY");
  const product = await productOf(d, productId);
  // Auto-renewing products go through POST /v1/billing/subscriptions, never a one-time order.
  if (!product?.active || isRecurring(product.kind)) throw new DomainError("VALIDATION_FAILED", { field: "productId" });
  // The price is read once, here, and recorded on the purchase: a later price or promo change never alters this checkout.
  const price = effectivePricePaise(product, d.clock.now());
  // Razorpay refuses orders under 100 paise; fail here with a clear code instead of a gateway error.
  if (!Number.isInteger(price) || price < PRICE_MIN_PAISE) throw new DomainError("VALIDATION_FAILED", { field: "pricePaise" });
  const now = d.clock.now();
  let order: { id: string };
  try {
    order = await d.gateway.createOrder({
      amountPaise: price,
      receipt: `hm_${now.getTime().toString(36)}`,
      notes: { userId: user.userId, productId: product.id },
    });
  } catch (e) {
    logGatewayFailure("createOrder", e);
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  await d.store.createPending({ userId: user.userId, productId: product.id, orderId: order.id, amountPaise: price, at: now });
  return {
    orderId: order.id,
    productId: product.id,
    amountPaise: price,
    currency: "INR" as const,
    keyId: d.gateway.keyId,
    name: "HeyMey",
    description: product.title,
    prefillEmail: user.email,
  };
}

/**
 * A Razorpay order for an institute seat plan, bought by its admin. The caller (institutions) has already checked the
 * buyer may act for the institution and computed the amount on the server; billing only bounds it and records it.
 */
export async function createSeatOrder(d: BillingDeps, a: { userId: string; email: string | null; institutionId: string; amountPaise: number; description: string }) {
  if (!d.gateway.configured) throw new DomainError("PAYMENTS_NOT_SET_UP");
  if (!d.live && isLiveKey(d.gateway.keyId)) throw new DomainError("PAYMENTS_NOT_SET_UP");
  if (!a.email) throw new DomainError("GUEST_CANNOT_PAY");
  if (!Number.isInteger(a.amountPaise) || a.amountPaise < PRICE_MIN_PAISE) throw new DomainError("VALIDATION_FAILED", { field: "amountPaise" });
  const now = d.clock.now();
  let order: { id: string };
  try {
    order = await d.gateway.createOrder({
      amountPaise: a.amountPaise,
      receipt: `hm_seat_${now.getTime().toString(36)}`,
      notes: { userId: a.userId, institutionId: a.institutionId, productId: SEAT_PLAN_PRODUCT },
    });
  } catch (e) {
    logGatewayFailure("createOrder", e);
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  await d.store.createPending({ userId: a.userId, productId: SEAT_PLAN_PRODUCT, orderId: order.id, amountPaise: a.amountPaise, at: now });
  return {
    orderId: order.id,
    productId: SEAT_PLAN_PRODUCT,
    amountPaise: a.amountPaise,
    currency: "INR" as const,
    keyId: d.gateway.keyId,
    name: "HeyMey",
    description: a.description,
    prefillEmail: a.email,
  };
}

export interface ReceiptExtras {
  buyerName?: string;
  method?: string | null;
  periodStart?: Date | null;
  periodEnd?: Date | null;
}

/** Razorpay's payment method (upi, card ...) for the receipt. Best effort: unknown is fine. */
async function methodOf(d: BillingDeps, paymentId: string | null, given: string | null | undefined): Promise<string | null> {
  if (given) return given;
  if (!paymentId?.startsWith("pay_") || !d.subGateway) return null;
  try {
    return (await d.subGateway.fetchPayment(paymentId)).method ?? null;
  } catch {
    return null;
  }
}

/**
 * The receipt (or, after a refund, the refund receipt) for an order. Keyed by the purchase, so webhook replays and the
 * repair path in `grant` never make a second one. A failure is audited and never blocks the grant; a replay tries again.
 */
async function invoiceFor(d: BillingDeps, row: PurchaseRow, title: string, paymentId: string | null, credit = false, x: ReceiptExtras = {}): Promise<void> {
  if (!d.invoicing || row.amountPaise === null) return;
  try {
    const ref = paymentId ?? row.paymentId;
    const p = {
      id: row.id,
      userId: row.userId,
      title,
      totalPaise: row.amountPaise,
      paymentRef: ref,
      ...(x.buyerName ? { buyerName: x.buyerName } : {}),
      periodStart: x.periodStart ?? null,
      periodEnd: x.periodEnd ?? null,
    };
    if (credit) await issueCreditNote(d.invoicing, p);
    else if (!(await d.invoicing.invoices.byPurchase(row.id))) await issueInvoice(d.invoicing, { ...p, paymentMethod: await methodOf(d, ref, x.method) });
  } catch {
    await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: credit ? "billing.credit_note_failed" : "billing.invoice_failed", target: `order:${row.orderId}` });
  }
}

/** Which entitlement a time-based product gives. */
const entitlementKindOf = (kind: ProductDef["kind"]): EntitlementKind => (kind === "exam_pass" ? "exam_pass" : kind === "track_addon" ? "track_addon" : "pro");

/** When the time an entitlement paid for ends. On a subscription charge the renewal grace is left out, so it never adds up. */
async function paidEndOf(d: BillingDeps, e: EntitlementRow): Promise<Date | null> {
  if (!e.endsAt || !e.source.startsWith(SUB_SOURCE)) return e.endsAt;
  const row = await d.store.byOrderId(e.source);
  const days = row ? (await productOf(d, row.productId))?.days : null;
  if (!days) return e.endsAt;
  return new Date(Math.max(e.startsAt.getTime() + days * DAY_MS, e.endsAt.getTime() - RENEWAL_GRACE_MS));
}

/**
 * Grants what the order (or subscription charge) bought, exactly once (markPaid is the gate). Sparks come only from a
 * Sparks pack: Pro, the add-on, subscriptions and seat plans never credit Sparks (money/game firewall).
 * `cycleEnd` is Razorpay's end of the cycle a subscription charge paid for: calendar months can be longer than the
 * product's days, so access runs to the later of the two (plus the renewal grace).
 */
export async function grant(d: BillingDeps, row: PurchaseRow, paymentId: string, raw: unknown, method?: string | null, cycleEnd?: Date | null): Promise<boolean> {
  const now = d.clock.now();
  const fresh = await d.store.markPaid(row.orderId, paymentId, now, raw);
  // A repeat (retry or webhook after checkout) repairs a crash between "paid" and "granted": every step below is
  // idempotent (Sparks by order key, entitlement by source, seat plan by order), so running it again never double-grants.
  if (!fresh && (await d.store.byOrderId(row.orderId))?.status !== "paid") return false;
  if (row.productId === SEAT_PLAN_PRODUCT) {
    // An institute's seats, never Pro for the buyer. The invoice is made out to the institution.
    const plan = d.seatPlans ? await d.seatPlans.paid(row.orderId) : null;
    if (!plan) throw new DomainError("INTERNAL_ERROR", { reason: "seat plan missing" });
    await invoiceFor(d, row, plan.title, paymentId, false, { buyerName: plan.buyerName, method });
  } else {
    const product = await productOf(d, row.productId);
    if (!product) throw new DomainError("INTERNAL_ERROR", { reason: "product missing" });
    let period: { periodStart: Date; periodEnd: Date } | null = null;
    if (product.kind === "sparks") {
      await d.sparks.creditPurchase(row.userId, product.sparks ?? 0, row.orderId);
    } else {
      const kind = entitlementKindOf(product.kind);
      // Paid time stacks: a new purchase or charge starts when the current paid time of the same kind ends. A seat from an
      // institute is not paid time (it can be removed at any moment), so it never pushes a start date back.
      // Time bought earlier and not started yet counts too, so a third purchase queues behind the second.
      const mine = (await d.store.entitlementsOf(row.userId)).filter(
        (e) => !e.source.startsWith(SEAT_SOURCE) && e.source !== row.orderId && !e.revokedAt && (e.kind === "track_addon") === (kind === "track_addon") && e.endsAt && e.endsAt > now,
      );
      const ends = await Promise.all(mine.map((e) => paidEndOf(d, e)));
      const startsAt = new Date(Math.max(now.getTime(), ...ends.map((x) => x?.getTime() ?? 0)));
      let endsAt = new Date(startsAt.getTime() + (product.days ?? 30) * DAY_MS);
      if (product.kind === "exam_pass") {
        const exam = await d.examDateOf(row.userId);
        // Until the exam day ends (IST), never longer than the 12-month cap, never shorter than 7 days.
        if (exam && exam > now) {
          const examEnd = new Date(exam.getTime() + DAY_MS);
          const floor = new Date(startsAt.getTime() + 7 * DAY_MS);
          endsAt = new Date(Math.max(floor.getTime(), Math.min(endsAt.getTime(), examEnd.getTime())));
        }
      }
      // A cycle end far past this payment belongs to a later charge (an old payment checked again): ignored.
      const cycle = cycleEnd && cycleEnd.getTime() <= (row.paidAt ?? now).getTime() + (product.days ?? 30) * DAY_MS + CYCLE_SLACK_MS ? cycleEnd : null;
      const already = (await d.store.entitlementsOf(row.userId)).find((e) => e.source === row.orderId);
      if (already) {
        // The same charge seen again with its cycle end, which the first event did not carry.
        if (cycle) await d.store.extendEntitlement(row.orderId, new Date(cycle.getTime() + RENEWAL_GRACE_MS));
        period = { periodStart: already.startsAt, periodEnd: (await paidEndOf(d, already)) ?? endsAt };
      } else {
        period = { periodStart: startsAt, periodEnd: cycle && cycle > endsAt ? cycle : endsAt };
        if (cycle) endsAt = new Date(Math.max(endsAt.getTime(), cycle.getTime() + RENEWAL_GRACE_MS));
        await d.store.addEntitlement({ userId: row.userId, kind, startsAt, endsAt, source: row.orderId });
      }
    }
    await invoiceFor(d, row, product.title, paymentId, false, { method, ...(period ?? {}) });
  }
  if (!fresh) return false;
  await d.audit.record({
    actor: { userId: row.userId, role: "USER" },
    action: "billing.paid",
    target: `order:${row.orderId}`,
    after: { productId: row.productId, amountPaise: row.amountPaise, paymentId },
  });
  return true;
}

export async function verifyPayment(d: BillingDeps, userId: string, orderId: string, paymentId: string, signature: string) {
  // Subscription charges have their own verify route; their keys are never an order id.
  if (orderId.startsWith(SUB_SOURCE)) throw new DomainError("ORDER_NOT_FOUND");
  const row = await d.store.byOrderId(orderId);
  if (!row || row.userId !== userId) throw new DomainError("ORDER_NOT_FOUND");
  if (!d.gateway.verifyPayment(orderId, paymentId, signature)) throw new DomainError("PAYMENT_SIGNATURE_INVALID");
  let method: string | null = null;
  // A signature is also given for a payment that is only authorized, which Razorpay can still send back. Only a captured
  // one is money in hand; otherwise the row stays pending and the webhook or the reconcile job grants it. The app shows
  // any answer but a bad signature as "confirming your payment".
  if (row.status !== "paid" && d.subGateway) {
    const payment = await d.subGateway.fetchPayment(paymentId).catch((e: unknown) => (logGatewayFailure("fetchPayment", e), null));
    if (payment?.status !== "captured") throw new DomainError("PAYMENT_GATEWAY_ERROR", { reason: "payment not confirmed yet" });
    method = payment.method ?? null;
  }
  const fresh = await grant(d, row, paymentId, { via: "checkout", paymentId }, method);
  return { status: fresh ? ("paid" as const) : ("already_paid" as const), subscription: await mySubscription(d, userId) };
}

interface RazorpayEvent {
  event?: string;
  payload?: {
    payment?: { entity?: { id?: string; order_id?: string; subscription_id?: string; invoice_id?: string | null; status?: string; amount?: number; currency?: string; method?: string; amount_refunded?: number } };
    dispute?: { entity?: { id?: string; payment_id?: string; amount?: number; reason_code?: string; status?: string } };
    refund?: { entity?: { id?: string; payment_id?: string; amount?: number; notes?: Record<string, string> | unknown[] } };
    subscription?: { entity?: { id?: string; status?: string; current_end?: number; charge_at?: number } };
  };
}

export interface SubscriptionWebhookHandlers {
  event(e: RazorpayEvent): Promise<void>;
  payment(p: { id: string; subscription_id?: string; amount?: number; currency?: string }): Promise<void>;
  /** A refund for a subscription charge we have no row for yet: records the charge (not granted). Null when it is not ours. */
  refundedCharge?(p: { id: string; subscription_id?: string; invoice_id?: string | null; amount?: number; currency?: string }): Promise<PurchaseRow | null>;
  /** Stops the user's Razorpay mandates, so a refunded or lost charge cannot be followed by another one that re-grants Pro. */
  cancelAll?(userId: string): Promise<unknown>;
}

/** Razorpay webhook. Subscription events go to `subs` (subscriptions.ts), passed in so the two files do not import each other. */
export async function handleWebhook(d: BillingDeps, rawBody: string, signature: string, subs: SubscriptionWebhookHandlers): Promise<{ ok: true }> {
  if (!d.gateway.verifyWebhook(rawBody, signature)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
  let e: RazorpayEvent;
  try {
    e = JSON.parse(rawBody) as RazorpayEvent;
  } catch {
    return { ok: true };
  }
  if (e.event?.startsWith("subscription.")) {
    await subs.event(e);
    return { ok: true };
  }
  const payment = e.payload?.payment?.entity;
  const orderId = payment?.order_id;
  // A subscription charge has no order of ours: it is found by its payment key.
  let row = (orderId ? await d.store.byOrderId(orderId) : null) ?? (payment?.id ? await d.store.byOrderId(`${SUB_SOURCE}${payment.id}`) : null);
  if (!row && payment?.id && (e.event === "refund.processed" || e.event === "refund.created")) row = (await subs.refundedCharge?.({ ...payment, id: payment.id })) ?? null;
  if (!row) {
    if (e.event === "payment.captured" && payment?.id) await subs.payment({ ...payment, id: payment.id });
    return { ok: true };
  }
  const key = row.orderId;
  // A second payment on an order that is already settled is a duplicate charge: it goes straight back, untouched by grants.
  const dupId = payment?.id && row.paymentId && payment.id !== row.paymentId && !key.startsWith(SUB_SOURCE) ? payment.id : null;
  const duplicate = dupId !== null;
  if (dupId && (e.event === "payment.captured" || e.event === "order.paid")) {
    if (row.status === "paid" || row.status === "refunded") await refundDuplicate(d, row, dupId, payment?.amount ?? row.amountPaise);
    return { ok: true };
  }
  if ((e.event === "payment.captured" || e.event === "order.paid") && payment?.id) {
    // Grant only for the full catalogue amount in INR. Anything else is audited and left for staff.
    const amountOk = payment.amount === undefined || payment.amount === row.amountPaise;
    const currencyOk = payment.currency === undefined || payment.currency === "INR";
    if (!amountOk || !currencyOk) {
      await d.audit.record({
        actor: { userId: null, role: "SYSTEM" },
        action: "billing.amount_mismatch",
        target: `order:${key}`,
        after: { paymentId: payment.id, amount: payment.amount ?? null, currency: payment.currency ?? null },
      });
      return { ok: true };
    }
    await grant(d, row, payment.id, { via: "webhook", event: e.event, paymentId: payment.id }, payment.method ?? null);
  } else if (e.event === "payment.failed" && row.status === "pending") {
    await d.store.markFailed(key, { event: e.event, paymentId: payment?.id ?? null });
  } else if (e.event === "payment.dispute.created" || e.event === "payment.dispute.lost" || e.event === "payment.dispute.won") {
    const dispute = e.payload?.dispute?.entity;
    const disputedPayment = dispute?.payment_id ?? payment?.id ?? null;
    const outcome = e.event.slice("payment.dispute.".length);
    const base = { disputeId: dispute?.id ?? null, paymentId: disputedPayment, amountPaise: dispute?.amount ?? null, reason: dispute?.reason_code ?? null };
    await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: `billing.dispute_${outcome}`, target: `order:${key}`, after: base });
    if (outcome === "created") console.warn(`razorpay dispute opened order=${key} dispute=${base.disputeId ?? "?"} reason=${base.reason ?? "?"}`);
    // A lost chargeback takes the money for good: same as a full refund, Pro and Sparks from it go. A dispute on a duplicate charge is audit only.
    else if (outcome === "lost" && (!row.paymentId || !disputedPayment || row.paymentId === disputedPayment)) {
      await applyRefund(d, row, { keepAccess: false, paymentId: disputedPayment });
      await stopMandate(d, row, subs);
    }
  } else if ((e.event === "refund.processed" || e.event === "refund.created") && !duplicate) {
    const refund = e.payload?.refund?.entity;
    const refundedSoFar = payment?.amount_refunded ?? refund?.amount;
    const notes = refund?.notes && !Array.isArray(refund.notes) ? (refund.notes as Record<string, string>) : {};
    if (refundedSoFar !== undefined && row.amountPaise !== null && refundedSoFar < row.amountPaise) {
      // A partial (goodwill) refund: the learner keeps what they bought until it ends.
      await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.partial_refund", target: `order:${key}`, after: { refundedPaise: refundedSoFar } });
    } else {
      const keepAccess = notes.keep_access === "1";
      await applyRefund(d, row, { keepAccess, paymentId: payment?.id ?? null });
      if (!keepAccess) await stopMandate(d, row, subs);
    }
  }
  return { ok: true };
}

/** A subscription charge that is gone for good ends the mandate too. Safe to repeat: ended mandates are skipped. */
async function stopMandate(d: BillingDeps, row: PurchaseRow, subs: SubscriptionWebhookHandlers): Promise<void> {
  if ((await productOf(d, row.productId))?.kind === "pro_sub") await subs.cancelAll?.(row.userId);
}

/**
 * A full refund is final: the purchase becomes refunded, Pro from it ends now (or Sparks from it are taken back), and a
 * refund receipt is issued. Runs once (markRefunded is the gate), so the self-serve path and the webhook that follows it
 * never apply it twice. `keepAccess` is a staff goodwill refund: the money goes back and the time paid for stays.
 * Razorpay does not promise event order: a refund can arrive before the capture. The row then goes straight to refunded,
 * so the late capture grants nothing, and there is nothing to take back.
 */
export async function applyRefund(d: BillingDeps, row: PurchaseRow, o: { keepAccess: boolean; paymentId?: string | null }): Promise<boolean> {
  const key = row.orderId;
  const refund = () => d.store.markRefunded(key, d.clock.now(), { keepAccess: o.keepAccess });
  let fresh = await refund();
  if (!fresh && (await d.store.markRefundedUnpaid(key, o.paymentId ?? row.paymentId, { via: "refund_before_grant" }))) {
    await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.refunded_before_grant", target: `order:${key}` });
    return true;
  }
  const seen = fresh ? null : await d.store.byOrderId(key);
  // Granted between the two updates above: refund it now.
  if (seen?.status === "paid") fresh = await refund();
  // Already refunded: a run that stopped after the status change may have skipped the reversal. Redo it (both steps are
  // idempotent: the Sparks ledger key is the order, revoking twice changes nothing); no second receipt or audit row.
  if (!fresh) {
    // No paid time: it was refunded before anything was granted, so there is nothing to reverse.
    if (seen?.status !== "refunded" || !seen.paidAt || row.productId === SEAT_PLAN_PRODUCT) return false;
    const product = await productOf(d, row.productId);
    if (product?.kind === "sparks") await d.sparks.reversePurchase(row.userId, product.sparks ?? 0, key);
    else if (!o.keepAccess) await d.store.revokeBySource(key, d.clock.now());
    return false;
  }
  let title: string;
  if (row.productId === SEAT_PLAN_PRODUCT) {
    // The institute's plan ends and its learners' seat Pro goes with it.
    await d.seatPlans?.refunded(key);
    title = "Institute seat plan";
  } else {
    const product = await productOf(d, row.productId);
    if (product?.kind === "sparks") await d.sparks.reversePurchase(row.userId, product.sparks ?? 0, key);
    else if (!o.keepAccess) await d.store.revokeBySource(key, d.clock.now());
    title = product?.title ?? row.productId;
  }
  await invoiceFor(d, row, title, row.paymentId, true);
  await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.refunded", target: `order:${key}`, after: { keepAccess: o.keepAccess } });
  return true;
}

/** Sends a duplicate payment back in full. Without refund keys it is audited for staff. A replay is refused by Razorpay and audited. */
async function refundDuplicate(d: BillingDeps, row: PurchaseRow, paymentId: string, amountPaise: number | null): Promise<void> {
  const target = `order:${row.orderId}`;
  if (!d.refunds?.configured || !amountPaise) {
    await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.duplicate_payment", target, after: { paymentId, amountPaise } });
    return;
  }
  try {
    const r = await d.refunds.refundPayment({ paymentId, amountPaise, notes: { order: row.orderId, reason: "duplicate_charge" } });
    await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.duplicate_refunded", target, after: { paymentId, amountPaise, refundRef: r.id } });
  } catch {
    await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.duplicate_refund_failed", target, after: { paymentId, amountPaise } });
  }
}

export interface ReconcileResult {
  checked: number;
  paid: number;
  failed: number;
  mismatched: number;
  errors: number;
  /** False when the run stopped at its budget; the next call carries on. */
  done: boolean;
}

/**
 * Job `payments-reconcile` (daily): purchases still pending after `olderThanMs` are checked against Razorpay. A paid order
 * is granted through the same path as the webhook (so it happens once); one never attempted or not captured is marked
 * failed (a late webhook can still turn it paid, markPaid accepts failed). An amount or currency that does not match the
 * catalogue price is audited and left for staff. A gateway error on one order never stops the rest.
 */
export async function reconcilePending(
  d: BillingDeps,
  opts: { olderThanMs: number; limit: number; deadline: () => boolean },
): Promise<ReconcileResult> {
  const result: ReconcileResult = { checked: 0, paid: 0, failed: 0, mismatched: 0, errors: 0, done: true };
  if (!d.gateway.configured) return result;
  const cutoff = new Date(d.clock.now().getTime() - opts.olderThanMs);
  let after: string | null = null;
  for (;;) {
    const rows = await d.store.pendingBefore(cutoff, after, opts.limit);
    for (const row of rows) {
      if (opts.deadline()) return { ...result, done: false };
      result.checked++;
      try {
        if (row.orderId.startsWith(SUB_SOURCE)) {
          // A subscription charge stopped between its row and its grant: the payment id is in the key.
          const paymentId = row.orderId.slice(SUB_SOURCE.length);
          const p = d.subGateway ? await d.subGateway.fetchPayment(paymentId) : null;
          if (p?.status === "captured" && p.currency === "INR" && p.amountPaise === row.amountPaise) {
            if (await grant(d, row, paymentId, { via: "reconcile", paymentId })) result.paid++;
          } else if (p && (p.status === "authorized" || p.status === "created")) {
            // Not captured yet: the webhook or a later run settles it.
          } else if (p) {
            await d.store.markFailed(row.orderId, { via: "reconcile", paymentStatus: p.status });
            result.failed++;
          }
          continue;
        }
        const order = await d.gateway.fetchOrder(row.orderId);
        if (order.status === "paid" && order.paymentId) {
          if (order.currency !== "INR" || (row.amountPaise !== null && order.amountPaise !== row.amountPaise)) {
            result.mismatched++;
            await d.audit.record({
              actor: { userId: null, role: "SYSTEM" },
              action: "billing.amount_mismatch",
              target: `order:${row.orderId}`,
              after: { paymentId: order.paymentId, amount: order.amountPaise, currency: order.currency },
            });
            continue;
          }
          if (await grant(d, row, order.paymentId, { via: "reconcile", paymentId: order.paymentId })) result.paid++;
        } else {
          await d.store.markFailed(row.orderId, { via: "reconcile", orderStatus: order.status });
          result.failed++;
        }
      } catch {
        result.errors++;
      }
    }
    if (rows.length < opts.limit) return result;
    after = rows[rows.length - 1]?.id ?? null;
  }
}

export async function deskPayments(d: BillingDeps, f: { status: PurchaseStatus | null; limit: number }) {
  const now = d.clock.now();
  const [rows, totals, titles] = await Promise.all([d.store.recent(f), d.store.totals(new Date(now.getTime() - DAY_MS)), titlesOf(d)]);
  const numbers = d.invoicing ? await d.invoicing.invoices.numbersFor(rows.map((r) => r.id)) : new Map<string, string>();
  return { items: rows.map((r) => ({ ...view(r, titles), userId: r.userId, email: r.email, invoiceNumber: numbers.get(r.id) ?? null })), totals };
}
