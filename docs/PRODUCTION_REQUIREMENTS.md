# HeyMey: everything needed for a full, proper production launch

Owner: founder. Status: living checklist, kept with the code. Items marked **[you]** need the founder (accounts, money, legal);
**[dev]** is code or configuration the team does; **[test]** is the final testing phase.

## 1. Accounts and services (founder creates; sign-up accepts terms in the founder's name)

| Service | Needed for | Plan note |
| --- | --- | --- |
| **[you]** Vercel (3-4 projects: api, marketing, app, desk) | Hosting | **Move the team to Pro before the first real payment**: Hobby is non-commercial. Region `bom1` for the API. |
| **[you]** Supabase, two projects (staging, production) | Database, Vault, cron, queues | Free tier has **no backups** and pauses when idle. Use Pro for production, or keep the nightly dump to R2 mandatory. |
| **[you]** Razorpay (HeyMey Technologies) | Payments | Test mode now. For live: KYC complete, bank account, webhook configured. No GST registration while under the threshold (2026-12-02). |
| **[you]** Cloudflare R2 | APK downloads, nightly `pg_dump` backups | Separate bucket for backups, no public access. |
| **[you]** Brevo (primary) and Resend (fallback) | Email OTP, receipts | Verify the sending domain: SPF, DKIM, DMARC on heymey.app. |
| **[you]** Firebase (FCM) | Push notifications | `google-services.json` for the Android app; server key in Vercel only. |
| **[you]** Sentry, PostHog, UptimeRobot | Errors, analytics (after consent), uptime | Strip personal data from events. |
| **[you]** Cloudinary, Render | Papers service (already running) | Turn on PDF delivery in Cloudinary; keep the Cloudinary secret on Render only. |
| **[you]** Google Play Console (later) | Play listing | Decide billing approach first (see section 7). |
| (none) | Calendar sync | Not needed: calendar files and the private subscription link (`/v1/calendar/{token}.ics`) work with Google Calendar and any calendar app without OAuth (ADR 0016). |
| **[you]** OpenRouter / Gemini keys | AI doubt help | Budgets set in the AI gateway. |
| (none) | Cam study rooms | Not needed: peer-to-peer WebRTC (at most 6 people) with free public STUN servers, setting `rooms.stun_urls`. Optional TURN server (settings `rooms.turn_url`, `rooms.turn_username`, `rooms.turn_credential`, blank by default) only if some networks cannot connect; a TURN relay is not free, so it is a founder decision (ADR 0016). |

## 2. Secrets and environment variables (only in Vercel, Supabase, GitHub, Render settings; never in git, never in chat)

API (Vercel): `DATABASE_URL` (transaction pooler, 6543, `pgbouncer=true`, `connection_limit=1`, `sslmode=require`), `DIRECT_URL` (session pooler, 5432, `sslmode=require`), JWT keys,
`CORS_ORIGINS`, `EMAIL_PROVIDER` plus Brevo/Resend keys, `RAZORPAY_API_KEY`/`RAZORPAY_SECRET` (or `_KEY_ID`/`_KEY_SECRET`),
`RAZORPAY_WEBHOOK_SECRET`, `BILLING_LIVE` (`false` until the founder switches), `JOBS_SECRET` (32+ chars, same value in Supabase Vault),
`PAPERS_SERVICE_URL`, `PAPERS_SERVICE_SECRET`, `TRUST_PROXY_HOPS` (check on staging; probably `1`), AI keys, FCM credentials.
Staging uses Razorpay **test** keys; production uses live keys only after the go-live checklist below.
Marketing: none secret. App/Desk builds: `API_BASE_URL` (GitHub variable). GitHub secrets: Android keystore (set), Vercel tokens, R2 keys for backups.
Rotate any secret that was ever pasted in a chat or file.

## 3. Database runbook (Supabase SQL editor, in order, staging first, then production after a fresh backup)

