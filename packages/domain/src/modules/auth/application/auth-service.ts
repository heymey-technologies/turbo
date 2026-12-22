import type { OtpVerifyResponse, SessionGranted, TokenPair, z } from "@heymey/contracts";
import type { Clock } from "../../../shared/clock.js";
import { DomainError } from "../../../shared/errors.js";
import type { Actor, RateLimiter } from "../../../shared/ports.js";
import type { AuditApi } from "../../audit/index.js";
import type { UsersApi } from "../../users/index.js";
import { isMinorOn } from "../../users/index.js";
import { istDayKey } from "../../../shared/clock.js";
import { gmailMailbox,
  AUTH_POLICY,
  candidateSteps,
  hasDeskRole,
  normalizeEmail,
  otpStatus,
  totpLocked,
  totpRetryAfterSeconds,
  type Purpose,
} from "../domain/policy.js";
import { OTP_ABUSE_POLICY, resendGapSeconds } from "../domain/otp-abuse.js";
import { guardOtpRequest, reserveSend } from "./otp-abuse-guard.js";
import type {
  AccessContext,
  AuthCrypto,
  OtpAbuseDeps,
  AuthRepositories,
  ChallengeClaims,
  OneTimeTokenStore,
  OtpHasher,
  OtpMailer,
  OtpRecord,
  RevokeReason,
  RoleDirectory,
  SecretBox,
  TokenService,
  TotpService,
  GoogleIdTokenVerifier,
  WebAuthnService,
} from "./ports.js";

export type TokenPairView = z.infer<typeof TokenPair>;
export type SessionGrantedView = z.infer<typeof SessionGranted>;
export type OtpVerifyView = z.infer<typeof OtpVerifyResponse>;

export interface AuthDeps {
  repos: AuthRepositories;
  users: UsersApi;
  roles: RoleDirectory;
  audit: AuditApi;
  clock: Clock;
  rateLimiter: RateLimiter;
  mailer: OtpMailer;
  hasher: OtpHasher;
  tokens: TokenService;
  secretBox: SecretBox;
  totp: TotpService;
  crypto: AuthCrypto;
  /** Single-use Desk challenges (SEC-H2). */
  oneTimeTokens: OneTimeTokenStore;
  /** Guardian grants (plan v2 Phase 7): lets an approved under-18 sign in to a new, restricted account. */
  minors?: MinorGrants;
  /** r24: passkeys and Google sign-in; absent when the server is not configured for them. */
  webauthn?: WebAuthnService;
  google?: GoogleIdTokenVerifier;
  /** Defences against using code requests to fill strangers' inboxes. Absent = only the per-address hour and day limits. */
  abuse?: OtpAbuseDeps;
}

export interface MinorGrants {
  assertRedeemable(g: { requestId: string; secret: string; childEmail: string }): Promise<{ dateOfBirth: string }>;
  redeem(g: { requestId: string; secret: string; childUserId: string }): Promise<void>;
}

const SYSTEM: Actor = { userId: null, role: "SYSTEM" };
const VISITOR: Actor = { userId: null, role: "VISITOR" };

// ---------------------------------------------------------------- OTP request (§38 step 1)

export interface RequestOtpInput {
  email: string;
  purpose: Purpose;
  /** The signed-in caller, if any (required for `delete_account`). */
  callerUserId?: string | null;
  ip?: string | null;
  /** r24: the app skips the email when the address already has a password. */
  client?: "app" | "desk" | undefined;
  /** The install's id, when the app sends it: one install cannot ask for many codes. */
  deviceId?: string | null | undefined;
  /** The app build header (a hint that the request comes from the app; scripts rarely send it). */
  appBuild?: string | null | undefined;
  /** Two-letter country from the edge. Written to abuse events only; never used to refuse anyone. */
  country?: string | null | undefined;
  /** Cloudflare Turnstile token from the web app, when it shows the widget. */
  challengeToken?: string | null | undefined;
}

const defaultSleep = (ms: number) => new Promise<void>((resolve) => setTimeout(resolve, ms));

/** Every answer takes at least `responseFloorMs`, so "no mail was sent" is not quicker than a real send. Off when the guard is off. */
async function evenOut(d: AuthDeps, startedAtMs: number): Promise<void> {
  if (!d.abuse) return;
  const wait = OTP_ABUSE_POLICY.responseFloorMs - (performance.now() - startedAtMs);
  if (wait > 0) await (d.abuse.sleep ?? defaultSleep)(wait);
}

