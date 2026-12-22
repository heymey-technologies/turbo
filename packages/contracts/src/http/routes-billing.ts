import { z } from "../zod.js";
import { ErrorEnvelope } from "../errors.js";
import type { HmRoute } from "./common.js";
import {
  CheckoutOrder,
  CreateOrderBody,
  CreateSubscriptionBody,
  SubscriptionCheckout,
  SubscriptionVerifyResult,
  DeskPaymentList,
  DeskProduct,
  DeskProductList,
  SetPromoBody,
  InvoiceLink,
  InvoiceList,
  InvoiceView,
  UpdateProductBody,
  MySubscription,
  ProductList,
  RazorpayWebhookAck,
  VerifyPaymentBody,
  VerifyResult,
  SelfRefundResult,
  PlayVerifyResult,
  VerifyPlayPurchaseBody,
} from "./billing.js";

const json = <T extends z.ZodType>(schema: T) => ({ content: { "application/json": { schema } } });
const err = (description: string) => ({ description, ...json(ErrorEnvelope) });
const authErrors = { 400: err("Validation failed"), 401: err("Not signed in"), 403: err("Not allowed"), 429: err("Rate limited (see Retry-After)") };
const idempotency = z.object({ "idempotency-key": z.uuid() });
const bearer = [{ bearerAuth: [] }];
const perUser = (limit: number, windowSeconds: number) => [{ scope: "user" as const, limit, windowSeconds }];

