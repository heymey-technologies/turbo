// r24 Razorpay end to end over HTTP on REAL Postgres (Testcontainers): orders, subscriptions, signed webhooks,
// idempotency, entitlements, receipts and refunds. Razorpay itself is a local fake: no network, dummy keys only.
import { createHmac, randomUUID } from "node:crypto";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { startPostgres, type StartedDb } from "@heymey/testing";
import { CATALOGUE, RECURRING_SEED } from "@heymey/domain/modules/billing";
import { seeder } from "../../../../packages/db/prisma/seed/catalog.js";
import { createApiApp } from "../../src/bootstrap.js";
import { captureMailQueue } from "../support/mail.js";
import { setTestEnv } from "../support/env.js";

const KEY_SECRET = ["test", "only", "key", randomUUID()].join("-");
const WEBHOOK_SECRET = ["test", "only", "hook", randomUUID()].join("-");

let pg: StartedDb;
let app: NestFastifyApplication;
let prisma: PrismaClient;
let otpQueue: ReturnType<typeof captureMailQueue>;
let clientIp = "198.51.100.1";
let ipSeq = 1;
let seq = 0;
const rzpCalls: { method: string; path: string; body: Record<string, unknown> | null }[] = [];
const rzpPayments = new Map<string, { status: string; amount: number; currency: string }>();

type Res = { statusCode: number; json: () => any }; // eslint-disable-line @typescript-eslint/no-explicit-any

async function call(
  method: string,
  url: string,
  opts: { body?: unknown; token?: string; raw?: string; headers?: Record<string, string> } = {},
): Promise<Res> {
  const headers: Record<string, string> = { "x-forwarded-for": clientIp, ...opts.headers };
  if (opts.token) headers.authorization = `Bearer ${opts.token}`;
  if (method !== "GET") headers["idempotency-key"] ??= randomUUID();
  if (opts.raw !== undefined) headers["content-type"] = "application/json";
  const res = await app
    .getHttpAdapter()
    .getInstance()
    .inject({
      method: method as "GET",
      url,
      headers,
      ...(opts.raw !== undefined
        ? { payload: opts.raw }
        : opts.body !== undefined
          ? { payload: opts.body as object }
          : {}),
    });
  return { statusCode: res.statusCode, json: () => res.json() };
}

async function signIn(email: string): Promise<{ token: string; userId: string }> {
  expect((await call("POST", "/v1/auth/otp/request", { body: { email } })).statusCode).toBe(200);
  const jobs = (await otpQueue.getJobs()).filter((j) => j.data.to === email).sort((a, b) => b.timestamp - a.timestamp);
  const res = await call("POST", "/v1/auth/otp/verify", {
    body: { email, code: jobs[0]!.data.code, deviceId: randomUUID(), platform: "android" },
  });
  expect(res.statusCode).toBe(200);
  const body = res.json();
  const token = body.tokens.accessToken as string;
  // Paying needs the 18+ check (DPDP: no under-18 accounts before guardian consent).
  const profile = {
    dateOfBirth: "1998-06-15",
    qualification: "degree",
    community: "BC",
    pstm: false,
    specialCategories: [],
  };
  expect((await call("PUT", "/v1/me/profile", { token, body: profile })).statusCode).toBe(200);
  return { token, userId: (await call("GET", "/v1/me", { token })).json().id as string };
}

const sign = (raw: string, secret = WEBHOOK_SECRET) => createHmac("sha256", secret).update(raw).digest("hex");
const webhook = (event: unknown, signature?: string) => {
  const raw = JSON.stringify(event);
  return call("POST", "/v1/webhooks/razorpay", { raw, headers: { "x-razorpay-signature": signature ?? sign(raw) } });
};

