import type { ImageStorage } from "@heymey/domain/modules/feed";

/** The private bucket for post images (infra/supabase/sql/012_rls_grants.sql). */
export const POST_IMAGES_BUCKET = "post-images";
/** The private bucket for squad chat images (infra/supabase/sql/043_chat_images_bucket.sql). */
export const CHAT_IMAGES_BUCKET = "chat-images";
/** Supabase signed upload tokens last two hours; we tell the app one hour, the same as the claim window. */
const UPLOAD_URL_TTL_MS = 60 * 60 * 1000;
const TIMEOUT_MS = 8_000;

type Fetch = typeof fetch;

/**
 * Supabase Storage over its REST API with the service role key (server only). The app never gets the key: it gets one
 * signed upload URL per object path the server chose, and signed read URLs that expire. Errors never include the key.
 */
export class SupabaseImageStorage implements ImageStorage {
  private readonly base: string;

  constructor(
    url: string,
    private readonly serviceKey: string,
    private readonly bucket = POST_IMAGES_BUCKET,
    private readonly http: Fetch = fetch,
    private readonly now: () => Date = () => new Date(),
  ) {
    this.base = `${url.replace(/\/+$/, "")}/storage/v1`;
  }

  private headers(extra: Record<string, string> = {}) {
    return { authorization: `Bearer ${this.serviceKey}`, apikey: this.serviceKey, ...extra };
  }

  private objectPath(path: string) {
    // <owner id>/<object id>.<ext>, and direct/<chat id>/<object id>.<ext> for one-to-one chat photos.
    if (!/^(direct\/)?[0-9a-f-]{36}\/[0-9a-f-]{36}\.(jpg|png|webp)$/.test(path)) throw new Error("unexpected object path");
    return `${this.bucket}/${path}`;
  }

  async signUpload(path: string) {
    const res = await this.http(`${this.base}/object/upload/sign/${this.objectPath(path)}`, {
      method: "POST",
      headers: this.headers({ "content-type": "application/json" }),
      body: "{}",
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (!res.ok) throw new Error(`storage sign upload failed: HTTP ${res.status}`);
    const body = (await res.json()) as { url?: string };
    if (!body.url) throw new Error("storage sign upload: no url");
    return { url: `${this.base}${body.url}`, expiresAt: new Date(this.now().getTime() + UPLOAD_URL_TTL_MS) };
  }

  async stat(path: string) {
    const res = await this.http(`${this.base}/object/authenticated/${this.objectPath(path)}`, {
      method: "HEAD",
      headers: this.headers(),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (res.status === 400 || res.status === 404) return null;
    if (!res.ok) throw new Error(`storage stat failed: HTTP ${res.status}`);
    const bytes = Number(res.headers.get("content-length") ?? "0");
    const contentType = (res.headers.get("content-type") ?? "").split(";")[0]?.trim().toLowerCase() ?? "";
    return { bytes: Number.isFinite(bytes) ? bytes : 0, contentType };
  }

  async signRead(paths: string[], ttlSeconds: number) {
    const out = new Map<string, string>();
    const unique = [...new Set(paths)];
    if (!unique.length) return out;
    for (const p of unique) this.objectPath(p);
    const res = await this.http(`${this.base}/object/sign/${this.bucket}`, {
      method: "POST",
      headers: this.headers({ "content-type": "application/json" }),
      body: JSON.stringify({ expiresIn: ttlSeconds, paths: unique }),
      signal: AbortSignal.timeout(TIMEOUT_MS),
    }).catch(() => null);
    // Images are decoration on a post: when signing fails, the post still shows (without them) instead of failing.
    if (!res?.ok) return out;
    const rows = (await res.json().catch(() => [])) as { path?: string; signedURL?: string | null; error?: string | null }[];
    for (const r of Array.isArray(rows) ? rows : []) if (r.path && r.signedURL && !r.error) out.set(r.path, `${this.base}${r.signedURL}`);
    return out;
  }

  async remove(paths: string[]) {
    const unique = [...new Set(paths)];
    for (let i = 0; i < unique.length; i += 100) {
      const chunk = unique.slice(i, i + 100);
      for (const p of chunk) this.objectPath(p);
      const res = await this.http(`${this.base}/object/${this.bucket}`, {
        method: "DELETE",
        headers: this.headers({ "content-type": "application/json" }),
        body: JSON.stringify({ prefixes: chunk }),
        signal: AbortSignal.timeout(TIMEOUT_MS),
      });
      if (!res.ok && res.status !== 404) throw new Error(`storage remove failed: HTTP ${res.status}`);
    }
  }
}

/** Null (image posting off) unless both settings are present. */
export function imageStorageFrom(env: { SUPABASE_URL?: string | undefined; SUPABASE_SERVICE_ROLE_KEY?: string | undefined }): ImageStorage | null {
  return env.SUPABASE_URL && env.SUPABASE_SERVICE_ROLE_KEY ? new SupabaseImageStorage(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY) : null;
}

/** The private bucket for Help images (infra/supabase/sql/047_help_images_bucket.sql). */
export const HELP_IMAGES_BUCKET = "help-images";

/** Null (Help photos off) unless both settings are present. */
export function helpImageStorageFrom(env: { SUPABASE_URL?: string | undefined; SUPABASE_SERVICE_ROLE_KEY?: string | undefined }): ImageStorage | null {
  return env.SUPABASE_URL && env.SUPABASE_SERVICE_ROLE_KEY
    ? new SupabaseImageStorage(env.SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY, HELP_IMAGES_BUCKET)
    : null;
}
