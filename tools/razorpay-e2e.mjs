#!/usr/bin/env node
// Razorpay end to end in TEST MODE against a local API and a local database (r24).
//
// What it does, with the real Razorpay test API:
//   1. a Sparks pack order through the API (a real Razorpay test order), checked back on Razorpay;
//   2. signed payment.captured / order.paid webhooks, each sent twice -> one purchase, one Sparks ledger row, one invoice;
//   3. a Pro subscription through the API (a real Razorpay plan and subscription), checked back on Razorpay;
//   4. signed subscription.charged + payment.captured for the same charge -> one Pro entitlement, one invoice;
//   5. signed refund.processed -> Sparks reversal row, purchase refunded, one credit note;
//   6. a forged signature -> 401 and no rows;
//   7. cancels the test subscription on Razorpay through the API.
//
// Webhook payloads are signed here with RAZORPAY_WEBHOOK_SECRET (the same secret the API verifies), because a test
// payment cannot be captured without the hosted checkout. Real deliveries from the dashboard are the manual step in
// docs/RAZORPAY_LIVE.md.
//
// Needs (environment only; nothing is printed):
//   RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET, RAZORPAY_WEBHOOK_SECRET  test keys, the same ones the local API runs with
//   E2E_ACCESS_TOKEN   bearer token of an adult test user on the local API (sign in once in the app or with curl)
//   DATABASE_URL       the local database the API uses (must be localhost; never staging or production)
//   E2E_API_URL        default http://localhost:4567
//
// Run: pnpm dev (api against a local Postgres), then `node tools/razorpay-e2e.mjs`.
import { createHmac, randomUUID } from "node:crypto";
import { createRequire } from "node:module";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const env = process.env;
const API = (env.E2E_API_URL ?? "http://localhost:4567").replace(/\/$/, "");

function fail(msg) {
  console.error(`FAIL ${msg}`);
  process.exit(1);
}

export function preflight(e) {
  const keyId = e.RAZORPAY_KEY_ID ?? e.RAZORPAY_API_KEY ?? "";
  const secret = e.RAZORPAY_KEY_SECRET ?? e.RAZORPAY_SECRET ?? "";
  if (keyId.startsWith("rzp_live")) return "refusing: live key. This script runs in test mode only.";
  if (!keyId.startsWith("rzp_test_")) return "RAZORPAY_KEY_ID must be a test key (rzp_test_...)";
  if (!secret) return "RAZORPAY_KEY_SECRET is not set";
  if (!e.RAZORPAY_WEBHOOK_SECRET) return "RAZORPAY_WEBHOOK_SECRET is not set";
  if (!e.E2E_ACCESS_TOKEN) return "E2E_ACCESS_TOKEN is not set (an adult test user's bearer token on the local API)";
  let host = "";
  try {
    host = new URL(e.DATABASE_URL ?? "").hostname;
  } catch {
    return "DATABASE_URL is not set";
  }
  if (!["localhost", "127.0.0.1", "::1", "[::1]"].includes(host))
    return "refusing: DATABASE_URL is not local. Never run this against staging or production.";
  const apiHost = new URL(e.E2E_API_URL ?? "http://localhost:4567").hostname;
  if (!["localhost", "127.0.0.1", "::1", "[::1]"].includes(apiHost)) return "refusing: E2E_API_URL is not local.";
  return null;
}

const sign = (raw) => createHmac("sha256", env.RAZORPAY_WEBHOOK_SECRET).update(raw).digest("hex");
const basic = () =>
  `Basic ${Buffer.from(`${env.RAZORPAY_KEY_ID ?? env.RAZORPAY_API_KEY}:${env.RAZORPAY_KEY_SECRET ?? env.RAZORPAY_SECRET}`).toString("base64")}`;

