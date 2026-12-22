import type { Role } from "@heymey/contracts";
import type { Actor } from "../../../shared/ports.js";
import type { Purpose } from "../domain/policy.js";

/** Who is calling, from a valid access token. Same shape as the API's AuthContext. */
export interface AccessContext {
  userId: string;
  sessionId: string;
  roles: Role[];
  isDesk: boolean;
  /** Device the session is bound to (set by verifyAccessToken; SEC-P2-L1). */
  deviceId?: string;
  /** An approved under-18 account (set by verifyAccessToken from the live user row, never from the token). */
  isMinor?: boolean;
  /**
   * An email account with no saved date of birth (not a guest, not an approved minor, not a Desk session). PlatformGuard
   * refuses MINOR_BLOCKED_OPERATIONS with PROFILE_REQUIRED until the profile route has run the 18+ check.
   */
  profileRequired?: boolean;
}

export interface OtpRecord {
  id: string;
  email: string;
  purpose: Purpose;
  codeHash: string;
  attempts: number;
  expiresAt: Date;
  usedAt: Date | null;
  lockedAt: Date | null;
  createdAt: Date;
}

export interface OtpRepository {
  create(input: { email: string; purpose: Purpose; codeHash: string; expiresAt: Date; requestIp: string | null; at: Date }): Promise<{ id: string }>;
  /** The newest code for email + purpose, used or not. */
  latest(email: string, purpose: Purpose): Promise<OtpRecord | null>;
  /**
   * Atomically reserves one attempt BEFORE the code is compared (SEC-M1): adds 1 to `attempts` only if the code is
   * unused, unlocked, not expired at `now` and has fewer than `max` attempts. Returns the attempt number this caller
   * reserved, or null when no attempt is left (the caller then reports OTP_EXPIRED / OTP_LOCKED).
   */
  reserveAttempt(id: string, now: Date, max: number): Promise<number | null>;
  lock(id: string, at: Date): Promise<void>;
  /** Marks the code used if it is still unused. False if someone else used it first. */
  markUsed(id: string, at: Date): Promise<boolean>;
  /** Deletes every code sent to this (normalised) email. Returns how many (SEC-M3, §38.7 erasure). */
  purgeByEmail(email: string): Promise<number>;
  /** Deletes codes created before `before` (scheduled GC, SEC-M3). Returns how many. */
  purgeCreatedBefore(before: Date): Promise<number>;
  /**
   * Different addresses that were sent a code from this client address since `since`: how many never had a code used
   * (`unverified`) and how many did (`verified`). Many unverified and almost no verified means someone is filling inboxes.
   */
  sendOutcomesFromIp(ip: string, since: Date): Promise<{ unverified: number; verified: number }>;
}

export interface DeviceRecord {
  id: string;
  userId: string;
  platform: string;
}

export interface DeviceRepository {
  find(id: string): Promise<DeviceRecord | null>;
  upsert(input: { id: string; userId: string; platform: string; at: Date }): Promise<void>;
  /** Moves the device to another account, only if it still belongs to `fromUserId`. */
  reassign(id: string, fromUserId: string, toUserId: string): Promise<boolean>;
}

export interface SessionRecord {
  id: string;
  userId: string;
  deviceId: string;
  isDesk: boolean;
  /** When the session began, which for a Desk session is when the authenticator code was accepted. Refresh does not move it. */
  createdAt?: Date;
  expiresAt: Date;
  revokedAt: Date | null;
  revokedReason: string | null;
}

export type RevokeReason = "logout" | "logout_all" | "token_reuse" | "deleted" | "expired" | "role_removed";

export interface SessionRepository {
  create(input: { userId: string; deviceId: string; isDesk: boolean; expiresAt: Date; at: Date }): Promise<SessionRecord>;
  findById(id: string): Promise<SessionRecord | null>;
  touch(id: string, at: Date): Promise<void>;
  /** Revokes if active. True if this call revoked it. */
  revoke(id: string, reason: RevokeReason, at: Date): Promise<boolean>;
  /** Revokes every active session of the user. Returns how many. */
  revokeAllForUser(userId: string, reason: RevokeReason, at: Date): Promise<number>;
  /** Revokes the user's active sessions on one device only. Returns how many. */
  revokeForUserOnDevice(userId: string, deviceId: string, reason: RevokeReason, at: Date): Promise<number>;
  /** True if the user has a session on this device that is neither revoked nor expired at `now`. */
  hasLiveOnDevice(userId: string, deviceId: string, now: Date): Promise<boolean>;
}

