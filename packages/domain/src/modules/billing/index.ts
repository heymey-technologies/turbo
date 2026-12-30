/**
 * Public API of the `billing` module. Store receipts, server notifications, entitlements, refunds, gifts, Razorpay.
 * Export use cases and types only. Never export repositories or Prisma models.
 */
export const BillingModule = { name: "billing" } as const;

// ---- BOLT-0010 (practice): Phase 2 entitlement stub (everyone Free). Additive.
import type { EntitlementReader } from "./application/entitlements.js";
export type { Entitlement, EntitlementReader } from "./application/entitlements.js";
export { createEntitlementStub } from "./application/entitlements.js";

// ---- Plan v2 Phase 1: Razorpay payments, real entitlements, Desk Finance.
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, DomainError, type Actor, type Clock, type SettingsPort } from "../../shared/index.js";
import { createSparksWallet, PrismaSparksStore } from "../economy/index.js";
import { isLiveKey } from "./application/payments.js";
import * as payments from "./application/payments.js";
import type { BillingDeps, BillingStore, PaymentGateway, PurchaseStatus } from "./application/payments.js";
import type { ProductDef, ProductPatch, PromoInput } from "./domain/catalogue.js";
import * as invoices from "./application/invoices.js";
import * as subscriptions from "./application/subscriptions.js";
import type { SubscriptionGateway, SubscriptionStore } from "./application/subscriptions.js";
import { PrismaSubscriptionStore } from "./infrastructure/prisma-subscription-store.js";
import type { InvoiceStore } from "./application/invoices.js";
import { PrismaInvoiceStore } from "./infrastructure/prisma-invoice-store.js";
import { PrismaBillingStore } from "./infrastructure/prisma-billing-store.js";
import { RazorpayGateway } from "./infrastructure/razorpay-gateway.js";
import * as play from "./application/play.js";
import * as selfRefund from "./application/self-refund.js";
import type { RefundGateway } from "./application/finance-desk.js";
import type { PlayGateway } from "./application/play.js";
export type { PlayGateway, PlayProductPurchase } from "./application/play.js";
export { PLAY_SOURCE } from "./application/play.js";
export { GooglePlayGateway, googlePlayFromEnv } from "./infrastructure/play-gateway.js";

export type { ReconcileResult } from "./application/payments.js";
export type { BillingStore, EntitlementKind, EntitlementRow, PaymentGateway, PurchaseRow, PurchaseStatus, RefundLog, RefundState, SeatPlanHooks } from "./application/payments.js";
export { selfRefundCheck, type SelfRefundFacts, type SelfRefundCheck } from "./application/self-refund.js";
export { PRE_DEBIT_NOTICE } from "./application/payments.js";
export type { GatewaySubscription, SubscriptionGateway, SubscriptionRow, SubscriptionStore, SubStatus } from "./application/subscriptions.js";
export { SUB_SOURCE } from "./application/subscriptions.js";
export { CATALOGUE, RECURRING_SEED, RECURRING_KINDS, SEAT_PLAN_PRODUCT, isRecurring, planPeriodOf, PRICE_NOTE, DEFAULT_PRO_FEATURES, PRICE_MAX_PAISE, PRICE_MIN_PAISE, effectivePricePaise, promoOf, percentOffOf, perMonthPaise, type PromoInput, type PromoState, type ProductDef, type ProductId, type ProductKind, type ProductPatch } from "./domain/catalogue.js";
export type { InvoiceStore } from "./application/invoices.js";
export * from "./domain/invoice.js";
export { RazorpayGateway } from "./infrastructure/razorpay-gateway.js";

const CATALOGUE_CACHE_MS = 60_000;