export async function requestOtp(d: AuthDeps, input: RequestOtpInput): Promise<{ resendAfterSeconds: number }> {
  const startedAtMs = performance.now();
  const email = normalizeEmail(input.email);

  const ownAddressOnly = input.purpose === "delete_account" || input.purpose === "guardian_action";
  if (ownAddressOnly) {
    const caller = input.callerUserId ? await d.users.getById(input.callerUserId) : null;
    if (!caller || caller.deletedAt || caller.email !== email) throw new DomainError("FORBIDDEN");
  }

  // Limits, blocks, throwaway domains, mail-server check, bot check and the day's send budget (otp-abuse-guard.ts).
  const guard = await guardOtpRequest(d, {
    email,
    purpose: input.purpose,
    client: input.client,
    authenticated: ownAddressOnly,
    ip: input.ip,
    deviceId: input.deviceId,
    appBuild: input.appBuild,
    country: input.country,
    challengeToken: input.challengeToken,
  });
  const answer = { resendAfterSeconds: d.abuse ? resendGapSeconds(guard.requestsThisHour) : AUTH_POLICY.resendAfterSeconds };
  // The same answer, after the same wait, whether or not a code goes out (section 38: nothing reveals if the address has an account).
  const quiet = async () => {
    await d.hasher.hash(d.crypto.otpCode()); // the same work as a real code
    await evenOut(d, startedAtMs);
    return answer;
  };
  if (guard.verdict === "drop") return quiet();

  // r24: no email when it could not be used: a reset for an unknown address, an app sign-up code for an address that
  // already has a password, or a Desk code for someone who is not staff. The answer stays the same, so this reveals nothing.
  if (input.purpose === "password_reset" || (input.purpose === "login" && input.client !== undefined)) {
    const user = await findAccount(d, email);
    const live = user && !user.deletedAt ? user : null;
    if (input.purpose === "password_reset" && !live) return quiet();
    if (input.purpose === "login" && input.client === "app" && live && (await d.repos.passwords.find(live.id))) return quiet();
    if (input.purpose === "login" && input.client === "desk" && !(live && hasDeskRole(await d.roles.rolesOf(live.id)))) return quiet();
  }

  await reserveSend(d, { purpose: input.purpose, client: input.client });
  const now = d.clock.now();
  const code = d.crypto.otpCode();
  const { id } = await d.repos.otps.create({
    email,
    purpose: input.purpose,
    codeHash: await d.hasher.hash(code),
    expiresAt: new Date(now.getTime() + AUTH_POLICY.otpTtlMs),
    requestIp: input.ip ?? null,
    at: now,
  });
  await d.mailer.send({ otpId: id, to: email, code, purpose: input.purpose });
  await evenOut(d, startedAtMs);
  return answer;
}

/** Throws OTP_EXPIRED or OTP_LOCKED for a code that cannot be tried any more (locks it if it is maxed out). */
async function refuseUntryable(d: AuthDeps, otp: OtpRecord | null, now: Date): Promise<never> {
  const status = otpStatus(otp, now);
  if (status === "expired" || !otp) throw new DomainError("OTP_EXPIRED");
  if (!otp.lockedAt) await d.repos.otps.lock(otp.id, now);
  throw new DomainError("OTP_LOCKED");
}

/**
 * Checks `code` against the latest code. Throws OTP_EXPIRED / OTP_LOCKED / OTP_INVALID; does NOT mark it used.
 * §38 "max 5 tries per code" holds under concurrency (SEC-M1): every try first RESERVES an attempt with one atomic
 * conditional update, and only a caller holding a reservation runs the (slow) argon2 compare.
 */
export async function checkCode(d: AuthDeps, email: string, purpose: Purpose, code: string): Promise<OtpRecord> {
  const otp = await d.repos.otps.latest(email, purpose);
  const now = d.clock.now();
  if (!otp || otpStatus(otp, now) !== "ok") return refuseUntryable(d, otp, now);

  const attempt = await d.repos.otps.reserveAttempt(otp.id, now, AUTH_POLICY.otpMaxAttempts);
  if (attempt === null) {
    // Someone else used, locked or exhausted it between our read and the reservation.
    // A newer code replaced it -> OTP_EXPIRED; otherwise OTP_EXPIRED (used) or OTP_LOCKED (no tries left).
    const fresh = await d.repos.otps.latest(email, purpose);
    return refuseUntryable(d, fresh?.id === otp.id ? fresh : null, now);
  }
  if (!(await d.hasher.verify(otp.codeHash, code))) {
    if (attempt >= AUTH_POLICY.otpMaxAttempts) {
      await d.repos.otps.lock(otp.id, now);
      throw new DomainError("OTP_LOCKED");
    }
    throw new DomainError("OTP_INVALID", { attemptsLeft: AUTH_POLICY.otpMaxAttempts - attempt });
  }
  return otp;
}

