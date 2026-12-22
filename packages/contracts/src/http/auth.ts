import { z } from "../zod.js";
import { GuardianPairing } from "./guardian.js";

/** Email OTP login. Blueprint §38. */
export const OtpPurpose = z.enum(["login", "delete_account", "guardian_action", "password_reset"]).openapi("OtpPurpose");

export const OtpRequestBody = z
  .object({
    email: z.email().max(254),
    /** `delete_account` requires a signed-in session for the same email. */
    purpose: OtpPurpose.default("login"),
    /**
     * r24: `app` skips the email when the address already has a password (the app signs in with the password then).
     * Left out (Desk), a `login` code is always sent.
     */
    client: z.enum(["app", "desk"]).optional(),
    /** The install's id (the same id sent at verify). One install cannot ask for many codes. */
    deviceId: z.uuid().optional(),
    /** Cloudflare Turnstile token from the web app. Verified only when the server has TURNSTILE_SECRET. */
    challengeToken: z.string().min(1).max(2048).optional(),
  })
  .openapi("OtpRequestBody");

export const OtpRequestResponse = z
  .object({ resendAfterSeconds: z.number().int() })
  .openapi("OtpRequestResponse", {
    description:
      "Returned the same way whether or not the email has an account, and after the same wait. resendAfterSeconds grows with repeat requests for one address (60, then 300, then 3600).",
  });

export const ClientKind = z.enum(["app", "desk"]).openapi("ClientKind");

export const OtpVerifyBody = z
  .object({
    email: z.email().max(254),
    code: z.string().regex(/^\d{6}$/),
    deviceId: z.uuid(),
    platform: z.enum(["android", "ios", "web"]),
    client: ClientKind.default("app"),
    /** An under-18 whom a guardian approved: the pairing from the request. The account is created already restricted. */
    guardianPairing: GuardianPairing.optional(),
  })
  .openapi("OtpVerifyBody");

export const TokenPair = z
  .object({
    accessToken: z.string().openapi({ description: "JWT (EdDSA), 15 minutes" }),
    refreshToken: z.string().openapi({ description: "Opaque, rotates on every use. 60 days (app), 12 hours (Desk)" }),
    accessTokenExpiresAt: z.iso.datetime(),
  })
  .openapi("TokenPair");

export const SessionGranted = z
  .object({
    kind: z.literal("session"),
    tokens: TokenPair,
    isNewUser: z.boolean(),
    /** True when signing in cancelled a pending account deletion (§38.7). */
    deletionCancelled: z.boolean(),
    /**
     * Set only when a guest signed in with an email (guest mode, D-2026-11-27). `kept`: the email was new, so the
     * guest account became this account and all progress stays. `not_merged`: the email already had an account;
     * you are now in that account and the guest progress was NOT moved into it.
     */
    guestProgress: z.enum(["kept", "not_merged"]).optional(),
    /** r24: true when the account has no password yet. The app asks for one right after the first email code. */
    needsPassword: z.boolean().optional(),
  })
  .openapi("SessionGranted");

/** Guest mode (D-2026-11-27): try the app without an email. Adults only; under-18s join the waitlist (DPDP). */
export const GuestSessionBody = z
  .object({
    deviceId: z.uuid(),
    platform: z.enum(["android", "ios", "web"]),
    /** Must be true; the server answers UNDER_18 otherwise. */
    ageConfirmed18: z.boolean(),
  })
  .openapi("GuestSessionBody");

/** Desk sign-in needs a second factor. The challenge token lives 5 minutes. */
export const DeskChallenge = z
  .object({
    kind: z.literal("desk_2fa"),
    challengeToken: z.string(),
    totpEnrolled: z.boolean(),
  })
  .openapi("DeskChallenge");

export const OtpVerifyResponse = z
  .discriminatedUnion("kind", [SessionGranted, DeskChallenge])
  .openapi("OtpVerifyResponse");

