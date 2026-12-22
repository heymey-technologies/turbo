import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/**
 * Payments with Razorpay (plan v2 Phase 1). Prepaid Pro (no auto-renew), Exam Pass and Sparks packs.
 * Prices are integer paise and final: nothing is added at checkout (HeyMey has no GSTIN). Sparks buy cosmetics only
 * (money/game firewall).
 */
export const RAZORPAY_SIGNATURE_HEADER = "x-razorpay-signature";

/** Product code. Products live in the database and Desk can add or rename them, so this is a pattern, not a list. */
export const ProductId = z.string().regex(/^[a-z0-9_]{2,40}$/);

export const Product = z
  .object({
    id: ProductId,
    kind: z.enum(["pro", "exam_pass", "sparks", "pro_sub", "track_addon"]),
    title: z.string(),
    description: z.string(),
    pricePaise: z.int(),
    /** Pro days granted; null for Sparks. */
    days: z.int().nullable(),
    /** Sparks granted; null for Pro. */
    sparks: z.int().nullable(),
    /** Shown as a quiet label, e.g. "Best value". Never a fake discount or countdown. */
    badge: z.string().nullable(),
    /** True for auto-renewing plans (UPI Autopay or card): buy with POST /v1/billing/subscriptions, not an order. */
    recurring: z.boolean(),
    /** Price per month for a plan with a period, from the price charged now; null for one-time products. */
    perMonthPaise: z.int().nullable(),
    /**
     * Present only while a real promo runs (set in Desk Finance). `pricePaise` is then the promo price. Every number is
     * from the two stored prices; the client never invents a discount or a timer. Null means show the price alone.
     */
    promo: z
      .object({
        listPricePaise: z.int(),
        percentOff: z.int(),
        label: z.string().nullable(),
        /** When the promo ends; null when it has no end time. */
        endsAt: z.iso.datetime().nullable(),
        listPerMonthPaise: z.int().nullable(),
      })
      .nullable(),
  })
  .openapi("Product");

export const ProductList = z
  .object({
    items: z.array(Product),
    currency: z.literal("INR"),
    /** The line shown under prices, from the `billing.price_note` setting. */
    priceNote: z.string(),
    /** What Pro gives, one short line each (setting `billing.pro_features`). */
    proFeatures: z.array(z.string()),
    /** Server time, for counting down to a promo end against the real clock. */
    serverNow: z.iso.datetime(),
    /** False until the founder turns on live payments (`billing.live`); test payments still work in test mode. */
    live: z.boolean(),
  })
  .openapi("ProductList");

export const CreateOrderBody = z.object({ productId: ProductId }).strict().openapi("CreateOrderBody");

export const CheckoutOrder = z
  .object({
    orderId: z.string(),
    productId: ProductId,
    amountPaise: z.int(),
    currency: z.literal("INR"),
    /** Razorpay key id (public). The key secret never leaves the server. */
    keyId: z.string(),
    name: z.string(),
    description: z.string(),
    prefillEmail: z.string().nullable(),
  })
  .openapi("CheckoutOrder");

export const VerifyPaymentBody = z
  .object({
    paymentId: z.string().min(4).max(64),
    signature: z.string().min(16).max(256),
  })
  .strict()
  .openapi("VerifyPaymentBody");

export const PurchaseView = z
  .object({
    id: z.uuid(),
    productId: z.string(),
    title: z.string(),
    amountPaise: z.int().nullable(),
    status: z.enum(["pending", "paid", "refunded", "failed"]),
    createdAt: z.iso.datetime(),
    paidAt: z.iso.datetime().nullable(),
    /** Razorpay payment id, shown on the receipt for support. */
    paymentRef: z.string().nullable(),
    /**
     * Self-serve refund (7-day rule). Null when it does not apply (older than the window, already refunded, not a kind the
     * learner can refund, or refunds are not set up). `eligible: false` carries the plain-words reason to show.
     */
    refund: z.object({ eligible: z.boolean(), until: z.iso.datetime().nullable(), reason: z.string().nullable() }).nullable().optional(),
  })
  .openapi("PurchaseView");

