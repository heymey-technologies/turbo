/** Subscription rows, ports and views: the part of `subscriptions.ts` that `payments.ts` needs (no import cycle). */

/** Entitlement source and Purchase key of one subscription charge. */
export const SUB_SOURCE = "sub:";

export type SubStatus = "created" | "authenticated" | "active" | "pending" | "halted" | "cancelled" | "completed" | "expired" | "paused";
export const SUB_STATUSES: readonly SubStatus[] = ["created", "authenticated", "active", "pending", "halted", "cancelled", "completed", "expired", "paused"];
export const ENDED: readonly SubStatus[] = ["cancelled", "completed", "expired"];
/** A user may hold one of these per product kind at a time. */
export const LIVE: readonly SubStatus[] = ["created", "authenticated", "active", "pending", "halted", "paused"];

export interface SubscriptionRow {
  id: string;
  userId: string;
  productId: string;
  razorpaySubscriptionId: string;
  status: SubStatus;
  amountPaise: number;
  currentPeriodEnd: Date | null;
  nextChargeAt: Date | null;
  cancelAtCycleEnd: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export type SubPatch = Partial<Pick<SubscriptionRow, "status" | "currentPeriodEnd" | "nextChargeAt" | "cancelAtCycleEnd">>;

export interface SubscriptionStore {
  setPlanId(productId: string, planId: string | null): Promise<void>;
  /** Remember the Razorpay plan for one `<mode>:<amountPaise>` of a product. */
  setPlanFor(productId: string, key: string, planId: string): Promise<void>;
  createSubscription(r: Omit<SubscriptionRow, "id" | "updatedAt">): Promise<SubscriptionRow>;
  subscription(id: string): Promise<SubscriptionRow | null>;
  byRazorpayId(razorpaySubscriptionId: string): Promise<SubscriptionRow | null>;
  subscriptionsOf(userId: string): Promise<SubscriptionRow[]>;
  updateSubscription(id: string, patch: SubPatch, at: Date): Promise<void>;
  /**
   * Reconcile: not-ended subscriptions untouched since `before`, oldest first.
   * Unfinished checkouts ("created") come last and only if made since `createdSince`: the learner may have approved the
   * mandate with the app closed.
   */
  stale(before: Date, limit: number, createdSince: Date): Promise<SubscriptionRow[]>;
}

export interface GatewaySubscription {
  status: string;
  currentEnd: Date | null;
  chargeAt: Date | null;
}

/** Razorpay Plans and Subscriptions API, behind a port so tests never call the network. */
export interface SubscriptionGateway {
  createPlan(a: { period: "monthly" | "yearly"; interval: number; amountPaise: number; name: string; description: string }): Promise<{ id: string }>;
  createSubscription(a: { planId: string; totalCount: number; notes: Record<string, string>; notifyEmail: string }): Promise<{ id: string }>;
  fetchSubscription(id: string): Promise<GatewaySubscription>;
  cancelSubscription(id: string, atCycleEnd: boolean): Promise<GatewaySubscription>;
  /** HMAC-SHA256(paymentId + "|" + subscriptionId, key secret) === signature, in constant time. */
  verifySubscriptionPayment(subscriptionId: string, paymentId: string, signature: string): boolean;
  fetchPlan(id: string): Promise<{ period: string; interval: number; amountPaise: number; currency: string }>;
  /** Every paid charge of a subscription, oldest first, with the end of the cycle it paid for. */
  paidInvoices(subscriptionId: string): Promise<{ paymentId: string; cycleEnd: Date | null }[]>;
  /** The subscription an invoice belongs to; null when there is none. */
  subscriptionOfInvoice(invoiceId: string): Promise<string | null>;
  fetchPayment(paymentId: string): Promise<{ status: string; amountPaise: number; currency: string; method?: string | null }>;
}

/** Razorpay says the id does not exist (404, or its 400 "The id provided does not exist"). Never true for a 401 or an outage. */
export function isUnknownId(e: unknown): boolean {
  const x = e as { statusCode?: number; error?: { description?: string } } | null;
  return x?.statusCode === 404 || (x?.statusCode === 400 && /does not exist/i.test(x.error?.description ?? ""));
}

export function subscriptionView(s: SubscriptionRow, titles: Map<string, string>) {
  return {
    id: s.id,
    productId: s.productId,
    title: titles.get(s.productId) ?? s.productId,
    status: s.status,
    amountPaise: s.amountPaise,
    currentPeriodEnd: s.currentPeriodEnd ? s.currentPeriodEnd.toISOString() : null,
    nextChargeAt: s.nextChargeAt ? s.nextChargeAt.toISOString() : null,
    cancelAtCycleEnd: s.cancelAtCycleEnd,
    canCancel: !ENDED.includes(s.status) && !s.cancelAtCycleEnd,
  };
}
