# Google Play readiness

Status: the app can be built for Google Play. Nothing is published. The founder decides when to publish and makes the
decisions listed in "Founder decisions" below.

Policy facts here come from Google's published pages as known in mid-2026. They were not re-fetched when this was
written (1 December 2026). Re-read every linked page on the day you submit; if a link has moved, search its title.

Files in this folder:

| File | What it is |
| --- | --- |
| `README.md` | Build setup, permissions audit, app quality, pre-launch checklist, Play Console steps |
| `billing.md` | Google Play payments policy for India, what the Play build does, founder decision |
| `data-safety.md` | Data safety form answers, mapped to what the code sends |
| `listing.md` | Store listing text, content rating, target audience, app access for reviewers, graphics, release notes |

## 1. Two Android builds from one codebase

| | Sideload APK (`dl.heymey.app`, GitHub Releases today) | Google Play bundle |
| --- | --- | --- |
| Build define | `--dart-define=DISTRIBUTION=sideload` (the default) | `--dart-define=DISTRIBUTION=play` |
| Workflow | `.github/workflows/android-beta.yml` (push to `main`) | `.github/workflows/mobile-release.yml` (manual run) |
| Output | Universal APK (stable `latest` link) plus per-ABI APKs (`arm64-v8a`, `armeabi-v7a`, `x86_64`) | Signed `.aab` as a workflow artifact, with R8 mapping and Dart symbols. Not uploaded anywhere |
| Updates | In-app dialog opens the APK link from `GET /v1/app/version` | Same server check, then Google Play In-App Updates (`in_app_update`, official Play Core API). Falls back to the Play listing. Never downloads an APK |
| Payments | Razorpay | Google Play Billing (`in_app_purchase`), off until `PLAY_BILLING=true` at build time and `BILLING_PLAY=true` on the server. See `billing.md` |

Why two behaviours: Google Play's Device and Network Abuse policy forbids an app from Play to update itself by any
method other than Play, and the Payments policy requires Play Billing for digital goods sold in a Play app.

The code is `dart/hm_core/lib/src/config/distribution.dart` (the switch), `dart/hm_features/lib/src/app_update/app_update.dart`
(updates) and `dart/hm_features/lib/src/store/` (`play_billing.dart`, `store_controller.dart`). Tests:
`dart/hm_features/test/play_distribution_test.dart`, `packages/domain/test/modules/billing-play.spec.ts`.

## 2. Release configuration (`apps/mobile/android/app/build.gradle.kts`)

- **applicationId** `app.heymey.heymey_mobile`. It is kept so installed beta APKs upgrade in place. It becomes permanent
  the moment the first bundle is uploaded to Play. See founder decision F1.
- **targetSdk 36, compileSdk 36.** Play requires new apps and updates to target a recent API level: API 35 (Android 15)
  from 31 August 2025. Google raises it once a year around 31 August, which makes API 36 (Android 16) the 2026 level.
  Targeting 36 meets either reading; confirm the current level on the page below before submitting.
  Source: <https://developer.android.com/google/play/requirements/target-sdk> and
  <https://support.google.com/googleplay/android-developer/answer/11926878>. Re-check before submitting.
- **minSdk 24** (Android 7.0). Covers the budget phones we expect; every plugin supports it.
- **versionCode** from `tools/release/version-code.mjs`: whole minutes since 2026-01-01 UTC. Both workflows use it, so a
  later build always has a higher code, whichever workflow made it. `-P force-version-code-ignoring-abi=true` keeps
  per-ABI APKs on the same code as the bundle. **versionName** is the `version:` in `apps/mobile/pubspec.yaml`
  (0.1.0, the same as `appVersion` in `apps/mobile/lib/main.dart`; keep them equal).
- **R8 and resource shrinking** on for release. Keep rules in `apps/mobile/android/app/proguard-rules.pro` (Razorpay,
  WebRTC, Play Core warnings, the focus service). The Play bundle is built with `--obfuscate --split-debug-info`; upload
  `mapping.txt` and keep the Dart symbols from the artifact so crashes can be read.
