// Pure helpers for /download/android, kept free of imports so tools/test-apk-guard.mjs can run them directly.
export const ALLOWED_HOSTS = [
  "github.com",
  "objects.githubusercontent.com",
  "release-assets.githubusercontent.com",
  "dl.heymey.app",
];
export const MAX_APK_BYTES = 250 * 1024 * 1024;
export const MAX_HOPS = 5;

export function isAllowedUpstream(url: string): boolean {
  try {
    const u = new URL(url);
    return u.protocol === "https:" && ALLOWED_HOSTS.includes(u.hostname);
  } catch {
    return false;
  }
}

/** True when the length is missing or within the cap; false when it is over the cap or not a number. */
export function lengthWithinCap(length: string | null): boolean {
  if (length === null) return true;
  const n = Number(length);
  return Number.isFinite(n) && n >= 0 && n <= MAX_APK_BYTES;
}

/** Normalised path for the request: only `check=1` is kept, so other params cannot create CDN cache keys. */
export function normalisedSearch(search: string): string {
  return new URLSearchParams(search).get("check") === "1" ? "?check=1" : "";
}
