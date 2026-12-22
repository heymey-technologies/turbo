# Release 2.2 runbook

What the founder runs, in order, to put release 2.2 (the `r22: integrate social, pricing, avatars, desk, guidance` PR) on staging and then production. Run everything on **staging first**, smoke test, then repeat on production.

Rules that apply to every step: take a fresh backup before a production run (`docs/runbooks/restore.md`), and run the SQL files in the Supabase SQL editor from the staging project before production. Every file is idempotent, so a second run changes nothing, except the two risky steps noted below.

## 0. Before you start

1. Merge to `main` only after `ci-ok` is green. Production deploys run from `main`.
2. Fresh backup: run the nightly `pg_dump` workflow by hand and confirm the file reached R2. Supabase Free has no backups of its own.
3. Add the environment variables in section 3 first, so the new API build starts with them.

## 1. SQL files, in this order

Run in the Supabase SQL editor (staging, then production). Files live in `infra/supabase/sql/`. The Prisma migrations of the same name in `packages/db/prisma/migrations/` hold identical statements, so `prisma migrate deploy` from CI is an alternative; use one route per environment, not both.

| Order | File | Prisma migration | What it does | Risk |
| --- | --- | --- | --- | --- |
| 1 | `10_dynamic_config.sql` | (older) | Re-run only if staging or production never had it. It creates the `Setting` and `FeatureFlag` tables the new Desk settings read. The new setting keys come from the code registry, so nothing new is needed in this file. | Low |
| 2 | `30_social_trophies.sql` | `20261202000000_social_trophies` | Follower list indexes, `UserNotice` inbox, `AlertPreference` social switch, `TrophyDef` and `UserMetric` tables, trophy seed. | Low. Drops the old `Follow_followeeId_idx` after the new indexes exist. |
| 3 | `32_pricing_features.sql` | `20261202100000_pricing_features` | Seeds the `billing.pro_features` setting (never overwrites a value edited in Desk). | Low |
| 4 | `33_avatars_cosmetics.sql` | `20261201200000_avatars_cosmetics` | `CosmeticItem`, `UserCosmetic`, `UserEquipped`, `User.avatarKey`, the default-avatar trigger, catalogue seed. | **Risky. Irreversible.** It backfills `avatarKey` for every account from the old DiceBear seed and then **drops `User.avatarSeed` and `User.avatarStyle`**. Backup first. The old API build reads those columns, so deploy the new API right after, or the old build errors on avatars. Check `SELECT count(*) FROM "User" WHERE "avatarKey" IS NULL;` returns 0 before you rely on it. |
| 5 | `34_desk_content.sql` | `20261202090000_desk_content` | Source and `PastPaper` review columns, `DeskNotification`, `DeskNotificationRead`, `DeskTourSeen`. | Low |
| 6 | `35_desk_ops.sql` | `20261202100000_desk_ops` | `AuditLog` extra columns and **append-only triggers**, `RolePermission`, `StaffAccess`, `Refund`, `InstitutionInvite`, `Challenge`, sticker and expo columns. | **Risky.** The audit triggers (`audit_log_no_update`, `audit_log_no_truncate`) make `AuditLog` append-only. Any script or job that updates or truncates audit rows will fail from now on. Run in a quiet moment, then check that a Desk action still writes an audit row. |
| 7 | `36_papers_pipeline.sql` | none (SQL only) | Papers pipeline: `pg_cron` and `pg_net` jobs that call the Render papers service. Needs `11_cron_jobs` already applied (it reuses the Vault secret `jobs_secret`) and the Vault step below run first, or the jobs only log a warning. | Medium. Schedules new recurring jobs. |

Number 31 is unused. If a later bolt adds a file, run it in numeric order.

Founder step before or right after `36`, in the SQL editor: `select vault.create_secret('<Render host>', 'papers_service_url');` (use the full https URL of the Render papers service).

Prisma timestamps sort in the same order as the SQL numbers apart from one point: `avatars_cosmetics` (20261201200000) sorts before `social_trophies` (20261202000000), and `desk_ops` and `pricing_features` share the timestamp 20261202100000. They touch different tables, so the order between them does not matter, and `migrate deploy` applies both.

