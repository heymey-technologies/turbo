# Environment setup

Where each environment variable comes from. Secrets live only in Vercel (API, marketing, web app), Supabase and
GitHub settings, and in the git-ignored root `.env` for local work. Never commit a value.

## Auth

Sign-in works like this (r24): a new learner confirms their email once with a 6-digit code, then chooses a password.
After that they sign in with email and password. "Forgot password" sends a reset code. Passkeys and
"Continue with Google" are passwordless options. Each option is off until its variables are set; the app hides the
buttons the server does not offer (`GET /v1/auth/methods`).

### Email codes: Brevo first, then Gmail SMTP

| Variable | Value | Where |
| --- | --- | --- |
| `EMAIL_PROVIDER` | `brevo` (default) | API (Vercel) |
| `EMAIL_FALLBACK_PROVIDER` | `smtp` (default) | API |
| `EMAIL_FROM` | `notifications@heymey.app` | API |
| `EMAIL_FROM_NAME` | `HeyMey` | API |
| `BREVO_API_KEY` | Brevo API key | API |
| `SMTP_HOST` | `smtp.gmail.com` | API |
| `SMTP_PORT` | `465` | API |
| `SMTP_SECURE` | `true` | API |
| `SMTP_USER` | `heymeyapp@gmail.com` | API |
| `SMTP_PASS` | Gmail app password (16 letters, no spaces) | API |
| `SMTP_FROM` | optional; defaults to `SMTP_USER` | API |
| `BREVO_DAILY_LIMIT` / `SMTP_DAILY_LIMIT` / `RESEND_DAILY_LIMIT` | `300` / `500` / `100` (defaults) | API |

The API counts sends per provider per IST day in the `EmailSendCount` table. It skips a provider once that day's
count reaches its limit. When every provider is at its limit, code requests answer `EMAIL_QUOTA_EXHAUSTED` and the
app offers Google and passkeys instead.

**Brevo API key.** Sign in at brevo.com > top-right menu > SMTP & API > API Keys > Generate a new API key. Before
sending, add and verify the sender `notifications@heymey.app` (Senders, Domains & Dedicated IPs > Senders) and
authenticate the domain `heymey.app` there (Brevo shows the DKIM and DMARC DNS records to add).

**Gmail app password.** Sign in to `heymeyapp@gmail.com` > Google Account > Security > turn on 2-Step Verification
> search "App passwords" > create one named "HeyMey API" > copy the 16-letter password into `SMTP_PASS`. Gmail sends
only as the signed-in address or a verified "Send mail as" alias, so mail from this fallback comes from
`heymeyapp@gmail.com` unless `SMTP_FROM` is a verified alias.

### Continue with Google

| Variable | Value | Where |
| --- | --- | --- |
| `GOOGLE_OAUTH_CLIENT_IDS` | Web client ID and Android client ID, comma-separated | API |
| `GOOGLE_WEB_CLIENT_ID` | the Web client ID | Flutter build: `--dart-define=GOOGLE_WEB_CLIENT_ID=...` (Android and web) |

Google Cloud Console (console.cloud.google.com), project for HeyMey:

1. APIs & Services > OAuth consent screen: app name HeyMey, support email, authorised domain `heymey.app`, scopes
   `openid`, `email`, `profile`. Publish it.
2. Credentials > Create credentials > OAuth client ID > **Web application**. Authorised JavaScript origins:
   `https://app.heymey.app` (and `http://localhost:<port>` for local web runs). Copy the client ID.
3. Credentials > Create credentials > OAuth client ID > **Android**. Package name `app.heymey.heymey_mobile`, SHA-1
   of the signing certificate (see "Android signing fingerprints" below; add one Android client per certificate).
4. Put both client IDs in `GOOGLE_OAUTH_CLIENT_IDS`. The app sends the Web client ID as the server client ID, so ID
   tokens from Android carry the Web client as their audience; listing both is still safe.

The API checks every ID token's signature against Google's published keys, the issuer, the audience (one of these
IDs), the expiry and `email_verified`.

### Passkeys (WebAuthn)

| Variable | Value | Where |
| --- | --- | --- |
| `WEBAUTHN_RP_ID` | `heymey.app` (default) | API |
| `WEBAUTHN_RP_NAME` | `HeyMey` (default) | API |
| `WEBAUTHN_ORIGINS` | `https://app.heymey.app,android:apk-key-hash:<hash>` (one `android:` entry per signing key) | API |
| `ANDROID_CERT_SHA256` | `AA:BB:...` SHA-256 fingerprints, comma-separated | marketing build (Vercel) and the Flutter web build |

