# App updates (Android)

How phones learn about a new version, and how staff control it from Desk. Reworked on 2026-12-03, after the
GitHub APK told people to update even when they had the newest build: the API sent `X-Min-App-Version: 1.0.0` while
every beta is named `0.1.0`. That header no longer exists.

## How it works

Every Android build carries a **build number** (versionCode). `tools/release/version-code.mjs` sets it to the
minutes since 2026-01-01, so it only grows and the GitHub APK and the Play build share one counter. The version name
(`0.1.0`) is for display only. Every beta has the same name, so names cannot tell builds apart.

The app calls `GET /v1/app/version?platform=android&channel=sideload|play` when it opens, and again when it comes back
to the front after 6 hours. The answer has:

| Field | GitHub APK (`sideload`) | Google Play (`play`) |
| --- | --- | --- |
| `latestBuild` | From `heymey-latest.json` on the `latest` GitHub release, which `android-beta` uploads after each APK | Desk setting `app.play.latest_build` |
| `softUpdate` | Desk setting `app.android.soft_update` = 1 and a release exists | `app.play.latest_build` > 0 |
| `minBuild` | Desk setting `app.android.min_build` | Desk setting `app.play.min_build` |
| `releaseNotes` | Desk setting `app.android.release_notes` (both channels) | same |

The API caps `minBuild` at `latestBuild`, so nobody is asked for a build they cannot install. If GitHub cannot be
reached, the API keeps the last good answer, or offers nothing. An update check never blocks study.

On the phone:

- **Build below `minBuild`: hard update.** A full screen with Mey. "Download the update" on the GitHub APK, or "Update
  on Google Play" on the Play build, and "I have updated. Check again". On the GitHub APK it also lists the three
  install steps. Nothing else in the app opens until the phone updates.
- **Build below `latestBuild` and `softUpdate` is true: soft update.** A sheet with Mey and what's new. "Update now"
  starts the download, and on the GitHub APK the sheet then shows the three install steps. On the Play build it opens
  Google Play's own update screen. "Later" hides that build for 3 days on that phone.
- **A request answered 426 `APP_UPDATE_REQUIRED`** shows the hard screen at once.
- **Build 0** (a local `flutter run`) is never offered a build. Web and iOS never get a prompt.

Old APKs, built before build numbers, compare version names. They are told to update only if Desk sets
`app.android.min_version` above `0.1.0`. Leave it at `0.0.0` unless every old APK must stop.

## Release a GitHub APK

1. Merge to `main` a change under `apps/mobile/`, `dart/`, `tools/release/` or the workflow. API-only and docs-only
   merges build nothing, so phones are not offered an identical app.
2. `android-beta` builds and signs the APK, publishes `v0.1.0-beta.<date>.<run>`, then moves `latest` and uploads
   `heymey-latest.apk` followed by `heymey-latest.json`.
3. Within 5 minutes, Desk > Flags and switches > **App updates** shows the new build as "Newest". Phones on older
   builds see the soft sheet the next time they open the app.
4. Optional: edit "What's new" in the same card before or after the release.

## Force an update (hard)

Use this only when an older build is broken or unsafe, or the API changed in a way old builds cannot handle.

1. Wait until the fixed build is the "Newest" in the App updates card.
2. Press **Require the newest build** and confirm. Every older GitHub build is blocked within a minute.
3. To undo, press **Stop requiring**.

## Google Play (after launch)

1. Roll out the release in Play Console.
2. When Play shows it as live, enter its versionCode in App updates > Google Play > **Live build**. Play phones on
   older builds are offered it.
3. To force it, set **Required Play build** to that number. It is never applied above the live build.

## Checks

```sh
curl -s "https://api.heymey.app/v1/app/version?platform=android&channel=sideload"
curl -s "https://api.heymey.app/v1/app/version?platform=android&channel=play"
curl -sL "https://github.com/heymey-technologies/turbo/releases/download/latest/heymey-latest.json"
```

The `latestBuild` from the API should equal `versionCode` in the JSON file (allow 5 minutes for the cache).