## 2. After the SQL

1. Deploy the API (Vercel, `bom1`) and Desk, then app and marketing.
2. Smoke test on staging: sign in, change your avatar in Store, follow someone and see the alert, open the Pro screen, open Desk Settings, Notifications and a paper draft, upload a picture in Studio.
3. In Desk Settings, confirm `billing.pro_features` shows five lines and that `billing.live` is still `false`.
4. Production: repeat sections 1 and 2 with a fresh backup in place. No deploys during stall hours.

## 3. Environment variables to add

Names only. Values go in Vercel, Render and GitHub settings, never in the repo.

New in this release:

| Name | Where | Notes |
| --- | --- | --- |
| `CLOUDINARY_URL` | Vercel API (staging and production) | Format `cloudinary://KEY:SECRET@CLOUD_NAME`. Used by Desk picture uploads (questions, options, cosmetic artwork). Without it Desk shows "uploads are not set up" and uploads answer `MEDIA_UPLOADS_DISABLED`. Already listed in `docs/DEPLOYMENT_SECRETS.md` for the papers service on Render, where the same secret already lives. |
| `DESK_ORIGIN` | Vercel API | Optional. Defaults to `https://desk.heymey.app`. Used in institution invite links. Set it on staging to the staging Desk URL. |

Read by the merged code and needed for the features to work, but missing from `docs/DEPLOYMENT_SECRETS.md`. Add them to that file as well, and set them in Vercel (API, both environments) if not already set:

| Name | Notes |
| --- | --- |
| `SUPABASE_URL` | Supabase project URL, for Storage signed links (content packs, avatar and cosmetic artwork). |
| `SUPABASE_SERVICE_ROLE_KEY` | Server only. Never in the app or in a `NEXT_PUBLIC_` or public variable. |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Alternative names for `RAZORPAY_API_KEY` and `RAZORPAY_SECRET`; set one pair, not both. Refunds from Desk Finance call Razorpay with these. |
| `EMAIL_FALLBACK_PROVIDER` | Optional. Resend as fallback to Brevo for the OTP email. |
| `API_DEBUG_ERRORS`, `LOG_LEVEL`, `APP_VERSION`, `HEYMEY_ENV` | Optional runtime knobs. Leave `API_DEBUG_ERRORS` unset in production. |
| `CHANGEDETECTION_WEBHOOK_SECRET` | Only if the change-detection webhook is switched on. |

Legacy names still in the config schema (`S3_*`, `SMTP_*`, `VALKEY_URL`, `GLITCHTIP_DSN`, `JWT_PUBLIC_KEY`, `OPENROUTER_BASE_URL`, `MAIL_FROM`, `PORT`, `NODE_ENV`) are optional and need nothing for the no-Docker deployment.

Already documented and unchanged: `DATABASE_URL`, `DIRECT_URL`, `JOBS_SECRET`, `INVOICE_LINK_SECRET`, `RAZORPAY_WEBHOOK_SECRET`, `BREVO_API_KEY`, `RESEND_API_KEY`, `EMAIL_PROVIDER`, `EMAIL_FROM`, `EMAIL_FROM_NAME`, `JWT_ISSUER`, `PAPERS_SERVICE_SECRET`.

Render, papers service (`services/papers`): `DATABASE_URL`, `JOBS_SECRET` (the same value as the Vault secret `jobs_secret`, 32 characters or more), `PAPERS_SERVICE_SECRET` (same as Vercel), `CLOUDINARY_URL`, `HEYMEY_API_URL`.

GitHub Actions: no new secrets for this release.

## 4. Rollback notes

- Before step 4 (`33`), everything can be rolled back by redeploying the previous build.
- After `33`, the dropped `avatarSeed` and `avatarStyle` columns come back only from the backup. Do not roll the API back past this release once `33` has run on that environment; restore from backup instead.
- After `35`, to bypass the audit triggers for a one-off repair, an Admin drops and recreates them in the SQL editor and records why in the decision log.
