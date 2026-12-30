import { createPrivateKey } from "node:crypto";
import { existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { z } from "zod";

/** Which deployment we are in. "Day" logic always uses Asia/Kolkata regardless (blueprint §37). */
export const HeyMeyEnv = z.enum(["local", "test", "staging", "production"]);
export type HeyMeyEnv = z.infer<typeof HeyMeyEnv>;

export const baseEnv = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  HEYMEY_ENV: HeyMeyEnv.default("local"),
  LOG_LEVEL: z.enum(["trace", "debug", "info", "warn", "error", "fatal"]).default("info"),
  GLITCHTIP_DSN: z.url().optional(),
});

/**
 * DATABASE_URL: what the app uses. Staging/production: the Supabase TRANSACTION pooler (:6543,
 * `?pgbouncer=true&connection_limit=N`); createPrismaClient strips the hints and maps connection_limit to the pool.
 * DIRECT_URL: session/direct connection for `prisma migrate` only (prisma.config.ts). Defaults to DATABASE_URL
 * (local dev, tests). BOLT-0023, ADR-0014.
 */
export const databaseEnv = z.object({
  DATABASE_URL: z.url(),
  DIRECT_URL: z.url().optional(),
});

const LOCAL_DB_HOSTS = new Set(["localhost", "127.0.0.1", "[::1]", "::1"]);
const TLS_SSLMODES = new Set(["require", "verify-ca", "verify-full"]);

/**
 * SEC-P2-M3: in staging/production every non-localhost DATABASE_URL / DIRECT_URL must ask for TLS
 * (`sslmode=require|verify-ca|verify-full`). Returns one message per bad variable. Messages name the variable,
 * NEVER its value (it holds the DB password).
 */
export function databaseTlsIssues(env: Record<string, unknown>): string[] {
  if (env.HEYMEY_ENV !== "production" && env.HEYMEY_ENV !== "staging") return [];
  const issues: string[] = [];
  for (const name of ["DATABASE_URL", "DIRECT_URL"] as const) {
    const v = env[name];
    if (typeof v !== "string" || v === "") continue;
    let u: URL;
    try {
      u = new URL(v);
    } catch {
      issues.push(`${name}: is not a valid URL`);
      continue;
    }
    if (LOCAL_DB_HOSTS.has(u.hostname)) continue;
    if (!TLS_SSLMODES.has(u.searchParams.get("sslmode") ?? "")) {
      issues.push(`${name}: must include sslmode=require (or verify-ca / verify-full) in ${String(env.HEYMEY_ENV)}`);
    }
  }
  return issues;
}

/**
 * Behind Vercel every request arrives through a proxy. With TRUST_PROXY_HOPS at 0 `req.ip` is the proxy, so every user
 * shares one rate-limit bucket. Production logs a warning on every start (only for schemas that include httpEnv); it does not refuse to boot, so a missing variable cannot cause an outage.
 */
export function proxyHopsIssues(env: Record<string, unknown>): string[] {
  if (env.HEYMEY_ENV !== "production" || !("TRUST_PROXY_HOPS" in env)) return [];
  return Number(env.TRUST_PROXY_HOPS) >= 1 ? [] : ["TRUST_PROXY_HOPS must be 1 or more in production (Vercel needs 1); with 0 every user shares one rate-limit bucket"];
}

/** The migration URL: DIRECT_URL, else DATABASE_URL (local dev, where both are the same Postgres). */
export const directUrl = (e: { DATABASE_URL: string; DIRECT_URL?: string | undefined }): string => e.DIRECT_URL ?? e.DATABASE_URL;

export const valkeyEnv = z.object({
  VALKEY_URL: z.url(),
});

/**
 * Transactional email from the API (r24). Primary: Brevo over HTTPS from EMAIL_FROM (300 a day on the free plan).
 * Fallback: Gmail SMTP (about 500 a day), tried when Brevo fails or its daily count is used up. Daily counts per
 * provider live in Postgres ("EmailSendCount"); when every provider is at its limit the API answers
 * EMAIL_QUOTA_EXHAUSTED and the app offers Google or a passkey. Resend is also supported. docs/ENV_SETUP.md "Auth".
 * For Gmail use an App Password (Google account > Security > 2-Step Verification > App passwords), not the account password.
 */
