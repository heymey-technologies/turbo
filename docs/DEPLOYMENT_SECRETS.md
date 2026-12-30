# Where every secret goes (names only; never put values in this repo)

Generate with `openssl rand -base64 48 | tr -d '/+=\n' | cut -c1-48`. Rotate any value that was pasted into a chat.

## Vercel: project `heymey-api` (Production and Preview; staging project uses staging values)

| Name | Value / source | Notes |
| --- | --- | --- |
| DATABASE_URL | Supabase transaction pooler (port 6543) with `?pgbouncer=true&connection_limit=1&sslmode=require` (the API will not boot in production without sslmode) | Per environment |
| DIRECT_URL | Supabase session pooler (port 5432) | Migrations only |
| JWT_PRIVATE_KEY | Existing PEM (already set). **Do not rotate**: every user would be signed out | |
| OTP_PEPPER, TOTP_ENC_KEY | Existing (already set). **Do not rotate** (breaks Desk TOTP) | |
| JWT_ISSUER, EMAIL_PROVIDER, EMAIL_FROM, EMAIL_FROM_NAME, BREVO_API_KEY, RESEND_API_KEY | Existing | |
| CORS_ORIGINS | `https://app.heymey.app,https://desk.heymey.app,https://heymey.app` | |
| RAZORPAY_API_KEY, RAZORPAY_SECRET | Razorpay live keys in production (since December 2026); test keys everywhere else | Same names the founder uses |
| RAZORPAY_WEBHOOK_SECRET | The value you type when creating the webhook in Razorpay | Webhook URL: `https://api.heymey.app/v1/webhooks/razorpay`; events `payment.captured`, `payment.failed`, `order.paid`, `refund.created`, `refund.processed`, the three `payment.dispute.*` events and every `subscription.*` event (UPI Autopay renewals arrive only as `subscription.charged`). Full list: `docs/RAZORPAY_LIVE.md` |
| CHAT_ENCRYPTION_KEY | 32 random bytes as 64 hex characters or base64 (for example `openssl rand -hex 32`) | Encrypts direct messages at rest. Unset means messaging is paused and nothing is stored. Keep the old key if you ever rotate, so old messages stay readable |
| BILLING_LIVE | `false` until go-live, then `true` | Live keys with `false` are refused |
| RAZORPAY_PLAN_IDS | Optional. `pro_sub_1m=plan_..,pro_sub_3m=plan_..,pro_sub_12m=plan_..` from the dashboard of the same mode as the keys | Unset: plans are created on first sale and stored per mode (`test:` / `live:`) |
| BILLING_PLAY | `false` (default). `true` only after founder decision F3 in docs/playstore/billing.md | Google Play Billing for the Play Store build |
| GOOGLE_PLAY_SERVICE_ACCOUNT_JSON, GOOGLE_PLAY_PACKAGE_NAME | Play Console service account key (JSON) and `app.heymey.heymey_mobile` | Only when Play Billing is turned on |
| FCM_PROJECT_ID, FCM_SERVICE_ACCOUNT_JSON | Firebase project ID, and the service account key (whole JSON). Steps under GitHub below | Unset: no push is sent, alerts stay in the in-app inbox |
| JOBS_SECRET | 32+ chars; **same value in Supabase Vault** as `jobs_secret` | Scheduled jobs |
| INVOICE_LINK_SECRET | 32+ chars | Signed invoice links |
| PAPERS_SERVICE_URL, PAPERS_SERVICE_SECRET | Existing (Render) | |
| OTP_ABUSE_GUARD | Optional, default `on`. `off` is the emergency switch if the guard ever blocks real people: it turns off the client, device, block, DNS, bot-check and budget layers (the per-address limits stay) | Email codes |
| OTP_DAILY_BUDGET | Optional, default `300`. Keep it at or below the Brevo daily limit. Sign-up codes stop at 80% of it (docs/security/otp-abuse.md) | Email codes |
| TURNSTILE_SECRET, OTP_REQUIRE_CHALLENGE | Optional. Cloudflare Turnstile secret key for the web app's bot check; leave `OTP_REQUIRE_CHALLENGE=false` until the web app shows the widget | Email codes |
| TRUST_PROXY_HOPS | `1` on Vercel (set it to 1: with 0 the API logs a warning on every start and all users share one rate-limit bucket); check `req.ip` on staging | Rate limits |
| OPENROUTER_API_KEY | OpenRouter key, server only | Unset: AI doubt help answers with the written fallback and costs nothing |
| AI_MODEL_PRIMARY, AI_MODEL_FALLBACKS | Model ids, cheap or free first; fallbacks comma separated (max 5) | Required with the key |
| AI_SUBJECT_SALT | 32+ random characters (`openssl rand -hex 32`) | Pseudonymises users in the AI tables (HMAC). Required: AI stays off without it. **Do not rotate**: old usage rows and the per-person limits would stop matching their owner |
| AI_DAILY_TOKEN_BUDGET, AI_MONTHLY_TOKEN_BUDGET | Whole tokens, all users together per UTC day and month | Safe defaults when unset: 500000 a day, 10000000 a month. Never uncapped |
| AI_USER_DAILY_TOKEN_LIMIT, AI_USER_MONTHLY_TOKEN_LIMIT | Whole tokens per person | Defaults 30000 a day, 300000 a month |
| AI_GLOBAL_DAILY_COST_MICRO_USD, AI_GLOBAL_MONTHLY_COST_MICRO_USD | Micro-USD (1000000 = 1 USD) | Defaults 2000000 (2 USD) a day, 30000000 (30 USD) a month |
| AI_USER_DAILY_COST_MICRO_USD, AI_USER_MONTHLY_COST_MICRO_USD | Micro-USD per person | Defaults 100000 (0.10 USD) a day, 1000000 (1 USD) a month |
| AI_MODEL_PRICES | `model=inPer1k/outPer1k;...` in micro-USD per 1000 tokens | Used to reserve the worst-case cost before each call. An unlisted paid model is priced at 3000/15000 (never 0); `:free` models cost 0 |
| AI_DOUBT_FREE_PER_MONTH, AI_DOUBT_PRO_PER_DAY | Doubt help plan limits | Defaults 3 a month (Free), 30 a day (Pro). Counted on the IST calendar |
| AI_TIMEOUT_LIVE_MS, AI_TIMEOUT_BATCH_MS, AI_MAX_RETRIES, AI_MAX_INPUT_TOKENS, AI_MAX_TURNS, AI_MAX_MESSAGE_CHARS, AI_CACHE_TTL_MS | Optional tuning, see `packages/ai-gateway/AGENTS.md` | Defaults are fine |