/** A minimal Razorpay API: orders, plans, subscriptions, payments. Anything else is a test failure. */
function fakeRazorpay(next: typeof fetch): typeof fetch {
  return (async (input: unknown, init?: { method?: string; body?: string }) => {
    const url = String(input);
    if (!url.startsWith("https://api.razorpay.com/v1")) return next(input as string, init as RequestInit);
    const path = url.slice("https://api.razorpay.com/v1".length);
    const body = init?.body ? (JSON.parse(init.body) as Record<string, unknown>) : null;
    rzpCalls.push({ method: init?.method ?? "GET", path, body });
    const ok = (b: unknown) => new Response(JSON.stringify(b), { status: 200 });
    if (path === "/orders") return ok({ id: `order_e2e${++seq}` });
    if (path === "/plans") return ok({ id: `plan_e2e${++seq}` });
    if (path === "/subscriptions") return ok({ id: `sub_e2e${++seq}`, status: "created" });
    if (/^\/payments\/[^/]+\/refund$/.test(path)) return ok({ id: `rfnd_e2e${++seq}`, status: "processed" });
    const pay = /^\/payments\/([^/]+)$/.exec(path);
    if (pay && rzpPayments.has(pay[1]!)) return ok(rzpPayments.get(pay[1]!));
    const sub = /^\/subscriptions\/([^/]+)$/.exec(path);
    if (sub) return ok({ id: sub[1], status: "active" });
    return new Response("{}", { status: 404 });
  }) as typeof fetch;
}

beforeAll(async () => {
  pg = await startPostgres();
  prisma = createPrismaClient(pg.url);
  await seeder.run(prisma);
  for (const p of [...CATALOGUE, ...RECURRING_SEED]) {
    const { razorpayPlanId: _ignored, ...row } = p as typeof p & { razorpayPlanId?: string | null };
    await prisma.product.upsert({ where: { id: p.id }, update: {}, create: row as never });
  }
  setTestEnv({ DATABASE_URL: pg.url });
  Object.assign(process.env, {
    RAZORPAY_KEY_ID: "rzp_test_r24dummy",
    RAZORPAY_KEY_SECRET: KEY_SECRET,
    RAZORPAY_WEBHOOK_SECRET: WEBHOOK_SECRET,
    BILLING_LIVE: "false",
    INVOICE_LINK_SECRET: ["test", "only", "invoice", randomUUID()].join("-"),
  });
  otpQueue = captureMailQueue();
  globalThis.fetch = fakeRazorpay(globalThis.fetch);
  app = await createApiApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
});

afterAll(async () => {
  await otpQueue?.close();
  await app?.close();
  await prisma?.$disconnect();
  await pg?.stop();
});

beforeEach(() => {
  clientIp = `198.51.100.${++ipSeq}`;
});