export interface RefreshTokenRecord {
  id: string;
  sessionId: string;
  expiresAt: Date;
  usedAt: Date | null;
}

export interface RefreshTokenRepository {
  create(input: { sessionId: string; tokenHash: string; expiresAt: Date; at: Date }): Promise<void>;
  findByHash(tokenHash: string): Promise<RefreshTokenRecord | null>;
  /** Marks used if unused. False if it was already used (reuse / race). */
  markUsed(id: string, at: Date): Promise<boolean>;
  /** Refresh tokens issued for the session at or after `since` (bounds grace-window reissues). */
  countIssuedSince(sessionId: string, since: Date): Promise<number>;
}

export interface TwoFactorRecord {
  userId: string;
  secretEnc: string;
  confirmedAt: Date | null;
  lastUsedStep: number | null;
  /** Wrong codes since the last success or lock (SEC-H2). */
  failedAttempts: number;
  /** While in the future, every verify is TOTP_LOCKED, even with the right code (SEC-H2). */
  lockedUntil: Date | null;
  /** When the current (pending or confirmed) secret was stored. */
  createdAt: Date;
}

export interface TwoFactorRepository {
  find(userId: string): Promise<TwoFactorRecord | null>;
  /**
   * Stores a new, unconfirmed secret: creates the row, or replaces an UNCONFIRMED secret stored at or before
   * `replaceIfCreatedBefore` (SEC-M4: a fresh pending secret cannot be overwritten). False if nothing was stored.
   */
  savePending(userId: string, secretEnc: string, at: Date, replaceIfCreatedBefore: Date): Promise<boolean>;
  /**
   * Records `step` as used if it is newer than the last used step and the user is not locked at `at`; resets the
   * failure counter; confirms the enrolment if `confirm`.
   */
  acceptStep(userId: string, step: number, at: Date, confirm: boolean): Promise<boolean>;
  /**
   * Atomically counts one wrong code (SEC-H2). When the count reaches `max` the user is locked until `lockUntil` and
   * the counter restarts at 0. Returns the count including this failure and whether this call set the lock.
   */
  recordFailure(userId: string, max: number, lockUntil: Date): Promise<{ failedAttempts: number; locked: boolean }>;
  /** Removes the authenticator so the user sets it up again (Admin reset, BOLT-0124). True if one existed. */
  remove(userId: string): Promise<boolean>;
  /** Replaces the sealed secret if it is still `expectedEnc` (re-seal of a legacy secret with AAD, SEC-L6). */
  reseal(userId: string, expectedEnc: string, secretEnc: string): Promise<void>;
}

/** r24: one argon2id password hash per account. */
export interface PasswordRepository {
  find(userId: string): Promise<{ hash: string } | null>;
  /** Creates or replaces the hash. */
  save(userId: string, hash: string, at: Date): Promise<void>;
  /** Creates the hash only if the account has none. False if one already exists. */
  createIfAbsent(userId: string, hash: string, at: Date): Promise<boolean>;
  /** Erasure: deletes the hash. False if there was none. */
  remove(userId: string): Promise<boolean>;
}

export interface PasskeyRecord {
  /** Credential ID, base64url. */
  id: string;
  userId: string;
  /** COSE public key, base64url. */
  publicKey: string;
  counter: number;
  transports: string[];
  createdAt: Date;
  lastUsedAt: Date | null;
}

export interface PasskeyRepository {
  find(id: string): Promise<PasskeyRecord | null>;
  listForUser(userId: string): Promise<PasskeyRecord[]>;
  create(input: Omit<PasskeyRecord, "lastUsedAt" | "createdAt"> & { deviceType: string | null; backedUp: boolean; at: Date }): Promise<void>;
  markUsed(id: string, counter: number, at: Date): Promise<void>;
  /** Deletes the passkey if it belongs to `userId`. */
  remove(id: string, userId: string): Promise<boolean>;
  /** Erasure: deletes every passkey of the account. Returns how many. */
  removeAllForUser(userId: string): Promise<number>;
}

