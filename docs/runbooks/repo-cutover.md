# Moving from `hellomey/turbo` to `heymey-technologies/turbo`

Do not archive the old repository until every box is ticked. Archiving stops its Actions, and today they make the **only** database backup.

| Part | Old | New | State on 29 December 2026 |
| --- | --- | --- | --- |
| Current APK and update file | `hellomey/turbo` release `latest` | `heymey-technologies/turbo` release `latest` | Copied, same file hashes |
| Update check in the API | read the old release | reads the new one, then the old one | Live after the merge to `main` |
| `heymey.app/download/android` | sent phones to the old release | sends them to the new one | Live after the merge to `main` |
| GitHub Actions | working | not running (GitHub lists no workflows) | **Blocked** |
| Secrets and variables | set | none | **To do** |

## Before archiving

- [ ] Actions run in the new repository. GitHub lists 0 workflows there although the files exist. Sign in as `heymey-technologies`: verify the email, turn on
      two-factor sign-in, check for a notice at the top of the Actions tab, then ask GitHub Support if it stays empty.
- [ ] Secrets copied from where they are kept (GitHub never shows them again): `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
      `ANDROID_KEY_PASSWORD`, `PRIMARY_DIRECT_URL`, `BACKUP_DIRECT_URL`, `PAPERS_DATABASE_URL`, `PAPERS_SERVICE_SECRET`, `PAPERS_SERVICE_URL`,
      `CLOUDINARY_URL`, `HEYMEY_API_URL`.
- [ ] Variables: `ANDROID_CERT_SHA256`, `API_BACKEND_LABEL`, `API_BASE_URL`, `GOOGLE_WEB_CLIENT_ID`. Add `BACKUP_AGE_PUBLIC_KEY` (see `docs/BACKUP.md`).
- [ ] The keystore is the **same file** as before. With another key, installed phones cannot update.
- [ ] `APK_SOURCE_URL` in the marketing project on Vercel is empty or points at the new repository. It overrides the code.
- [ ] No Vercel project is still connected to the old repository.
- [ ] `db-backup` finished green in the new repository, then its schedule in the old one is turned off.
- [ ] `papers-daily` finished green in the new repository, then its schedule in the old one is turned off. Never leave both on.
- [ ] A new APK was released from the new repository and installed over the old app on one real phone.

Archive the old repository; do not delete it. Its downloads keep working when archived and break when deleted.
