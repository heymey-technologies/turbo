# Razorpay: from test mode to live

**Status, 30 December 2026: LIVE in production, with real paying customers (D-2026-12-30-01), on Vercel Pro.** Sections 0 to 5 are kept as the
record of the switch and for staging. Section 7 (rollback) applies now.

Owner: Kanakku (billing). Every step marked **Founder** is a founder decision or needs the founder's own accounts.
Nothing here is done by an agent.

## 0. Before anything (Founder)

1. **Razorpay KYC** for HeyMey Technologies is approved and the account is activated for live payments
   (Dashboard > Account & Settings > Activation). Live keys cannot be generated before that.
2. **Settlement bank account** is the company current account; settlement cycle confirmed (Razorpay default is T+2
   working days). Check it under Account & Settings > Bank account.
3. **UPI Autopay / e-mandate** is enabled on the account (Subscriptions needs it; ask Razorpay support if the
   Subscriptions tab shows it as not activated). Without it, Pro auto-renew fails; one-time Pro and Sparks still work.
4. **No GST registration** (founder decision 2026-12-02): HeyMey is under the ₹20 lakh threshold, so payments get a
   plain receipt with the Udyam registration, not a tax invoice (section 4). If yearly turnover nears ₹20 lakh,
   register for GST first and revisit `docs/PRICING.md`.
5. **Vercel plan.** Vercel Hobby is for non-commercial use only. Taking real money on it breaks its terms. Moving the
   team to Vercel Pro before the first live payment is a **founder decision** (CLAUDE.md section 3). Recommended: move.
6. **Public pages** live and linked from the Razorpay website-details form: `https://heymey.app/terms`,
   `https://heymey.app/privacy`, `https://heymey.app/refunds` (refund policy), contact details. Razorpay checks these
   during activation. The refund terms themselves are a founder decision.

## 1. Test mode sign-off (run before switching)

- Unit and integration tests: `pnpm --filter @heymey/domain test` and
  `pnpm --filter @heymey/api test:integration -- billing` (Testcontainers Postgres; Razorpay faked locally).
- Real Razorpay test API, local API and local database:
  1. `pnpm dev` with the **test** keys (`rzp_test_...`) and a local `DATABASE_URL`.
  2. Sign in once as an adult test user and copy the access token.
  3. `E2E_ACCESS_TOKEN=... node tools/razorpay-e2e.mjs` (it refuses `rzp_live_` keys and any non-local database or API).
- Manual, on staging, once: buy a Sparks pack and Pro monthly with Razorpay test cards / the test UPI id
  `success@razorpay`, on Android and on the web app; then refund one payment from Desk Finance. Confirm the
  dashboard's webhook log shows `200` for each delivery.

## 2. Live plans (one per recurring product, per environment)

Plan ids are per Razorpay mode: a test plan does not exist in live mode. Two ways, pick one:

- **Automatic (default).** Leave `RAZORPAY_PLAN_IDS` unset. The first live sale of each recurring product creates its
  plan from the server price and stores it as `live:<planId>` on the product row. Test plans are stored as
  `test:<planId>` and are never reused with live keys, so no clean-up is needed.
- **Pinned.** Create the plans in the live dashboard (Subscriptions > Plans), with exactly the server price and these periods, then set `RAZORPAY_PLAN_IDS` in Vercel production:

  | Product          | Period  | Interval |
  | ---------------- | ------- | -------- |
  | `pro_sub_1m`     | monthly | 1        |
  | `pro_sub_3m`     | monthly | 3        |
  | `pro_sub_12m`    | yearly  | 1        |
  | `track_addon_1m` | monthly | 1        |

  Format: `RAZORPAY_PLAN_IDS=pro_sub_1m=plan_XXXX,pro_sub_3m=plan_YYYY,pro_sub_12m=plan_ZZZZ`. A pinned plan wins over
  the stored one, but only if Razorpay shows it at the price and period on sale; otherwise it is skipped, the sale uses an
  automatic plan, and the audit log gets `billing.pinned_plan_mismatch`. If a price changes in Desk, create a new plan and update this variable (Desk clears only stored plans).

Check product ids against Desk > Finance > Products before pinning.

## 3. Live webhook (Founder, in the live dashboard)

Account & Settings > Webhooks > Add new webhook, **in live mode**:

