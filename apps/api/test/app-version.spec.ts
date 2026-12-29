import { describe, expect, it } from "vitest";
import { ANDROID_RELEASE_MANIFEST_URL, AndroidReleaseFeed, parseManifest, PREVIOUS_RELEASE_MANIFEST_URL, RELEASE_CACHE_MS } from "../src/health/android-release.js";
import { ANDROID_DOWNLOAD_URL, AppVersionController, DEFAULT_RELEASE_NOTES, PLAY_LISTING_URL } from "../src/health/app-version.controller.js";

const settingsWith = (values: Record<string, string | number>) =>
  ({
    text: async (key: string, fallback: string) => (typeof values[key] === "string" ? (values[key] as string) : fallback),
    int: async (key: string, fallback: number) => (typeof values[key] === "number" ? (values[key] as number) : fallback),
  }) as never;

const feedOf = (release: { versionName: string; versionCode: number; publishedAt: string | null } | null) =>
  ({ latest: async () => release }) as unknown as AndroidReleaseFeed;

const RELEASE = { versionName: "0.1.0", versionCode: 482_000, publishedAt: "2026-12-03T10:00:00.000Z" };
const flagsOf = (on: boolean | "throws") =>
  ({ isOn: async () => (on === "throws" ? Promise.reject(new Error("db down")) : on) }) as never;
const controller = (values: Record<string, string | number>, release: typeof RELEASE | null = RELEASE, flags = flagsOf(true)) =>
  new AppVersionController(settingsWith(values), feedOf(release), flags);

describe("GET /v1/app/version flags", () => {
  it("reports growth.pro_nudges for every platform", async () => {
    expect((await controller({}).version({ platform: "android" })).flags).toEqual({ "growth.pro_nudges": true });
    expect((await controller({}, RELEASE, flagsOf(false)).version({ platform: "web" })).flags).toEqual({ "growth.pro_nudges": false });
    expect((await controller({}).version({ platform: "ios" })).flags).toEqual({ "growth.pro_nudges": true });
    expect((await controller({}).version({ platform: "android", channel: "play" })).flags).toEqual({ "growth.pro_nudges": true });
  });

  it("uses the flag's default when the read throws and never breaks the update check", async () => {
    const r = await controller({}, RELEASE, flagsOf("throws")).version({ platform: "android" });
    expect(r.flags).toEqual({ "growth.pro_nudges": true });
    expect(r.latestBuild).toBe(482_000);
  });
});

describe("GET /v1/app/version (GitHub APK)", () => {
  it("offers the newest GitHub build and keeps the required build from Desk", async () => {
    const c = controller({ "app.android.min_build": 481_000, "app.android.release_notes": "New update screens." });
    expect(await c.version({ platform: "android" })).toEqual({
      platform: "android",
      channel: "sideload",
      latestVersion: "0.1.0",
      latestBuild: 482_000,
      softUpdate: true,
      minBuild: 481_000,
      publishedAt: "2026-12-03T10:00:00.000Z",
      minVersion: "0.0.0",
      releaseNotes: "New update screens.",
      downloadUrl: ANDROID_DOWNLOAD_URL,
      flags: { "growth.pro_nudges": true },
    });
  });

  it("does not offer the build when Desk switched soft updates off, but still reports it", async () => {
    const r = await controller({ "app.android.soft_update": 0 }).version({ platform: "android" });
    expect(r.softUpdate).toBe(false);
    expect(r.latestBuild).toBe(482_000);
  });

  it("never requires a build newer than the newest one people can install", async () => {
    expect((await controller({ "app.android.min_build": 999_999 }).version({})).minBuild).toBe(482_000);
  });

  it("keeps the required build when the release file cannot be read, and offers nothing", async () => {
    const r = await controller({ "app.android.min_build": 481_000 }, null).version({});
    expect(r).toMatchObject({ latestBuild: 0, softUpdate: false, minBuild: 481_000, latestVersion: "0.0.0", publishedAt: null });
  });

  it("ignores a negative required build and a badly formed legacy version", async () => {
    const r = await controller({ "app.android.min_build": -5, "app.android.min_version": "v9" }).version({});
    expect(r.minBuild).toBe(0);
    expect(r.minVersion).toBe("0.0.0");
  });

  it("passes the legacy version floor for apps built before build numbers", async () => {
    expect((await controller({ "app.android.min_version": "0.1.1" }).version({})).minVersion).toBe("0.1.1");
  });

  it("falls back to the default notes when Desk notes are blank", async () => {
    expect((await controller({ "app.android.release_notes": "   " }).version({})).releaseNotes).toBe(DEFAULT_RELEASE_NOTES);
  });
});