/** One auto-renewing plan (Razorpay subscription with a UPI Autopay or card mandate). */
export const AutopayView = z
  .object({
    id: z.uuid(),
    productId: z.string(),
    title: z.string(),
    status: z.enum(["created", "authenticated", "active", "pending", "halted", "cancelled", "completed", "expired", "paused"]),
    /** Per charge. */
    amountPaise: z.int(),
    currentPeriodEnd: z.iso.datetime().nullable(),
    /** Null once auto-renew is stopped or the mandate ended. */
    nextChargeAt: z.iso.datetime().nullable(),
    cancelAtCycleEnd: z.boolean(),
    /** Show "Stop auto-renew". */
    canCancel: z.boolean(),
  })
  .openapi("AutopayView");

export const MySubscription = z
  .object({
    plan: z.enum(["free", "pro"]),
    /** End of Pro access (paid time; prepaid purchases never renew on their own). */
    proUntil: z.iso.datetime().nullable(),
    /** End of the extra-tracks add-on, if any. */
    addonUntil: z.iso.datetime().nullable(),
    sparks: z.int(),
    purchases: z.array(PurchaseView),
    autopay: z.array(AutopayView),
    /** RBI e-mandate pre-debit notice text, shown under auto-renewing plans. */
    preDebitNotice: z.string(),
  })
  .openapi("MySubscription");

export const CreateSubscriptionBody = z.object({ productId: ProductId }).strict().openapi("CreateSubscriptionBody");

export const SubscriptionCheckout = z
  .object({
    /** Our subscription id: use it for verify and cancel. */
    id: z.uuid(),
    /** Razorpay subscription id for Checkout (`subscription_id`). */
    subscriptionId: z.string(),
    productId: ProductId,
    amountPaise: z.int(),
    currency: z.literal("INR"),
    keyId: z.string(),
    name: z.string(),
    description: z.string(),
    prefillEmail: z.string().nullable(),
    /** E-mandate terms to show before Checkout opens (amount, frequency, how to stop, pre-debit notice). */
    mandateTerms: z.string(),
  })
  .openapi("SubscriptionCheckout");

export const SubscriptionVerifyResult = z
  .object({
    /** processing: the mandate is set up and the webhook will confirm the first charge shortly. */
    status: z.enum(["paid", "processing"]),
    subscription: MySubscription,
  })
  .openapi("SubscriptionVerifyResult");

export const SelfRefundResult = z
  .object({ status: z.literal("refunded"), amountPaise: z.int(), subscription: MySubscription })
  .openapi("SelfRefundResult");

export const VerifyResult = z
  .object({ status: z.enum(["paid", "already_paid"]), subscription: MySubscription })
  .openapi("VerifyResult");

export const RazorpayWebhookAck = z.object({ ok: z.boolean() }).openapi("RazorpayWebhookAck");

/** Desk Finance. */
export const DeskPaymentsQuery = z.object({
  status: z.enum(["pending", "paid", "refunded", "failed"]).optional(),
  limit: z.coerce.number().int().min(1).max(200).default(50),
});

export const DeskPayment = PurchaseView.extend({ userId: z.uuid(), email: z.string().nullable(), invoiceNumber: z.string().nullable() }).openapi("DeskPayment");

export const DeskPaymentList = z
  .object({
    items: z.array(DeskPayment),
    totals: z.object({ paidPaise: z.int(), paidCount: z.int(), todayPaise: z.int(), todayCount: z.int() }),
  })
  .openapi("DeskPaymentList");