async function api(method, path, body) {
  const res = await fetch(`${API}${path}`, {
    method,
    headers: {
      authorization: `Bearer ${env.E2E_ACCESS_TOKEN}`,
      ...(method === "GET" ? {} : { "idempotency-key": randomUUID(), "content-type": "application/json" }),
    },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  const text = await res.text();
  if (!res.ok) fail(`${method} ${path} -> ${res.status} ${text.slice(0, 300)}`);
  return text ? JSON.parse(text) : null;
}

async function rzp(path) {
  const res = await fetch(`https://api.razorpay.com/v1${path}`, { headers: { authorization: basic() } });
  if (!res.ok) fail(`Razorpay GET ${path} -> ${res.status}`);
  return res.json();
}

async function hook(event, signature) {
  const raw = JSON.stringify(event);
  const res = await fetch(`${API}/v1/webhooks/razorpay`, {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-razorpay-signature": signature ?? sign(raw),
      "idempotency-key": randomUUID(),
    },
    body: raw,
  });
  return res.status;
}

let passed = 0;
function check(cond, what) {
  if (!cond) fail(what);
  passed++;
  console.log(`ok   ${what}`);
}

async function main() {
  const problem = preflight(env);
  if (problem) fail(problem);

  const require = createRequire(join(root, "apps/api/package.json"));
  const { createPrismaClient } = await import(pathToFileURL(require.resolve("@heymey/db")).href);
  const db = createPrismaClient(env.DATABASE_URL);
  try {
    const me = await api("GET", "/v1/me");
    const userId = me.id;
    const products = await api("GET", "/v1/billing/products");
    check(products.live === false, "billing.live is off on the local API");

    // 1-2. Sparks pack.
    const order = await api("POST", "/v1/billing/orders", { productId: "sparks_100" });
    check(
      order.keyId === (env.RAZORPAY_KEY_ID ?? env.RAZORPAY_API_KEY),
      "the API hands the app the public key id only",
    );
    const remote = await rzp(`/orders/${order.orderId}`);
    check(
      remote.amount === order.amountPaise && remote.currency === "INR",
      `Razorpay test order ${order.orderId} has the server price`,
    );
    const payId = `pay_e2e${Date.now()}`;
    const captured = {
      event: "payment.captured",
      payload: {
        payment: {
          entity: {
            id: payId,
            order_id: order.orderId,
            amount: order.amountPaise,
            currency: "INR",
            status: "captured",
          },
        },
      },
    };
    const forgedStatus = await hook(captured, "0".repeat(64));
    check(forgedStatus === 401, "a forged webhook signature is refused (401)");
    check(
      (await db.purchase.findUnique({ where: { storeTxnId: order.orderId } }))?.status === "pending",
      "the forged webhook changed nothing",
    );
    for (const e of [captured, captured, { ...captured, event: "order.paid" }])
      check((await hook(e)) === 200, `${e.event} acknowledged`);
    const purchase = await db.purchase.findUnique({ where: { storeTxnId: order.orderId } });
    check(purchase?.status === "paid" && purchase.paymentId === payId, "purchase is paid once");
    const ledger = await db.sparksLedger.findMany({ where: { userId, reference: order.orderId } });
    check(
      ledger.length === 1 && ledger[0].delta > 0 && ledger[0].source === "purchase",
      "exactly one Sparks ledger row for three deliveries",
    );
    const invoice = await db.invoice.findUnique({ where: { purchaseId: purchase.id } });
    check(invoice?.totalPaise === order.amountPaise, `one GST invoice ${invoice?.number ?? "-"} for the full amount`);
    check(
      invoice.taxablePaise + invoice.cgstPaise + invoice.sgstPaise + invoice.igstPaise === invoice.totalPaise,
      "invoice tax lines add up to the total",
    );

    // 3-4. Pro subscription.
    const sub = await api("POST", "/v1/billing/subscriptions", { productId: "pro_sub_1m" });
    const remoteSub = await rzp(`/subscriptions/${sub.subscriptionId}`);
    const plan = await rzp(`/plans/${remoteSub.plan_id}`);
    check(
      plan.item.amount === sub.amountPaise && plan.period === "monthly" && plan.interval === 1,
      `Razorpay plan ${plan.id} is monthly at the server price`,
    );
    const subPay = `pay_e2es${Date.now()}`;
    const end = Math.floor(Date.now() / 1000) + 30 * 86_400;
    const charged = {
      event: "subscription.charged",
      payload: {
        subscription: { entity: { id: sub.subscriptionId, status: "active", current_end: end, charge_at: end } },
        payment: { entity: { id: subPay, amount: sub.amountPaise, currency: "INR", status: "captured" } },
      },
    };
    const capturedSub = {
      event: "payment.captured",
      payload: {
        payment: {
          entity: { id: subPay, subscription_id: sub.subscriptionId, amount: sub.amountPaise, currency: "INR" },
        },
      },
    };
    for (const e of [charged, charged, capturedSub]) check((await hook(e)) === 200, `${e.event} acknowledged`);
    const ents = await db.entitlement.findMany({ where: { userId, source: `sub:${subPay}`, revokedAt: null } });
    check(ents.length === 1 && ents[0].kind === "pro", "exactly one Pro entitlement for the charge");
    const subPurchase = await db.purchase.findUnique({ where: { storeTxnId: `sub:${subPay}` } });
    check(
      (await db.invoice.count({ where: { purchaseId: subPurchase.id } })) === 1,
      "exactly one invoice for the charge",
    );

    // 5. Refund of the Sparks pack.
    const refund = {
      event: "refund.processed",
      payload: {
        payment: { entity: { id: payId, order_id: order.orderId, amount: order.amountPaise, currency: "INR" } },
      },
    };
    check((await hook(refund)) === 200 && (await hook(refund)) === 200, "refund.processed acknowledged twice");
    const reversal = await db.sparksLedger.findMany({
      where: { userId, source: "reversal", reference: order.orderId },
    });
    check(reversal.length === 1, "exactly one Sparks reversal row");
    check(
      (await db.purchase.findUnique({ where: { storeTxnId: order.orderId } })).status === "refunded",
      "purchase is refunded",
    );
    check(
      (await db.creditNote.count({ where: { invoiceId: invoice.id } })) === 1,
      "one credit note against the invoice",
    );

    // 7. Clean up the Razorpay test subscription.
    await api("POST", `/v1/billing/subscriptions/${sub.id}/cancel`);
    check(true, "test subscription cancelled through the API");
    console.log(`\n${passed} checks passed.`);
  } finally {
    await db.$disconnect();
  }
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? "").href) {
  main().catch((e) => fail(e instanceof Error ? e.message : String(e)));
}