export async function consume(d: AuthDeps, otp: OtpRecord): Promise<void> {
  if (!(await d.repos.otps.markUsed(otp.id, d.clock.now()))) throw new DomainError("OTP_EXPIRED");
}

// ---------------------------------------------------------------- OTP verify (§38 step 3, §15 Desk)

export interface VerifyOtpInput {
  /** The signed-in caller, if any. A guest caller keeps their progress (guest mode, D-2026-11-27). */
  callerUserId?: string | null;
  email: string;
  code: string;
  deviceId: string;
  platform: "android" | "ios" | "web";
  client: "app" | "desk";
  /** An approved under-18's pairing from the guardian request. */
  guardianPairing?: { requestId: string; secret: string } | undefined;
}

export async function verifyOtp(d: AuthDeps, input: VerifyOtpInput): Promise<OtpVerifyView> {
  const email = normalizeEmail(input.email);
  const otp = await checkCode(d, email, "login", input.code);

  const existing = await findAccount(d, email);
  await refuseSignIn(d, existing, input.deviceId);
  // r24: the email code is for the first sign-up only. Once a password exists the app signs in with it (Desk keeps
  // its email code + authenticator). Checked before the code is used, so nothing changes.
  if (input.client === "app" && existing && !existing.deletedAt && (await d.repos.passwords.find(existing.id))) {
    throw new DomainError("PASSWORD_LOGIN_REQUIRED");
  }
  const pairing = input.guardianPairing;
  if (pairing) {
    // Only a brand-new email can become an approved minor account. No pairing for a Desk sign-in, a guest or an existing account.
    if (existing || input.client === "desk" || (input.callerUserId && (await isLiveGuest(d, input.callerUserId)))) {
      throw new DomainError("GUARDIAN_PAIRING_INVALID");
    }
    if (!d.minors) throw new DomainError("FEATURE_PAUSED");
    await d.minors.assertRedeemable({ requestId: pairing.requestId, secret: pairing.secret, childEmail: email });
  }
  await consume(d, otp);
  return completeSignIn(d, email, existing, input, { pairing, askPassword: true });
}

type UserView = Awaited<ReturnType<UsersApi["findByEmail"]>>;

/** The account for a normalised address: the exact email first, then another spelling of the same Gmail mailbox. */
export async function findAccount(d: AuthDeps, email: string): Promise<UserView> {
  const exact = await d.users.findByEmail(email);
  if (exact) return exact;
  const mailbox = gmailMailbox(email);
  return mailbox ? d.users.findByGmailMailbox(mailbox) : null;
}

/**
 * One account at a time on a device (§18); a paused account cannot sign in. Throws before anything is used up.
 * A phone whose previous account signed out (no live session on it) may sign in to another account: the device moves.
 * Only a phone that is still signed in to another account is refused, with its own code.
 */
export async function refuseSignIn(d: AuthDeps, existing: UserView, deviceId: string): Promise<void> {
  await refuseBusyDevice(d, deviceId, existing?.id ?? null);
  if (existing?.pausedByGuardianAt && !existing.deletedAt) throw new DomainError("ACCOUNT_PAUSED");
}

async function refuseBusyDevice(d: AuthDeps, deviceId: string, userId: string | null): Promise<void> {
  const device = await d.repos.devices.find(deviceId);
  if (!device || device.userId === userId || (await isLiveGuest(d, device.userId))) return;
  if (await d.repos.sessions.hasLiveOnDevice(device.userId, deviceId, d.clock.now())) {
    throw new DomainError("DEVICE_IN_USE", { field: "deviceId" });
  }
}

export interface SignInTarget {
  callerUserId?: string | null | undefined;
  deviceId: string;
  platform: "android" | "ios" | "web";
  client: "app" | "desk";
}

/**
 * Everything after the email is proven (code, password, passkey or Google): Desk challenge, guest upgrade, account
 * creation for a new email, deletion cancel, device binding and the session. `askPassword` sets `needsPassword` for
 * app sessions of accounts without a password (the email-code path only).
 */
