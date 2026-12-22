// Checks the Razorpay test setup from the environment only: node tools/check-razorpay.mjs
// Reads RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET and (optionally) RAZORPAY_WEBHOOK_SECRET. Writes nothing, prints no secrets.
const { RAZORPAY_KEY_ID: id, RAZORPAY_KEY_SECRET: secret, RAZORPAY_WEBHOOK_SECRET: hook } = process.env;
const fail = (m) => { console.error(`FAIL ${m}`); process.exit(1); };
if (!id || !secret) fail("RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET must be set in the environment (Vercel for the API).");
if (!id.startsWith("rzp_test_")) fail("The key id is not a test key (rzp_test_...). This check only runs in test mode.");
console.log(hook ? "ok   RAZORPAY_WEBHOOK_SECRET is set" : "warn RAZORPAY_WEBHOOK_SECRET is not set: webhooks will be refused");
const auth = Buffer.from(`${id}:${secret}`).toString("base64");
const call = async (path, body) => {
  const res = await fetch(`https://api.razorpay.com/v1${path}`, {
    method: "POST",
    headers: { authorization: `Basic ${auth}`, "content-type": "application/json" },
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok) fail(`${path} answered ${res.status}: ${json?.error?.description ?? "no description"}`);
  return json;
};
const order = await call("/orders", { amount: 100, currency: "INR", receipt: `hm_check_${Date.now().toString(36)}` });
console.log(`ok   test order created (${order.id}, 100 paise)`);
const plan = await call("/plans", { period: "monthly", interval: 1, item: { name: "HeyMey check", amount: 100, currency: "INR" } });
console.log(`ok   test plan created (${plan.id}): Subscriptions are enabled on this account`);