/** Payments with Razorpay (plan v2 Phase 1). */
export const billingRoutes: HmRoute[] = [
  {
    method: "get", path: "/v1/billing/products", tags: ["billing"], operationId: "listProducts",
    auth: "public", idempotent: false,
    summary: "What can be bought, with final prices in paise (nothing is added at checkout).",
    responses: { 200: { description: "Products", ...json(ProductList) }, 429: err("Rate limited") },
  },
  {
    method: "post", path: "/v1/billing/orders", tags: ["billing"], operationId: "createOrder",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(20, 3600),
    summary: "Creates a Razorpay order for one product. The amount comes from the server's catalogue, never the app.",
    request: { headers: idempotency, body: json(CreateOrderBody) },
    responses: {
      200: { description: "Order for Razorpay Checkout", ...json(CheckoutOrder) },
      ...authErrors, 503: err("PAYMENTS_NOT_SET_UP"), 403: err("Not allowed, or GUEST_CANNOT_PAY"),
    },
  },
  {
    method: "post", path: "/v1/billing/orders/{orderId}/verify", tags: ["billing"], operationId: "verifyPayment",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 3600),
    summary: "Checks Razorpay's payment signature and grants the product. Safe to repeat; the webhook grants it too.",
    request: { headers: idempotency, params: z.object({ orderId: z.string().min(4).max(64) }), body: json(VerifyPaymentBody) },
    responses: { 200: { description: "Granted", ...json(VerifyResult) }, ...authErrors, 400: err("Validation failed, or PAYMENT_SIGNATURE_INVALID"), 404: err("ORDER_NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/billing/play/verify", tags: ["billing"], operationId: "verifyPlayPurchase",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 3600),
    summary:
      "Play Store build only: checks a Google Play purchase token with Google and grants the one-time product once. " +
      "The token must carry this account's id. Off (PAYMENTS_NOT_SET_UP) until the founder turns on Play Billing.",
    request: { headers: idempotency, body: json(VerifyPlayPurchaseBody) },
    responses: {
      200: { description: "Granted, already granted, or still pending at Google", ...json(PlayVerifyResult) },
      ...authErrors, 404: err("ORDER_NOT_FOUND"), 502: err("PAYMENT_GATEWAY_ERROR"), 503: err("PAYMENTS_NOT_SET_UP"),
    },
  },
  {
    method: "post", path: "/v1/billing/subscriptions", tags: ["billing"], operationId: "createSubscription",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(10, 3600),
    summary:
      "Starts an auto-renewing plan (Razorpay subscription; UPI Autopay or card mandate). The amount is the server's price. " +
      "Returns the Checkout parameters and the mandate terms to show first. One live subscription per kind.",
    request: { headers: idempotency, body: json(CreateSubscriptionBody) },
    responses: {
      200: { description: "Subscription for Razorpay Checkout", ...json(SubscriptionCheckout) },
      ...authErrors,
      403: err("Not allowed, GUEST_CANNOT_PAY, or PRO_REQUIRED (the add-on needs Pro)"),
      409: err("SUBSCRIPTION_EXISTS"),
      503: err("PAYMENTS_NOT_SET_UP (also when auto-renew is switched off)"),
    },
  },
  {
    method: "post", path: "/v1/billing/subscriptions/{id}/verify", tags: ["billing"], operationId: "verifySubscription",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 3600),
    summary: "Checks Razorpay's signature (payment_id|subscription_id) after Checkout. Grants the first charge once it is captured; otherwise the webhook does.",
    request: { headers: idempotency, params: z.object({ id: z.uuid() }), body: json(VerifyPaymentBody) },
    responses: { 200: { description: "Recorded", ...json(SubscriptionVerifyResult) }, ...authErrors, 400: err("Validation failed, or PAYMENT_SIGNATURE_INVALID"), 404: err("NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/billing/subscriptions/{id}/cancel", tags: ["billing"], operationId: "cancelSubscription",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(20, 3600),
    summary: "Stop auto-renew in one tap. No further charges; the time already paid for stays. Safe to repeat.",
    request: { headers: idempotency, params: z.object({ id: z.uuid() }) },
    responses: { 200: { description: "Stopped", ...json(MySubscription) }, ...authErrors, 404: err("NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/webhooks/razorpay", tags: ["billing", "webhooks"], operationId: "razorpayWebhook",
    // Machine caller (Razorpay): no Idempotency-Key. Signed with the webhook secret over the raw body; granting is
    // keyed by the order id, so a repeated event changes nothing.
    auth: "public", idempotent: false,
    rateLimit: [{ scope: "ip", limit: 600, windowSeconds: 600 }],
    summary: "Razorpay events (payment.captured, payment.failed, refund.processed, payment.dispute.created/lost/won, subscription.*). The source of truth for payments.",
    request: { headers: z.object({ "x-razorpay-signature": z.string().min(16) }), body: json(z.object({}).passthrough()) },
    responses: { 200: { description: "Received", ...json(RazorpayWebhookAck) }, 401: err("Bad signature") },
  },
  {
    method: "get", path: "/v1/me/subscription", tags: ["billing"], operationId: "getMySubscription",
    auth: "user", idempotent: false, security: bearer,
    summary: "My plan, Pro end date, Sparks balance and receipts.",
    responses: { 200: { description: "Subscription", ...json(MySubscription) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/me/purchases/{id}/refund", tags: ["billing"], operationId: "requestSelfRefund",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(5, 3600),
    summary:
      "Full refund from the app, no staff step: the first Pro purchase within 7 days if fewer than 3 full mock tests were started since. Sparks packs are not refundable from the app. Pro ends at once and auto-renew stops.",
    request: { headers: idempotency, params: z.object({ id: z.uuid() }) },
    responses: {
      200: { description: "Refunded", ...json(SelfRefundResult) },
      ...authErrors,
      404: err("NOT_FOUND"),
      409: err("REFUND_NOT_ALLOWED (details.reason says why, in plain words)"),
      502: err("REFUND_FAILED: Razorpay did not accept the refund; nothing changed"),
      503: err("PAYMENTS_NOT_SET_UP"),
    },
  },
  {
    method: "get", path: "/v1/me/invoices", tags: ["billing"], operationId: "listMyInvoices",
    auth: "user", idempotent: false, security: bearer,
    summary: "My payment receipts, newest first. A refunded one carries its refund receipt.",
    responses: { 200: { description: "Invoices", ...json(InvoiceList) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/me/invoices/{id}", tags: ["billing"], operationId: "getMyInvoice",
    auth: "user", idempotent: false, security: bearer,
    summary: "One of my receipts as JSON. Someone else's id is NOT_FOUND.",
    request: { params: z.object({ id: z.uuid() }) },
    responses: { 200: { description: "Invoice", ...json(InvoiceView) }, ...authErrors, 404: err("NOT_FOUND") },
  },
  {
    method: "post", path: "/v1/me/invoices/{id}/link", tags: ["billing"], operationId: "createInvoiceLink",
    auth: "user", idempotent: true, security: bearer,
    rateLimit: perUser(30, 600),
    summary: "A 10 minute signed link to the printable receipt page, so the phone's browser can open it (print or save as PDF there).",
    request: { headers: idempotency, params: z.object({ id: z.uuid() }) },
    responses: { 200: { description: "Link", ...json(InvoiceLink) }, ...authErrors, 404: err("NOT_FOUND"), 503: err("PAYMENTS_NOT_SET_UP") },
  },
  {
    method: "get", path: "/v1/billing/invoices/{id}/pdf", tags: ["billing"], operationId: "getMyInvoicePdf",
    auth: "user", idempotent: false, security: bearer,
    rateLimit: perUser(30, 600),
    summary: "One of my receipts as a PDF, for its owner only. With Razorpay test keys the page says: TEST - not a tax invoice. Someone else's id is NOT_FOUND.",
    request: { params: z.object({ id: z.uuid() }) },
    responses: { 200: { description: "PDF file", content: { "application/pdf": { schema: z.string() } } }, ...authErrors, 404: err("NOT_FOUND"), 429: err("Rate limited") },
  },
  {
    method: "get", path: "/v1/invoices/doc/{token}", tags: ["billing"], operationId: "viewInvoiceDocument",
    // The signed token is the credential. Served as text/html with a locked-down CSP, no caching, no referrer.
    auth: "public", idempotent: false,
    rateLimit: [{ scope: "ip", limit: 60, windowSeconds: 600 }],
    summary: "Printable HTML receipt for a link token. With ?format=pdf the same receipt as a PDF file.",
    request: { params: z.object({ token: z.string().min(20).max(400) }), query: z.object({ format: z.enum(["pdf"]).optional() }) },
    responses: { 200: { description: "HTML page, or a PDF file with ?format=pdf", content: { "text/html": { schema: z.string() }, "application/pdf": { schema: z.string() } } }, 404: err("NOT_FOUND"), 429: err("Rate limited") },
  },
  {
    method: "get", path: "/v1/desk/payments", tags: ["billing", "desk"], operationId: "listDeskPayments",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: perUser(120, 600),
    summary: "Desk Finance: payments, newest first, with totals. Role FINANCE or ADMIN.",
    responses: { 200: { description: "Payments", ...json(DeskPaymentList) }, ...authErrors },
  },
  {
    method: "get", path: "/v1/desk/billing/products", tags: ["billing", "desk"], operationId: "listDeskProducts",
    auth: "desk", idempotent: false, security: bearer,
    rateLimit: perUser(120, 600),
    summary: "Desk Finance plans and prices: every product, switched off ones too, with the price note. Role FINANCE or ADMIN.",
    responses: { 200: { description: "Products", ...json(DeskProductList) }, ...authErrors },
  },
  {
    method: "post", path: "/v1/desk/billing/products/{productId}", tags: ["billing", "desk"], operationId: "updateDeskProduct",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: perUser(30, 600),
    summary: "Edit a product's title, description, badge, price or on/off. Role ADMIN. A price change needs `confirm` = the product code. Audited.",
    request: { headers: idempotency, params: z.object({ productId: z.string().min(2).max(40) }), body: json(UpdateProductBody) },
    responses: {
      200: { description: "Updated", ...json(DeskProduct) },
      ...authErrors,
      400: err("Validation failed, or PRICE_CONFIRMATION_REQUIRED"),
      404: err("NOT_FOUND"),
    },
  },
  {
    method: "post", path: "/v1/desk/billing/products/{productId}/promo", tags: ["billing", "desk"], operationId: "setDeskProductPromo",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: perUser(30, 600),
    summary: "Start or change a real promo: list price, current price, optional label and end time. Role ADMIN. Needs `confirm` = the product code. Audited.",
    request: { headers: idempotency, params: z.object({ productId: z.string().min(2).max(40) }), body: json(SetPromoBody) },
    responses: {
      200: { description: "Updated", ...json(DeskProduct) },
      ...authErrors,
      400: err("Validation failed (list price not above current price, end time not ahead), or PRICE_CONFIRMATION_REQUIRED"),
      404: err("NOT_FOUND"),
    },
  },
  {
    method: "post", path: "/v1/desk/billing/products/{productId}/promo/end", tags: ["billing", "desk"], operationId: "endDeskProductPromo",
    auth: "desk", idempotent: true, security: bearer,
    rateLimit: perUser(30, 600),
    summary: "End a promo now: the product returns to its list price. Role ADMIN. Audited.",
    request: { headers: idempotency, params: z.object({ productId: z.string().min(2).max(40) }) },
    responses: {
      200: { description: "Updated", ...json(DeskProduct) },
      ...authErrors,
      400: err("No promo to end"),
      404: err("NOT_FOUND"),
    },
  },
];