- **64-bit**: Flutter builds `arm64-v8a`, `armeabi-v7a` and `x86_64`; Play's 64-bit requirement is met.
- **Signing**: the four repository secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD` (the release keystore already used for the beta). For Play this is the **upload key**. The
  Play workflow fails if any of the four is missing; it never ships a debug-signed bundle. On pull requests that touch
  the Android build, the same workflow builds the bundle and the per-ABI APKs with the debug key as a compile check.

## 3. Permissions audit (`apps/mobile/android/app/src/main/AndroidManifest.xml`)

| Permission | Used for | Play requirement | Status |
| --- | --- | --- | --- |
| `INTERNET`, `ACCESS_NETWORK_STATE` | API calls, offline detection | None | Keep |
| `QUERY_ALL_PACKAGES` | Not declared | Would need a Permissions Declaration | Not used. App blocking lists launchable apps through `<queries>` intents (MAIN/LAUNCHER, HOME), which Play allows without a declaration |
| `PACKAGE_USAGE_STATS` (Usage Access) | Focus app blocking: which app is in front, only during a session | Special app access the user grants in Settings. Play's User Data policy requires a prominent in-app disclosure first | Disclosure screen exists: `dart/hm_features/lib/src/focus/focus_permissions.dart` ("Let HeyMey see which app is open", what it sees, what it never does, then "Open settings" or "Not now"). Nothing leaves the phone |
| `SYSTEM_ALERT_WINDOW` | Lets the focus service bring HeyMey back to the front (background activity start) during a session | Special app access; no Play declaration form; prominent disclosure expected | Disclosure screen exists (same file, "Let HeyMey bring you back"). Note: Android Go phones cannot grant it, so blocking reports "needs a permission" there |
| `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_SPECIAL_USE` | `FocusGuardService` (type `specialUse`, subtype text in the manifest) | Play Console foreground service declaration with a description and a short video: <https://support.google.com/googleplay/android-developer/answer/13392821> | Keep. Declaration text below |
| `POST_NOTIFICATIONS` | Focus session notice, study reminder, pushed alerts | Runtime permission (Android 13+) | Asked after the first finished activity, or from Settings and Alert settings, never at start |
| `WAKE_LOCK`, `com.google.android.c2dm.permission.RECEIVE` | Added by Firebase Cloud Messaging to receive pushes | None | Keep |
| `com.google.android.gms.permission.AD_ID` | Removed with `tools:node="remove"` | Declare "no advertising ID" in Play Console | Removed |
| `CAMERA` | Cam focus and cam study rooms, off by default | Runtime permission; disclose in Data safety only if data leaves the device to us | Asked after a reason screen when the learner taps "Camera on". Video goes peer to peer, never to HeyMey servers |
| `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS` | Talking in a study room, off by default | Runtime permission | Asked after a reason screen when the learner taps "Mic on" |
| `WRITE_EXTERNAL_STORAGE` | Removed with `tools:node="remove"` | | Removed |
| `REQUEST_INSTALL_PACKAGES` | Declared in the sideload APK only (`app/src/installer/AndroidManifest.xml`, added by `app/build.gradle.kts` unless the task is `bundle*`) | Restricted on Play | Not in the Play bundle. The sideload build downloads its own update inside the app and opens Android's installer; the Play build never downloads APKs |

The `in_app_purchase` plugin adds `com.android.vending.BILLING` through manifest merge; that is expected.

**Foreground service declaration text (Play Console, App content, Foreground service permissions):**

> HeyMey's focus timer lets a learner choose apps to keep closed while they study. When the learner starts a focus
> session with blocking on, a foreground service with a visible notification runs until the session ends. About once
> a second it checks which app is in front, and if it is one the learner chose to block, it brings HeyMey back. The
> service stops itself when the session ends or the learner stops it. It cannot be deferred or interrupted, because
> blocking only works while the session is running. Video: start a focus session, open a blocked app, HeyMey returns,
> end the session, the notification disappears.

Record that video on a test phone before submitting (founder or QA). Do not use a mock-up.

## 4. App quality for review

| Item | State |
| --- | --- |
| Adaptive icon | `mipmap-anydpi-v26/ic_launcher.xml` with background, foreground and a monochrome layer for Android 13+ themed icons |
| Splash | Android 12+ system splash with the launcher icon on the theme background (`LaunchTheme`, light and night). Flutter removes it on the first frame |
| Start without network | The app opens offline: the update check and catalogue fail silently or show the offline state; the update check never blocks study (`appUpdateProvider` returns "no prompt" on any error) |
| Back button | `go_router` handles system back; dialogs close on back. A running focus session asks before ending (`PopScope` in `focus_screens.dart`). Exam Hall has no `PopScope` guard: on the internal track, check what system back does mid-mock, and ask the app owner for a confirm step if it loses work |
| Predictive back (Android 14+) | `android:enableOnBackInvokedCallback="true"` on the application; Flutter's `PopScope` keeps working |
| Edge-to-edge (Android 15+) | Enforced by targetSdk 35+. Flutter draws edge to edge; screens use `SafeArea`. Check the status and gesture bars on a real Android 15 phone before submitting (shot list in `listing.md`) |
| 64-bit | Yes (see section 2) |
| Crashes and ANRs | Sentry, when the build has `SENTRY_DSN` (`docs/DEPLOYMENT_SECRETS.md`). The Play bundle is obfuscated, so its Dart stack traces need the `build/symbols` files from the workflow artifact. Also check Play Console's pre-launch report and Android vitals |

## 5. Pre-launch checklist

- [ ] Founder decisions F1 to F6 below are made and written in `aidlc/decisions.md`.
- [ ] Google Play developer account in the name of HeyMey Technologies (organisation account, D-U-N-S number).
- [ ] `heymey.app/privacy`, `heymey.app/terms`, `heymey.app/refunds` and `heymey.app/delete-account` are live, with
      every "Founder to decide" placeholder filled.
- [ ] Production API is live and `API_BASE_URL` points at it for the Play build.
- [ ] `mobile-release` workflow run (manual) produced a signed bundle; `bundletool` or Play Console's App bundle
      explorer shows `targetSdk 36`, `minSdk 24`, 64-bit libraries and the expected permissions.
- [ ] Internal testing track: install from Play on a 3 GB budget phone and a recent phone; sign in with the reviewer
      account; complete a lesson, a practice set, a mock, a focus session with blocking, and account deletion.
- [ ] Pre-launch report has no crashes and no policy warnings.
- [ ] Data safety form filled from `data-safety.md`; content rating questionnaire from `listing.md`.
- [ ] Foreground service declaration with the video.
- [ ] Store listing text and graphics from `listing.md`, checked by the founder.
- [ ] Vercel team on Pro before any real payment (CLAUDE.md section 3).
- [ ] No deploys during stall hours.

## 6. Founder decisions

| # | Decision | Recommendation |
| --- | --- | --- |
| F1 | Package name. It can never change after the first upload | Keep `app.heymey.heymey_mobile` so beta testers upgrade in place. Choose `app.heymey` only if you accept that beta testers reinstall |
| F2 | Play App Signing key | Upload the existing release key as the **app signing key** (Play Console offers "use existing key", with Google's PEPK tool) and then make a new upload key. Then a phone with the sideload APK can update to the Play version without uninstalling. If Play generates a new signing key instead, sideload users must uninstall first and lose nothing on the server, but lose local offline data |
| F3 | Billing in the Play build | See `billing.md`. Recommended: Play Billing only for one-time products at launch; no auto-renew on Play until server notifications are built |
| F4 | Target audience | 18 and over at launch (matches CLAUDE.md: under-18s only join the waitlist). Revisit when guardian consent ships |
| F5 | Games with spin and slot visuals | Answer the content rating questionnaire honestly (simulated gambling: yes). Expect a higher age rating. Recommended: keep it, since the audience is 18+ |
| F6 | Reviewer access | A dedicated mailbox for Google's reviewers (see `listing.md`, App access). No sign-in bypass in code |

## 7. Play Console steps for the founder

1. Create the developer account as an organisation (HeyMey Technologies): D-U-N-S number, verified contact details,
   one-time registration fee. A personal account created after November 2023 must run a closed test with at least 12
   testers for 14 days before it can publish to production
   (<https://support.google.com/googleplay/android-developer/answer/14151465>); an organisation account does not.
2. Create the app: name "HeyMey", default language English (India), App, Free (in-app products are separate).
3. Setup, App integrity: choose Play App Signing and upload the existing key (decision F2).
4. App content: privacy policy `https://heymey.app/privacy`; app access (reviewer account from `listing.md`); ads: no;
   content rating questionnaire; target audience (decision F4); data safety (`data-safety.md`); government app: no;
   financial features: none; health: none; news app: no; account deletion URL `https://heymey.app/delete-account`;
   foreground service declaration (section 3).
5. Store listing: texts and graphics from `listing.md`; category Education; contact email; website `https://heymey.app`.
6. Monetise (only after decision F3): set up a payments profile, then create one-time products whose ids match the
   server catalogue (`sparks_100`, `sparks_300`, `sparks_800`, `pro_1m`, `pro_3m`, `pro_12m`, `exam_pass`) at the
   same GST-inclusive prices. Create a service account with "View financial data" and "Manage orders" and give its
   JSON key to Vercel as `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`, with `GOOGLE_PLAY_PACKAGE_NAME`.
7. Testing, Internal testing: create a release, upload the `.aab` from the `mobile-release` workflow artifact, add
   testers, roll out. Fix anything the pre-launch report finds.
8. Closed or open testing if you want a wider beta, then Production: countries India, staged rollout starting at 10%.
9. After publishing, update `heymey.app/try` so Android visitors are offered Google Play first and the APK second.