export async function completeSignIn(
  d: AuthDeps,
  email: string,
  existing: UserView,
  input: SignInTarget,
  opts: { pairing?: { requestId: string; secret: string } | undefined; askPassword: boolean },
): Promise<OtpVerifyView> {
  const pairing = opts.pairing;
  const now = d.clock.now();
  const withPassword = async <T extends { kind: "session" }>(userId: string, view: T): Promise<T> =>
    opts.askPassword ? { ...view, needsPassword: !(await d.repos.passwords.find(userId)) } : { ...view, needsPassword: false };

  if (input.client === "desk") {
    if (!existing || existing.deletedAt) throw new DomainError("DESK_NOT_ALLOWED");
    if (!hasDeskRole(await d.roles.rolesOf(existing.id))) throw new DomainError("DESK_NOT_ALLOWED");
    await bindDevice(d, input.deviceId, existing.id, input.platform, now);
    const tf = await d.repos.twoFactors.find(existing.id);
    const challengeToken = await d.tokens.signChallenge({ userId: existing.id, deviceId: input.deviceId }, now);
    return { kind: "desk_2fa", challengeToken, totpEnrolled: Boolean(tf?.confirmedAt) };
  }

  const guestId = input.callerUserId && (await isLiveGuest(d, input.callerUserId)) ? input.callerUserId : null;
  if (guestId && !existing) {
    // The email is new: the guest account becomes this account, so every bit of progress stays.
    await d.users.attachEmailToGuest(guestId, email);
    await bindDevice(d, input.deviceId, guestId, input.platform, now);
    await d.repos.sessions.revokeAllForUser(guestId, "logout", now); // the short guest session ends here
    const tokens = await issueSession(d, guestId, input.deviceId, false);
    return withPassword(guestId, { kind: "session", tokens, isNewUser: false, deletionCancelled: false, guestProgress: "kept" as const });
  }

  const { user, created } = existing ? { user: existing, created: false } : await d.users.findOrCreateByEmail(email);
  if (created) await d.roles.grant({ userId: user.id, role: "ASPIRANT", actor: SYSTEM });
  if (pairing && d.minors) {
    try {
      await d.minors.redeem({ requestId: pairing.requestId, secret: pairing.secret, childUserId: user.id });
    } catch (e) {
      // Never leave an unrestricted account behind a failed grant.
      await d.users.requestDeletion(user.id, SYSTEM);
      throw e;
    }
  }
  const deletionCancelled = created ? false : await d.users.cancelDeletion(user.id);
  await bindDevice(d, input.deviceId, user.id, input.platform, now);
  const tokens = await issueSession(d, user.id, input.deviceId, false);
  if (!guestId) return withPassword(user.id, { kind: "session" as const, tokens, isNewUser: created, deletionCancelled });
  // The email already has an account. Study data lives in many modules, so it is not moved: the guest account is
  // signed out and goes into the normal deletion path, and the app says the guest progress was not merged.
  await d.users.requestDeletion(guestId, SYSTEM);
  await revokeAllForUser(d, guestId, "deleted", SYSTEM);
  return withPassword(user.id, { kind: "session" as const, tokens, isNewUser: created, deletionCancelled, guestProgress: "not_merged" as const });
}

// ---------------------------------------------------------------- guest mode (D-2026-11-27)

export interface GuestSessionInput {
  deviceId: string;
  platform: "android" | "ios" | "web";
  ageConfirmed18: boolean;
}

export async function isLiveGuest(d: AuthDeps, userId: string): Promise<boolean> {
  const u = await d.users.getById(userId);
  return Boolean(u?.isGuest && !u.deletedAt && !u.deletionRequestedAt);
}

/**
 * Binds the device to `userId`. A device held by a guest, or by an account that signed out on it, moves over. A guest
 * is signed out everywhere (it lives on one device); another account only loses its sessions on this device.
 */
async function bindDevice(d: AuthDeps, deviceId: string, userId: string, platform: string, now: Date): Promise<void> {
  const device = await d.repos.devices.find(deviceId);
  const previous = device?.userId;
  if (previous && previous !== userId) {
    const wasGuest = await isLiveGuest(d, previous);
    if (await d.repos.devices.reassign(deviceId, previous, userId)) {
      if (wasGuest) await d.repos.sessions.revokeAllForUser(previous, "logout", now);
      else await d.repos.sessions.revokeForUserOnDevice(previous, deviceId, "logout", now);
    }
  }
  await d.repos.devices.upsert({ id: deviceId, userId, platform, at: now });
}

/** "Try it now": an 18+ visitor gets a guest account (no email) with a 30-day session. Under-18s: waitlist only. */
export async function startGuestSession(d: AuthDeps, input: GuestSessionInput): Promise<TokenPairView> {
  if (input.ageConfirmed18 !== true) throw new DomainError("UNDER_18");
  await refuseBusyDevice(d, input.deviceId, null);
  const user = await d.users.createGuest();
  await d.roles.grant({ userId: user.id, role: "ASPIRANT", actor: SYSTEM });
  await bindDevice(d, input.deviceId, user.id, input.platform, d.clock.now());
  return issueSession(d, user.id, input.deviceId, false, AUTH_POLICY.guestSessionTtlMs);
}

