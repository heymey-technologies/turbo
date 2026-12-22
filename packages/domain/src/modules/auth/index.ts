/**
 * Public API of the `auth` module. Email OTP login, sessions, refresh-token rotation, device binding, Desk TOTP,
 * account deletion confirmation (blueprint §15, §18, §37, §38).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import type { Clock } from "../../shared/clock.js";
import type { Actor, RateLimiter } from "../../shared/ports.js";
import type { AuditApi } from "../audit/index.js";
import type { UsersApi } from "../users/index.js";
import * as svc from "./application/auth-service.js";
import * as signin from "./application/sign-in-service.js";
import type {
  AccessContext,
  AuthCrypto,
  AuthRepositories,
  OneTimeTokenStore,
  OtpHasher,
  OtpMailer,
  RevokeReason,
  GoogleIdTokenVerifier,
  RoleDirectory,
  SecretBox,
  WebAuthnService,
  TokenService,
  TotpService,
  OtpAbuseDeps,
} from "./application/ports.js";
import { AesGcmSecretBox, Argon2OtpHasher, JoseTokenService, nodeAuthCrypto, otplibTotp } from "./infrastructure/crypto.js";
import { jobQueueOtpMailer, type JobQueueLike } from "./infrastructure/job-queue-mailer.js";
import { createPrismaAuthRepositories } from "./infrastructure/prisma-auth-repositories.js";

export const AuthModule = { name: "auth" } as const;

export type {
  AccessContext,
  AuthRepositories,
  ChallengeClaims,
  OneTimeTokenStore,
  OtpMailer,
  RoleDirectory,
  RevokeReason,
  OtpRecord,
  SessionRecord,
  DeviceRecord,
  RefreshTokenRecord,
  TwoFactorRecord,
  PasskeyRecord,
  GoogleIdTokenVerifier,
  WebAuthnService,
  OtpAbuseDeps,
  OtpAbuseStore,
  OtpSendBudget,
  MxChecker,
  ChallengeVerifier,
  AbuseLog,
  AbuseEvent,
} from "./application/ports.js";
export { OTP_ABUSE_POLICY, blockSeconds, ipKeys, mailboxKey, parseDomainList, coarseCountry } from "./domain/otp-abuse.js";
export type { PasswordLoginInput, PasswordResetInput, GoogleSignInInput, PasskeyLoginInput } from "./application/sign-in-service.js";
export { GoogleJwksVerifier, SimpleWebAuthnService, type WebAuthnConfig } from "./infrastructure/sign-in-adapters.js";
export type { GuestSessionInput, RequestOtpInput, VerifyOtpInput, TokenPairView, SessionGrantedView, OtpVerifyView } from "./application/auth-service.js";
export { AUTH_POLICY, composeOtpEmail, gmailMailbox, isDisposableEmail, normalizeEmail } from "./domain/policy.js";
export { jobQueueOtpMailer, OTP_EMAIL_QUEUE, type JobQueueLike } from "./infrastructure/job-queue-mailer.js";

export interface AuthConfig {
  jwtPrivateKeyPem: string;
  jwtPublicKeyPem: string;
  jwtIssuer: string;
  otpPepper: string;
  /** base64, 32 bytes */
  totpEncKey: string;
}

export interface AuthModuleDeps {
  prisma?: PrismaClient;
  /** Unit tests pass in-memory repositories instead of Prisma. */
  repositories?: AuthRepositories;
  users: UsersApi;
  roles: RoleDirectory;
  audit: AuditApi;
  clock: Clock;
  rateLimiter: RateLimiter;
  /** Where OTP emails go: a JobQueue (`email.otp`) or a custom mailer. */
  jobQueue?: JobQueueLike;
  mailer?: OtpMailer;
  /** Single-use Desk challenges (SEC-H2): Valkey in the API, in-memory in unit tests. Must be shared by all replicas. */
  oneTimeTokens: OneTimeTokenStore;
  config: AuthConfig;
  /** Overrides for tests. */
  hasher?: OtpHasher;
  tokens?: TokenService;
  secretBox?: SecretBox;
  totp?: TotpService;
  crypto?: AuthCrypto;
  /** Guardian grants (plan v2 Phase 7). */
  minors?: svc.MinorGrants;
  /** r24: passkeys. Absent = passkey routes answer SIGN_IN_METHOD_UNAVAILABLE. */
  webauthn?: WebAuthnService;
  /** r24: Continue with Google. Absent = SIGN_IN_METHOD_UNAVAILABLE. */
  google?: GoogleIdTokenVerifier;
  /** Defences for the email-code request (limits per client address and device, blocks, budget, MX and bot checks). */
  abuse?: OtpAbuseDeps;
}

