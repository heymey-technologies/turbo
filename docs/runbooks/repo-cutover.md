# Moving from `hellomey/turbo` to `heymey-technologies/turbo`

Do not archive the old repository until every box is ticked. Archiving stops its Actions.

| Part | Old | New | State on 29 December 2026 |
| --- | --- | --- | --- |
| Current APK and update file | `hellomey/turbo` release `latest` | `heymey-technologies/turbo` release `latest` | Copied, same file hashes |
| Update check in the API | read the old release | reads the new one, then the old one | Live |
| `heymey.app/download/android` | sent phones to the old release | sends them to the new one | Live |
| GitHub Actions | working | working | Done |
| Secrets and variables | set | signing keys, variables, `HEYMEY_API_URL` and `PAPERS_SERVICE_URL` set | Three papers secrets to do |

## Before archiving

- [x] Actions run in the new repository.
- [x] The four `ANDROID_KEYSTORE_*` secrets, with the same keystore as before.
- [ ] `PAPERS_DATABASE_URL`, `CLOUDINARY_URL` and a **new** `PAPERS_SERVICE_SECRET` (the old value was public in `SETUP_R24.md`).
- [x] Variables: `ANDROID_CERT_SHA256`, `API_BACKEND_LABEL`, `API_BASE_URL`, `GOOGLE_WEB_CLIENT_ID`.
- [ ] `APK_SOURCE_URL` in the marketing project on Vercel is empty or points at the new repository. It overrides the code.
- [ ] No Vercel project is still connected to the old repository.
- [ ] `papers-daily` finished green in the new repository, then its schedule in the old one is turned off. Never leave both on.
- [ ] A new APK was released from the new repository and installed over the old app on one real phone.

Archive the old repository; do not delete it. Its downloads keep working when archived and break when deleted.