export interface BillingApi extends EntitlementReader {
  products(): ReturnType<typeof payments.listProducts>;
  deskProducts(): ReturnType<typeof payments.deskProducts>;
  updateProduct(actor: Actor, id: string, patch: ProductPatch): ReturnType<typeof payments.updateProduct>;
  setPromo(actor: Actor, id: string, input: PromoInput): ReturnType<typeof payments.setPromo>;
  endPromo(actor: Actor, id: string): ReturnType<typeof payments.endPromo>;
  createOrder(user: { userId: string; email: string | null; isGuest: boolean }, productId: string): ReturnType<typeof payments.createOrder>;
  verify(userId: string, orderId: string, paymentId: string, signature: string): ReturnType<typeof payments.verifyPayment>;
  /** True when the signature matches the raw body. Checked before an event id is claimed, so a forgery cannot burn one. */
  verifyWebhookSignature(rawBody: string, signature: string): boolean;
  webhook(rawBody: string, signature: string): Promise<{ ok: true }>;
  subscription(userId: string): ReturnType<typeof payments.mySubscription>;
  isPro(userId: string): Promise<boolean>;
  /** Institute seat: Pro until `endsAt`, source `seat:<seatId>`. Idempotent. Called by institutions only. */
  grantSeat(g: { userId: string; seatId: string; endsAt: Date }): Promise<void>;
  /** Ends the Pro of `seat:<seatId>`. Idempotent. */
  revokeSeat(seatId: string): Promise<void>;
  desk(f: { status: PurchaseStatus | null; limit: number }): ReturnType<typeof payments.deskPayments>;
  /** Payment receipts (read side). Issuing happens inside the paid and refund paths. */
  myInvoices(userId: string): ReturnType<typeof invoices.listMyInvoices>;
  myInvoice(userId: string, id: string): ReturnType<typeof invoices.getMyInvoice>;
  /** The receipt as a PDF; owner only. */
  invoicePdf(userId: string, id: string): ReturnType<typeof invoices.invoicePdf>;
  /** Short-lived signed path to the printable page; the caller prefixes its API base URL. */
  invoiceLink(userId: string, id: string): ReturnType<typeof invoices.invoiceLink>;
  /** The printable page for a link token (no bearer token; the signature is the credential). */
  invoiceDocument(token: string): Promise<string>;
  /** The receipt PDF for a link token (the app opens it in the browser). */
  invoicePdfByToken(token: string): ReturnType<typeof invoices.pdfByToken>;
  /** The learner's own full refund within the 7-day rule (self-refund.ts). */
  selfRefund(userId: string, purchaseId: string): ReturnType<typeof selfRefund.requestSelfRefund>;
  /** Job `payments-reconcile`: settle purchases stuck pending by asking Razorpay (see payments.reconcilePending). */
  reconcile(opts: { olderThanMs: number; limit: number; deadline: () => boolean }): Promise<payments.ReconcileResult & { subsSynced: number; subErrors: number }>;
  /** Pro features on a track: the main one needs Pro; tracks 2 and 3 also need the add-on once it is required. */
  proForTrack(userId: string, isMain: boolean): Promise<boolean>;
  // ---- UPI Autopay subscriptions
  createSubscription(user: { userId: string; email: string | null; isGuest: boolean }, productId: string): ReturnType<typeof subscriptions.createSubscription>;
  verifySubscription(userId: string, id: string, paymentId: string, signature: string): ReturnType<typeof subscriptions.verifySubscription>;
  cancelSubscription(userId: string, id: string): ReturnType<typeof subscriptions.cancelSubscription>;
  /** Account deletion: stop every mandate at once. Throws while one may still charge, so the account stays due. */
  cancelAllSubscriptions(userId: string): Promise<number>;
  // ---- Institute seat plans (institutions calls these through the composition root)
  createSeatOrder(a: { userId: string; email: string | null; institutionId: string; amountPaise: number; description: string }): ReturnType<typeof payments.createSeatOrder>;
  setSeatPlanHooks(h: payments.SeatPlanHooks): void;
  // ---- Google Play Billing (Play Store build). Off unless BILLING_PLAY=true and a Play service account is set.
  verifyPlay(userId: string, productId: string, purchaseToken: string): ReturnType<typeof play.verifyPlayPurchase>;
}