// ---------------------------------------------------------------- sessions (§37, D-2026-10-20-11)

export async function issueSession(
  d: AuthDeps,
  userId: string,
  deviceId: string,
  isDesk: boolean,
  ttl: number = isDesk ? AUTH_POLICY.deskSessionTtlMs : AUTH_POLICY.appSessionTtlMs,
): Promise<TokenPairView> {
  const now = d.clock.now();
  const session = await d.repos.sessions.create({ userId, deviceId, isDesk, expiresAt: new Date(now.getTime() + ttl), at: now });
  return issueTokens(d, session.id, userId, isDesk, session.expiresAt, now);
}

async function issueTokens(
  d: AuthDeps,
  sessionId: string,
  userId: string,
  isDesk: boolean,
  sessionExpiresAt: Date,
  now: Date,
): Promise<TokenPairView> {
  const refreshToken = d.crypto.opaqueToken();
  await d.repos.refreshTokens.create({ sessionId, tokenHash: d.crypto.sha256(refreshToken), expiresAt: sessionExpiresAt, at: now });
  const roles = await d.roles.rolesOf(userId);
  const access = await d.tokens.signAccess({ userId, sessionId, roles, isDesk }, now);
  return { accessToken: access.token, refreshToken, accessTokenExpiresAt: access.expiresAt.toISOString() };
}

async function revokeAndAudit(d: AuthDeps, sessionId: string, userId: string, reason: RevokeReason, actor: Actor): Promise<void> {
  if (await d.repos.sessions.revoke(sessionId, reason, d.clock.now())) {
    await d.audit.record({ actor, action: "auth.session_revoked", target: `session:${sessionId}`, after: { reason, userId } });
  }
}

/** Rotate on every use; a used token presented again revokes the whole family (§37). */
export async function refresh(d: AuthDeps, refreshToken: string, actor: Actor): Promise<TokenPairView> {
  const rec = await d.repos.refreshTokens.findByHash(d.crypto.sha256(refreshToken));
  if (!rec) throw new DomainError("SESSION_REVOKED");
  const session = await d.repos.sessions.findById(rec.sessionId);
  if (!session) throw new DomainError("SESSION_REVOKED");
  const now = d.clock.now();

  if (session.revokedAt || session.expiresAt <= now) throw new DomainError("SESSION_REVOKED");
  // The account may have changed since the token was issued: an erased account has no session, a guardian pause blocks
  // refresh without ending the session, and a Desk session ends once the person holds no Desk role (the next Desk
  // sign-in needs the email code and the authenticator again).
  const owner = await d.users.getById(session.userId);
  if (!owner || owner.deletedAt) {
    await revokeAndAudit(d, session.id, session.userId, "deleted", actor);
    throw new DomainError("SESSION_REVOKED");
  }
  if (owner.pausedByGuardianAt) throw new DomainError("ACCOUNT_PAUSED");
  if (session.isDesk && !hasDeskRole(await d.roles.rolesOf(owner.id))) {
    await revokeAndAudit(d, session.id, session.userId, "role_removed", actor);
    throw new DomainError("SESSION_REVOKED");
  }
  // A reply lost to a timeout, a closed app or a second browser tab makes the phone send the token it just used.
  // Inside the short grace window that is the same device retrying, not theft: issue a fresh pair, keep the session.
  const inGrace = (usedAt: Date) => now.getTime() - usedAt.getTime() <= AUTH_POLICY.refreshReuseGraceMs;
  // Grace reissues are bounded: a stolen just-used token must not mint an unlimited number of live tokens.
  const graceReissue = async (since: Date) => {
    if ((await d.repos.refreshTokens.countIssuedSince(session.id, since)) >= AUTH_POLICY.refreshGraceMaxIssued) {
      await revokeAndAudit(d, session.id, session.userId, "token_reuse", actor);
      throw new DomainError("SESSION_REVOKED");
    }
    return issueTokens(d, session.id, session.userId, session.isDesk, session.expiresAt, now);
  };
  if (rec.usedAt) {
    if (inGrace(rec.usedAt)) return graceReissue(rec.usedAt);
    await revokeAndAudit(d, session.id, session.userId, "token_reuse", actor);
    throw new DomainError("SESSION_REVOKED");
  }
  if (rec.expiresAt <= now) throw new DomainError("SESSION_REVOKED");
  if (!(await d.repos.refreshTokens.markUsed(rec.id, now))) {
    // Two requests raced on the same token a moment ago: that is the grace case too.
    return graceReissue(new Date(now.getTime() - AUTH_POLICY.refreshReuseGraceMs));
  }
  await d.repos.sessions.touch(session.id, now);
  return issueTokens(d, session.id, session.userId, session.isDesk, session.expiresAt, now);
}

