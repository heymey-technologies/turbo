import { Body, ConflictException, Controller, Get, Headers, HttpCode, Inject, Param, PayloadTooLargeException, Post, Query, Req, Res } from "@nestjs/common";
import type { FastifyReply } from "fastify";
import { CreateOrderBody, CreateSubscriptionBody, DeskPaymentsQuery, RAZORPAY_SIGNATURE_HEADER, SetPromoBody, UpdateProductBody, VerifyPaymentBody, VerifyPlayPurchaseBody, z } from "@heymey/contracts";
import type { BillingApi } from "@heymey/domain/modules/billing";
import type { UsersApi } from "@heymey/domain/modules/users";
import { DomainError } from "@heymey/domain/shared";
import { actorOf, type HmRequest, requireAuth } from "../../platform/request-context.js";
import { parse } from "../../platform/zod.js";
import { BILLING_API, USERS_API, WEBHOOK_EVENTS } from "../../platform/tokens.js";
import { normaliseEventId, type PgWebhookEventStore } from "../../platform/webhook-events.js";

/** Razorpay's own header with the id of the event in a delivery. */
const RAZORPAY_EVENT_ID_HEADER = "x-razorpay-event-id";
const RAZORPAY_SOURCE = "razorpay";
/** A real Razorpay event is a few KB. Anything bigger is refused before the signature or the database is touched. */
export const WEBHOOK_MAX_BODY_BYTES = 64 * 1024;

const OrderId = z.string().min(4).max(64).regex(/^[A-Za-z0-9_]+$/);
const ProductCode = z.string().regex(/^[a-z0-9_]{2,40}$/);

/**
 * Payments with Razorpay (plan v2 Phase 1). The amount always comes from the server catalogue; entitlements change
 * only after a verified signature (checkout) or a signed webhook. Razorpay's key secret never leaves the server.
 */
@Controller()
export class BillingController {
  constructor(
    @Inject(BILLING_API) private readonly billing: BillingApi,
    @Inject(USERS_API) private readonly users: UsersApi,
    @Inject(WEBHOOK_EVENTS) private readonly webhookEvents: Pick<PgWebhookEventStore, "claim" | "complete" | "release">,
  ) {}

  @Get("v1/billing/products")
  products() {
    return this.billing.products();
  }

  @Post("v1/billing/orders")
  @HttpCode(200)
  async order(@Req() req: HmRequest, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const me = await this.users.getMe(userId);
    return this.billing.createOrder({ userId, email: me.email, isGuest: me.isGuest }, parse(CreateOrderBody, body).productId);
  }

  @Post("v1/billing/orders/:orderId/verify")
  @HttpCode(200)
  verify(@Req() req: HmRequest, @Param("orderId") orderId: string, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const b = parse(VerifyPaymentBody, body);
    return this.billing.verify(userId, parse(OrderId, orderId), b.paymentId, b.signature);
  }

  /** Play Store build: Google decides what the token bought; off until BILLING_PLAY=true (docs/playstore/billing.md). */
  @Post("v1/billing/play/verify")
  @HttpCode(200)
  verifyPlay(@Req() req: HmRequest, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const b = parse(VerifyPlayPurchaseBody, body);
    return this.billing.verifyPlay(userId, b.productId, b.purchaseToken);
  }

  /** UPI Autopay: amount from the server's product, never the app. Minors are refused by PlatformGuard. */
  @Post("v1/billing/subscriptions")
  @HttpCode(200)
  async createSubscription(@Req() req: HmRequest, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const me = await this.users.getMe(userId);
    return this.billing.createSubscription({ userId, email: me.email, isGuest: me.isGuest }, parse(CreateSubscriptionBody, body).productId);
  }

  @Post("v1/billing/subscriptions/:id/verify")
  @HttpCode(200)
  verifySubscription(@Req() req: HmRequest, @Param("id") id: string, @Body() body: unknown) {
    const { userId } = requireAuth(req);
    const b = parse(VerifyPaymentBody, body);
    return this.billing.verifySubscription(userId, parse(z.uuid(), id), b.paymentId, b.signature);
  }

