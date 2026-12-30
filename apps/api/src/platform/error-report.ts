/**
 * Sends unexpected server errors (HTTP 500) to Sentry when SENTRY_DSN is set; does nothing otherwise.
 *
 * Only the error's type, its code, the code locations and the route template leave the server. The message never does: database errors
 * can echo emails, codes and answers. No user id, address, headers, query or body. A plain HTTPS call, so no SDK to load on a cold start.
 */
import { randomUUID } from "node:crypto";

export interface ErrorContext {
  requestId: string;
  method: string;
  /** The route template, for example /v1/topics/:id. Never the address that was called. */
  route: string;
}

const PER_MINUTE = 20; // per instance: one broken query must not use up the free monthly quota
let windowStart = -Infinity;
let sent = 0;

export function parseDsn(dsn: string | undefined): { endpoint: string; key: string } | null {
  if (!dsn) return null;
  try {
    const u = new URL(dsn);
    const project = u.pathname.replace(/^\/|\/$/g, "");
    if (u.protocol !== "https:" || !u.username || !/^\d+$/.test(project)) return null;
    return { endpoint: `https://${u.host}/api/${project}/envelope/`, key: u.username };
  } catch {
    return null;
  }
}

/** Stack lines as Sentry frames, oldest call first. Only file, function and position are read from the stack. */
export function frames(stack: string | undefined) {
  const out: { function: string; filename: string; lineno: number; colno: number; in_app: boolean }[] = [];
  for (const line of (stack ?? "").split("\n")) {
    const m = /^\s+at (?:(.+?) \()?((?:file:|node:|\/|[A-Za-z]:\\)[^()]*?):(\d+):(\d+)\)?$/.exec(line);
    const file = m?.[2];
    if (m && file) out.push({ function: m[1] ?? "?", filename: file, lineno: Number(m[3]), colno: Number(m[4]), in_app: !/node_modules|^node:/.test(file) });
  }
  return out.slice(0, 40).reverse();
}

export function buildEvent(error: unknown, ctx: ErrorContext, env: Record<string, string | undefined> = process.env) {
  const e = error instanceof Error ? error : null;
  const raw = (error as { code?: unknown } | null)?.code;
  const code = typeof raw === "string" && /^[A-Z0-9_]{2,40}$/.test(raw) ? raw : undefined;
  return {
    event_id: randomUUID().replaceAll("-", ""),
    timestamp: new Date().toISOString(),
    platform: "node",
    level: "error",
    server_name: "api",
    environment: env.VERCEL_ENV ?? env.NODE_ENV ?? "unknown",
    ...(env.VERCEL_GIT_COMMIT_SHA ? { release: `api@${env.VERCEL_GIT_COMMIT_SHA.slice(0, 12)}` } : {}),
    transaction: `${ctx.method} ${ctx.route}`,
    tags: { requestId: ctx.requestId, ...(code ? { code } : {}) },
    exception: { values: [{ type: e?.name ?? typeof error, value: code ?? "message withheld", stacktrace: { frames: frames(e?.stack) } }] },
  };
}

/** Never throws and never delays the answer to the learner. */
export function reportError(error: unknown, ctx: ErrorContext, send: typeof fetch = fetch): Promise<void> {
  const target = parseDsn(process.env.SENTRY_DSN);
  if (!target) return Promise.resolve();
  const now = performance.now(); // only measures the minute; no server time needed
  if (now - windowStart > 60_000) {
    windowStart = now;
    sent = 0;
  }
  if (++sent > PER_MINUTE) return Promise.resolve();
  const event = buildEvent(error, ctx);
  const body = [{ event_id: event.event_id, sent_at: event.timestamp }, { type: "event" }, event].map((x) => JSON.stringify(x)).join("\n");
  const work = send(target.endpoint, {
    method: "POST",
    headers: { "content-type": "application/x-sentry-envelope", "x-sentry-auth": `Sentry sentry_version=7, sentry_client=heymey-api/1, sentry_key=${target.key}` },
    body,
    signal: AbortSignal.timeout(3000),
  }).then(() => undefined, () => undefined);
  // Vercel may freeze the function once the answer is sent; its request context keeps it awake until this finishes.
  const vercel = (globalThis as Record<symbol, unknown>)[Symbol.for("@vercel/request-context")] as
    | { get?: () => { waitUntil?: (p: Promise<unknown>) => void } | undefined }
    | undefined;
  vercel?.get?.()?.waitUntil?.(work);
  return work;
}