/** A WebAuthn ceremony in flight: the issued challenge, single use. */
export interface PasskeyCeremonyRepository {
  create(input: { challenge: string; userId: string | null; expiresAt: Date }): Promise<{ id: string }>;
  /** Deletes and returns the ceremony if it exists and has not expired at `now`. Null otherwise (single use). */
  take(id: string, now: Date): Promise<{ challenge: string; userId: string | null } | null>;
}

export interface AuthRepositories {
  passwords: PasswordRepository;
  passkeys: PasskeyRepository;
  ceremonies: PasskeyCeremonyRepository;
  otps: OtpRepository;
  devices: DeviceRepository;
  sessions: SessionRepository;
  refreshTokens: RefreshTokenRepository;
  twoFactors: TwoFactorRepository;
}

/** argon2id + pepper in production. */
export interface OtpHasher {
  hash(code: string): Promise<string>;
  verify(hash: string, code: string): Promise<boolean>;
}

/** EdDSA JWTs (jose) in production. */
export interface TokenService {
  signAccess(ctx: AccessContext, now: Date): Promise<{ token: string; expiresAt: Date }>;
  verifyAccess(token: string, now: Date): Promise<AccessContext | null>;
  /** Desk 2-step challenge. Carries a random `jti` so it can be consumed once (SEC-H2). */
  signChallenge(input: { userId: string; deviceId: string }, now: Date): Promise<string>;
  verifyChallenge(token: string, now: Date): Promise<ChallengeClaims | null>;
}

export interface ChallengeClaims {
  userId: string;
  deviceId: string;
  jti: string;
  expiresAt: Date;
}

/**
 * Single-use marks for tokens (SEC-H2). Valkey `SET key 1 EX ttl NX` in production. `consume` resolves true only
 * for the first caller for a `jti`; the mark lives `ttlSeconds` (at least the token's remaining lifetime).
 */
export interface OneTimeTokenStore {
  consume(jti: string, ttlSeconds: number): Promise<boolean>;
}

/**
 * AES-256-GCM in production. `aad` (additional authenticated data; the userId for TOTP secrets) binds the ciphertext
 * to its owner, so a database writer cannot move a secret to another user (SEC-L6).
 */
export interface SecretBox {
  seal(plain: string, aad: string): string;
  /** `legacy` = sealed in the old format without AAD; the caller should re-seal it. Throws if it cannot be opened. */
  open(sealed: string, aad: string): { plain: string; legacy: boolean };
}

export interface TotpService {
  generateSecret(): string;
  uri(label: string, secret: string): string;
  /** The 6-digit code for the 30-s step starting at `epochSeconds`. */
  codeAt(secret: string, epochSeconds: number): Promise<string>;
}

/** CSPRNG + digests (node:crypto in production). */
export interface AuthCrypto {
  /** 6 digits from a CSPRNG. */
  otpCode(): string;
  /** Opaque 32-byte refresh token. */
  opaqueToken(): string;
  sha256(value: string): string;
  /** Constant-time string comparison. */
  equals(a: string, b: string): boolean;
}

/** Queues the OTP email (BullMQ `email.otp` in production). */
export interface OtpMailer {
  send(input: { otpId: string; to: string; code: string; purpose: Purpose }): Promise<void>;
}

/**
 * Structural port onto the `roles` module, filled by the composition root (auth does not import roles:
 * module.json allows users + audit only).
 */
export interface RoleDirectory {
  rolesOf(userId: string): Promise<Role[]>;
  grant(input: { userId: string; role: Role; actor: Actor }): Promise<unknown>;
}

/**
 * WebAuthn ceremonies (@simplewebauthn/server in production). JSON in, JSON out: the options go to the platform
 * authenticator unchanged, and its response comes back unchanged. Verification returns null for anything invalid.
 */