1. `01`-`04` base schema and security (already applied)  2. `05_desk_squads_focus`  3. `06_past_papers`  4. `07_v2_platform`
5. `08_exam_tracks`  6. `09_syllabus_v2`  7. `10_dynamic_config`  8. set `JOBS_SECRET` in Vercel and Vault, then `11_cron_jobs` and `12_cron_jobs_more`
9. the final v2 migration (feed, referrals, chat read, exam columns, `leftApp`, billing columns), generated from the Prisma schema diff at the end.
10. `13_invoices`, `14_v2_schema_diff`, then `15_billing_v2` (UPI Autopay `Subscription` table, `Product.razorpayPlanId`, enum values `track_addon` and seat plan `pending`, recurring product rows, `institutions-sweep` schedule). Re-run `12` and `15` after any re-run of `11`.
Then: grant staff roles (`04_grant_staff`), set TOTP for staff, run seeds only on staging. Verify with the smoke tests in section 8.
**Never run a production migration without a fresh backup.** Row-level security stays on for every table; the API connects with the service role.

## 4. Backups, recovery, monitoring

- **[dev]** Nightly `pg_dump` to R2 via GitHub Actions; **[test]** a restore drill must pass before launch; keep 30 daily and 12 monthly dumps.
- **[dev]** UptimeRobot on `/health` for api, app, desk, marketing; Sentry alerts to the founder's email/phone.
- **[dev]** Status of scheduled jobs visible in Desk Ops; alert if a job has not run in 2 expected windows.
- Incident plan: who decides, how to roll back a Vercel deploy (promote previous), how to disable billing (`BILLING_LIVE=false`), how to hide a feed (Desk flag).

## 5. Legal and compliance **[you] with a lawyer**

- Real text for `/privacy`, `/terms`, `/refunds`, `/community-guidelines`, `/rules` (Game Rules & Odds). Today `/privacy` and `/terms` are drafts and `/refunds` does not exist; Razorpay verification and users expect them. Include business name, address, contact email, grievance officer (IT Rules 2021), GST number.
- **DPDP Act:** consent before analytics, notice of purposes, data deletion flow (built), no personal data to AI, under-18 only via guardian consent (Phase 7). Appoint who answers data requests.
- **Consumer rules:** prices are final (no GST: under the threshold, no GSTIN); a receipt for every payment, in the app and by email; no hidden charges, no fake urgency, cancel/stop in one tap; self-serve 7-day refunds as on `/refunds` (decided 2026-12-02).
- **Online Gaming Act 2025:** firewall tests stay green on every change; odds page published and signed off by the founder.
- Past papers: lawyer's answer per exam body on how much may be shown. UPSC, JEE Main and NEET sites block bots, so those papers are added by hand or skipped.
- Trademark/logo, app store policies, accessibility statement.

## 6. Content and data (the real bottleneck)

- Per exam: official syllabus tree, pattern, dates, eligibility (from official notifications only), verified question bank with source, answer-key source and reviewer; a track goes live only with its syllabus and one verified mock.
- Today: TNPSC Group 4 has lessons and questions; 118 shared topics are draft outlines; the other exams show "Syllabus and practice" until content is written and verified in Studio/Review.
- Staff to hire or contract: content writers, reviewers, a moderator, a support agent, Finance. Give each a Desk account with the right role and TOTP.
- Run the papers service on a schedule you control; Ops publishes after checking each paper.

## 7. Money