- URL: `https://api.heymey.app/v1/webhooks/razorpay` (the production API host)
- Secret: a new random value of 32+ characters. Never the test secret.
- Active events (all of these, nothing else needed):
  `payment.captured`, `payment.failed`, `order.paid`, `refund.created`, `refund.processed`,
  `subscription.authenticated`, `subscription.activated`, `subscription.charged`, `subscription.pending`,
  `subscription.halted`, `subscription.cancelled`, `subscription.completed`, `subscription.paused`,
  `subscription.resumed`, `subscription.updated`,
  `payment.dispute.created`, `payment.dispute.won`, `payment.dispute.lost`.
- Alert email: the founder's ops address.

The webhook is the source of truth. Every delivery is verified (HMAC-SHA256 of the raw body) and is idempotent:
a repeated delivery never creates a second ledger row, entitlement or receipt. The nightly `payments-reconcile` job also
asks Razorpay for paid subscription charges whose webhook never arrived and grants them once.

**Changing the secret:** Razorpay signs retries of older events with the old secret. In Vercel production set
`RAZORPAY_WEBHOOK_SECRET_PREVIOUS` to the old value and `RAZORPAY_WEBHOOK_SECRET` to the new one, redeploy, then change the
secret in the Razorpay dashboard. Remove `RAZORPAY_WEBHOOK_SECRET_PREVIOUS` after 2 days and redeploy.

## 4. Receipts and refunds (settings table, editable by Admin; defaults already set)

| Setting                       | Default                                                                  |
| ----------------------------- | ------------------------------------------------------------------------ |
| `billing.seller_name`         | HeyMey Technologies                                                      |
| `billing.seller_registration` | MSME (Udyam) registration: UDYAM-TN-03-0218546                           |
| `billing.support_email`       | support@heymey.app                                                       |
| `billing.price_note`          | the line under prices: the price you see is what you pay                 |
| `billing.refund_window_days`  | 7: days after paying in which a learner can refund from the app          |
| `billing.refund_max_mocks`    | 3: a first Pro is refundable only below this many full mocks since paying |

Every payment gets a receipt (no tax lines), in the app and by email; a full refund gets a refund receipt. A receipt
copies the seller name when issued, so a later change never rewrites an old one. Refunds need no staff: the learner
refunds a first Pro (7 days, fewer than 3 full mocks) in the app. A Sparks pack is delivered at once, so it cannot be
refunded; if the money was taken and the Sparks did not arrive, or it was charged twice, support fixes it or refunds it. A
second payment on a paid order is refunded automatically; Razorpay returns payments that were never captured on its own. Desk Finance
refunds are only for the rest (goodwill keeps Pro until the period ends). A database built before 2 Dec 2026 needs
`infra/supabase/sql/021_receipts_and_prices.sql` once.

## 5. Switch (Founder, Vercel production environment only)

| Variable                  | Test (local, staging) | Live (production)                                  |
| ------------------------- | --------------------- | -------------------------------------------------- |
| `RAZORPAY_KEY_ID`         | `rzp_test_...`        | `rzp_live_...`                                     |
| `RAZORPAY_KEY_SECRET`     | test secret           | live secret                                        |
| `RAZORPAY_WEBHOOK_SECRET` | test webhook secret   | the live webhook secret from section 3             |
| `BILLING_LIVE`            | `false`               | `true`                                             |
| `RAZORPAY_PLAN_IDS`       | unset                 | unset (automatic) or the live plan ids (section 2) |
| `INVOICE_LINK_SECRET`     | any 32+ chars         | a new 32+ character random value                   |

Staging keeps test keys. Live keys exist only in Vercel production; they never go into the repo, `.env` files shared
with agents, or the app (the app only receives the public key id from the API).

Safety: with live keys and `BILLING_LIVE=false`, the API refuses to create orders and subscriptions
(`PAYMENTS_NOT_SET_UP`), so live keys can be set first and checked, then `BILLING_LIVE=true` flips sales on.
Also set the Desk flag `billing.live` to match, so staff screens show the right state.

Redeploy production after changing variables (Vercel applies env changes on the next deployment).

## 6. First live payment

1. Founder buys Pro for 1 month (pay once) with a real UPI id. Check: Desk Finance shows it paid, one receipt with the
   Udyam line arrives by email, the webhook log shows `200`.
2. Refund it from the app (Receipts, Get a refund). Check: purchase refunded, Pro ended, refund receipt emailed, refund
   visible on the dashboard. (A Sparks pack has no refund button in the app.)
3. Subscribe to Pro monthly, then cancel auto-renew in the app. Check: Pro stays until the period end; the dashboard
   shows the subscription cancelled at cycle end.

## 7. Rollback

Set `BILLING_LIVE=false` and redeploy. New orders stop at once; paid purchases, entitlements and mandates are
unchanged, and webhooks keep being processed.
