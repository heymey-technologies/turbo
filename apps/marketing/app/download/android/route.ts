/**
 * Android download on our own domain: heymey.app/download/android redirects to the latest release APK (the file is not proxied, to keep Vercel origin transfer low). The release
 * workflow keeps a stable "heymey-latest.apk" asset up to date.
 */
export const runtime = "edge";

import { MAX_HOPS, isAllowedUpstream, lengthWithinCap, normalisedSearch } from "../../../lib/apk-guard";

// Read on the server only; never sent to the browser.
const SOURCE =
  process.env.APK_SOURCE_URL ??
  ["https:", "", "github.com", "heymey-technologies", "turbo", "releases", "download", "latest", "heymey-latest.apk"].join("/");

const unavailable = () =>
  new Response("The download is not available right now. Please try again in a few minutes.", {
    status: 503,
    headers: { "content-type": "text/plain; charset=utf-8", "retry-after": "120" },
  });

/** Follows redirects by hand so every hop is checked against the host allowlist. */
async function fetchAllowed(method: string): Promise<Response | null> {
  let url = SOURCE;
  for (let hop = 0; hop <= MAX_HOPS; hop++) {
    if (!isAllowedUpstream(url)) return null;
    const res = await fetch(url, { method, redirect: "manual", cache: "no-store" });
    if (res.status >= 300 && res.status < 400) {
      const next = res.headers.get("location");
      if (!next) return null;
      url = new URL(next, url).toString();
      continue;
    }
    return res;
  }
  return null;
}

export async function GET(request: Request): Promise<Response> {
  const requestUrl = new URL(request.url);
  // Only ?check=1 is meaningful. Any other query string would be a separate CDN cache key, so send it to the clean URL.
  const wanted = normalisedSearch(requestUrl.search);
  if (requestUrl.search !== wanted) {
    return new Response(null, {
      status: 302,
      headers: { location: `${requestUrl.pathname}${wanted}`, "cache-control": "public, max-age=3600" },
    });
  }
  if (wanted === "?check=1") {
    // Uptime check: headers only, so the file itself never moves through this function.
    const upstream = await fetchAllowed("HEAD");
    if (!upstream || !upstream.ok || !lengthWithinCap(upstream.headers.get("content-length"))) return unavailable();
    return new Response(null, {
      status: 200,
      headers: {
        "content-type": "application/vnd.android.package-archive",
        "cache-control": "public, max-age=0, s-maxage=300",
        "x-content-type-options": "nosniff",
      },
    });
  }
  // The download itself goes straight from the release host to the phone. Streaming ~40 MB through Vercel counted
  // as Fast Origin Transfer on every install, so the function now only answers with a short, cacheable redirect.
  if (!isAllowedUpstream(SOURCE)) return unavailable();
  return new Response(null, {
    status: 302,
    headers: {
      location: SOURCE,
      "cache-control": "public, max-age=0, s-maxage=300, stale-while-revalidate=600",
      "x-content-type-options": "nosniff",
    },
  });
}
