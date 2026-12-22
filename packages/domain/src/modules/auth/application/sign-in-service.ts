import { DomainError } from "../../../shared/errors.js";
import type { Actor } from "../../../shared/ports.js";
import { AUTH_POLICY, normalizeEmail } from "../domain/policy.js";
import {
  checkCode,
  completeSignIn,
  findAccount,
  consume,
  refuseSignIn,
  revokeAllForUser,
  type AuthDeps,
  type OtpVerifyView,
  type SessionGrantedView,
  type SignInTarget,
} from "./auth-service.js";

// r24 sign-in: email + password (after the first email code), forgot password, passkeys, Google.

type Platform = "android" | "ios" | "web";

const session = (v: OtpVerifyView): SessionGrantedView => {
  if (v.kind !== "session") throw new DomainError("DESK_NOT_ALLOWED");
  return v;
};

/** A live, non-guest account with an email: the only kind that may hold a password or a passkey. */
async function emailAccount(d: AuthDeps, userId: string): Promise<{ id: string; email: string }> {
  const user = await d.users.getById(userId);
  if (!user || user.deletedAt) throw new DomainError("UNAUTHENTICATED");
  if (user.isGuest || !user.email) throw new DomainError("GUEST_NOT_ALLOWED");
  return { id: user.id, email: user.email };
}

// ---------------------------------------------------------------- password

export interface PasswordLoginInput extends SignInTarget {
  email: string;
  password: string;
}

export async function loginWithPassword(d: AuthDeps, input: PasswordLoginInput): Promise<OtpVerifyView> {
  const email = normalizeEmail(input.email);
  const rl = await d.rateLimiter.hit(
    `pwd:email:${d.crypto.sha256(email)}`,
    AUTH_POLICY.passwordLoginPerEmailLimit,
    AUTH_POLICY.passwordLoginPerEmailWindowSeconds,
  );
  if (!rl.allowed) throw new DomainError("RATE_LIMITED", { retryAfterSeconds: rl.retryAfterSeconds });

  const user = await findAccount(d, email);
  const stored = user && !user.deletedAt ? await d.repos.passwords.find(user.id) : null;
  if (!stored) {
    await d.hasher.hash(input.password); // same work as a real check, so timing does not reveal the account
    throw new DomainError("INVALID_CREDENTIALS");
  }
  if (!(await d.hasher.verify(stored.hash, input.password))) throw new DomainError("INVALID_CREDENTIALS");
  await refuseSignIn(d, user, input.deviceId);
  return completeSignIn(d, email, user, input, { askPassword: false });
}

/** The first password, right after the first email code. Later changes go through the reset code. */
export async function setPassword(d: AuthDeps, userId: string, password: string, actor: Actor): Promise<{ ok: true }> {
  const user = await emailAccount(d, userId);
  if (!(await d.repos.passwords.createIfAbsent(user.id, await d.hasher.hash(password), d.clock.now()))) {
    throw new DomainError("PASSWORD_ALREADY_SET");
  }
  await d.audit.record({ actor: { ...actor, userId }, action: "auth.password_set", target: `user:${userId}` });
  return { ok: true };
}

export interface PasswordResetInput {
  email: string;
  code: string;
  password: string;
  deviceId: string;
  platform: Platform;
}

/** Forgot password: the reset code proves the email; every session ends, then this device signs in. */
export async function resetPassword(d: AuthDeps, input: PasswordResetInput, actor: Actor): Promise<SessionGrantedView> {
  const email = normalizeEmail(input.email);
  const otp = await checkCode(d, email, "password_reset", input.code);
  const user = await findAccount(d, email);
  if (!user || user.deletedAt) throw new DomainError("OTP_EXPIRED");
  await refuseSignIn(d, user, input.deviceId);
  await consume(d, otp);
  await d.repos.passwords.save(user.id, await d.hasher.hash(input.password), d.clock.now());
  await revokeAllForUser(d, user.id, "logout_all", actor);
  await d.audit.record({ actor: { ...actor, userId: user.id }, action: "auth.password_reset", target: `user:${user.id}` });
  return session(await completeSignIn(d, email, user, { deviceId: input.deviceId, platform: input.platform, client: "app" }, { askPassword: false }));
}

// ---------------------------------------------------------------- Google

export interface GoogleSignInInput {
  idToken: string;
  deviceId: string;
  platform: Platform;
  callerUserId?: string | null | undefined;
}

/** A verified Google email signs in, or creates the account for a new email (same 18+ profile step as any sign-up). */
export async function signInWithGoogle(d: AuthDeps, input: GoogleSignInInput): Promise<SessionGrantedView> {
  if (!d.google) throw new DomainError("SIGN_IN_METHOD_UNAVAILABLE");
  const claims = await d.google.verify(input.idToken);
  if (!claims) throw new DomainError("GOOGLE_TOKEN_INVALID");
  if (!claims.emailVerified) throw new DomainError("GOOGLE_EMAIL_NOT_VERIFIED");
  const googleEmail = normalizeEmail(claims.email);
  // Same mailbox, other spelling: "john.doe@gmail.com" typed at sign-up and "johndoe@gmail.com" from Google are one
  // account. The account keeps the email it was made with.
  const existing = await findAccount(d, googleEmail);
  const email = existing?.email ?? googleEmail;
  await refuseSignIn(d, existing, input.deviceId);
  const target = { callerUserId: input.callerUserId, deviceId: input.deviceId, platform: input.platform, client: "app" as const };
  return session(await completeSignIn(d, email, existing, target, { askPassword: false }));
}