export function createBilling(
  deps: ({ prisma: PrismaClient } | { store: BillingStore; sparks: BillingDeps["sparks"] }) & {
    gateway: PaymentGateway;
    audit: BillingDeps["audit"];
    clock: Clock;
    live: boolean;
    examDateOf?: (userId: string) => Promise<Date | null>;
    settings?: SettingsPort;
    /** Memory mode only; Prisma mode builds its own invoice store. */
    invoiceStore?: InvoiceStore;
    /** Secret for invoice links (INVOICE_LINK_SECRET). Without it, links are refused. */
    invoiceLinkSecret?: string;
    /** Emails each new receipt to the buyer. */
    mailer?: invoices.InvoiceDeps["mailer"];
    /** Defaults to `gateway` when it can refund (RazorpayGateway can). */
    refunds?: RefundGateway;
    /** Memory mode only; Prisma mode uses the Refund table. */
    refundLog?: payments.RefundLog;
    /** Mock tests started since a moment, from Exam Hall (wired by the composition root). Absent: Pro self-refunds are off. */
    mocksSince?: (userId: string, since: Date) => Promise<number>;
    /** Memory mode only; Prisma mode builds its own. */
    subs?: SubscriptionStore;
    /** Defaults to `gateway` when it speaks the Subscriptions API (RazorpayGateway does). */
    subGateway?: SubscriptionGateway;
    /** Google Play Developer API (Play Store build). Absent: Play purchases answer PAYMENTS_NOT_SET_UP. */
    play?: PlayGateway;
    /** BILLING_PLAY=true. The founder's switch; off by default. */
    playEnabled?: boolean;
    /** RAZORPAY_PLAN_IDS parsed by `planIdsFromEnv`. */
    planIds?: Record<string, string>;
  },
): BillingApi {
  const store = "prisma" in deps ? new PrismaBillingStore(deps.prisma) : deps.store;
  // One read per instance per minute; a Desk edit on this instance drops it at once, other instances within a minute.
  let cache: { at: number; rows: ProductDef[] } | null = null;
  const catalogue: BillingDeps["catalogue"] = {
    all: async () => {
      const now = deps.clock.now().getTime();
      if (!cache || now - cache.at >= CATALOGUE_CACHE_MS) cache = { at: now, rows: await store.products() };
      return cache.rows;
    },
    invalidate: () => void (cache = null),
  };
  const invoiceStore = "prisma" in deps ? new PrismaInvoiceStore(deps.prisma) : deps.invoiceStore;
  const invoicing: invoices.InvoiceDeps | undefined = invoiceStore
    ? { invoices: invoiceStore, settings: deps.settings ?? codeDefaults, clock: deps.clock, linkSecret: deps.invoiceLinkSecret, testMode: !isLiveKey(deps.gateway.keyId), ...(deps.mailer ? { mailer: deps.mailer } : {}) }
    : undefined;
  const need = () => {
    if (!invoicing) throw new Error("invoices are not configured");
    return invoicing;
  };
  const d: BillingDeps = {
    invoicing,
    store,
    catalogue,
    settings: deps.settings ?? codeDefaults,
    sparks: "prisma" in deps ? createSparksWallet(new PrismaSparksStore(deps.prisma)) : deps.sparks,
    gateway: deps.gateway,
    audit: deps.audit,
    clock: deps.clock,
    live: deps.live,
    ...(deps.planIds ? { planIds: deps.planIds } : {}),
    examDateOf: deps.examDateOf ?? (async () => null),
    subs: "prisma" in deps ? new PrismaSubscriptionStore(deps.prisma) : deps.subs,
    subGateway: deps.subGateway ?? (deps.gateway instanceof RazorpayGateway ? deps.gateway : undefined),
    refunds: deps.refunds ?? (deps.gateway instanceof RazorpayGateway ? deps.gateway : undefined),
    refundLog: "prisma" in deps ? new PrismaFinanceStore(deps.prisma) : deps.refundLog,
    ...(deps.mocksSince ? { mocksSince: deps.mocksSince } : {}),
  };
  d.refundStatesOf = (rows) => selfRefund.refundStates(d, rows);
  return {
    products: () => payments.listProducts(d),
    deskProducts: () => payments.deskProducts(d),
    updateProduct: (actor, id, patch) => payments.updateProduct(d, actor, id, patch),
    setPromo: (actor, id, input) => payments.setPromo(d, actor, id, input),
    endPromo: (actor, id) => payments.endPromo(d, actor, id),
    createOrder: (user, productId) => payments.createOrder(d, user, productId),
    verify: (userId, orderId, paymentId, signature) => payments.verifyPayment(d, userId, orderId, paymentId, signature),
    verifyWebhookSignature: (raw, sig) => d.gateway.verifyWebhook(raw, sig),
    webhook: (raw, sig) =>
      payments.handleWebhook(d, raw, sig, {
        event: (e) => subscriptions.handleSubscriptionEvent(d, e),
        payment: (p) => subscriptions.handleSubscriptionPayment(d, p),
        refundedCharge: (p) => subscriptions.recordRefundedCharge(d, p),
        cancelAll: (userId) => subscriptions.cancelAllFor(d, userId),
      }),
    subscription: (userId) => payments.mySubscription(d, userId),
    entitlementOf: (userId) => payments.entitlementOf(d, userId),
    isPro: async (userId) => (await payments.entitlementOf(d, userId)) === "pro",
    grantSeat: (g) => payments.grantSeat(d, g),
    revokeSeat: (seatId) => payments.revokeSeat(d, seatId),
    desk: (f) => payments.deskPayments(d, f),
    myInvoices: (u) => invoices.listMyInvoices(need(), u),
    myInvoice: (u, id) => invoices.getMyInvoice(need(), u, id),
    invoicePdf: (u, id) => invoices.invoicePdf(need(), u, id),
    invoiceLink: (u, id) => invoices.invoiceLink(need(), u, id),
    invoiceDocument: (t) => invoices.renderByToken(need(), t),
    invoicePdfByToken: (t) => invoices.pdfByToken(need(), t),
    selfRefund: (u, id) => selfRefund.requestSelfRefund(d, u, id),
    reconcile: async (o) => {
      const r = await payments.reconcilePending(d, o);
      const s = await subscriptions.reconcileSubscriptions(d, { limit: o.limit, deadline: o.deadline });
      return { ...r, paid: r.paid + s.paid, done: r.done && s.done, subsSynced: s.synced, subErrors: s.errors };
    },
    proForTrack: (u, isMain) => payments.proForTrack(d, u, isMain),
    createSubscription: (user, productId) => subscriptions.createSubscription(d, user, productId),
    verifySubscription: (u, id, p, s) => subscriptions.verifySubscription(d, u, id, p, s),
    cancelSubscription: (u, id) => subscriptions.cancelSubscription(d, u, id),
    cancelAllSubscriptions: (u) => subscriptions.cancelAllForDeletion(d, u),
    createSeatOrder: (a) => payments.createSeatOrder(d, a),
    setSeatPlanHooks: (h) => void (d.seatPlans = h),
    verifyPlay: (u, productId, token) => play.verifyPlayPurchase(d, { gateway: deps.play, enabled: deps.playEnabled ?? false }, u, productId, token),
  };
}