- Decide and confirm prices (proposal: Pro 1/3/12 months ₹149/₹399/₹999, Exam Pass ₹499, Sparks packs). Edit in Desk → Finance.
- Razorpay go-live: complete KYC, switch to live keys in Vercel production only, set `BILLING_LIVE=true`, create the webhook with its secret (events `payment.captured`, `payment.failed`, `order.paid`, `refund.created`, `refund.processed`, and for auto-renew `subscription.authenticated`, `subscription.activated`, `subscription.charged`, `subscription.pending`, `subscription.halted`, `subscription.cancelled`, `subscription.completed`, `subscription.paused`, `subscription.resumed`), place one real small payment and refund end to end, and one auto-renew subscription, its first charge, and a stop.
- UPI Autopay (Razorpay Subscriptions): ask Razorpay to enable Subscriptions and UPI Autopay / e-mandate on the account (test and live). Plans are created by the API on first sale (no dashboard plans needed) and their ids show in Desk Finance; a price change makes a new plan, running subscriptions keep their price. `billing.autopay_enabled` (Desk setting, default 1) stops new subscriptions. Confirm the auto-renew prices (seeded equal to prepaid Pro: ₹149 a month, ₹399 every 3 months, ₹999 a year) and the refund rule for an auto-renew charge. RBI e-mandate rules: the app shows the mandate terms before Checkout and the pre-debit notice under each plan; Razorpay and the bank send the actual pre-debit notification (check it arrives in test mode).
- Extra-tracks add-on (₹49 a month, seeded switched off): decide whether Pro on tracks 2 and 3 needs it. If yes, switch the `track_addon_1m` product on and set `billing.track_addon_required = 1` together; never one without the other. Today it gates the Pro readiness bars and trend on a non-main track.
- Institute seat plans online: set `institutions.seat_price_paise` (per seat per month, GST included; 0 keeps online purchase off) and, if needed, `institutions.max_checkout_paise` (default ₹5,00,000 per checkout). The invoice is issued to the institution by name; add buyer GSTIN handling with the CA before the first B2B sale.
- Google Play: if the app goes on the Play Store, digital goods need Play's billing rules; decide Play Billing or the alternative-billing programme before the listing. The sideloaded APK and web app use Razorpay.
- Refund rule: partial refunds currently revoke the whole purchase; decide.
- Bookkeeping: GST filing, TDS/TCS handling, settlement reconciliation (a daily reconcile job is being added).

## 8. Quality gates **[test]** (final phase, before anything is pushed)

- Update the ~19 failing widget tests that expect the old onboarding/Me-tab/greeting; regenerate goldens (CI goldens have always been flaky): 100% and 200% text, light and dark, for every new screen.
- Run integration tests against staging Supabase (Testcontainers specs, `*.int.spec.ts`), contract test, firewall check, `pnpm verify`.
- End-to-end on a real Android phone (3 GB RAM budget phone) and the web app: sign-up, OTP, onboarding for a TNPSC and a non-TN exam, Study Map progression, practice, mock, plan, Sunday report, feed (post, like, comment, report, hide in Desk), referrals, rankings, chat, focus with app blocking, camera permission, cam study room with 2 to 6 phones on different networks (camera and mic each off until tapped, leave, report, owner remove and close, Desk close), calendar add and calendar link subscribed in Google Calendar, payment with Razorpay test cards (success, failure, refund via webhook), stall checklist and Desk redeem, update-over-update install with the permanent keystore.
- Load test the API (k6) for sign-in, feed, rankings; check p95 under 500 ms and serverless duration well under the plan limit.
- Security: run the review checklist in `docs/security/plan-v2-review.md`; verify `TRUST_PROXY_HOPS`; test rate limits, IDOR cases, headers; secret scan (gitleaks) on the whole history.
- Accessibility pass: screen reader, 200% text, reduce motion, high contrast.
- APK: build with the permanent keystore, size under 40 MB if possible, test the in-app update prompt.

## 9. Release steps

1. Final tests pass on `dev/v2`. 2. Take a fresh Supabase backup. 3. Run the SQL runbook on staging, smoke test, then production.
4. Push `dev/v2` as PRs by bolt (or one release PR), CI green, merge to `main`. 5. Vercel deploys api, marketing, app, desk; the Android workflow publishes the APK.
6. Founder-run checks: `/health`, sign-in, one payment (test, then live), Desk login with TOTP, a job run in Desk Ops. 7. Announce only after a clean 24 hours.
No deploys during stall hours; critical fixes only, after hours.

## 10. Known open items (tracked)

Guardians and under-18 accounts (Phase 7); institutions and seats (Phase 8); cam study rooms: measure how often phones fail to connect without TURN, and the polling load on Vercel and Supabase (ADR 0016);
Receipt PDF (today a printable HTML page; the browser saves it as PDF); push credentials; iOS (APNs, App Store); remove the old `apps/worker` and Docker files after the jobs are proven;
signed Pro-pack links; glossary and Final Stretch content; the `TRUST_PROXY_HOPS` check; a decision on partial-refund behaviour; humanizer pass on all new copy.