describe("GET /v1/app/version (Google Play)", () => {
  it("uses the Play numbers from Desk and links to the Play listing", async () => {
    const r = await controller({ "app.play.latest_build": 480_000, "app.play.min_build": 470_000 }).version({ platform: "android", channel: "play" });
    expect(r).toMatchObject({ channel: "play", latestBuild: 480_000, softUpdate: true, minBuild: 470_000, downloadUrl: PLAY_LISTING_URL });
  });

  it("offers nothing before a Play release is live, and caps the required build at the live one", async () => {
    expect(await controller({}).version({ channel: "play" })).toMatchObject({ latestBuild: 0, softUpdate: false, minBuild: 0 });
    const r = await controller({ "app.play.latest_build": 480_000, "app.play.min_build": 490_000 }).version({ channel: "play" });
    expect(r.minBuild).toBe(480_000);
  });
});

describe("GET /v1/app/version (web and iOS)", () => {
  it("never prompts", async () => {
    for (const platform of ["web", "ios"]) {
      const r = await controller({ "app.android.min_build": 1 }).version({ platform });
      expect(r).toMatchObject({ platform, latestBuild: 0, softUpdate: false, minBuild: 0, latestVersion: "0.0.0", minVersion: "0.0.0" });
    }
  });

  it("rejects an unknown channel", async () => {
    await expect(controller({}).version({ channel: "beta" })).rejects.toThrow();
  });
});

describe("AndroidReleaseFeed", () => {
  it("parses only a well-formed manifest", () => {
    expect(parseManifest({ versionName: "0.1.0", versionCode: 482_000, publishedAt: "2026-12-03T10:00:00Z" })).toEqual({
      versionName: "0.1.0",
      versionCode: 482_000,
      publishedAt: "2026-12-03T10:00:00.000Z",
    });
    expect(parseManifest({ versionName: "0.1.0", versionCode: 482_000 })?.publishedAt).toBeNull();
    for (const bad of [null, "x", {}, { versionName: "v1", versionCode: 1 }, { versionName: "0.1.0", versionCode: 0 }, { versionName: "0.1.0", versionCode: 1.5 }]) {
      expect(parseManifest(bad)).toBeNull();
    }
  });

  it("caches for five minutes, then reads again", async () => {
    let t = 0;
    let calls = 0;
    const feed = new AndroidReleaseFeed(
      async () => {
        calls++;
        return { ok: true, json: async () => ({ versionName: "0.1.0", versionCode: 100 + calls }) };
      },
      () => t,
    );
    expect((await feed.latest())?.versionCode).toBe(101);
    t = RELEASE_CACHE_MS - 1;
    expect((await feed.latest())?.versionCode).toBe(101);
    t = RELEASE_CACHE_MS;
    expect((await feed.latest())?.versionCode).toBe(102);
    expect(calls).toBe(2);
  });

  it("reads the current repository first and the previous one only when it gives no usable answer", async () => {
    const run = async (answers: Record<string, unknown>) => {
      const asked: string[] = [];
      const feed = new AndroidReleaseFeed(
        async (url) => {
          asked.push(url);
          return { ok: url in answers, json: async () => answers[url] };
        },
        () => 0,
      );
      return { code: (await feed.latest())?.versionCode, asked };
    };
    const current = { versionName: "0.1.0", versionCode: 20 };
    const previous = { versionName: "0.1.0", versionCode: 10 };
    expect(await run({ [ANDROID_RELEASE_MANIFEST_URL]: current, [PREVIOUS_RELEASE_MANIFEST_URL]: previous })).toEqual({ code: 20, asked: [ANDROID_RELEASE_MANIFEST_URL] });
    expect(await run({ [PREVIOUS_RELEASE_MANIFEST_URL]: previous })).toEqual({ code: 10, asked: [ANDROID_RELEASE_MANIFEST_URL, PREVIOUS_RELEASE_MANIFEST_URL] });
  });

  it("keeps the last good release when GitHub fails, and returns null when it never answered", async () => {
    let t = 0;
    let fail = false;
    const feed = new AndroidReleaseFeed(
      async () => {
        if (fail) throw new Error("offline");
        return { ok: true, json: async () => ({ versionName: "0.1.0", versionCode: 7 }) };
      },
      () => t,
    );
    expect((await feed.latest())?.versionCode).toBe(7);
    fail = true;
    t = RELEASE_CACHE_MS;
    expect((await feed.latest())?.versionCode).toBe(7);
    expect(await new AndroidReleaseFeed(async () => ({ ok: false, json: async () => ({}) }), () => 0).latest()).toBeNull();
    expect(await new AndroidReleaseFeed(async () => ({ ok: true, json: async () => ({ versionName: "nope" }) }), () => 0).latest()).toBeNull();
  });
});
