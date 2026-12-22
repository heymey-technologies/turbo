# Legacy Docker files

These Dockerfiles built the old server runtime, migrator and backup images. They are no longer part of the deploy path.
HeyMey runs on Vercel and Supabase without Docker (see `CLAUDE.md` section 3). Backups run through the `db-backup`
GitHub Action (`docs/BACKUP.md`).

The files are kept for reference and git history only. CI no longer builds them. The manual-only `deploy.yml`
workflow still points here and is retired.