  @Post("v1/billing/subscriptions/:id/cancel")
  @HttpCode(200)
  cancelSubscription(@Req() req: HmRequest, @Param("id") id: string) {
    return this.billing.cancelSubscription(requireAuth(req).userId, parse(z.uuid(), id));
  }

  /**
   * Razorpay's signed webhook. Three guards before anything is changed: a size cap, the signature (checked by billing),
   * and replay protection. The signature is verified first, so a forged request never touches the event table. Then the
   * `x-razorpay-event-id` is claimed atomically in state "processing": a delivery whose id was already handled is
   * acknowledged with 200, one whose id is being handled right now gets 409 (Razorpay retries), and the first one runs
   * the handler and marks the id done. If the handler fails the claim is released so Razorpay's retry runs it again.
   * The payment and subscription handlers also repeat safely, which stays the second line of defence.
   */
  @Post("v1/webhooks/razorpay")
  @HttpCode(200)
  async webhook(
    @Req() req: HmRequest & { rawBody?: Buffer },
    @Headers(RAZORPAY_SIGNATURE_HEADER) signature: string | undefined,
    @Headers(RAZORPAY_EVENT_ID_HEADER) eventIdHeader?: string,
  ) {
    if (!signature || !req.rawBody) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    if (req.rawBody.length > WEBHOOK_MAX_BODY_BYTES) throw new PayloadTooLargeException();
    const raw = req.rawBody.toString("utf8");
    // Signature first: a forged request is refused here and never touches the event table, so it cannot claim a real id.
    if (!this.billing.verifyWebhookSignature(raw, signature)) throw new DomainError("WEBHOOK_UNAUTHORIZED");
    const eventId = normaliseEventId(eventIdHeader);
    if (!eventId) return this.billing.webhook(raw, signature);

    const claim = await this.webhookEvents.claim(RAZORPAY_SOURCE, eventId);
    if (claim === "done") return { ok: true as const };
    // Another delivery of this event is running right now. A non-2xx answer makes Razorpay retry later, and the retry
    // is acknowledged as handled (or runs, if the first one failed).
    if (claim === "busy") throw new ConflictException("event is being processed");
    try {
      const result = await this.billing.webhook(raw, signature);
      await this.webhookEvents.complete(RAZORPAY_SOURCE, eventId);
      return result;
    } catch (err) {
      // Free the id so Razorpay's retry can run it. If this fails too, the lease expires and the retry takes over.
      await this.webhookEvents.release(RAZORPAY_SOURCE, eventId).catch(() => undefined);
      throw err;
    }
  }

  @Get("v1/me/subscription")
  subscription(@Req() req: HmRequest) {
    return this.billing.subscription(requireAuth(req).userId);
  }

  /** The learner's own refund (7-day rule). Every check is on the server; the app only shows the result. */
  @Post("v1/me/purchases/:id/refund")
  @HttpCode(200)
  selfRefund(@Req() req: HmRequest, @Param("id") id: string) {
    return this.billing.selfRefund(requireAuth(req).userId, parse(z.uuid(), id));
  }

  @Get("v1/me/invoices")
  invoices(@Req() req: HmRequest) {
    return this.billing.myInvoices(requireAuth(req).userId);
  }

  @Get("v1/me/invoices/:id")
  invoice(@Req() req: HmRequest, @Param("id") id: string) {
    return this.billing.myInvoice(requireAuth(req).userId, parse(z.uuid(), id));
  }

  @Post("v1/me/invoices/:id/link")
  @HttpCode(200)
  invoiceLink(@Req() req: HmRequest, @Param("id") id: string) {
    return this.billing.invoiceLink(requireAuth(req).userId, parse(z.uuid(), id));
  }

  /** The owner's receipt as a PDF. Private and never cached. */
  @Get("v1/billing/invoices/:id/pdf")
  async invoicePdf(@Req() req: HmRequest, @Param("id") id: string, @Res({ passthrough: true }) reply: FastifyReply): Promise<Buffer> {
    const { filename, data } = await this.billing.invoicePdf(requireAuth(req).userId, parse(z.uuid(), id));
    void reply
      .type("application/pdf")
      .header("Content-Disposition", `inline; filename="${filename}"`)
      .header("Cache-Control", "no-store, private")
      .header("X-Content-Type-Options", "nosniff");
    return data;
  }

