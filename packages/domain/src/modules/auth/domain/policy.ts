import type { OtpPurpose, Role, z } from "@heymey/contracts";
import { DESK_ROLES } from "@heymey/contracts";
import { MORE_DISPOSABLE_EMAIL_DOMAINS, onDomainList } from "./otp-abuse.js";

export type Purpose = z.infer<typeof OtpPurpose>;

const MINUTE = 60_000;
const DAY = 24 * 60 * MINUTE;

/** Blueprint §18 "OTP abuse" + §38 + D-2026-10-20-11. */
export const AUTH_POLICY = {
  otpTtlMs: 10 * MINUTE,
  otpMaxAttempts: 5,
  /** Per-address, per-IP, per-device and daily-budget limits live in otp-abuse.ts (OTP_ABUSE_POLICY). */
  resendAfterSeconds: 60,
  accessTokenTtlMs: 15 * MINUTE,
  /** A just-used refresh token presented again within this window is a retry from the same device, not reuse. */
  refreshReuseGraceMs: 2 * MINUTE,
  /**
   * Most refresh tokens one session may be issued inside a grace window (the normal rotation plus retries). More is
   * someone replaying a stolen token to mint parallel live tokens, so the whole family is revoked.
   */
  refreshGraceMaxIssued: 3,
  appSessionTtlMs: 60 * DAY,
  /** Guest mode (D-2026-11-27): never extended; signing in with email starts a normal app session. */
  guestSessionTtlMs: 30 * DAY,
  deskSessionTtlMs: 12 * 60 * MINUTE,
  deskChallengeTtlMs: 5 * MINUTE,
  totpStepSeconds: 30,
  /** Accept the previous and next 30-s step for phone clock drift. */
  totpDriftSteps: 1,
  /** SEC-H2 (§15 second factor): 5 consecutive wrong authenticator codes lock the user's TOTP for 15 minutes. */
  totpMaxFailures: 5,
  totpLockMs: 15 * MINUTE,
  /** SEC-M4 (interim until D-2026-10-20-20): a pending, unconfirmed secret younger than this cannot be replaced. */
  totpPendingProtectMs: 10 * MINUTE,
  /** SEC-M3 (§38.7, §23): OTP rows (email + request IP) are deleted after 24 hours. */
  otpRetentionMs: DAY,
  /** r24: wrong-password guard per email (credential stuffing). The route also limits per IP. */
  passwordLoginPerEmailLimit: 10,
  passwordLoginPerEmailWindowSeconds: 15 * 60,
  /** r24: a WebAuthn challenge is valid once, for 5 minutes. */
  passkeyCeremonyTtlMs: 5 * MINUTE,
} as const;

/** Is the user's Desk TOTP locked at `now`? (SEC-H2) */
export function totpLocked(lockedUntil: Date | null, now: Date): boolean {
  return lockedUntil !== null && now.getTime() < lockedUntil.getTime();
}

/** Seconds until a TOTP lock ends (at least 1). */
export function totpRetryAfterSeconds(lockedUntil: Date, now: Date): number {
  return Math.max(1, Math.ceil((lockedUntil.getTime() - now.getTime()) / 1000));
}

/** Lower-case + trim. The one email form the server stores, rate-limits and compares. */
export function normalizeEmail(email: string): string {
  return email.trim().toLowerCase();
}

/**
 * The Gmail mailbox behind an address: Gmail ignores dots and anything after "+" in the local part, and
 * googlemail.com is the same service. Returns the local part in that form (for example "johndoe"), or null when the
 * address is not a Gmail address. Used only to match a Google sign-in to an account made with another spelling of
 * the same mailbox; stored emails are never rewritten.
 */
export function gmailMailbox(email: string): string | null {
  const e = normalizeEmail(email);
  const at = e.lastIndexOf("@");
  if (at <= 0) return null;
  const domain = e.slice(at + 1);
  if (domain !== "gmail.com" && domain !== "googlemail.com") return null;
  const local = e.slice(0, at).split("+", 1).join("").replaceAll(".", "");
  return local.length ? local : null;
}

/**
 * A small built-in list of disposable inbox providers (§18 "Farming free Sparks with fake accounts").
 * Sub-domains count too. Extend here; a data-driven list can replace it later.
 */
export const DISPOSABLE_EMAIL_DOMAINS: readonly string[] = [
  "mailinator.com", "guerrillamail.com", "guerrillamail.net", "guerrillamailblock.com", "sharklasers.com", "grr.la",
  "10minutemail.com", "10minutemail.net", "tempmail.com", "temp-mail.org", "tempmail.net", "tempail.com", "tempr.email",
  "yopmail.com", "yopmail.net", "trashmail.com", "trashmail.de", "getnada.com", "nada.email", "dispostable.com",
  "maildrop.cc", "throwawaymail.com", "fakeinbox.com", "mailnesia.com", "mintemail.com", "emailondeck.com", "moakt.com",
  "mohmal.com", "burnermail.io", "discard.email", "spamgourmet.com", "mailcatch.com", "mytemp.email", "tmpmail.org",
  "getairmail.com", "inboxkitten.com", "mailpoof.com", "spambox.us", "trbvm.com", "fakemail.net",
];

/** `extra` is the Desk-editable list (Setting `auth.extra_disposable_domains`); the built-in lists always apply. */
export function isDisposableEmail(normalizedEmail: string, extra: readonly string[] = []): boolean {
  return onDomainList(normalizedEmail, DISPOSABLE_EMAIL_DOMAINS, MORE_DISPOSABLE_EMAIL_DOMAINS, extra);
}

export interface OtpState {
  attempts: number;
  expiresAt: Date;
  usedAt: Date | null;
  lockedAt: Date | null;
}

/**
 * Can this (latest) code still be tried? Expired at exactly `expiresAt`. A used code counts as expired
 * (only the latest code is ever valid). A code with 5 failed attempts is locked.
 */
export function otpStatus(otp: OtpState | null, now: Date): "ok" | "expired" | "locked" {
  if (!otp || otp.usedAt || now.getTime() >= otp.expiresAt.getTime()) return "expired";
  if (otp.lockedAt || otp.attempts >= AUTH_POLICY.otpMaxAttempts) return "locked";
  return "ok";
}

export function hasDeskRole(roles: readonly Role[]): boolean {
  return roles.some((r) => DESK_ROLES.includes(r));
}

/** The 30-s TOTP step that contains `at`. */
export function totpStep(at: Date): number {
  return Math.floor(at.getTime() / 1000 / AUTH_POLICY.totpStepSeconds);
}

/** Steps tried for a code: previous, current, next (oldest first). */
export function candidateSteps(at: Date): number[] {
  const s = totpStep(at);
  const out: number[] = [];
  for (let d = -AUTH_POLICY.totpDriftSteps; d <= AUTH_POLICY.totpDriftSteps; d++) out.push(s + d);
  return out;
}

export { composeOtpEmail } from "./otp-email.js";
export { OTP_ABUSE_POLICY, mailboxKey, ipKeys, blockSeconds, resendGapSeconds, isCriticalOtp } from "./otp-abuse.js";
