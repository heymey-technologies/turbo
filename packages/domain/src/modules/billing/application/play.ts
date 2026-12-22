import { DomainError } from "../../../shared/errors.js";
import { SEAT_PLAN_PRODUCT, isRecurring } from "../domain/catalogue.js";
import { grant, mySubscription, type BillingDeps } from "./payments.js";

/**
 * Google Play Billing for the Play Store build (docs/playstore/billing.md). The app buys a one-time product through
 * Play, then sends the purchase token here. The server asks the Google Play Developer API what the token is, and only
 * a purchased token, bound to this account, grants anything, through the same `grant` path Razorpay uses.
 *
 * Off unless the founder sets BILLING_PLAY=true and a Play service account is configured. Auto-renewing Play
 * subscriptions are not handled yet (they need Real-time developer notifications); recurring products are refused.
 */
export interface PlayProductPurchase {
  /** Google's order id (GPA.xxxx). Unique per purchase. */
  orderId: string;
  state: "purchased" | "pending" | "cancelled";
  /** The `obfuscatedAccountId` the app set when it started the purchase: the HeyMey user id. */
  accountId: string | null;
  consumed: boolean;
}

/** Google Play Developer API, behind a port so tests never call the network. */
export interface PlayGateway {
  readonly configured: boolean;
  /** purchases.products.get */
  productPurchase(productId: string, purchaseToken: string): Promise<PlayProductPurchase>;
  /** purchases.products.consume: the product can be bought again (Sparks packs, passes). */
  consume(productId: string, purchaseToken: string): Promise<void>;
}

/** The purchase key in our purchases table. Never collides with Razorpay order ids (order_...). */
export const PLAY_SOURCE = "play:";

export async function verifyPlayPurchase(
  d: BillingDeps,
  play: { gateway: PlayGateway | undefined; enabled: boolean },
  userId: string,
  productId: string,
  purchaseToken: string,
) {
  if (!play.enabled || !play.gateway?.configured) throw new DomainError("PAYMENTS_NOT_SET_UP");
  const product = (await d.catalogue.all()).find((p) => p.id === productId);
  if (!product?.active || isRecurring(product.kind) || product.id === SEAT_PLAN_PRODUCT) {
    throw new DomainError("VALIDATION_FAILED", { field: "productId" });
  }
  let p: PlayProductPurchase;
  try {
    p = await play.gateway.productPurchase(productId, purchaseToken);
  } catch {
    throw new DomainError("PAYMENT_GATEWAY_ERROR");
  }
  // A token bought by another account (or with no account tag) never grants here: tokens can be copied.
  if (p.accountId !== userId || !p.orderId) throw new DomainError("ORDER_NOT_FOUND");
  if (p.state === "pending") return { status: "pending" as const, subscription: await mySubscription(d, userId) };
  if (p.state !== "purchased") throw new DomainError("ORDER_NOT_FOUND");

  const key = `${PLAY_SOURCE}${p.orderId}`;
  let row = await d.store.byOrderId(key);
  if (row && row.userId !== userId) throw new DomainError("ORDER_NOT_FOUND");
  // The catalogue price is recorded; the Play Console price for the same product id must match it (docs/playstore).
  row ??= await d.store.createPending({ userId, productId, orderId: key, amountPaise: product.pricePaise, at: d.clock.now() });
  const fresh = await grant(d, row, p.orderId, { via: "play", orderId: p.orderId });
  // Consumed only after the grant: an unconsumed, unacknowledged purchase is refunded by Google after 3 days.
  if (!p.consumed) {
    try {
      await play.gateway.consume(productId, purchaseToken);
    } catch {
      await d.audit.record({ actor: { userId: null, role: "SYSTEM" }, action: "billing.play_consume_failed", target: `order:${key}` });
    }
  }
  return { status: fresh ? ("paid" as const) : ("already_paid" as const), subscription: await mySubscription(d, userId) };
}