export const RefreshBody = z.object({ refreshToken: z.string().min(20) }).openapi("RefreshBody");

export const DeskTotpEnrollBody = z.object({ challengeToken: z.string() }).openapi("DeskTotpEnrollBody");
export const DeskTotpEnrollResponse = z
  .object({
    otpauthUri: z.string().openapi({ description: "Show as a QR code. Shown only until the first successful verify." }),
    secret: z.string().openapi({ description: "Base32, for manual entry" }),
  })
  .openapi("DeskTotpEnrollResponse");

export const DeskTotpVerifyBody = z
  .object({ challengeToken: z.string(), code: z.string().regex(/^\d{6}$/) })
  .openapi("DeskTotpVerifyBody");

export const DeleteAccountBody = z.object({ code: z.string().regex(/^\d{6}$/) }).openapi("DeleteAccountBody");
export const DeleteAccountResponse = z
  .object({ deletionScheduledFor: z.iso.datetime() })
  .openapi("DeleteAccountResponse", { description: "Sign in before this time to cancel." });

// `ok` is a plain boolean (always true): openapi-generator `dart` cannot compile boolean literal enums.
export const OkResponse = z.object({ ok: z.boolean() }).openapi("OkResponse");

// ---------------------------------------------------------------- r24 sign-in: password, passkeys, Google

const Platform = z.enum(["android", "ios", "web"]);
/** 8 to 128 characters. Long passphrases are welcome; there are no composition rules (NIST SP 800-63B). */
export const Password = z.string().min(8).max(128).openapi("Password");

export const PasswordLoginBody = z
  .object({ email: z.email().max(254), password: z.string().min(1).max(128), deviceId: z.uuid(), platform: Platform, client: ClientKind.default("app") })
  .openapi("PasswordLoginBody");

export const SetPasswordBody = z.object({ password: Password }).openapi("SetPasswordBody");

/** Forgot password: the `password_reset` email code plus the new password. Signs out every other device. */
export const PasswordResetBody = z
  .object({ email: z.email().max(254), code: z.string().regex(/^\d{6}$/), password: Password, deviceId: z.uuid(), platform: Platform })
  .openapi("PasswordResetBody");

export const GoogleSignInBody = z
  .object({
    /** The Google ID token (JWT) from Google Sign-In on Android or the web. */
    idToken: z.string().min(20).max(4096),
    deviceId: z.uuid(),
    platform: Platform,
  })
  .openapi("GoogleSignInBody");

/** WebAuthn JSON (PublicKeyCredentialCreationOptionsJSON / RequestOptionsJSON), passed to the platform as is. */
const WebAuthnJson = z.record(z.string(), z.unknown());

export const PasskeyOptions = z
  .object({
    /** Send back with the verify call. Valid for 5 minutes, once. */
    ceremonyId: z.uuid(),
    options: WebAuthnJson,
  })
  .openapi("PasskeyOptions");

export const PasskeyRegisterBody = z.object({ ceremonyId: z.uuid(), credential: WebAuthnJson }).openapi("PasskeyRegisterBody");
export const PasskeyRegistered = z.object({ credentialId: z.string() }).openapi("PasskeyRegistered");

export const PasskeyLoginBody = z
  .object({ ceremonyId: z.uuid(), credential: WebAuthnJson, deviceId: z.uuid(), platform: Platform })
  .openapi("PasskeyLoginBody");

export const PasskeyList = z
  .object({ items: z.array(z.object({ credentialId: z.string(), createdAt: z.iso.datetime(), lastUsedAt: z.iso.datetime().nullable() })) })
  .openapi("PasskeyList");

/** Which sign-in options the server has configured, so the app hides buttons that cannot work. */
export const SignInMethods = z
  .object({ password: z.boolean(), google: z.boolean(), passkey: z.boolean(), emailCodes: z.boolean() })
  .openapi("SignInMethods");
