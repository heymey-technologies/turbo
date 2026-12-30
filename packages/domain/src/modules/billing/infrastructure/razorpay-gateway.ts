import { createHmac, timingSafeEqual } from "node:crypto";
import type { PaymentGateway } from "../application/payments.js";
import { isUnknownId, type GatewaySubscription, type SubscriptionGateway } from "../application/subscription-model.js";

const sameHex = (a: string, b: string) => {
  const x = Buffer.from(a, "utf8");
  const y = Buffer.from(b, "utf8");
  return x.length === y.length && timingSafeEqual(x, y);
};

/** A Razorpay refusal with its own status and description, so logs say why (never contains keys). */
export class RazorpayError extends Error {
  constructor(
    what: string,
    readonly statusCode: number,
    readonly error: { code?: string; description?: string } | undefined,
  ) {
    super(`razorpay ${what} ${statusCode}`);
  }
}

async function refused(what: string, res: Response): Promise<RazorpayError> {
  let error: { code?: string; description?: string } | undefined;
  try {
    error = ((await res.json()) as { error?: { code?: string; description?: string } }).error;
  } catch {
    // Not JSON: the status alone is logged.
  }
  return new RazorpayError(what, res.status, error);
}

/**
 * Razorpay Orders API over fetch (no SDK). The key secret stays on the server. Test keys (rzp_test_...) and live
 * keys work the same way; which one runs is decided only by the environment.
 */