export interface AuthApi {
  requestOtp(input: svc.RequestOtpInput): Promise<{ resendAfterSeconds: number }>;
  verifyOtp(input: svc.VerifyOtpInput): Promise<svc.OtpVerifyView>;
  startGuestSession(input: svc.GuestSessionInput): Promise<svc.TokenPairView>;
  refresh(refreshToken: string, actor: Actor): Promise<svc.TokenPairView>;
  logout(auth: AccessContext): Promise<{ ok: true }>;
  logoutAll(userId: string, actor: Actor): Promise<{ ok: true }>;
  /** `actor` is recorded in the audit log (ip, requestId); the user comes from the challenge. */
  enrollDeskTotp(challengeToken: string, actor?: Actor): Promise<{ otpauthUri: string; secret: string }>;
  verifyDeskTotp(challengeToken: string, code: string, actor: Actor): Promise<svc.SessionGrantedView>;
  /** Admin Desk (caller checks ADMIN): remove a staff member's authenticator and end their sessions. */
  resetDeskTotp(userId: string, actor: Actor): Promise<{ reset: boolean }>;
  /** True when the Desk session's authenticator sign-in is at most `maxAgeMs` old. */
  isFreshDeskSession(sessionId: string, maxAgeMs: number): Promise<boolean>;
  deleteAccount(userId: string, code: string, actor: Actor): Promise<{ deletionScheduledFor: string }>;
  /** Consumes a guardian_action code for the signed-in guardian. Throws OTP_* errors. */
  confirmStepUp(userId: string, code: string): Promise<void>;
  /** Returns null for any invalid, expired or revoked token. Never throws. */
  verifyAccessToken(token: string): Promise<AccessContext | null>;
  revokeAllForUser(userId: string, reason: RevokeReason, actor: Actor): Promise<number>;
  /** Erasure (SEC-M3, §38.7): delete every OTP row for this email. Returns how many. */
  purgeOtpCodesFor(email: string): Promise<number>;
  /** Scheduled GC (SEC-M3): delete OTP rows created before `olderThan`. Returns how many. */
  purgeExpiredOtpCodes(olderThan: Date): Promise<number>;
  // r24 sign-in
  signInMethods(): { password: boolean; google: boolean; passkey: boolean; emailCodes: boolean };
  loginWithPassword(input: signin.PasswordLoginInput): Promise<svc.OtpVerifyView>;
  setPassword(userId: string, password: string, actor: Actor): Promise<{ ok: true }>;
  resetPassword(input: signin.PasswordResetInput, actor: Actor): Promise<svc.SessionGrantedView>;
  signInWithGoogle(input: signin.GoogleSignInInput): Promise<svc.SessionGrantedView>;
  passkeyRegisterOptions(userId: string): Promise<{ ceremonyId: string; options: Record<string, unknown> }>;
  passkeyRegister(userId: string, ceremonyId: string, credential: Record<string, unknown>, actor: Actor): Promise<{ credentialId: string }>;
  passkeyLoginOptions(): Promise<{ ceremonyId: string; options: Record<string, unknown> }>;
  passkeyLogin(input: signin.PasskeyLoginInput): Promise<svc.SessionGrantedView>;
  listPasskeys(userId: string): Promise<{ items: { credentialId: string; createdAt: string; lastUsedAt: string | null }[] }>;
  deletePasskey(userId: string, credentialId: string, actor: Actor): Promise<{ ok: true }>;
}