## Supabase (SQL editor / Vault), per project

- Vault: `select vault.create_secret('<JOBS_SECRET value>', 'jobs_secret');` and for staging `select vault.create_secret('https://<staging-api>', 'jobs_base_url');`
- Run the SQL files in order (see docs/PRODUCTION_REQUIREMENTS.md section 3).

## Render: `heymey-papers`

`PAPERS_SERVICE_SECRET` (same as Vercel), `CLOUDINARY_URL` (`cloudinary://KEY:SECRET@dekitmlm7`), `HEYMEY_API_URL`/`API_BASE_URL` as already configured. Cloudinary secret lives only here.

## GitHub (Settings > Secrets and variables > Actions)

Secrets: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS` (set), Vercel tokens/ids used by `web-deploy.yml`.
Variables: `API_BASE_URL` (`https://api.heymey.app`).

### Crash reports and push in the Android app (repository **variables**, not secrets)

These are public ids that ship inside every app, so they go under the **Variables** tab. Leave one empty and that feature
stays off; nothing else changes. They take effect in the next APK (`android-beta`) or Play bundle (`mobile-release`).

| Variable | Turns on | Where to copy it from |
| --- | --- | --- |
| `SENTRY_DSN` | Crash reports | Sentry: Settings > Projects > (the Flutter project) > Client Keys (DSN) |
| `FIREBASE_PROJECT_ID` | Push (needs all four) | Firebase: gear icon > Project settings > General > Project ID |
| `FIREBASE_MESSAGING_SENDER_ID` | Push | Firebase: Project settings > Cloud Messaging > Sender ID (the same as "Project number") |
| `FIREBASE_APP_ID` | Push | Firebase: Project settings > General > Your apps > the Android app > App ID (looks like `1:123:android:abc`) |
| `FIREBASE_API_KEY` | Push | Open that Android app's `google-services.json`: the value of `current_key` |

Sentry, first time:

1. sentry.io > Create project > Flutter, name it `heymey-app`. Skip the setup wizard; the code is already in the app.
2. Copy the DSN into the GitHub variable `SENTRY_DSN`.
3. Settings > Security & Privacy: turn on "Prevent Storing of IP Addresses".

Firebase, first time:

1. console.firebase.google.com > the HeyMey project. Turn Google Analytics off if it asks.
2. Your apps must list an Android app with the package `app.heymey.heymey_mobile`. If it is missing, choose Add app > Android,
   type that package name and download `google-services.json`. Never commit that file; only the four values above are used.
3. Copy the four values into GitHub variables.
4. Server side, so that something is sent: Project settings > Service accounts > Generate new private key. Put the whole
   JSON in Vercel (`heymey-api`) as `FCM_SERVICE_ACCOUNT_JSON`, which **is a secret**, and set `FCM_PROJECT_ID` to the same
   project ID. Redeploy the API.
5. The app and the API must use the **same** Firebase project, or every push fails.

Set the app variables first and the Vercel pair second: the API then has phones to send to.

## Marketing, App, Desk Vercel projects

No secrets. `API_BASE_URL` is a build variable only.

## Local `.env` (git-ignored, root)

`RAZORPAY_API_KEY`, `RAZORPAY_SECRET` (test), `DATABASE_URL`/`DIRECT_URL` for staging, `JOBS_SECRET`, `INVOICE_LINK_SECRET`, `RAZORPAY_WEBHOOK_SECRET` for local runs.

## Back up offline (password manager)

The Android release keystore file and its password (losing them means no one can update the app), the Supabase database password, the JWT private key.

## Desk question pictures (r22)

The API signs Cloudinary uploads for Desk, so the API needs `CLOUDINARY_URL` (`cloudinary://KEY:SECRET@CLOUD`) in Vercel staging and production. The secret stays on the server; the browser only receives a short-lived signature. Without it, picture upload answers MEDIA_UPLOADS_DISABLED and Desk says so.