export interface WebAuthnService {
  registrationOptions(input: { userId: string; userName: string; excludeIds: string[] }): Promise<{ options: Record<string, unknown>; challenge: string }>;
  verifyRegistration(input: { response: Record<string, unknown>; challenge: string }): Promise<{
    id: string;
    publicKey: string;
    counter: number;
    transports: string[];
    deviceType: string | null;
    backedUp: boolean;
  } | null>;
  authenticationOptions(): Promise<{ options: Record<string, unknown>; challenge: string }>;
  /** The credential ID the response claims, read before verification to look the passkey up. */
  credentialIdOf(response: Record<string, unknown>): string | null;
  verifyAuthentication(input: {
    response: Record<string, unknown>;
    challenge: string;
    credential: Pick<PasskeyRecord, "id" | "publicKey" | "counter" | "transports">;
  }): Promise<{ newCounter: number } | null>;
}

/** Verifies a Google ID token (signature against Google's keys, issuer, audience = our client IDs, expiry). */
export interface GoogleIdTokenVerifier {
  verify(idToken: string): Promise<{ email: string; emailVerified: boolean } | null>;
}

// ---------------------------------------------------------------- OTP abuse guard (docs/security/otp-abuse.md)

/** Why a client address is blocked, kept as a short code. Never an email, never a name. */
export interface AbuseEvent {
  reason: string;
  /** "ip" or "range": what was blocked or counted. The adapter stores only a keyed hash of the value. */
  subjectKind: "ip" | "range" | "device" | "email";
  subject: string;
  /** Two-letter country from the edge header, if any. */
  country: string | null;
  at: Date;
}

/** Blocks and the append-only log of refusals. Postgres in production (SQL 082). */
export interface OtpAbuseStore {
  /** The latest block end among these subjects (for example the exact address and its range) that is still in the future. */
  blockedUntil(subjects: readonly string[], now: Date): Promise<Date | null>;
  /** Counts a strike (forgotten after `memorySeconds` without one) and returns how many there are now, this one included. */
  addStrike(subject: string, now: Date, memorySeconds: number): Promise<number>;
  blockUntil(subject: string, until: Date): Promise<void>;
  record(event: AbuseEvent): Promise<void>;
}

/** Today's send count against a ceiling, kept in Postgres. */
export interface OtpSendBudget {
  /** True when `limit` sends have already been counted today (IST). Read only. */
  isExhausted(limit: number): Promise<boolean>;
  /** Counts one send if `limit` has not been reached. False if it had. */
  reserve(limit: number): Promise<boolean>;
}

/** Does the domain of an address accept mail? "unknown" when DNS did not answer in time: the address is then allowed. */
export interface MxChecker {
  check(domain: string): Promise<"yes" | "no" | "unknown">;
}

/** Cloudflare Turnstile (or another bot check) on the web app. `unknown` when the service cannot be reached. */
export interface ChallengeVerifier {
  verify(token: string, ip: string | null): Promise<"ok" | "failed" | "unknown">;
}

/** Structured warnings for the logs. Fields are codes, counts and hashes: never an email or an IP address. */
export interface AbuseLog {
  warn(event: string, fields: Record<string, string | number | boolean | null>): void;
}

export interface OtpAbuseDeps {
  store: OtpAbuseStore;
  budget?: OtpSendBudget;
  mx?: MxChecker;
  challenge?: ChallengeVerifier;
  /** Waits `ms`. Tests pass a no-op; the default is a timer. */
  sleep?: (ms: number) => Promise<void>;
  /** Extra disposable domains kept in the database (Setting `auth.extra_disposable_domains`), cached by the adapter. */
  extraDisposableDomains?: () => Promise<readonly string[]>;
  log?: AbuseLog;
  config: {
    /** Provider quota to protect (default 300). Sign-up codes stop at 80% of it. */
    dailyBudget: number;
    /** Refuse web requests that carry no valid challenge token. Off until the web app shows the widget. */
    requireChallenge: boolean;
    /**
     * Client addresses are only reliable when the API trusts the right number of proxy hops. When false the IP and range
     * limits and blocks are skipped (otherwise every user would share one bucket); email and device limits stay on.
     */
    ipSignalsTrusted: boolean;
  };
}