export async function logout(d: AuthDeps, auth: AccessContext): Promise<{ ok: true }> {
  await d.repos.sessions.revoke(auth.sessionId, "logout", d.clock.now());
  return { ok: true };
}

export async function logoutAll(d: AuthDeps, userId: string, actor: Actor): Promise<{ ok: true }> {
  await revokeAllForUser(d, userId, "logout_all", actor);
  return { ok: true };
}

export async function revokeAllForUser(
  d: Pick<AuthDeps, "repos" | "audit" | "clock">,
  userId: string,
  reason: RevokeReason,
  actor: Actor,
): Promise<number> {
  const count = await d.repos.sessions.revokeAllForUser(userId, reason, d.clock.now());
  if (count > 0) await d.audit.record({ actor, action: "auth.session_revoked", target: `user:${userId}`, after: { reason, count } });
  return count;
}

/** For PlatformGuard: signature, issuer, audience, expiry AND a live session. Never throws. */
export async function verifyAccessToken(d: AuthDeps, token: string): Promise<AccessContext | null> {
  try {
    const now = d.clock.now();
    const ctx = await d.tokens.verifyAccess(token, now);
    if (!ctx) return null;
    const session = await d.repos.sessions.findById(ctx.sessionId);
    if (!session || session.revokedAt || session.expiresAt <= now || session.userId !== ctx.userId) return null;
    if (session.isDesk !== ctx.isDesk) return null;
    const user = await d.users.getById(ctx.userId);
    if (!user || user.deletedAt || user.pausedByGuardianAt) return null; // a paused or erased account has no access
    const isMinor = isMinorOn(user.minorUntil, istDayKey(now));
    // No saved date of birth yet: the 18+ check has not run, so treat the account like a minor for the risky operations.
    const profileRequired = !isMinor && !user.isGuest && !user.hasProfile && !ctx.isDesk;
    return { ...ctx, deviceId: session.deviceId, isMinor, profileRequired }; // SEC-P2-L1: the device this session is bound to
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------- Desk TOTP (§15, §38 step 5)

async function deskUser(d: AuthDeps, challengeToken: string) {
  const ch = await d.tokens.verifyChallenge(challengeToken, d.clock.now());
  if (!ch) throw new DomainError("CHALLENGE_EXPIRED");
  const user = await d.users.getById(ch.userId);
  if (!user || user.deletedAt) throw new DomainError("CHALLENGE_EXPIRED");
  if (!hasDeskRole(await d.roles.rolesOf(user.id))) throw new DomainError("DESK_NOT_ALLOWED");
  return { user, ch };
}

function refuseIfLocked(lockedUntil: Date | null, now: Date): void {
  if (lockedUntil && totpLocked(lockedUntil, now)) {
    throw new DomainError("TOTP_LOCKED", { retryAfterSeconds: totpRetryAfterSeconds(lockedUntil, now) });
  }
}

/** A challenge allows ONE code check (SEC-H2). The mark lives as long as the challenge could still verify. */
async function consumeChallenge(d: AuthDeps, ch: ChallengeClaims, now: Date): Promise<void> {
  const ttlSeconds = Math.max(1, Math.ceil((ch.expiresAt.getTime() - now.getTime()) / 1000));
  if (!(await d.oneTimeTokens.consume(ch.jti, ttlSeconds))) throw new DomainError("CHALLENGE_EXPIRED");
}

/**
 * First Desk sign-in: issue a pending authenticator secret (§15, §38 step 5). Does NOT consume the challenge (the
 * user verifies the first code with it). Interim rules until the enrollment ceremony is decided (SEC-M4,
 * D-2026-10-20-20): a confirmed authenticator is never replaced, and a pending one younger than 10 minutes is not
 * replaced either. If the same person comes back within those 10 minutes (a reload, a lost tab) they get the same
 * pending secret again (BOLT-0124): they have just passed the email code, so this only helps the real user finish.
 * Every call is audited.
 */
export async function enrollDeskTotp(
  d: AuthDeps,
  challengeToken: string,
  actor: Actor = VISITOR,
): Promise<{ otpauthUri: string; secret: string }> {
  const { user } = await deskUser(d, challengeToken);
  const now = d.clock.now();
  const who: Actor = { ...actor, userId: user.id };
  const target = `user:${user.id}`;
  const existing = await d.repos.twoFactors.find(user.id);
  refuseIfLocked(existing?.lockedUntil ?? null, now);
  if (existing?.confirmedAt) {
    await d.audit.record({ actor: who, action: "auth.desk_totp_enroll_refused", target, after: { reason: "already_set_up" } });
    throw new DomainError("FORBIDDEN", { reason: "authenticator already set up" });
  }
  const replaceIfCreatedBefore = new Date(now.getTime() - AUTH_POLICY.totpPendingProtectMs);
  if (existing && !existing.confirmedAt && existing.createdAt.getTime() > replaceIfCreatedBefore.getTime()) {
    try {
      const pending = d.secretBox.open(existing.secretEnc, user.id).plain;
      await d.audit.record({ actor: who, action: "auth.desk_totp_enroll_resumed", target });
      return { otpauthUri: d.totp.uri(user.email ?? user.id, pending), secret: pending };
    } catch {
      // Unreadable (wrong key or tampered): fall through, it is refused below and may be replaced after 10 minutes.
    }
  }
  const secret = d.totp.generateSecret();
  if (!(await d.repos.twoFactors.savePending(user.id, d.secretBox.seal(secret, user.id), now, replaceIfCreatedBefore))) {
    await d.audit.record({ actor: who, action: "auth.desk_totp_enroll_refused", target, after: { reason: "pending_recent" } });
    throw new DomainError("FORBIDDEN", { reason: "authenticator set-up already started; try again in 10 minutes" });
  }
  await d.audit.record({ actor: who, action: "auth.desk_totp_enroll_started", target });
  return { otpauthUri: d.totp.uri(user.email ?? user.id, secret), secret };
}

/**
 * Admin Desk: a staff member lost their phone (BOLT-0124). Removes their authenticator and ends their Desk sessions;
 * their next sign-in sets up a new one after the email code. The caller checks the ADMIN role. Audited.
 */
export async function resetDeskTotp(d: AuthDeps, userId: string, actor: Actor): Promise<{ reset: boolean }> {
  const reset = await d.repos.twoFactors.remove(userId);
  await revokeAllForUser(d, userId, "logout_all", actor);
  await d.audit.record({ actor, action: "auth.desk_totp_reset", target: `user:${userId}`, after: { hadAuthenticator: reset } });
  return { reset };
}

/**
 * True when this Desk session began (authenticator code accepted) no longer than `maxAgeMs` ago. Admin-grade actions use
 * it so a session left open on a shared laptop cannot hand out the ADMIN role. Refreshing tokens never extends it.
 */
export async function isFreshDeskSession(d: AuthDeps, sessionId: string, maxAgeMs: number): Promise<boolean> {
  const session = await d.repos.sessions.findById(sessionId);
  if (!session || !session.isDesk || session.revokedAt || !session.createdAt) return false;
  return d.clock.now().getTime() - session.createdAt.getTime() <= maxAgeMs;
}

/**
 * Desk second factor (§15, §38 step 5). Brute-force limits (SEC-H2): the challenge is single-use (burnt before the
 * code is compared, so parallel guesses on one challenge are never evaluated), 5 consecutive wrong codes lock the
 * user's TOTP for 15 minutes (TOTP_LOCKED even for the right code), success resets the counter. Failures, locks and
 * sign-ins are audited (never the code).
 */
export async function verifyDeskTotp(d: AuthDeps, challengeToken: string, code: string, actor: Actor): Promise<SessionGrantedView> {
  const { user, ch } = await deskUser(d, challengeToken);
  const who: Actor = { ...actor, userId: user.id };
  const target = `user:${user.id}`;
  const tf = await d.repos.twoFactors.find(user.id);
  if (!tf) throw new DomainError("TOTP_INVALID"); // nothing enrolled: nothing to guess; the user enrolls first
  const now = d.clock.now();
  refuseIfLocked(tf.lockedUntil, now);
  await consumeChallenge(d, ch, now);

  let opened: { plain: string; legacy: boolean };
  try {
    opened = d.secretBox.open(tf.secretEnc, user.id);
  } catch {
    // Tampered, swapped between users (AAD mismatch) or sealed with another key: never usable.
    await d.audit.record({ actor: who, action: "auth.desk_totp_secret_unreadable", target });
    throw new DomainError("TOTP_INVALID");
  }

  let matched: number | null = null;
  for (const step of candidateSteps(now)) {
    const expected = await d.totp.codeAt(opened.plain, step * AUTH_POLICY.totpStepSeconds);
    if (d.crypto.equals(expected, code)) matched = step;
  }
  const firstConfirm = !tf.confirmedAt;
  // Each 30-s step may be used once (replay protection); acceptStep re-checks step and lock atomically.
  const fresh = matched !== null && (tf.lastUsedStep === null || matched > tf.lastUsedStep);
  if (!fresh || !(await d.repos.twoFactors.acceptStep(user.id, matched as number, now, firstConfirm))) {
    const lockUntil = new Date(now.getTime() + AUTH_POLICY.totpLockMs);
    const r = await d.repos.twoFactors.recordFailure(user.id, AUTH_POLICY.totpMaxFailures, lockUntil);
    await d.audit.record({ actor: who, action: "auth.desk_totp_failed", target, after: { failedAttempts: r.failedAttempts } });
    if (r.locked) {
      await d.audit.record({ actor: who, action: "auth.desk_totp_locked", target, after: { lockedUntil: lockUntil.toISOString() } });
      throw new DomainError("TOTP_LOCKED", { retryAfterSeconds: totpRetryAfterSeconds(lockUntil, now) });
    }
    throw new DomainError("TOTP_INVALID", { attemptsLeft: AUTH_POLICY.totpMaxFailures - r.failedAttempts });
  }
  // SEC-L6: a secret sealed before AAD binding is re-sealed with the userId on its first successful use.
  if (opened.legacy) await d.repos.twoFactors.reseal(user.id, tf.secretEnc, d.secretBox.seal(opened.plain, user.id));
  if (firstConfirm) await d.audit.record({ actor: who, action: "auth.desk_totp_enrolled", target });
  const tokens = await issueSession(d, user.id, ch.deviceId, true);
  await d.audit.record({ actor: who, action: "auth.desk_signin", target, after: { deviceId: ch.deviceId } });
  return { kind: "session", tokens, isNewUser: false, deletionCancelled: false };
}

// ---------------------------------------------------------------- OTP data retention (SEC-M3, §38.7, §23)

/** Erasure: delete every OTP row (email + request IP) for this address. Called before the email is replaced. */
export function purgeOtpCodesFor(d: { repos: Pick<AuthRepositories, "otps"> }, email: string): Promise<number> {
  return d.repos.otps.purgeByEmail(normalizeEmail(email));
}

/**
 * Erasure: delete the password hash, every passkey and the Desk authenticator of an erased account. Sign-in already
 * refuses an erased account; this removes the credential material itself. Returns how many rows went; safe to repeat.
 */
export async function purgeCredentialsFor(d: { repos: Pick<AuthRepositories, "passwords" | "passkeys" | "twoFactors"> }, userId: string): Promise<number> {
  const password = (await d.repos.passwords.remove(userId)) ? 1 : 0;
  const passkeys = await d.repos.passkeys.removeAllForUser(userId);
  const authenticator = (await d.repos.twoFactors.remove(userId)) ? 1 : 0;
  return password + passkeys + authenticator;
}

/** Scheduled GC (`auth.otp-gc`): delete OTP rows created before `olderThan`. */
export function purgeExpiredOtpCodes(d: { repos: Pick<AuthRepositories, "otps"> }, olderThan: Date): Promise<number> {
  return d.repos.otps.purgeCreatedBefore(olderThan);
}

// ---------------------------------------------------------------- delete account (§38 step 7)

/** A guardian confirms a sensitive action with the code emailed to their own address (OTP purpose guardian_action). */
export async function confirmStepUp(d: AuthDeps, userId: string, code: string): Promise<void> {
  const user = await d.users.getById(userId);
  if (!user || user.deletedAt || !user.email) throw new DomainError("UNAUTHENTICATED");
  const otp = await checkCode(d, user.email, "guardian_action", code);
  await consume(d, otp);
}

export async function deleteAccount(d: AuthDeps, userId: string, code: string, actor: Actor): Promise<{ deletionScheduledFor: string }> {
  const user = await d.users.getById(userId);
  if (!user || user.deletedAt) throw new DomainError("UNAUTHENTICATED");
  if (!user.email) throw new DomainError("FORBIDDEN", { reason: "guests have no email to confirm with" });
  const otp = await checkCode(d, user.email, "delete_account", code);
  await consume(d, otp);
  const scheduledFor = await d.users.requestDeletion(userId, actor);
  // Signed out everywhere; signing in again within 7 days cancels the deletion.
  await revokeAllForUser(d, userId, "deleted", actor);
  return { deletionScheduledFor: scheduledFor.toISOString() };
}
