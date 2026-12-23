# Deploying the API

The API deploys on Vercel from `main` whenever something under `apps/api`, `packages` or `pnpm-lock.yaml` changes
(see `vercel.json` `ignoreCommand`). Merging a pull request is the normal way to deploy.

Environment variables are read only when a deployment starts. After changing one in Vercel (for example
`PAPERS_SERVICE_URL` / `PAPERS_SERVICE_SECRET`, BOLT-0136), merge any change under `apps/api` to start a fresh
deployment, or use Redeploy in the Vercel dashboard.

Checks after a deploy:

- `GET https://api.heymey.app/v1/health` returns `{"status":"ok"}`.
- Desk, Operations, Question papers shows the papers service as Ready or Asleep (not "Not set up").

## Database URLs in production

Both Supabase URLs must carry `sslmode=require`, or the API refuses to boot with `API_BOOT_FAILED`:

- `DATABASE_URL`: transaction pooler, port 6543, ending `?pgbouncer=true&connection_limit=1&sslmode=require`
- `DIRECT_URL`: session pooler, port 5432, ending `?sslmode=require`
- `DATABASE_CA`: the Supabase root certificate (Supabase > Database > Settings > SSL Configuration > Download
  certificate), pasted whole with its BEGIN and END lines. The API verifies the pooler's certificate against it;
  without it every query fails and `/v1/health` returns `INTERNAL_ERROR`.

Vercel rebuilds the API only when a commit on `main` changes `apps/api`, `packages` or `pnpm-lock.yaml`
(see `ignoreCommand` in `vercel.json`). After changing an environment variable, redeploy from the Vercel dashboard or
push such a change.

Razorpay: `RAZORPAY_KEY_ID` and `RAZORPAY_KEY_SECRET` must be one matching pair from a single key generation (Dashboard,
Test Mode, Account & Settings, API Keys). Regenerating a key invalidates the old pair, so update both variables and
redeploy. Leave the Razorpay IP whitelist off: Vercel has no fixed outbound IP. A `createPlan failed status=401` line in
the logs right after the `razorpay config keyId=...` line means the deployment still holds an old pair; check that the
deployment ID in the log is the one built after the variables were saved.

## Production variables checklist

Set these on the `heymey-api` project (Production). Names only; values live in Vercel.

- Database: `DATABASE_URL`, `DIRECT_URL`, `DATABASE_CA` (see above).
- Auth: `JWT_PRIVATE_KEY`, `OTP_PEPPER` (32+ characters), `TOTP_ENC_KEY` (32 bytes, base64), `WEBAUTHN_*`.
- Chat: `CHAT_ENCRYPTION_KEY` (64 hex characters). Never change it once messages exist, or old direct messages become unreadable.
- AI: `OPENROUTER_API_KEY`, `AI_MONTHLY_BUDGET_INR`.
- Jobs and webhooks: `JOBS_SECRET`, `CHANGEDETECTION_WEBHOOK_SECRET`.

Vercel skips a build when nothing under `apps/api`, `packages` or `pnpm-lock.yaml` changed in the latest commit, and
Redeploy follows the same rule. To force a rebuild without a code change, set Settings, Build and Deployment, Ignored
Build Step to Automatic for one deploy, or merge any change under `apps/api`.