  /** Public: the signed token is the credential. Plain HTML, nothing that can run, never cached or leaked by referrer. */
  @Get("v1/invoices/doc/:token")
  async invoiceDocument(@Param("token") token: string, @Query("format") format: string | undefined, @Res({ passthrough: true }) reply: FastifyReply): Promise<string | Buffer> {
    const t = parse(z.string().min(20).max(400), token);
    const locked = () =>
      void reply
        .header("Cache-Control", "no-store, private")
        .header("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'")
        .header("X-Content-Type-Options", "nosniff")
        .header("Referrer-Policy", "no-referrer")
        .header("X-Robots-Tag", "noindex");
    if (format === "pdf") {
      const { filename, data } = await this.billing.invoicePdfByToken(t);
      locked();
      void reply.type("application/pdf").header("Content-Disposition", `inline; filename="${filename}"`);
      return data;
    }
    const html = await this.billing.invoiceDocument(t);
    locked();
    void reply.type("text/html; charset=utf-8");
    return html;
  }

  @Get("v1/desk/payments")
  desk(@Req() req: HmRequest, @Query() query: unknown) {
    const auth = requireAuth(req);
    if (!["FINANCE", "ADMIN"].some((r) => auth.roles.includes(r as never))) throw new DomainError("FORBIDDEN");
    const q = parse(DeskPaymentsQuery, query);
    return this.billing.desk({ status: q.status ?? null, limit: q.limit });
  }

  @Get("v1/desk/billing/products")
  async deskProducts(@Req() req: HmRequest) {
    const auth = requireAuth(req);
    if (!["FINANCE", "ADMIN"].some((r) => auth.roles.includes(r as never))) throw new DomainError("FORBIDDEN");
    const r = await this.billing.deskProducts();
    return { ...r, items: r.items.map((p) => ({ ...p, updatedAt: p.updatedAt ? p.updatedAt.toISOString() : null, promoEndsAt: p.promoEndsAt ? p.promoEndsAt.toISOString() : null })) };
  }

  @Post("v1/desk/billing/products/:productId")
  @HttpCode(200)
  async updateProduct(@Req() req: HmRequest, @Param("productId") productId: string, @Body() body: unknown) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    const b = parse(UpdateProductBody, body);
    const p = await this.billing.updateProduct({ ...actorOf(req), role: "ADMIN" }, parse(ProductCode, productId), b);
    return { ...p, updatedAt: p.updatedAt ? p.updatedAt.toISOString() : null, promoEndsAt: p.promoEndsAt ? p.promoEndsAt.toISOString() : null };
  }

  @Post("v1/desk/billing/products/:productId/promo")
  @HttpCode(200)
  async setPromo(@Req() req: HmRequest, @Param("productId") productId: string, @Body() body: unknown) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    const b = parse(SetPromoBody, body);
    const p = await this.billing.setPromo({ ...actorOf(req), role: "ADMIN" }, parse(ProductCode, productId), {
      listPricePaise: b.listPricePaise,
      pricePaise: b.pricePaise,
      label: b.label ?? null,
      endsAt: b.endsAt ? new Date(b.endsAt) : null,
      confirm: b.confirm,
    });
    return { ...p, updatedAt: p.updatedAt ? p.updatedAt.toISOString() : null, promoEndsAt: p.promoEndsAt ? p.promoEndsAt.toISOString() : null };
  }

  @Post("v1/desk/billing/products/:productId/promo/end")
  @HttpCode(200)
  async endPromo(@Req() req: HmRequest, @Param("productId") productId: string) {
    const auth = requireAuth(req);
    if (!auth.roles.includes("ADMIN")) throw new DomainError("FORBIDDEN");
    const p = await this.billing.endPromo({ ...actorOf(req), role: "ADMIN" }, parse(ProductCode, productId));
    return { ...p, updatedAt: p.updatedAt ? p.updatedAt.toISOString() : null, promoEndsAt: null };
  }
}
