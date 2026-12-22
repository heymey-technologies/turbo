import { z } from "../zod.js";

/**
 * The in-app update check (release 2.1, item 11; reworked 2026-12-03). Android apps compare their build number
 * (versionCode, one ever-growing counter shared by the GitHub APK and the Play build) with the server's:
 * - `latestBuild`: the newest build for the channel. GitHub: read from the `heymey-latest.json` that CI publishes with
 *   every APK. Play: set by staff in Desk once a Play release is live.
 * - `minBuild`: builds below it must update before they continue (hard update). Set by staff in Desk.
 * Web and iOS never get a prompt. Version names stay for display and for apps built before build numbers.
 */
export const AppVersionQuery = z.object({
  platform: z.enum(["android", "ios", "web"]).default("android"),
  /** How the app was installed: `sideload` (APK from heymey.app / GitHub) or `play` (Google Play). */
  channel: z.enum(["sideload", "play"]).default("sideload"),
});

export const AppVersion = z
  .object({
    platform: z.enum(["android", "ios", "web"]),
    channel: z.enum(["sideload", "play"]),
    /** Newest released version name, e.g. "0.1.0". "0.0.0" means none is published. Display only. */
    latestVersion: z.string(),
    /** Newest released build number. 0 means none is known. */
    latestBuild: z.number().int().min(0),
    /** True when Desk lets older apps be offered `latestBuild` (a prompt the learner can dismiss). */
    softUpdate: z.boolean(),
    /** Builds below this must update before they continue. 0 means no requirement. Never above `latestBuild`. */
    minBuild: z.number().int().min(0),
    /** When the newest build was published, if known. */
    publishedAt: z.iso.datetime().nullable(),
    /** For apps installed before build numbers existed: names below this must update. */
    minVersion: z.string(),
    releaseNotes: z.string(),
    downloadUrl: z.url(),
    /**
     * Server switches the app needs before sign-in. Older servers omit this; the app treats a missing key as off.
     * `growth.pro_nudges`: calm Pro suggestions and the plan screen's value line (Desk > Operations > Flags and switches).
     */
    flags: z.object({ "growth.pro_nudges": z.boolean() }).optional(),
  })
  .openapi("AppVersion");