// ---------------------------------------------------------------- passkeys (WebAuthn)

function webauthn(d: AuthDeps) {
  if (!d.webauthn) throw new DomainError("SIGN_IN_METHOD_UNAVAILABLE");
  return d.webauthn;
}

const ceremonyExpiry = (d: AuthDeps) => new Date(d.clock.now().getTime() + AUTH_POLICY.passkeyCeremonyTtlMs);

export async function passkeyRegisterOptions(d: AuthDeps, userId: string): Promise<{ ceremonyId: string; options: Record<string, unknown> }> {
  const w = webauthn(d);
  const user = await emailAccount(d, userId);
  const existing = await d.repos.passkeys.listForUser(user.id);
  const { options, challenge } = await w.registrationOptions({ userId: user.id, userName: user.email, excludeIds: existing.map((p) => p.id) });
  const { id } = await d.repos.ceremonies.create({ challenge, userId: user.id, expiresAt: ceremonyExpiry(d) });
  return { ceremonyId: id, options };
}

export async function passkeyRegister(
  d: AuthDeps,
  userId: string,
  ceremonyId: string,
  credential: Record<string, unknown>,
  actor: Actor,
): Promise<{ credentialId: string }> {
  const w = webauthn(d);
  const ceremony = await d.repos.ceremonies.take(ceremonyId, d.clock.now());
  if (!ceremony || ceremony.userId !== userId) throw new DomainError("PASSKEY_CHALLENGE_EXPIRED");
  await emailAccount(d, userId);
  const v = await w.verifyRegistration({ response: credential, challenge: ceremony.challenge });
  if (!v || (await d.repos.passkeys.find(v.id))) throw new DomainError("PASSKEY_INVALID");
  await d.repos.passkeys.create({ ...v, userId, at: d.clock.now() });
  await d.audit.record({ actor: { ...actor, userId }, action: "auth.passkey_added", target: `user:${userId}` });
  return { credentialId: v.id };
}

export async function passkeyLoginOptions(d: AuthDeps): Promise<{ ceremonyId: string; options: Record<string, unknown> }> {
  const { options, challenge } = await webauthn(d).authenticationOptions();
  const { id } = await d.repos.ceremonies.create({ challenge, userId: null, expiresAt: ceremonyExpiry(d) });
  return { ceremonyId: id, options };
}

export interface PasskeyLoginInput {
  ceremonyId: string;
  credential: Record<string, unknown>;
  deviceId: string;
  platform: Platform;
  callerUserId?: string | null | undefined;
}

export async function passkeyLogin(d: AuthDeps, input: PasskeyLoginInput): Promise<SessionGrantedView> {
  const w = webauthn(d);
  const now = d.clock.now();
  const ceremony = await d.repos.ceremonies.take(input.ceremonyId, now);
  if (!ceremony || ceremony.userId !== null) throw new DomainError("PASSKEY_CHALLENGE_EXPIRED");
  const credentialId = w.credentialIdOf(input.credential);
  const passkey = credentialId ? await d.repos.passkeys.find(credentialId) : null;
  if (!passkey) throw new DomainError("PASSKEY_INVALID");
  const v = await w.verifyAuthentication({ response: input.credential, challenge: ceremony.challenge, credential: passkey });
  if (!v) throw new DomainError("PASSKEY_INVALID");
  const user = await d.users.getById(passkey.userId);
  if (!user?.email || user.deletedAt) throw new DomainError("PASSKEY_INVALID");
  await refuseSignIn(d, user, input.deviceId);
  await d.repos.passkeys.markUsed(passkey.id, v.newCounter, now);
  const target = { callerUserId: input.callerUserId, deviceId: input.deviceId, platform: input.platform, client: "app" as const };
  return session(await completeSignIn(d, user.email, user, target, { askPassword: false }));
}

export async function listPasskeys(
  d: AuthDeps,
  userId: string,
): Promise<{ items: { credentialId: string; createdAt: string; lastUsedAt: string | null }[] }> {
  const items = await d.repos.passkeys.listForUser(userId);
  return {
    items: items.map((p) => ({ credentialId: p.id, createdAt: p.createdAt.toISOString(), lastUsedAt: p.lastUsedAt?.toISOString() ?? null })),
  };
}

export async function deletePasskey(d: AuthDeps, userId: string, credentialId: string, actor: Actor): Promise<{ ok: true }> {
  if (await d.repos.passkeys.remove(credentialId, userId)) {
    await d.audit.record({ actor: { ...actor, userId }, action: "auth.passkey_removed", target: `user:${userId}` });
  }
  return { ok: true };
}