export const emailEnv = z.object({
  EMAIL_PROVIDER: z.enum(["smtp", "brevo", "resend"]).default("brevo"),
  EMAIL_FALLBACK_PROVIDER: z.enum(["smtp", "brevo", "resend", "none"]).default("smtp"),
  SMTP_HOST: z.string().default("smtp.gmail.com"),
  SMTP_PORT: z.coerce.number().int().default(465),
  SMTP_SECURE: z.stringbool().default(true),
  SMTP_USER: z.string().optional(),
  SMTP_PASS: z.string().optional(),
  BREVO_API_KEY: z.string().optional(),
  RESEND_API_KEY: z.string().optional(),
  /** Sender for Brevo and Resend (a verified sender/domain there). */
  EMAIL_FROM: z.string().default("notifications@heymey.app"),
  /** Sender for Gmail SMTP. Gmail only sends as the signed-in account or a verified alias; defaults to SMTP_USER. */
  SMTP_FROM: z.string().optional(),
  /** Stop before the provider's free daily quota (IST day). */
  BREVO_DAILY_LIMIT: z.coerce.number().int().min(0).default(300),
  SMTP_DAILY_LIMIT: z.coerce.number().int().min(0).default(500),
  RESEND_DAILY_LIMIT: z.coerce.number().int().min(0).default(100),
  EMAIL_FROM_NAME: z.string().default("HeyMey"),
  /**
   * Email-code abuse defences (docs/security/otp-abuse.md). OTP_DAILY_BUDGET is the provider quota to protect (Brevo 300);
   * sign-up codes stop at 80% of it and the rest is kept for reset, guardian, delete and Desk codes.
   */
  OTP_DAILY_BUDGET: z.coerce.number().int().min(0).default(300),
  /** Emergency switch. "off" turns the client, device, block, DNS, bot-check and budget layers off; the per-address limits stay. */
  OTP_ABUSE_GUARD: z.enum(["on", "off"]).default("on"),
  /** Cloudflare Turnstile secret key. Unset or empty = no bot check. Add the widget to the web app before turning on OTP_REQUIRE_CHALLENGE. */
  TURNSTILE_SECRET: z.string().optional(),
  /** Refuse web requests with no valid Turnstile token and no app build header. Needs TURNSTILE_SECRET and the web widget. */
  OTP_REQUIRE_CHALLENGE: z.stringbool().default(false),
});

/**
 * Endpoint-agnostic S3 (BOLT-0023): local SeaweedFS (:4583) or Cloudflare R2
 * (`https://<account>.r2.cloudflarestorage.com`, region `auto`). S3_PUBLIC_BASE_URL is the public origin for
 * `packs/free/` only (production: https://cdn.heymey.app, an R2 custom domain). Layout: infra/content-cdn/README.md.
 */
export const s3Env = z.object({
  S3_ENDPOINT: z.url(),
  S3_REGION: z.string().default("auto"),
  S3_BUCKET: z.string().default("heymey-content"),
  /** @deprecated use S3_BUCKET; kept so existing env files still parse. */
  S3_BUCKET_CONTENT: z.string().optional(),
  S3_ACCESS_KEY: z.string(),
  S3_SECRET_KEY: z.string(),
  S3_PUBLIC_BASE_URL: z.url().optional(),
  /** true for SeaweedFS/MinIO (path-style); R2 works with either. */
  S3_FORCE_PATH_STYLE: z.stringbool().default(true),
});

const pem = (label: string) =>
  z
    .string()
    .transform((v) => normalisePemKey(v, label))
    .refine((v) => v.includes(`-----BEGIN ${label}-----`), `must be a PEM ${label}`);

/**
 * Hosting dashboards mangle multi-line secrets: surrounding quotes, `\n` written out, spaces instead of line breaks.
 * Rebuild a clean PEM from the base64 body so the key imports. Exported for tests.
 */
