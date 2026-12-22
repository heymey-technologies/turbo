# Payments in the Google Play build

Founder decision needed (F3 in `README.md`). Until it is made, the Play build sells nothing: buttons answer "Buying is
not open in the Google Play version of HeyMey yet. Everything free keeps working." The sideload APK and the web app keep
Razorpay exactly as today.

## What Google Play requires (as published by mid-2026; re-read before submitting)

1. **Play Billing for digital goods.** An app distributed on Google Play must use Google Play's billing system for
   in-app purchases of digital goods and services: subscriptions, app features, virtual currency, digital content.
   Pro, the Exam Pass and Sparks are all digital goods. Payments policy:
   <https://support.google.com/googleplay/android-developer/answer/9858738>
2. **User choice billing in India.** For users in India, Google offers user choice billing: the app may show an
   alternative billing system (for us, Razorpay) **next to** Google Play Billing, and the user picks. Play Billing
   must still be offered. Google's service fee on a purchase through the alternative system is reduced by 4
   percentage points, and the developer must report each such transaction to Google. It needs enrolment in Play
   Console and the Play Billing Library's user choice billing API. Overview and enrolment: Play Console Help,
   "Understanding user choice billing on Google Play" (we could not confirm the article number offline; search the title),
   developer guide:
   <https://developer.android.com/google/play/billing/alternative>
3. **Service fee.** 15% on subscriptions, and 15% on the first USD 1 million of earnings each year for developers in
   the 15% tier (enrolment needed); otherwise 30%. With user choice billing, 4 points less on alternative-billing
   purchases. <https://support.google.com/googleplay/android-developer/answer/112622>
4. **No steering in the Play build** outside what user choice billing allows: the Play build must not link to
   `heymey.app` checkout or tell people to pay on the website for a lower price.

The Indian Competition Commission's 2022 orders and the later litigation about Google's fees are still moving. Treat
points 2 and 3 as "true as of mid-2026"; read the linked pages again on the day you enrol.

## What the code does now

- `DISTRIBUTION=play` build: the Store and Pro screens buy **one-time products only** through Play Billing
  (`in_app_purchase`, Google's own Flutter plugin). Each purchase carries the HeyMey user id as
  `obfuscatedAccountId`. Auto-renew plans answer "Auto-renew is not available in the Google Play version yet."
  Razorpay never opens in this build. The "Payments are processed by" line says Google Play.
- The app sends the purchase token to `POST /v1/billing/play/verify` (contract `VerifyPlayPurchaseBody`,
  `PlayVerifyResult`). The server:
  1. refuses unless `BILLING_PLAY=true` and a Play service account is configured (`PAYMENTS_NOT_SET_UP`);
  2. refuses recurring, seat-plan and unknown products before calling Google;
  3. asks the Google Play Developer API about the token (`purchases.products.get`);
  4. refuses a token whose account id is not the caller's, or that is cancelled (`ORDER_NOT_FOUND`);
  5. answers `pending` without granting while Play is still collecting a slow payment;
  6. records the purchase as `play:<Google order id>` and grants through the same `grant` path as Razorpay (Sparks by
     order key, Pro time stacking, GST invoice), exactly once;
  7. consumes the purchase after granting, so it can be bought again. A purchase the server never confirms is
     refunded by Google after 3 days, so a failure here never keeps money without a grant.
- The app also re-sends any unfinished purchase Play delivers later (a slow UPI payment, or the app closed mid-way).
  The server answers `already_paid` for repeats.
- Under-18 accounts are refused by `PlatformGuard` (`verifyPlayPurchase` is in the minor-blocked list).
- **The Google adapter is a stub** (`packages/domain/src/modules/billing/infrastructure/play-gateway.ts`). It reports
  "configured" from the env vars, and every call fails, so nothing is granted until it is finished. The file says
  exactly which Google endpoints to call. Finishing it is a bolt for the billing owner once F3 is decided.

Server env names (Vercel only, never in the repo): `BILLING_PLAY` (`false` by default), `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`,
`GOOGLE_PLAY_PACKAGE_NAME`. App build define: `PLAY_BILLING=true` (off by default).

## Not built yet

- Play **subscriptions** (auto-renew on Play). They need Real-time developer notifications (Pub/Sub push to a signed
  endpoint) for renewals, cancellations and refunds.
- **Refunds and chargebacks** made in Play: Google's Voided Purchases API should revoke the grant. Until then, a Play
  refund does not take back Sparks or Pro automatically; Finance would handle it by hand.
- User choice billing (Razorpay as a choice inside the Play build).

## Options for the founder

| Option | What it means | Work |
| --- | --- | --- |
| A. Play Billing only, one-time products (recommended for launch) | Simple, clearly allowed. Same prices as Razorpay; Google keeps 15% | Finish the adapter; create the products in Play Console; turn on `BILLING_PLAY` and build with `PLAY_BILLING=true` |
| B. A plus Play subscriptions | Auto-renew on Play like UPI Autopay on Razorpay | A, plus real-time notifications, voided purchases, subscription verification |
| C. User choice billing (Play Billing plus Razorpay) | Learners choose; Google keeps 11% of Razorpay purchases, plus Razorpay's own fee; monthly reporting to Google | A, plus enrolment, the user choice billing API, and reporting each Razorpay transaction to Google |
| D. Publish on Play with no purchases at first | Everything free in the Play build; buying stays in the sideload and web apps without links to them from the Play build | None (current state) |

Recommended answer: **D at first publish, then A** as soon as the adapter is finished and tested on the internal
track. Revisit C only if the fee difference matters at real volume.