export function createAuthModule(deps: AuthModuleDeps): AuthApi {
  const repos = deps.repositories ?? (deps.prisma ? createPrismaAuthRepositories(deps.prisma) : undefined);
  if (!repos) throw new Error("createAuthModule: pass prisma or repositories");
  const mailer = deps.mailer ?? (deps.jobQueue ? jobQueueOtpMailer(deps.jobQueue) : undefined);
  if (!mailer) throw new Error("createAuthModule: pass jobQueue or mailer");

  const d: svc.AuthDeps = {
    repos,
    users: deps.users,
    roles: deps.roles,
    audit: deps.audit,
    clock: deps.clock,
    rateLimiter: deps.rateLimiter,
    mailer,
    hasher: deps.hasher ?? new Argon2OtpHasher(deps.config.otpPepper),
    tokens:
      deps.tokens ??
      new JoseTokenService({
        privateKeyPem: deps.config.jwtPrivateKeyPem,
        publicKeyPem: deps.config.jwtPublicKeyPem,
        issuer: deps.config.jwtIssuer,
      }),
    secretBox: deps.secretBox ?? new AesGcmSecretBox(deps.config.totpEncKey),
    totp: deps.totp ?? otplibTotp,
    crypto: deps.crypto ?? nodeAuthCrypto,
    oneTimeTokens: deps.oneTimeTokens,
    ...(deps.minors ? { minors: deps.minors } : {}),
    ...(deps.webauthn ? { webauthn: deps.webauthn } : {}),
    ...(deps.google ? { google: deps.google } : {}),
    ...(deps.abuse ? { abuse: deps.abuse } : {}),
  };

  return {
    requestOtp: (input) => svc.requestOtp(d, input),
    verifyOtp: (input) => svc.verifyOtp(d, input),
    startGuestSession: (input) => svc.startGuestSession(d, input),
    refresh: (token, actor) => svc.refresh(d, token, actor),
    logout: (auth) => svc.logout(d, auth),
    logoutAll: (userId, actor) => svc.logoutAll(d, userId, actor),
    enrollDeskTotp: (token, actor) => svc.enrollDeskTotp(d, token, actor),
    verifyDeskTotp: (token, code, actor) => svc.verifyDeskTotp(d, token, code, actor),
    resetDeskTotp: (userId, actor) => svc.resetDeskTotp(d, userId, actor),
    isFreshDeskSession: (sessionId, maxAgeMs) => svc.isFreshDeskSession(d, sessionId, maxAgeMs),
    deleteAccount: (userId, code, actor) => svc.deleteAccount(d, userId, code, actor),
    confirmStepUp: (userId, code) => svc.confirmStepUp(d, userId, code),
    verifyAccessToken: (token) => svc.verifyAccessToken(d, token),
    revokeAllForUser: (userId, reason, actor) => svc.revokeAllForUser(d, userId, reason, actor),
    purgeOtpCodesFor: (email) => svc.purgeOtpCodesFor(d, email),
    purgeExpiredOtpCodes: (olderThan) => svc.purgeExpiredOtpCodes(d, olderThan),
    signInMethods: () => ({ password: true, google: Boolean(d.google), passkey: Boolean(d.webauthn), emailCodes: true }),
    loginWithPassword: (input) => signin.loginWithPassword(d, input),
    setPassword: (userId, password, actor) => signin.setPassword(d, userId, password, actor),
    resetPassword: (input, actor) => signin.resetPassword(d, input, actor),
    signInWithGoogle: (input) => signin.signInWithGoogle(d, input),
    passkeyRegisterOptions: (userId) => signin.passkeyRegisterOptions(d, userId),
    passkeyRegister: (userId, ceremonyId, credential, actor) => signin.passkeyRegister(d, userId, ceremonyId, credential, actor),
    passkeyLoginOptions: () => signin.passkeyLoginOptions(d),
    passkeyLogin: (input) => signin.passkeyLogin(d, input),
    listPasskeys: (userId) => signin.listPasskeys(d, userId),
    deletePasskey: (userId, credentialId, actor) => signin.deletePasskey(d, userId, credentialId, actor),
  };
}

/**
 * Just the session revoker, for processes that must not hold signing keys (the worker's `users.deletion` job).
 */
export function createSessionRevoker(deps: { prisma: PrismaClient; audit: AuditApi; clock: Clock }): {
  revokeAllForUser(userId: string, reason: RevokeReason, actor: Actor): Promise<number>;
} {
  const repos = createPrismaAuthRepositories(deps.prisma);
  return { revokeAllForUser: (userId, reason, actor) => svc.revokeAllForUser({ repos, audit: deps.audit, clock: deps.clock }, userId, reason, actor) };
}

/** OTP data retention for the worker (no signing keys needed): erasure purge + the hourly `auth.otp-gc` (SEC-M3). */
export interface OtpMaintenance {
  purgeOtpCodesFor(email: string): Promise<number>;
  purgeExpiredOtpCodes(olderThan: Date): Promise<number>;
  /** Erasure: password hash, passkeys and Desk authenticator of an erased account. */
  purgeCredentialsFor(userId: string): Promise<number>;
}

export function createOtpMaintenance(deps: { prisma: PrismaClient } | { repositories: Pick<AuthRepositories, "otps"> & Partial<Pick<AuthRepositories, "passwords" | "passkeys" | "twoFactors">> }): OtpMaintenance {
  const repos = "repositories" in deps ? deps.repositories : createPrismaAuthRepositories(deps.prisma);
  return {
    purgeCredentialsFor: (userId) => {
      if (!repos.passwords || !repos.passkeys || !repos.twoFactors) throw new Error("purgeCredentialsFor needs the credential repositories");
      return svc.purgeCredentialsFor({ repos: { passwords: repos.passwords, passkeys: repos.passkeys, twoFactors: repos.twoFactors } }, userId);
    },
    purgeOtpCodesFor: (email) => svc.purgeOtpCodesFor({ repos }, email),
    purgeExpiredOtpCodes: (olderThan) => svc.purgeExpiredOtpCodes({ repos }, olderThan),
  };
}

/** When the user last used the app (newest session), for the guardian's progress summary. Auth owns sessions. */
export function createAuthActivity(deps: { prisma: PrismaClient }): { lastActiveAt(userId: string): Promise<Date | null> } {
  return {
    async lastActiveAt(userId) {
      const s = await deps.prisma.session.findFirst({ where: { userId }, orderBy: { lastUsedAt: "desc" }, select: { lastUsedAt: true } });
      return s?.lastUsedAt ?? null;
    },
  };
}