describe("Razorpay over HTTP (r24)", () => {
  it("a Sparks pack: one ledger row and one invoice however often Razorpay repeats payment.captured; refund reverses both", async () => {
    const { token, userId } = await signIn(`sparks-${randomUUID()}@example.test`);
    const order = await call("POST", "/v1/billing/orders", { token, body: { productId: "sparks_100" } });
    expect(order.statusCode).toBe(200);
    const { orderId, amountPaise, keyId } = order.json();
    expect(amountPaise).toBe(2_900);
    expect(keyId).toBe("rzp_test_r24dummy");
    expect(rzpCalls.find((c) => c.path === "/orders")!.body).toMatchObject({ amount: 2_900, currency: "INR" });

    const captured = {
      event: "payment.captured",
      payload: {
        payment: { entity: { id: "pay_sp1", order_id: orderId, amount: 2_900, currency: "INR", status: "captured" } },
      },
    };
    expect((await webhook(captured)).statusCode).toBe(200);
    expect((await webhook(captured)).statusCode).toBe(200);
    expect((await webhook({ ...captured, event: "order.paid" })).statusCode).toBe(200);

    const ledger = await prisma.sparksLedger.findMany({ where: { userId } });
    expect(ledger.map((l) => [l.delta, l.source])).toEqual([[100, "purchase"]]);
    const purchase = await prisma.purchase.findUniqueOrThrow({ where: { storeTxnId: orderId } });
    expect(purchase).toMatchObject({ status: "paid", paymentId: "pay_sp1", amountPaise: 2_900 });
    const invoices = await prisma.invoice.findMany({ where: { userId } });
    expect(invoices).toHaveLength(1);
    expect(invoices[0]!.totalPaise).toBe(2_900);
    // A receipt, not a tax invoice: no GST anywhere (HeyMey has no GSTIN).
    expect(invoices[0]).toMatchObject({ sellerName: "HeyMey Technologies", sellerGstin: "", sac: "", gstRatePct: 0, cgstPaise: 0, sgstPaise: 0, igstPaise: 0, periodStart: null, periodEnd: null });
    const mine = (await call("GET", "/v1/me/invoices", { token })).json().items;
    expect(mine).toHaveLength(1);
    expect(mine[0]).toMatchObject({ sellerRegistration: "MSME (Udyam) registration: UDYAM-TN-03-0218546", paymentRef: "pay_sp1", refundReceipt: null });

    const refund = {
      event: "refund.processed",
      payload: { payment: { entity: { id: "pay_sp1", order_id: orderId, amount: 2_900, currency: "INR" } } },
    };
    expect((await webhook(refund)).statusCode).toBe(200);
    expect((await webhook(refund)).statusCode).toBe(200);
    const after = await prisma.sparksLedger.findMany({ where: { userId }, orderBy: { id: "asc" } });
    expect(after.map((l) => [l.delta, l.source])).toEqual([
      [100, "purchase"],
      [-100, "reversal"],
    ]);
    expect((await prisma.purchase.findUniqueOrThrow({ where: { storeTxnId: orderId } })).status).toBe("refunded");
    expect(await prisma.creditNote.count({ where: { invoiceId: invoices[0]!.id } })).toBe(1);
  });

  it("a bad or missing signature changes nothing", async () => {
    const { token, userId } = await signIn(`forged-${randomUUID()}@example.test`);
    const { orderId } = (await call("POST", "/v1/billing/orders", { token, body: { productId: "sparks_300" } })).json();
    const forged = {
      event: "payment.captured",
      payload: { payment: { entity: { id: "pay_forged", order_id: orderId, amount: 7_900, currency: "INR" } } },
    };
    expect((await webhook(forged, sign(JSON.stringify(forged), "not_the_webhook_secret"))).statusCode).toBe(401);
    const raw = JSON.stringify(forged);
    expect((await call("POST", "/v1/webhooks/razorpay", { raw })).statusCode).toBe(401);
    expect(await prisma.sparksLedger.count({ where: { userId } })).toBe(0);
    expect((await prisma.purchase.findUniqueOrThrow({ where: { storeTxnId: orderId } })).status).toBe("pending");
  });

  it("a wrong amount is not granted; payment.failed marks the order failed", async () => {
    const { token, userId } = await signIn(`mismatch-${randomUUID()}@example.test`);
    const { orderId } = (await call("POST", "/v1/billing/orders", { token, body: { productId: "sparks_800" } })).json();
    await webhook({
      event: "payment.captured",
      payload: { payment: { entity: { id: "pay_low", order_id: orderId, amount: 100, currency: "INR" } } },
    });
    expect(await prisma.sparksLedger.count({ where: { userId } })).toBe(0);
    await webhook({ event: "payment.failed", payload: { payment: { entity: { id: "pay_low", order_id: orderId } } } });
    expect((await prisma.purchase.findUniqueOrThrow({ where: { storeTxnId: orderId } })).status).toBe("failed");
  });

  it("Pro by UPI Autopay: subscription.charged twice gives one Pro entitlement and one invoice; refund revokes it", async () => {
    const { token, userId } = await signIn(`pro-${randomUUID()}@example.test`);
    const created = await call("POST", "/v1/billing/subscriptions", { token, body: { productId: "pro_sub_1m" } });
    expect(created.statusCode).toBe(200);
    const { subscriptionId, amountPaise, mandateTerms } = created.json();
    expect(mandateTerms).toContain("pre-debit notice");
    expect(rzpCalls.filter((c) => c.path === "/plans").at(-1)!.body).toMatchObject({
      period: "monthly",
      interval: 1,
      item: { amount: amountPaise, currency: "INR" },
    });
    const stored = await prisma.product.findUniqueOrThrow({ where: { id: "pro_sub_1m" } });
    expect(JSON.stringify(stored.razorpayPlans)).toMatch(/"test:[0-9]+":"plan_/);

    const end = Math.floor(Date.now() / 1000) + 30 * 86_400;
    const charged = {
      event: "subscription.charged",
      payload: {
        subscription: { entity: { id: subscriptionId, status: "active", current_end: end, charge_at: end } },
        payment: { entity: { id: "pay_pro1", amount: amountPaise, currency: "INR", status: "captured" } },
      },
    };
    expect((await webhook(charged)).statusCode).toBe(200);
    expect((await webhook(charged)).statusCode).toBe(200);
    // Razorpay also sends payment.captured for the same charge: still one grant.
    expect(
      (
        await webhook({
          event: "payment.captured",
          payload: {
            payment: {
              entity: { id: "pay_pro1", subscription_id: subscriptionId, amount: amountPaise, currency: "INR" },
            },
          },
        })
      ).statusCode,
    ).toBe(200);

    const ents = await prisma.entitlement.findMany({ where: { userId, kind: "pro", revokedAt: null } });
    expect(ents).toHaveLength(1);
    expect(await prisma.invoice.count({ where: { userId } })).toBe(1);
    expect(await prisma.sparksLedger.count({ where: { userId } })).toBe(0); // Pro never pays out Sparks
    const me = (await call("GET", "/v1/me/subscription", { token })).json();
    expect(JSON.stringify(me)).toContain("active");

    await webhook({
      event: "refund.processed",
      payload: { payment: { entity: { id: "pay_pro1", amount: amountPaise, currency: "INR" } } },
    });
    expect(await prisma.entitlement.count({ where: { userId, kind: "pro", revokedAt: null } })).toBe(0);
  });

  it("the learner refunds their first Pro from the app: Razorpay is asked once, Pro ends, a refund receipt exists", async () => {
    const { token, userId } = await signIn(`selfrefund-${randomUUID()}@example.test`);
    const { orderId, amountPaise } = (await call("POST", "/v1/billing/orders", { token, body: { productId: "pro_1m" } })).json();
    await webhook({ event: "payment.captured", payload: { payment: { entity: { id: "pay_sr1", order_id: orderId, amount: amountPaise, currency: "INR", method: "upi" } } } });
    const purchase = await prisma.purchase.findUniqueOrThrow({ where: { storeTxnId: orderId } });
    const mine = (await call("GET", "/v1/me/subscription", { token })).json();
    expect(mine.purchases[0].refund).toMatchObject({ eligible: true });
    const before = rzpCalls.length;
    const res = await call("POST", `/v1/me/purchases/${purchase.id}/refund`, { token });
    expect(res.statusCode).toBe(200);
    expect(res.json()).toMatchObject({ status: "refunded", amountPaise, subscription: { plan: "free" } });
    expect(rzpCalls.slice(before).filter((c) => c.path === "/payments/pay_sr1/refund")).toHaveLength(1);
    expect(await prisma.entitlement.count({ where: { userId, kind: "pro", revokedAt: null } })).toBe(0);
    expect(await prisma.refund.findMany({ where: { purchaseId: purchase.id } })).toMatchObject([{ reason: "self_serve", status: "processed", amountPaise }]);
    const receipt = await prisma.invoice.findUniqueOrThrow({ where: { purchaseId: purchase.id } });
    expect(receipt.paymentMethod).toBe("upi");
    expect(await prisma.creditNote.count({ where: { invoiceId: receipt.id } })).toBe(1);
    const again = await call("POST", `/v1/me/purchases/${purchase.id}/refund`, { token });
    expect(again.statusCode).toBe(409);
  });

  it("checkout verify on the app: a valid subscription signature grants at once, a forged one is refused", async () => {
    const { token, userId } = await signIn(`verify-${randomUUID()}@example.test`);
    const c = (await call("POST", "/v1/billing/subscriptions", { token, body: { productId: "pro_sub_3m" } })).json();
    rzpPayments.set("pay_v1", { status: "captured", amount: c.amountPaise, currency: "INR" });
    const bad = await call("POST", `/v1/billing/subscriptions/${c.id}/verify`, {
      token,
      body: { paymentId: "pay_v1", signature: "0".repeat(64) },
    });
    expect(bad.statusCode).toBe(400);
    const signature = createHmac("sha256", KEY_SECRET).update(`pay_v1|${c.subscriptionId}`).digest("hex");
    const ok = await call("POST", `/v1/billing/subscriptions/${c.id}/verify`, {
      token,
      body: { paymentId: "pay_v1", signature },
    });
    expect(ok.statusCode).toBe(200);
    expect(ok.json().status).toBe("paid");
    expect(await prisma.entitlement.count({ where: { userId, kind: "pro", revokedAt: null } })).toBe(1);
  });
});
