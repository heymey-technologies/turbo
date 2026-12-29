# Database backup

Supabase Free keeps no backups. Every day at 02:00 IST the `db-backup` GitHub Action copies the production database
into a **second Supabase Free project** in the same organisation, owned by the founder (founder approval, 2026-12-02).
When we move to Supabase Pro, the backup project can be upgraded or deleted.

What the job does (`.github/workflows/db-backup.yml`):

1. `pg_dump` (Postgres 17 client) of production's `public` schema. Production is only read.
2. Copies it into the backup project with `tools/backup/copy-database.sh`. Mondays (IST), and any day a question or lesson
   changed, it is a **full** copy: the backup's `public` schema is dropped and restored. Other days it is a **light** copy that
   refreshes every table except the questions, lessons and papers tables, to save Supabase egress. If a light copy fails it is
   rolled back and a full copy runs. The papers tables (files, page text, drafts) can therefore be up to a week old in the
   backup. Tick **full** on a manual run to force a full copy; do that before running SQL on production.
3. Keeps the compressed dump as an Actions artifact for 7 days, and copies it to Cloudflare R2 when the R2 secrets exist.
4. Warns when production is over 400 MB of the 500 MB Free limit.
5. Every Monday at 03:30 IST a drill compares row counts of key tables (`User`, `SparksLedger`, `Purchase`,
   `AuditLog`, `Topic`, `Question`) between production and backup. It fails if a table is missing or empty in the
   backup while production has rows. Run it any time with "Run workflow" and **drill_only** ticked.

## 1. Create the backup project (once)

1. Supabase dashboard → your organisation → **New project**. Name it `heymey-backup`, region **Mumbai
   (ap-south-1)**, same Postgres major version as production (17). Save the database password in your password manager.
2. Nothing else is needed: the job creates every table. Do not point any app or Vercel project at it.
3. Free projects pause after a week idle; the daily job keeps it active.

## 2. GitHub secrets (Settings → Secrets and variables → Actions)

Take both URLs from Supabase → the project → **Connect** → **Session pooler** (port 5432). Never use the IPv6-only
direct host; GitHub runners cannot reach it.

| Secret | Value | Required |
| --- | --- | --- |
| `PRIMARY_DIRECT_URL` | Production session pooler URL | Yes |
| `BACKUP_DIRECT_URL` | Backup project session pooler URL | Yes |
| `R2_ACCOUNT_ID` | Cloudflare account ID | Optional (R2 copy) |
| `R2_ACCESS_KEY_ID` | R2 API token key ID | Optional |
| `R2_SECRET_ACCESS_KEY` | R2 API token secret | Optional |
| `R2_BACKUP_BUCKET` | Bucket name, e.g. `heymey-backups` | Optional |

### Dump encryption (age)

Every dump is encrypted with [age](https://age-encryption.org) before it is uploaded as an artifact or copied to R2.
The job fails if the public key is missing, so a plaintext dump never leaves the runner.

1. On a trusted machine: `age-keygen -o heymey-backup.key`. It prints the public key (`age1...`).
2. Add the public key as an Actions **variable** (not secret) named `BACKUP_AGE_PUBLIC_KEY`.
3. Keep `heymey-backup.key` offline (password manager and an offline copy). Do not commit it.
4. Add the private key as the Actions **secret** `BACKUP_AGE_PRIVATE_KEY` only when you need `db-restore-production`
   to decrypt a dump, and delete it afterwards.
5. To decrypt by hand: `age -d -i heymey-backup.key -o heymey.dump heymey-<stamp>.dump.age`.

Restore drill: download one encrypted artifact, decrypt it with the offline key, `pg_restore -l` it, and restore it
into a scratch Supabase project. Write the result up in `docs/runbooks/restore.md`.

Then create a GitHub **environment** named `production-restore` (Settings → Environments) and add yourself as a
required reviewer. The restore workflow waits for that approval.

Values are masked in logs. They never go in the repo or in `.env` files that are committed.

## 3. Check it works

Actions → **db-backup** → Run workflow. The run should end green with "N tables restored". Then run it again with
**drill_only** and read the row-count table in the run summary.

## 4. Restore production from the backup

Use this only when production data is lost or corrupted.

0. To restore from an encrypted artifact, pass its `db-backup` run id as `encrypted_dump_run_id` (needs
   `BACKUP_AGE_PRIVATE_KEY`, see section 2). Without it the job copies the backup project.
1. Decide the restore point: the backup project holds the state of the last successful 02:00 IST run. If that run
   already copied the damage, use an older Actions artifact (7 days) or R2 dump instead, with
   `pg_restore --no-owner -d "<production session pooler URL>" <file>.dump` after dropping and recreating `public`.
2. Actions → **db-restore-production** → Run workflow. Type `RESTORE PRODUCTION` exactly. Any other text skips the job.
3. Approve the `production-restore` environment when asked.
4. The job saves an age-encrypted safety dump of current production as an artifact (1 day; download it quickly), then replaces production's `public`
   schema with the backup's.
5. Verify:
   - [ ] `/v1/health` returns 200
   - [ ] row counts of `User`, `SparksLedger`, `Purchase` look right
   - [ ] latest `AuditLog` time is near the restore point
   - [ ] a test sign-in works
6. Reconcile payments made after the restore point from Razorpay (the webhook is the source of truth) so no paid
   learner loses access.
7. Write up what happened in `docs/runbooks/incident.md` format.

Only the `public` schema is copied. Auth users in Supabase Auth, Storage files, `pg_cron` jobs and pgmq queues are
not; re-run the matching scripts in `infra/supabase/sql/` after a restore if they are missing.