/** Desk Finance "Plans and prices" (ADMIN). Prices are integer paise and final. */
export const DeskProduct = Product.extend({
  active: z.boolean(),
  sortOrder: z.int(),
  updatedBy: z.uuid().nullable(),
  updatedAt: z.iso.datetime().nullable(),
  /** Razorpay plan of a recurring product, created on first sale; null until then or after a price change. */
  razorpayPlanId: z.string().nullable(),
  /** `pricePaise` here is the stored current price; this is what is charged now (the list price once a promo has ended). */
  effectivePricePaise: z.int(),
  listPricePaise: z.int().nullable(),
  promoLabel: z.string().nullable(),
  promoEndsAt: z.iso.datetime().nullable(),
  promoActive: z.boolean(),
}).openapi("DeskProduct");

export const DeskProductList = z.object({ items: z.array(DeskProduct), priceNote: z.string() }).openapi("DeskProductList");

export const UpdateProductBody = z
  .object({
    title: z.string().trim().min(2).max(80).optional(),
    description: z.string().trim().min(2).max(300).optional(),
    /** 1 rupee to 1,00,000 rupees. */
    pricePaise: z.int().min(100).max(10_000_000).optional(),
    badge: z.string().trim().max(30).nullable().optional(),
    active: z.boolean().optional(),
    /** The product code typed back. Required when the price changes. */
    confirm: z.string().max(40).optional(),
  })
  .strict()
  .openapi("UpdateProductBody");

/** Desk promo editor (ADMIN). The list price must be higher than the current price; the end time must be ahead. */
export const SetPromoBody = z
  .object({
    listPricePaise: z.int().min(100).max(10_000_000),
    pricePaise: z.int().min(100).max(10_000_000),
    label: z.string().trim().max(30).nullable().optional(),
    endsAt: z.iso.datetime().nullable().optional(),
    /** The product code typed back. */
    confirm: z.string().max(40),
  })
  .strict()
  .openapi("SetPromoBody");

/** Payment receipts (no GST: HeyMey has no GSTIN). Amounts are integer paise. */
export const InvoiceView = z
  .object({
    id: z.uuid(),
    purchaseId: z.uuid(),
    /** Receipt number, HM/2026-27/000001. */
    number: z.string(),
    issuedAt: z.iso.datetime(),
    title: z.string(),
    totalPaise: z.int(),
    sellerName: z.string(),
    /** "MSME (Udyam) registration: ..." */
    sellerRegistration: z.string(),
    supportEmail: z.string(),
    buyerName: z.string().nullable(),
    buyerEmail: z.string().nullable(),
    /** Razorpay payment id. */
    paymentRef: z.string().nullable(),
    /** upi | card | netbanking | wallet ...; null when unknown. */
    paymentMethod: z.string().nullable(),
    /** The paid time a Pro purchase covers; null for Sparks. */
    periodStart: z.iso.datetime().nullable(),
    periodEnd: z.iso.datetime().nullable(),
    /** Set when the payment was refunded in full. */
    refundReceipt: z.object({ number: z.string(), issuedAt: z.iso.datetime(), totalPaise: z.int() }).nullable(),
  })
  .openapi("InvoiceView");

export const InvoiceList = z.object({ items: z.array(InvoiceView) }).openapi("InvoiceList");

export const InvoiceLink = z
  .object({
    /** Path on the API host. Open it in a browser; valid for 10 minutes. */
    path: z.string(),
    expiresAt: z.iso.datetime(),
  })
  .openapi("InvoiceLink");

/** Google Play Billing (Play Store build only, docs/playstore/billing.md). */
export const VerifyPlayPurchaseBody = z
  .object({
    productId: z.string().regex(/^[a-z0-9_]{2,40}$/),
    purchaseToken: z.string().min(10).max(4096),
  })
  .strict()
  .openapi("VerifyPlayPurchaseBody");

export const PlayVerifyResult = z
  .object({
    /** pending: Play has not finished the payment (for example a slow UPI); the app asks again later. */
    status: z.enum(["paid", "already_paid", "pending"]),
    subscription: MySubscription,
  })
  .openapi("PlayVerifyResult");
