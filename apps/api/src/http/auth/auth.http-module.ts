import { createPublicKey } from "node:crypto";
import { Global, Module } from "@nestjs/common";
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "@heymey/domain/modules/audit";
import { createAuthModule, GoogleJwksVerifier, SimpleWebAuthnService, type AuthApi } from "@heymey/domain/modules/auth";
import { createGuardianGrants, type GuardianGrants } from "@heymey/domain/modules/guardian";
import type { RolesApi } from "@heymey/domain/modules/roles";
import type { UsersApi } from "@heymey/domain/modules/users";
import type { Clock, RateLimiter } from "@heymey/domain/shared";
import type { ApiEnv } from "../../platform/env.js";
import { httpOtpMailer } from "../../platform/mailer.js";
import { pgEmailSendLog } from "../../platform/email-log.js";
import { pgEmailQuota, pgOneTimeTokens } from "../../platform/pg-stores.js";
import { buildOtpAbuse } from "../../platform/otp-abuse.js";
import type { AccessTokenVerifier } from "../../platform/request-context.js";
import {
  ACCESS_TOKEN_VERIFIER,
  AUDIT_API,
  AUTH_API,
  CLOCK,
  GUARDIAN_GRANTS,
  ENV,
  PRISMA,
  RATE_LIMITER,
  ROLES_API,
  USERS_API,
} from "../../platform/tokens.js";
import { AuthController } from "./auth.controller.js";

const list = (v: string | undefined) => (v ?? "").split(",").map((s) => s.trim()).filter(Boolean);

/** r24: Google and passkeys are on only when their settings are present (docs/ENV_SETUP.md "Auth"). */
function signInOptions(env: ApiEnv, clock: Clock) {
  const clientIds = list(env.GOOGLE_OAUTH_CLIENT_IDS);
  const origins = list(env.WEBAUTHN_ORIGINS);
  return {
    ...(clientIds.length ? { google: new GoogleJwksVerifier(clientIds, undefined, () => clock.now()) } : {}),
    ...(origins.length ? { webauthn: new SimpleWebAuthnService({ rpId: env.WEBAUTHN_RP_ID, rpName: env.WEBAUTHN_RP_NAME, origins }) } : {}),
  };
}

/**
 * HTTP adapter for the `auth` module. Owner: backend (identity track).
 * Scope: OTP, sessions, refresh, logout, Desk TOTP, delete-account. Provides AUTH_API and ACCESS_TOKEN_VERIFIER
 * (used by PlatformGuard on every request). The roles API fills auth's RoleDirectory port.
 */
@Global()
@Module({
  controllers: [AuthController],
  providers: [
    {
      provide: AUTH_API,
      inject: [ENV, PRISMA, USERS_API, ROLES_API, AUDIT_API, CLOCK, RATE_LIMITER, GUARDIAN_GRANTS],
      useFactory: (
        env: ApiEnv,
        prisma: PrismaClient,
        users: UsersApi,
        roles: RolesApi,
        audit: AuditApi,
        clock: Clock,
        rateLimiter: RateLimiter,
        minors: GuardianGrants,
      ): AuthApi =>
        createAuthModule({
          prisma,
          users,
          roles,
          audit,
          clock,
          rateLimiter,
          minors,
          mailer: httpOtpMailer(env, undefined, pgEmailQuota(prisma, clock), pgEmailSendLog(prisma, clock, env.OTP_PEPPER)),
          ...signInOptions(env, clock),
          ...(env.OTP_ABUSE_GUARD === "off" ? {} : { abuse: buildOtpAbuse(env, prisma, clock) }),
          oneTimeTokens: pgOneTimeTokens(prisma),
          config: {
            jwtPrivateKeyPem: env.JWT_PRIVATE_KEY,
            // Derived from the private key so the pair always matches.
            jwtPublicKeyPem: createPublicKey(env.JWT_PRIVATE_KEY).export({ type: "spki", format: "pem" }).toString(),
            jwtIssuer: env.JWT_ISSUER,
            otpPepper: env.OTP_PEPPER,
            totpEncKey: env.TOTP_ENC_KEY,
          },
        }),
    },
    {
      provide: GUARDIAN_GRANTS,
      inject: [ENV, PRISMA, USERS_API, AUDIT_API, CLOCK],
      useFactory: (env: ApiEnv, prisma: PrismaClient, users: UsersApi, audit: AuditApi, clock: Clock): GuardianGrants =>
        createGuardianGrants({ prisma, pepper: env.OTP_PEPPER, clock, users, audit }),
    },
    {
      provide: ACCESS_TOKEN_VERIFIER,
      inject: [AUTH_API],
      useFactory: (auth: AuthApi): AccessTokenVerifier => ({ verify: (token) => auth.verifyAccessToken(token) }),
    },
  ],
  exports: [AUTH_API, ACCESS_TOKEN_VERIFIER, GUARDIAN_GRANTS],
})
export class AuthHttpModule {}
