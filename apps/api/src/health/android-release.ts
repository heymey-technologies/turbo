/**
 * The newest GitHub APK, read from the small JSON file the android-beta workflow uploads next to heymey-latest.apk on
 * the moving `latest` release. Release downloads are served from GitHub's file CDN, not its rate-limited REST API.
 * Each serverless instance keeps the answer for 5 minutes; a failed read keeps the last good answer (or none), so the
 * update check never fails a request.
 */
export const ANDROID_RELEASE_MANIFEST_URL = "https://github.com/heymey-technologies/turbo/releases/download/latest/heymey-latest.json";
/** The repository before the December 2026 move. Read only when the current one gives no usable answer; remove once it is archived. */
export const PREVIOUS_RELEASE_MANIFEST_URL = "https://github.com/hellomey/turbo/releases/download/latest/heymey-latest.json";

const NAME = /^\d{1,4}\.\d{1,4}\.\d{1,4}$/;

/** The manifest, or null when any field is missing or out of range (a bad file never forces an update). */
export function parseManifest(raw: unknown): AndroidRelease | null {
  if (typeof raw !== "object" || raw === null) return null;
  const m = raw as Record<string, unknown>;
  const { versionName, versionCode, publishedAt } = m;
  if (typeof versionName !== "string" || !NAME.test(versionName)) return null;
  if (typeof versionCode !== "number" || !Number.isInteger(versionCode) || versionCode < 1 || versionCode > 2_100_000_000) return null;
  const at = typeof publishedAt === "string" && !Number.isNaN(Date.parse(publishedAt)) ? new Date(publishedAt).toISOString() : null;
  return { versionName, versionCode, publishedAt: at };
}

export interface AndroidRelease {
  versionName: string;
  versionCode: number;
  publishedAt: string | null;
}

type Fetch = (url: string, init: { signal: AbortSignal; redirect: "follow" }) => Promise<{ ok: boolean; json(): Promise<unknown> }>;

export const RELEASE_CACHE_MS = 5 * 60_000;
const TIMEOUT_MS = 2_500;

export class AndroidReleaseFeed {
  private cache: { at: number; value: AndroidRelease | null } | null = null;

  /** `now` is the server clock in milliseconds (the Clock port); tests pass a fake one. */
  constructor(
    private readonly fetchFn: Fetch,
    private readonly now: () => number,
    private readonly urls: readonly string[] = [ANDROID_RELEASE_MANIFEST_URL, PREVIOUS_RELEASE_MANIFEST_URL],
  ) {}

  async latest(): Promise<AndroidRelease | null> {
    const t = this.now();
    if (this.cache && t - this.cache.at < RELEASE_CACHE_MS) return this.cache.value;
    const value = (await this.read()) ?? this.cache?.value ?? null;
    this.cache = { at: t, value };
    return value;
  }

  private async read(): Promise<AndroidRelease | null> {
    for (const url of this.urls) {
      const release = await this.readFrom(url);
      if (release) return release;
    }
    return null;
  }

  private async readFrom(url: string): Promise<AndroidRelease | null> {
    try {
      const res = await this.fetchFn(url, { signal: AbortSignal.timeout(TIMEOUT_MS), redirect: "follow" });
      if (!res.ok) return null;
      return parseManifest(await res.json());
    } catch {
      return null;
    }
  }
}