/** Razorpay keys from the environment. Accepts the founder's names (RAZORPAY_API_KEY / RAZORPAY_SECRET) too. */
export function razorpayFromEnv(env: Record<string, string | undefined>): RazorpayGateway {
  // A pasted secret often carries a trailing newline, a space or quotes; Razorpay then answers 401. Clean them.
  const clean = (v: string | undefined): string | undefined => {
    const t = v?.trim().replace(/^["']|["']$/g, "").trim();
    return t ? t : undefined;
  };
  const keyId = clean(env.RAZORPAY_KEY_ID) ?? clean(env.RAZORPAY_API_KEY);
  const keySecret = clean(env.RAZORPAY_KEY_SECRET) ?? clean(env.RAZORPAY_SECRET);
  // Safe to log: the public key id prefix and the lengths. Never the secret itself.
  console.info(
    `razorpay config keyId=${keyId ? `${keyId.slice(0, 12)}... (${keyId.length})` : "missing"} secretLength=${keySecret?.length ?? 0} webhook=${clean(env.RAZORPAY_WEBHOOK_SECRET) ? "set" : "missing"} previousWebhook=${clean(env.RAZORPAY_WEBHOOK_SECRET_PREVIOUS) ? "set" : "none"}`,
  );
  return new RazorpayGateway({ keyId, keySecret, webhookSecret: clean(env.RAZORPAY_WEBHOOK_SECRET), previousWebhookSecret: clean(env.RAZORPAY_WEBHOOK_SECRET_PREVIOUS) });
}
/** RAZORPAY_PLAN_IDS="pro_sub_1m=plan_A,pro_sub_3m=plan_B": Razorpay plan per recurring product for this environment. */
export function planIdsFromEnv(raw: string | undefined): Record<string, string> {
  const out: Record<string, string> = {};
  for (const pair of (raw ?? "").split(",")) {
    const [k, v] = pair.split("=").map((x) => x.trim());
    if (k && v && /^plan_[A-Za-z0-9]+$/.test(v)) out[k] = v;
  }
  return out;
}
export * from "./infrastructure/growth-reads.js";

// ---- r22 Desk Finance: payments, detail, refunds, revenue, attention, reconciliation, CSV.
import * as finance from "./application/finance-desk.js";
import { PrismaFinanceStore } from "./infrastructure/prisma-finance-store.js";
export type { FinancePaymentRow, FinanceDetail, FinanceListFilter, AttentionRow, ReconciliationReport, RefundReason } from "./application/finance-desk.js";
export { REFUND_REASONS, refundDecision, reconcile, summarizeRevenue, paymentsCsv } from "./application/finance-desk.js";

export interface FinanceDeskApi {
  list(f: finance.FinanceListFilter): Promise<{ items: finance.FinancePaymentRow[]; nextBefore: string | null }>;
  detail(purchaseId: string): Promise<finance.FinanceDetail>;
  refund(
    actor: Actor,
    actorIsAdmin: boolean,
    input: { purchaseId: string; amountPaise: number | null; reason: (typeof finance.REFUND_REASONS)[number]; note: string },
  ): ReturnType<typeof finance.requestRefund>;
  summary(from: Date, to: Date): Promise<ReturnType<typeof finance.summarizeRevenue>>;
  attention(): Promise<finance.AttentionRow[]>;
  reconciliation(from: Date, to: Date): Promise<finance.ReconciliationReport>;
  /** CSV of paid and refunded payments in the range. The caller audits the export. */
  exportCsv(from: Date, to: Date): Promise<{ csv: string; rows: number }>;
}

export function createFinanceDesk(deps: {
  prisma?: PrismaClient;
  store?: finance.FinanceStore;
  gateway: finance.RefundGateway;
  audit: finance.FinanceDeps["audit"];
  clock: Clock;
}): FinanceDeskApi {
  const store = deps.store ?? new PrismaFinanceStore(deps.prisma as PrismaClient);
  const d: finance.FinanceDeps = { store, gateway: deps.gateway, audit: deps.audit, now: () => deps.clock.now() };
  return {
    list: async (f) => {
      const rows = await store.list(f);
      const items = rows.slice(0, f.limit);
      return { items, nextBefore: rows.length > f.limit ? (items.at(-1)?.id ?? null) : null };
    },
    detail: async (id) => {
      const x = await store.detail(id);
      if (!x) throw new DomainError("PAYMENT_NOT_FOUND");
      return x;
    },
    refund: (actor, isAdmin, input) => finance.requestRefund(d, actor, input, isAdmin),
    summary: async (from, to) => finance.summarizeRevenue(await store.paidBetween(from, to)),
    attention: async () => {
      const rows = await store.attention(deps.clock.now());
      return rows.sort((a, b) => b.at.getTime() - a.at.getTime());
    },
    reconciliation: async (from, to) => finance.reconcile(await store.reconcileRows(from, to), deps.clock.now()),
    exportCsv: async (from, to) => {
      const rows = await store.paidBetween(from, to);
      return { csv: finance.paymentsCsv(rows), rows: rows.length };
    },
  };
}

// ---- R31 Free vs Pro limits (pure policy).
export {
  DEFAULT_LIMIT_POLICY,
  LIMIT_SETTING_KEYS,
  buildLimits,
  limitReachedError,
  limitTrendWeeks,
  loadLimitPolicy,
  mistakesVisible,
  nextIstMonthStart,
  practiceDailyLimit,
  trackLimit,
} from "./domain/limits.js";
export type { FeatureLimit, LimitFeature, LimitPolicy, LimitUsage, LimitsView, ProOnlyFeature } from "./domain/limits.js";
export { createLimitsService } from "./application/limits-service.js";
export type { LimitsPorts, LimitsService } from "./application/limits-service.js";

