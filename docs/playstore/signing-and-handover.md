# Signing key and the move from the APK to Google Play

Founder decision F2 in `README.md` (recommended answer below). Nothing here changes billing: Play Billing stays off
(`PLAY_BILLING` is not set), and the Play build sells nothing until F3 in `billing.md` is decided.

## Plan: one signing key for both channels

Android only installs an update over an app when both are signed with the same key. So a phone with the sideload APK
from `dl.heymey.app` can move to the Play version without uninstalling only if Play signs with the key we already use.

1. In Play Console, create the app and choose Play App Signing. At the key step pick "Use an existing key" and
   upload the current release key with Google's PEPK tool. Google then holds it as the **app signing key**.
2. Create a new **upload key** (a fresh keystore). The CI secrets `ANDROID_KEYSTORE_*` for the Play build switch to
   the upload key. The sideload build keeps signing with the original key, so both builds carry the same signature
   once Google re-signs the Play build.
3. Keep `applicationId` (`app.heymey.heymey_mobile`) identical in both builds, and keep the Play `versionCode` above the
   sideload one, because Android refuses a lower versionCode.
4. If the founder lets Play generate a new key instead, sideload users must uninstall first and lose local offline
   data (their server data stays). Do not choose this unless the old key is lost.

The keystore and its passwords stay in GitHub and Play settings only. They never enter the repo.

## What the app does at update time

The in-app update sheet decides by who installed the app, not only by the build:

| Installed by | Button | What happens |
| --- | --- | --- |
| Google Play (`com.android.vending`), any build | Update on Google Play | Play's own update screen, or the Play listing if that is unavailable |
| Anything else (browser, file manager) | Update now | Downloads the APK and opens Android's installer |

The installer package comes from `PackageManager` through the `app.heymey/installer` channel (`installSource` in
`MainActivity.kt`; Dart side in `dart/hm_features/lib/src/app_update/install_source.dart`). While the answer loads, or
if it fails, the sideload wording shows. A Play build (`DISTRIBUTION=play`) always shows the Play wording and never
downloads an APK.

## Moving a learner across

Once F2 is done and the Play listing is live, the update sheet on the sideload APK can point to Play for phones that
want it. That needs a server-side update channel entry and a founder decision, so it is not in this change. The
sideload APK keeps updating itself until then.
