import { Controller, Get, Inject, Optional, Query } from "@nestjs/common";
import { AppVersionQuery } from "@heymey/contracts";
import type { SettingsPort } from "@heymey/domain/shared";
import { FLAG_META } from "@heymey/domain/modules/liveops";
import { parse } from "../platform/zod.js";
import { FLAG_READER, SETTINGS } from "../platform/tokens.js";
import { AndroidReleaseFeed } from "./android-release.js";

/** Where the GitHub APK is downloaded. The marketing site streams the current file from the `latest` release. */
export const ANDROID_DOWNLOAD_URL = "https://heymey.app/download/android";
/** The Play listing: the Play build updates through Google Play, never by downloading an APK. */
export const PLAY_LISTING_URL = "https://play.google.com/store/apps/details?id=app.heymey.heymey_mobile";
export const DEFAULT_RELEASE_NOTES = "Fixes and small improvements.";

const VERSION = /^\d{1,4}\.\d{1,4}\.\d{1,4}$/;
const clean = (v: string) => (VERSION.test(v.trim()) ? v.trim() : "0.0.0");
const build = (n: number) => (Number.isInteger(n) && n > 0 ? n : 0);
/** A required build can never be newer than the newest one people can install, or nobody could get past it. */
const capped = (min: number, latest: number) => (latest > 0 ? Math.min(min, latest) : min);

/**
 * In-app update check (release 2.1 item 11; reworked 2026-12-03). Public: the app asks when it opens and when it comes
 * back after a while, signed in or not. Android compares build numbers; web and iOS never get a prompt. The newest
 * GitHub build comes from the release CI publishes; Desk settings (App updates) say whether to offer it and the oldest
 * build that may still run. Google Play builds use the Play numbers staff enter once a Play release is live.
 */
@Controller()
export class AppVersionController {
  constructor(
    @Inject(SETTINGS) private readonly settings: SettingsPort,
    @Inject(AndroidReleaseFeed) private readonly feed: AndroidReleaseFeed,
    @Optional() @Inject(FLAG_READER) private readonly flagReader?: { isOn(key: string): Promise<boolean> },
  ) {}

  /** Flags the app needs before sign-in. A failed read uses the flag's default, so it never breaks the update check. */
  private async flags(): Promise<{ "growth.pro_nudges": boolean }> {
    const key = "growth.pro_nudges";
    try {
      return { [key]: this.flagReader ? await this.flagReader.isOn(key) : (FLAG_META[key]?.default ?? false) };
    } catch {
      return { [key]: FLAG_META[key]?.default ?? false };
    }
  }

  @Get("v1/app/version")
  async version(@Query() query: unknown) {
    return { ...(await this.versionInfo(query)), flags: await this.flags() };
  }

  private async versionInfo(query: unknown) {
    const { platform, channel } = parse(AppVersionQuery, query);
    const play = channel === "play";
    const none = {
      platform,
      channel,
      latestVersion: "0.0.0",
      latestBuild: 0,
      softUpdate: false,
      minBuild: 0,
      publishedAt: null as string | null,
      minVersion: "0.0.0",
      releaseNotes: DEFAULT_RELEASE_NOTES,
      downloadUrl: play ? PLAY_LISTING_URL : ANDROID_DOWNLOAD_URL,
    };
    if (platform !== "android") return none;

    const [notes, legacyMin] = await Promise.all([
      this.settings.text("app.android.release_notes", DEFAULT_RELEASE_NOTES),
      this.settings.text("app.android.min_version", "0.0.0"),
    ]);
    const common = { ...none, releaseNotes: notes.trim() || DEFAULT_RELEASE_NOTES, minVersion: clean(legacyMin) };

    if (play) {
      const [latest, min] = await Promise.all([this.settings.int("app.play.latest_build", 0), this.settings.int("app.play.min_build", 0)]);
      const latestBuild = build(latest);
      return { ...common, latestBuild, softUpdate: latestBuild > 0, minBuild: capped(build(min), latestBuild) };
    }

    const [offer, min, release] = await Promise.all([
      this.settings.int("app.android.soft_update", 1),
      this.settings.int("app.android.min_build", 0),
      this.feed.latest(),
    ]);
    const latestBuild = release?.versionCode ?? 0;
    return {
      ...common,
      latestVersion: release?.versionName ?? "0.0.0",
      latestBuild,
      softUpdate: offer === 1 && latestBuild > 0,
      minBuild: capped(build(min), latestBuild),
      publishedAt: release?.publishedAt ?? null,
    };
  }
}
