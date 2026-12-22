import { generateKeyPairSync, randomBytes } from "node:crypto";

/** Shared secret the webhook tests send (BOLT-0014). */
export const TEST_WEBHOOK_SECRET = "test-webhook-secret-0123456789abcdef0123456789";

/**
 * A complete, throwaway API environment for tests. Pass real container URLs for integration tests;
 * unit/contract tests can use the defaults (connections are lazy and never opened).
 */
export function setTestEnv(overrides: { DATABASE_URL?: string } = {}): void {
  const { privateKey, publicKey } = generateKeyPairSync("ed25519");
  Object.assign(process.env, {
    HEYMEY_ENV: "test",
    NODE_ENV: "test",
    DATABASE_URL: overrides.DATABASE_URL ?? "postgresql://test:test@127.0.0.1:1/test",
    EMAIL_PROVIDER: "brevo",
    EMAIL_FALLBACK_PROVIDER: "none",
    BREVO_API_KEY: "test-key",
    JWT_ISSUER: "http://localhost:4567",
    JWT_PRIVATE_KEY: privateKey.export({ type: "pkcs8", format: "pem" }).toString(),
    JWT_PUBLIC_KEY: publicKey.export({ type: "spki", format: "pem" }).toString(),
    OTP_PEPPER: randomBytes(32).toString("hex"),
    TOTP_ENC_KEY: randomBytes(32).toString("base64"),
    CHANGEDETECTION_WEBHOOK_SECRET: TEST_WEBHOOK_SECRET,
    CORS_ORIGINS: "http://localhost:4569",
    // Production shape: Caddy is the single trusted hop and sets X-Forwarded-For to the client IP (SEC-H1).
    TRUST_PROXY_HOPS: "1",
    // The code-request guard has its own integration test (otp-abuse.int.spec.ts). Most tests sign in many people from a few
    // addresses with example.com mail, which the guard would rightly refuse (DNS, ranges), so it is off for them.
    OTP_ABUSE_GUARD: "off",
  });
}