export class RazorpayGateway implements PaymentGateway, SubscriptionGateway {
  constructor(
    private readonly cfg: { keyId?: string | undefined; keySecret?: string | undefined; webhookSecret?: string | undefined; previousWebhookSecret?: string | undefined },
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  get configured() {
    return Boolean(this.cfg.keyId && this.cfg.keySecret);
  }

  get keyId() {
    return this.cfg.keyId ?? "";
  }

  async createOrder(a: { amountPaise: number; receipt: string; notes: Record<string, string> }) {
    const auth = Buffer.from(`${this.cfg.keyId}:${this.cfg.keySecret}`).toString("base64");
    const res = await this.fetcher("https://api.razorpay.com/v1/orders", {
      method: "POST",
      headers: { authorization: `Basic ${auth}`, "content-type": "application/json" },
      body: JSON.stringify({ amount: a.amountPaise, currency: "INR", receipt: a.receipt, notes: a.notes }),
      signal: AbortSignal.timeout(10_000),
    });
    if (!res.ok) throw await refused("orders", res);
    const body = (await res.json()) as { id?: string };
    if (!body.id) throw new Error("razorpay order without id");
    return { id: body.id };
  }

  async fetchOrder(orderId: string) {
    const auth = Buffer.from(`${this.cfg.keyId}:${this.cfg.keySecret}`).toString("base64");
    const get = async <T>(path: string): Promise<T> => {
      const res = await this.fetcher(`https://api.razorpay.com/v1/orders/${encodeURIComponent(orderId)}${path}`, {
        headers: { authorization: `Basic ${auth}` },
        signal: AbortSignal.timeout(8_000),
      });
      if (!res.ok) throw await refused("order lookup", res);
      return (await res.json()) as T;
    };
    const order = await get<{ status?: string; amount?: number; currency?: string }>("");
    const status = order.status === "paid" || order.status === "attempted" ? order.status : "created";
    let paymentId: string | null = null;
    if (status === "paid") {
      const list = await get<{ items?: { id?: string; status?: string }[] }>("/payments");
      paymentId = list.items?.find((p) => p.status === "captured")?.id ?? null;
    }
    return { status, paymentId, amountPaise: order.amount ?? 0, currency: order.currency ?? "" } as const;
  }

  verifyPayment(orderId: string, paymentId: string, signature: string) {
    if (!this.cfg.keySecret) return false;
    const expected = createHmac("sha256", this.cfg.keySecret).update(`${orderId}|${paymentId}`).digest("hex");
    return sameHex(expected, signature);
  }

  verifyWebhook(rawBody: string, signature: string) {
    // After a rotation Razorpay still signs retries of older events with the old secret.
    return [this.cfg.webhookSecret, this.cfg.previousWebhookSecret].some(
      (secret) => !!secret && sameHex(createHmac("sha256", secret).update(rawBody).digest("hex"), signature),
    );
  }

  // ---- Subscriptions (UPI Autopay / card mandate). Plans are created on first use; the amount is the server's price.

  private async call<T>(method: "GET" | "POST", path: string, body?: unknown): Promise<T> {
    const auth = Buffer.from(`${this.cfg.keyId}:${this.cfg.keySecret}`).toString("base64");
    const res = await this.fetcher(`https://api.razorpay.com/v1${path}`, {
      method,
      headers: { authorization: `Basic ${auth}`, ...(body ? { "content-type": "application/json" } : {}) },
      ...(body ? { body: JSON.stringify(body) } : {}),
      signal: AbortSignal.timeout(10_000),
    });
    if (!res.ok) throw await refused(path.split("/")[1] ?? "call", res);
    return (await res.json()) as T;
  }

  async createPlan(a: { period: "monthly" | "yearly"; interval: number; amountPaise: number; name: string; description: string }) {
    const r = await this.call<{ id?: string }>("POST", "/plans", {
      period: a.period,
      interval: a.interval,
      item: { name: a.name, amount: a.amountPaise, currency: "INR", description: a.description },
    });
    if (!r.id) throw new Error("razorpay plan without id");
    return { id: r.id };
  }

  async fetchPlan(id: string) {
    const r = await this.call<{ period?: string; interval?: number; item?: { amount?: number; currency?: string } }>("GET", `/plans/${encodeURIComponent(id)}`);
    return { period: r.period ?? "", interval: r.interval ?? 0, amountPaise: r.item?.amount ?? 0, currency: r.item?.currency ?? "" };
  }

  async paidInvoices(subscriptionId: string) {
    // 100 is Razorpay's page limit and more than one mandate can have (60 monthly charges).
    const r = await this.call<{ items?: { status?: string; payment_id?: string | null; billing_end?: number | null; paid_at?: number | null }[] }>(
      "GET",
      `/invoices?subscription_id=${encodeURIComponent(subscriptionId)}&count=100`,
    );
    return (r.items ?? [])
      .filter((i) => i.status === "paid" && i.payment_id)
      .sort((a, b) => (a.paid_at ?? 0) - (b.paid_at ?? 0))
      .map((i) => ({ paymentId: i.payment_id as string, cycleEnd: fromUnix(i.billing_end) }));
  }

  async subscriptionOfInvoice(invoiceId: string) {
    try {
      return (await this.call<{ subscription_id?: string | null }>("GET", `/invoices/${encodeURIComponent(invoiceId)}`)).subscription_id ?? null;
    } catch (e) {
      if (isUnknownId(e)) return null;
      throw e;
    }
  }

  async createSubscription(a: { planId: string; totalCount: number; notes: Record<string, string>; notifyEmail: string }) {
    const r = await this.call<{ id?: string }>("POST", "/subscriptions", {
      plan_id: a.planId,
      total_count: a.totalCount,
      customer_notify: 1,
      notes: a.notes,
      notify_info: { notify_email: a.notifyEmail },
    });
    if (!r.id) throw new Error("razorpay subscription without id");
    return { id: r.id };
  }

  async fetchSubscription(id: string): Promise<GatewaySubscription> {
    return subView(await this.call("GET", `/subscriptions/${encodeURIComponent(id)}`));
  }

  async cancelSubscription(id: string, atCycleEnd: boolean): Promise<GatewaySubscription> {
    return subView(await this.call("POST", `/subscriptions/${encodeURIComponent(id)}/cancel`, { cancel_at_cycle_end: atCycleEnd ? 1 : 0 }));
  }

  async fetchPayment(paymentId: string) {
    const r = await this.call<{ status?: string; amount?: number; currency?: string; method?: string }>("GET", `/payments/${encodeURIComponent(paymentId)}`);
    return { status: r.status ?? "", amountPaise: r.amount ?? 0, currency: r.currency ?? "", method: r.method ?? null };
  }

  /** Refund through Razorpay (server side only). The refund then arrives again as a webhook, which marks the purchase refunded. */
  async refundPayment(a: { paymentId: string; amountPaise: number; notes: Record<string, string> }) {
    const r = await this.call<{ id?: string; status?: string }>("POST", `/payments/${encodeURIComponent(a.paymentId)}/refund`, {
      amount: a.amountPaise,
      speed: "normal",
      notes: a.notes,
    });
    if (!r.id) throw new Error("razorpay refund without id");
    return { id: r.id, status: r.status ?? "created" };
  }

  verifySubscriptionPayment(subscriptionId: string, paymentId: string, signature: string) {
    if (!this.cfg.keySecret) return false;
    const expected = createHmac("sha256", this.cfg.keySecret).update(`${paymentId}|${subscriptionId}`).digest("hex");
    return sameHex(expected, signature);
  }
}

const fromUnix = (n: unknown) => (typeof n === "number" && n > 0 ? new Date(n * 1000) : null);
const subView = (r: { status?: string; current_end?: number; charge_at?: number }): GatewaySubscription => ({
  status: r.status ?? "",
  currentEnd: fromUnix(r.current_end),
  chargeAt: fromUnix(r.charge_at),
});