export function normalisePemKey(raw: string, label: string): string {
  const text = raw.trim().replace(/^["']|["']$/g, "").replace(/\\n/g, "\n");
  const begin = `-----BEGIN ${label}-----`;
  const end = `-----END ${label}-----`;
  const body = text.replace(begin, "").replace(end, "").replace(/[^A-Za-z0-9+/=]/g, "");
  if (!body) return text;
  return `${begin}\n${(body.match(/.{1,64}/g) ?? []).join("\n")}\n${end}\n`;
}

/** Why a PEM is not a usable Ed25519 private key, or null. Never includes key material. */
export function ed25519KeyProblem(pemText: string): string | null {
  try {
    const k = createPrivateKey(pemText);
    return k.asymmetricKeyType === "ed25519" ? null : `is a ${k.asymmetricKeyType ?? "unknown"} key, expected Ed25519`;
  } catch {
    return "cannot be read as a PKCS#8 private key (damaged, cut short, or the public key pasted here)";
  }
}

export const authEnv = z.object({
  JWT_ISSUER: z.string().default("https://api.heymey.app"),
  /** Ed25519 keys (EdDSA), PKCS#8 / SPKI PEM. From SOPS in staging/production; `pnpm env:dev` locally. */
  JWT_PRIVATE_KEY: pem("PRIVATE KEY").superRefine((v, ctx) => {
    const problem = ed25519KeyProblem(v);
    if (problem) ctx.addIssue({ code: "custom", message: problem });
  }),
  /** Optional: the API derives the public key from JWT_PRIVATE_KEY, so a mismatched pair can never happen. */
  JWT_PUBLIC_KEY: z.string().optional(),
  /** Server-side secret mixed into OTP hashes. */
  OTP_PEPPER: z.string().min(32),
  /** 32-byte key (base64) for AES-256-GCM encryption of Desk TOTP secrets at rest. */
  TOTP_ENC_KEY: z.string().refine((v) => Buffer.from(v, "base64").length === 32, "must be 32 bytes, base64"),
  /**
   * r24 Continue with Google: comma-separated OAuth client IDs whose ID tokens we accept (the Web client, which the
   * Android app also uses as its server client ID, plus the Android client). Unset = Google sign-in is off.
   */
  GOOGLE_OAUTH_CLIENT_IDS: z.string().optional(),
  /** r24 passkeys: the WebAuthn relying party. Unset WEBAUTHN_ORIGINS = passkeys are off. */
  WEBAUTHN_RP_ID: z.string().default("heymey.app"),
  WEBAUTHN_RP_NAME: z.string().default("HeyMey"),
  /**
   * Comma-separated allowed origins: https://app.heymey.app for the web app and android:apk-key-hash:<base64url
   * SHA-256 of the app signing certificate> for the Android app (docs/ENV_SETUP.md "Auth").
   */
  WEBAUTHN_ORIGINS: z.string().optional(),
});

export const smtpEnv = z.object({
  SMTP_HOST: z.string(),
  SMTP_PORT: z.coerce.number().int(),
  SMTP_SECURE: z.stringbool().default(false),
  SMTP_USER: z.string().optional(),
  SMTP_PASS: z.string().optional(),
  MAIL_FROM: z.string().default("HeyMey <notification@heymey.app>"),
});

export const httpEnv = z.object({
  /** Comma-separated browser origins allowed to call the API (Desk, marketing). */
  CORS_ORIGINS: z
    .string()
    .default("https://desk.heymey.app,https://heymey.app,https://www.heymey.app")
    .transform((v) => v.split(",").map((s) => s.trim()).filter(Boolean)),
  /**
   * Reverse-proxy hops to trust for the client IP (SEC-H1). 0 = trust nothing (local, tests).
   * Production/staging: 1 (Caddy, which overwrites X-Forwarded-For with the Cloudflare-verified client IP).
   */
  TRUST_PROXY_HOPS: z.coerce.number().int().min(0).max(3).default(0),
});

/** changedetection.io -> POST /v1/webhooks/changedetection (header x-heymey-webhook-secret). Never logged. BOLT-0014. */
export const webhookEnv = z.object({
  CHANGEDETECTION_WEBHOOK_SECRET: z.string().min(32),
});

/**
 * Papers service on Render (BOLT-0136). Both optional: without them Desk says the service is not set up and the
 * ingest route refuses every call. The secret is shared only between the API and the service; never logged.
 */
export const papersEnv = z.object({
  PAPERS_SERVICE_URL: z.url().optional(),
  PAPERS_SERVICE_SECRET: z.string().min(32).optional(),
});

/** Cloudinary for Desk question pictures. The secret stays on the server; the app only ever gets a short-lived signature. */
export const cloudinaryEnv = z.object({
  CLOUDINARY_URL: z
    .string()
    .regex(/^cloudinary:\/\/[0-9]+:[^@:\s]+@[a-z0-9_-]+$/i, "expected cloudinary://KEY:SECRET@CLOUD_NAME")
    .optional(),
});

/** Razorpay (plan v2 Phase 1). Accepts RAZORPAY_API_KEY/RAZORPAY_SECRET (founder naming) or KEY_ID/KEY_SECRET. */
export const razorpayEnv = z.object({
  RAZORPAY_API_KEY: z.string().min(8).optional(),
  RAZORPAY_SECRET: z.string().min(8).optional(),
  RAZORPAY_KEY_ID: z.string().min(8).optional(),
  RAZORPAY_KEY_SECRET: z.string().min(8).optional(),
  RAZORPAY_WEBHOOK_SECRET: z.string().min(8).optional(),
  /** Only while the webhook secret is rotated: the old one, since Razorpay signs retries of older events with it. Remove after 2 days. */
  RAZORPAY_WEBHOOK_SECRET_PREVIOUS: z.string().min(8).optional(),
  /** Founder switch: true only with live keys. Test mode works either way. */
  BILLING_LIVE: z.enum(["true", "false"]).default("false"),
  /** Optional per-environment Razorpay plans: "pro_sub_1m=plan_A,pro_sub_3m=plan_B,pro_sub_12m=plan_C". Unset = created on first use. */
  RAZORPAY_PLAN_IDS: z.string().regex(/^[a-z0-9_]+=plan_[A-Za-z0-9]+(,[a-z0-9_]+=plan_[A-Za-z0-9]+)*$/).optional(),
  /** Signs the 10 minute invoice links. Without it, invoice links are refused. Use 32+ random characters. */
  INVOICE_LINK_SECRET: z.string().min(32).optional(),
  /** Founder switch for Google Play Billing in the Play Store build (docs/playstore/billing.md). Off by default. */
  BILLING_PLAY: z.enum(["true", "false"]).default("false"),
  /** Play service account key (JSON) with "View financial data" and "Manage orders" in Play Console. */
  GOOGLE_PLAY_SERVICE_ACCOUNT_JSON: z.string().min(20).optional(),
  GOOGLE_PLAY_PACKAGE_NAME: z.string().regex(/^[a-z][a-z0-9_]*(\.[a-z0-9_]+)+$/).optional(),
});

/**
 * Supabase Storage for feed images (release 2.1). Both optional: without them image posting is turned off and the app
 * says so. The service role key stays on the server; the app only ever gets short-lived signed upload and read URLs.
 */
export const supabaseStorageEnv = z.object({
  SUPABASE_URL: z.url().optional(),
  SUPABASE_SERVICE_ROLE_KEY: z.string().min(20).optional(),
});

/** Scheduled jobs (plan v2 §8): pg_cron + pg_net send this in x-heymey-jobs-secret. Optional: without it every job call is refused. */
export const jobsEnv = z.object({
  JOBS_SECRET: z.string().min(32).optional(),
});

export const openRouterEnv = z.object({
  OPENROUTER_API_KEY: z.string().min(1),
  OPENROUTER_BASE_URL: z.url().default("https://openrouter.ai/api/v1"),
  AI_MONTHLY_BUDGET_INR: z.coerce.number().positive(),
});

/**
 * Parse env once at boot and fail fast with a readable message.
 * Services compose the schemas they need, e.g. `baseEnv.extend(databaseEnv.shape)`.
 */
export function loadEnv<T extends z.ZodType>(schema: T, source: Record<string, string | undefined> = process.env): z.infer<T> {
  const parsed = schema.safeParse(source);
  if (!parsed.success) {
    const issues = parsed.error.issues.map((i) => `  - ${i.path.join(".")}: ${i.message}`).join("\n");
    throw new Error(`Invalid environment:\n${issues}\n(local development: run \`pnpm env:dev\` once)`);
  }
  const data = parsed.data as Record<string, unknown>;
  const issues = databaseTlsIssues(data);
  if (issues.length > 0) throw new Error(`Invalid environment:\n${issues.map((m) => `  - ${m}`).join("\n")}`);
  // A wrong proxy setting must not take the API down: warn loudly on every cold start instead of refusing to boot.
  for (const m of proxyHopsIssues(data)) console.warn(`[config] WARNING: ${m}`);
  return parsed.data;
}

/**
 * Local development only: load the repo-root `.env` written by `pnpm env:dev`.
 * Never used in staging/production, where env comes from SOPS-decrypted files via Compose.
 */
export function loadLocalEnv(startDir: string = process.cwd()): string | null {
  if (process.env.HEYMEY_ENV && process.env.HEYMEY_ENV !== "local") return null;
  let dir = startDir;
  for (let i = 0; i < 6; i++) {
    const file = join(dir, ".env");
    if (existsSync(join(dir, "pnpm-workspace.yaml")) && existsSync(file)) {
      process.loadEnvFile(file);
      return file;
    }
    dir = dirname(dir);
  }
  return null;
}