Android only uses passkeys for `heymey.app` when `https://heymey.app/.well-known/assetlinks.json` (and the same file
on `app.heymey.app`) lists the app's signing certificate. `node tools/write-assetlinks.mjs` writes both files from
`ANDROID_CERT_SHA256`; the marketing site runs it before every build (`prebuild`). For the web app, run it before
`flutter build web` so `web/.well-known/assetlinks.json` is copied into the output. Without the variable the files
keep the placeholder `REPLACE_WITH_ANDROID_CERT_SHA256` and Android passkeys do not work.

`<hash>` for `WEBAUTHN_ORIGINS` is the same SHA-256 written as unpadded base64url bytes instead of colon hex:

```sh
node -e "console.log('android:apk-key-hash:' + Buffer.from(process.argv[1].replace(/:/g, ''), 'hex').toString('base64url'))" AA:BB:...
```

For the current release signing key the value is:

```
android:apk-key-hash:fe_jZo-4Cwmk9CuNPF5CLsXbdWn44fM6SAs14JN4JkE
```

So production `WEBAUTHN_ORIGINS` is
`https://app.heymey.app,android:apk-key-hash:fe_jZo-4Cwmk9CuNPF5CLsXbdWn44fM6SAs14JN4JkE`.

`assetlinks.json` is what lets Android connect the app to `heymey.app`. Set `ANDROID_CERT_SHA256` to
`7D:EF:E3:66:8F:B8:0B:09:A4:F4:2B:8D:3C:5E:42:2E:C5:DB:75:69:F8:E1:F3:3A:48:0B:35:E0:93:78:26:41`
(the same key), redeploy, then check that both
`https://heymey.app/.well-known/assetlinks.json` and `https://app.heymey.app/.well-known/assetlinks.json` return that
fingerprint (not the placeholder) with HTTP 200 and no redirect. Add the Play app signing fingerprint too once the
app is on Play, with its own `android:apk-key-hash:` entry.

Passkeys are offered on Android 11 (API 30) and newer and on the web; the phone's PIN or pattern counts as well as
fingerprint or face.

### Android signing fingerprints

- **Upload / release keystore** (the one GitHub Actions signs the APK with):
  `keytool -list -v -keystore <release.jks> -alias <alias>` and copy the `SHA1:` and `SHA256:` lines.
- **Play app signing** (once the app is on Google Play): Play Console > the app > Test and release > App integrity
  > App signing key certificate. Add its SHA-256 too, because Play re-signs the app.
- **Debug builds**: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`.
  Add it only for staging.

<!-- Merged from r24/backup -->
# Environment setup

Secrets live only in Vercel, Supabase and GitHub settings. Never commit them and never paste them into chat or docs.
Local development runs `pnpm dev` against the staging Supabase project. Free tiers only until real revenue.

## Database (Supabase, staging and production)

- `DATABASE_URL`: transaction pooler, port 6543, with `pgbouncer=true&connection_limit=1&sslmode=require`. `DIRECT_URL` also needs `?sslmode=require`; production refuses to boot without it.
- `DIRECT_URL`: session pooler, port 5432, for migrations. Never the IPv6-only direct host.
- Fresh project: run `infra/supabase/sql/001`–`020` in order (a reset script is alongside), then
  `infra/supabase/sql/manual/grant_staff.sql` for staff. Old scripts are kept in `infra/supabase/sql/legacy/`.
  Prisma history starts at the baseline migration `20261205000000_baseline`.

## Sign-in and email

- Email OTP only at first sign-up and forgot-password; after that the learner signs in with a password.
- Passkeys (WebAuthn, via `credential_manager` in the app) and Continue with Google.
- Email: Brevo from `notifications@heymey.app` (300/day), then Gmail SMTP `heymeyapp@gmail.com` (500/day), then
  other providers when those quotas run out. SPF, DKIM and DMARC on heymey.app. Never SMS.

## Backups (GitHub Actions secrets)

`PRIMARY_DIRECT_URL`, `BACKUP_DIRECT_URL` (both session pooler URLs), and optionally `R2_ACCOUNT_ID`,
`R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BACKUP_BUCKET`. Details: `docs/BACKUP.md`.

## Papers pipeline

A daily GitHub Action wakes the Render papers service (`services/papers`): it fetches official papers, runs OCR,
stores images on Cloudinary and auto-checks items. Staff approve checked items in Desk with one click.

## Tooling

`pnpm graph` refreshes the graphify knowledge graph.
