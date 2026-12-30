# R24 → production checklist (founder)

Do the steps in order and tick each one. This file is git-ignored because it holds secrets.
Values you must paste yourself are marked PASTE.

## 0. One command first: regenerate the Dart client (Docker running)

```bash
cd /d/hellomey/wt-24-papers-auto
git pull
corepack pnpm -s --filter @heymey/contracts run codegen
node tools/dart-api-codegen.mjs
node tools/dart-api-nullable-fix.mjs
git add -A dart/hm_api packages/contracts && git commit -m "chore(api): regenerate Dart client" && git push
```

Tell Claude "pushed". Claude merges PR #120 when CI is green, then opens the release PR from dev to main. Do not merge it yet.

## 1. Accounts and keys

1. (Removed: the Supabase backup project, D-2026-12-29-02.)
2. **Firebase project "HeyMey"**:
   - Android app with package `app.heymey.heymey_mobile`. Download `google-services.json` and give it to Claude.
   - Web app. Give its config block to Claude.
   - Project settings → Service accounts → Generate new private key (JSON).
3. **Google Cloud** (the same project), APIs & Services:
   - OAuth consent screen: External, name HeyMey.
   - Credentials → OAuth client "Web application", JS origin `https://app.heymey.app`.
   - Credentials → OAuth client "Android", package `app.heymey.heymey_mobile`, SHA-1 of the release keystore. Get the SHA-1 and SHA-256 with:
     `keytool -list -v -keystore <release.jks> -alias <alias>`
4. **Brevo:**
   - Senders & Domains → add `heymey.app` and its DNS records, and the sender `notifications@heymey.app`.
   - SMTP & API → API Keys → Generate.
5. **Gmail heymeyapp@gmail.com:** Security → 2-Step Verification ON → App passwords → "HeyMey" (16 characters).

## 2. Supabase SQL (production project, SQL editor, one file per Run)

Before you start:
- Take a fresh backup with `pg_dump`, or Database → Backups → download.
- Use Storage → New bucket `papers` (private).

Files are in `infra/supabase/sql/`. Each file ends with a check query; confirm it before running the next.

| # | File |
|---|------|
| 0 | `reset/00_drop_everything.sql`. Edit its confirm line first. This wipes all app data. |
| 1–20 | `001_extensions.sql` … `020_seed_paper_sources.sql`, in order |
| 21 | `021_receipts_and_prices.sql` |
| 22 | `022_papers_auto.sql` |
| 23 | Run `012_rls_grants.sql` again so the new tables get RLS |
| 24 | `manual/grant_staff.sql`, after you sign up once in the app, with your email, to make yourself Desk admin |

Then, in a terminal with `DIRECT_URL` set to the Session pooler URL:
`pnpm --filter @heymey/db exec prisma migrate resolve --applied 20261205000000_baseline`

Vault (SQL editor):
```sql
select vault.update_secret((select id from vault.secrets where name='jobs_secret'), '<generate your own: openssl rand -hex 32>');
select vault.update_secret((select id from vault.secrets where name='papers_service_url'), 'https://heymey-papers.onrender.com');
```

## 3. Vercel

**heymey-api**
1. Delete the old variables.
2. Fill every PASTE line in `apps/api/.env.vercel`. Put the Firebase JSON on one line and uncomment the two FCM lines.
3. Import the file for Production.

**heymey-app** (Flutter web): add `GOOGLE_WEB_CLIENT_ID` and `ANDROID_CERT_SHA256` (SHA-256 in AA:BB:… form). Keep the rest.

**heymey-desk:** no change.

The team is on Vercel Pro. Claude pushes the redeploy trigger after the SQL.

## 4. Render (heymey-papers) → Environment

`DATABASE_URL` (Session pooler), `JOBS_SECRET`, `PAPERS_SERVICE_SECRET`, `CLOUDINARY_URL` and `HEYMEY_API_URL=https://api.heymey.app`. Use the same values as `.env.vercel`.

## 5. GitHub secrets (Git Bash, from the repo)

`gh secret set NAME` asks for the value; paste it and press Enter.

```bash
cd /d/hellomey/turbo
gh secret set PAPERS_DATABASE_URL         # production Session pooler URL
gh secret set CLOUDINARY_URL
gh secret set SUPABASE_URL
gh secret set SUPABASE_SERVICE_ROLE_KEY
gh secret set HEYMEY_API_URL --body "https://api.heymey.app"
gh secret set PAPERS_SERVICE_URL --body "https://heymey-papers.onrender.com"
gh secret set PAPERS_SERVICE_SECRET --body "<generate your own: openssl rand -hex 32>"
gh secret set GOOGLE_WEB_CLIENT_ID
gh secret set ANDROID_CERT_SHA256
gh secret list
```

## 6. Razorpay (live since December 2026; these were the test steps)

1. Webhooks → URL `https://api.heymey.app/v1/webhooks/razorpay`, secret `<generate your own: openssl rand -hex 32>`.
   Events: payment.captured, payment.failed, order.paid, refund.processed, refund.failed, and all subscription.* events.
2. Make sure UPI Autopay (Subscriptions) is enabled on the account.
3. Test on your phone with Razorpay's test UPI or card:
   - buy 1-month Pro: you get Pro and a receipt email;
   - use "Get a refund": Pro ends and a refund receipt arrives;
   - buy 100 Sparks.
4. Live, later, only after the tests pass: in Vercel production set `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET`, a new `RAZORPAY_WEBHOOK_SECRET` from the live webhook, and `BILLING_LIVE=true`. Full steps are in `docs/RAZORPAY_LIVE.md`.

## 7. Desk settings (after you are admin)

- `papers.auto_publish` = 1
- `exam_alerts.auto_publish` = 1
- Check `billing.refund_window_days` = 7 and `billing.refund_max_mocks` = 3.
- Paper questions: assign the 129 TRB files to PG, BT or Poly.

## 8. Go live

1. Tell Claude "setup done". Claude redeploys the API, checks `/health`, the jobs and email, then merges the release PR dev → main once CI is green.
2. Run the GitHub Action `exam-news` once by hand (Actions → Run workflow) and check it is green.
3. Final test on a real Android phone and on app.heymey.app:
   - sign up (email code), password login, passkey, Google;
   - onboarding with gender and avatar;
   - Study Map, practice, a mock, the written papers viewer;
   - Pro purchase and refund.
