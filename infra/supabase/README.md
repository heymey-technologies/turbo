# Supabase setup (staging project `femlzgwiilwccyudleai`)

Build or rebuild the database with the ordered files in `sql/`, run one by one in the Supabase SQL editor. The run
order, what each file does and how to verify it are in [`sql/README.md`](sql/README.md).

## Why the app does not use `supabase_flutter` for data
The Flutter app talks to the HeyMey API only (`dart/hm_api`, contract-first). The API connects to Postgres with the
server role, applies the rules (auth, rate limits, eligibility, honesty), and returns only what the user may see.
If the app read tables directly with the publishable key, those rules would be bypassed. The publishable key is safe to
ship in the app, but it must stay unable to read tables, which `sql/012_rls_grants.sql` guarantees. Supabase Realtime and Storage (later)
use the same key through their own policies.

## What the API needs (set as Vercel environment variables, never in git)
See `infra/supabase/env.template`. The database password comes from Supabase > Project Settings > Database.

## After the SQL: baseline
Mark the Prisma baseline as applied so `prisma migrate deploy` does not re-run it (see `sql/README.md`):
`pnpm --filter @heymey/db exec prisma migrate resolve --applied 20261205000000_baseline`. Do not run `pnpm db:seed` against
production: it writes local and staging seed data only.

## Vercel: importing the API
The import screen lists "marketing" and "realtime" only because it scans the repo root. For the API:
1. Click **Edit** next to Root Directory and choose `apps/api`. Application Preset: **Other**. Do not use "Services".
2. Leave Build and Install commands alone; `apps/api/vercel.json` sets them.
3. Settings > General: turn on "Include source files outside of the Root Directory in the Build Step".
4. Environment Variables: paste the values from `env.template`.
Project name suggestion: `heymey-api`. `apps/realtime` is the old Socket.IO server and is not deployed (replaced by Supabase Realtime).
