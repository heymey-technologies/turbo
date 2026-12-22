/** Where heymey.app/try sends each device. Pure functions, so they are easy to test. */
export const WEB_APP_URL = "https://app.heymey.app/";
// Served from our own domain; the route streams the latest release.
export const APK_URL = "https://heymey.app/download/android";

export type Device = "android" | "ios" | "other";

/** iPhone and iPad (including iPadOS, which reports itself as a Mac with a touch screen). */
export function isIos(ua: string, maxTouchPoints = 0): boolean {
  return /iphone|ipad|ipod/i.test(ua) || (/macintosh/i.test(ua) && maxTouchPoints > 1);
}

export function detectDevice(ua: string, maxTouchPoints = 0): Device {
  if (/android/i.test(ua)) return "android";
  return isIos(ua, maxTouchPoints) ? "ios" : "other";
}

/** Keep only a short, safe source tag such as "flex", "poster" or "table". */
export function cleanSrc(raw: string | null): string | null {
  if (!raw) return null;
  const v = raw.toLowerCase();
  return /^[a-z0-9-]{1,24}$/.test(v) ? v : null;
}

export function withSrc(url: string, src: string | null): string {
  if (!src) return url;
  const u = new URL(url);
  u.searchParams.set("src", src);
  return u.toString();
}

/** `?to=android` or `?to=web` lets someone on the wrong device pick, e.g. a laptop user who wants the APK. */
export function chooseDevice(ua: string, maxTouchPoints: number, to: string | null): Device {
  if (to === "android") return "android";
  if (to === "web") return "other";
  return detectDevice(ua, maxTouchPoints);
}

/** Destination for a device: Android downloads the app, everyone else opens the web app (a PWA on iPhone). */
export function destination(device: Device, src: string | null): string {
  return device === "android" ? withSrc(APK_URL, src) : withSrc(WEB_APP_URL, src);
}
