import {
  generateAuthenticationOptions,
  generateRegistrationOptions,
  verifyAuthenticationResponse,
  verifyRegistrationResponse,
  type AuthenticationResponseJSON,
  type AuthenticatorTransport,
  type RegistrationResponseJSON,
} from "@simplewebauthn/server";
import { createRemoteJWKSet, jwtVerify, type JWTVerifyGetKey } from "jose";
import type { GoogleIdTokenVerifier, WebAuthnService } from "../application/ports.js";

export interface WebAuthnConfig {
  /** heymey.app: covers app.heymey.app (web) and the Android app linked by assetlinks.json. */
  rpId: string;
  rpName: string;
  /** https://app.heymey.app and android:apk-key-hash:<base64url SHA-256 of the signing certificate>. */
  origins: string[];
}

const ANDROID_ORIGIN = "android:apk-key-hash:";

/**
 * One allowed WebAuthn origin in the exact form browsers and Android send. Android sends
 * `android:apk-key-hash:<unpadded base64url SHA-256>`; a value pasted as colon hex (the keytool / Play Console form)
 * or as padded / standard base64 is converted, so a copy-paste slip in the settings cannot switch passkeys off.
 * Web origins lose a trailing slash.
 */
export function normalizeWebAuthnOrigin(raw: string): string {
  const v = raw.trim();
  if (!v.startsWith(ANDROID_ORIGIN)) return v.replace(/\/+$/, "");
  const hash = v.slice(ANDROID_ORIGIN.length).trim();
  if (/^([0-9A-Fa-f]{2}:){31}[0-9A-Fa-f]{2}$/.test(hash)) {
    return ANDROID_ORIGIN + Buffer.from(hash.replaceAll(":", ""), "hex").toString("base64url");
  }
  return ANDROID_ORIGIN + hash.replace(/=+$/, "").replaceAll("+", "-").replaceAll("/", "_");
}

/**
 * WebAuthn with @simplewebauthn/server. Passkeys are discoverable (resident) and need user verification, which the
 * phone's screen lock gives: fingerprint, face, PIN or pattern all count.
 */
export class SimpleWebAuthnService implements WebAuthnService {
  private readonly cfg: WebAuthnConfig;

  constructor(cfg: WebAuthnConfig) {
    this.cfg = { ...cfg, origins: [...new Set(cfg.origins.map(normalizeWebAuthnOrigin).filter(Boolean))] };
  }

  /** The origins after normalising (for tests and the boot log). */
  get origins(): readonly string[] {
    return this.cfg.origins;
  }

  async registrationOptions(i: { userId: string; userName: string; excludeIds: string[] }) {
    const options = await generateRegistrationOptions({
      rpName: this.cfg.rpName,
      rpID: this.cfg.rpId,
      userName: i.userName,
      userID: new TextEncoder().encode(i.userId),
      attestationType: "none",
      excludeCredentials: i.excludeIds.map((id) => ({ id })),
      authenticatorSelection: { residentKey: "required", userVerification: "required" },
    });
    return { options: options as unknown as Record<string, unknown>, challenge: options.challenge };
  }

  async verifyRegistration(i: { response: Record<string, unknown>; challenge: string }) {
    try {
      const r = await verifyRegistrationResponse({
        response: i.response as unknown as RegistrationResponseJSON,
        expectedChallenge: i.challenge,
        expectedOrigin: this.cfg.origins,
        expectedRPID: this.cfg.rpId,
        requireUserVerification: true,
      });
      if (!r.verified) return null;
      const info = r.registrationInfo;
      return {
        id: info.credential.id,
        publicKey: Buffer.from(info.credential.publicKey).toString("base64url"),
        counter: info.credential.counter,
        transports: info.credential.transports ?? [],
        deviceType: info.credentialDeviceType,
        backedUp: info.credentialBackedUp,
      };
    } catch {
      return null; // malformed or forged: never a 500
    }
  }

  async authenticationOptions() {
    const options = await generateAuthenticationOptions({ rpID: this.cfg.rpId, userVerification: "required" });
    return { options: options as unknown as Record<string, unknown>, challenge: options.challenge };
  }

  credentialIdOf(response: Record<string, unknown>): string | null {
    return typeof response.id === "string" && response.id.length > 0 ? response.id : null;
  }

  async verifyAuthentication(i: {
    response: Record<string, unknown>;
    challenge: string;
    credential: { id: string; publicKey: string; counter: number; transports: string[] };
  }) {
    try {
      const r = await verifyAuthenticationResponse({
        response: i.response as unknown as AuthenticationResponseJSON,
        expectedChallenge: i.challenge,
        expectedOrigin: this.cfg.origins,
        expectedRPID: this.cfg.rpId,
        requireUserVerification: true,
        credential: {
          id: i.credential.id,
          publicKey: new Uint8Array(Buffer.from(i.credential.publicKey, "base64url")),
          counter: i.credential.counter,
          transports: i.credential.transports as AuthenticatorTransport[],
        },
      });
      return r.verified ? { newCounter: r.authenticationInfo.newCounter } : null;
    } catch {
      return null;
    }
  }
}

const GOOGLE_ISSUERS = ["https://accounts.google.com", "accounts.google.com"];

/**
 * Google ID tokens checked with jose against Google's published keys: signature, issuer, audience (one of our OAuth
 * client IDs: web and Android) and expiry. `keys` is injectable so tests use a local key set.
 */
export class GoogleJwksVerifier implements GoogleIdTokenVerifier {
  private readonly keys: JWTVerifyGetKey;

  constructor(
    private readonly clientIds: string[],
    keys?: JWTVerifyGetKey,
    private readonly now: () => Date = () => new Date(),
  ) {
    this.keys = keys ?? createRemoteJWKSet(new URL("https://www.googleapis.com/oauth2/v3/certs"));
  }

  async verify(idToken: string): Promise<{ email: string; emailVerified: boolean } | null> {
    try {
      const { payload } = await jwtVerify(idToken, this.keys, {
        issuer: GOOGLE_ISSUERS,
        audience: this.clientIds,
        currentDate: this.now(),
      });
      if (typeof payload.email !== "string") return null;
      return { email: payload.email, emailVerified: payload.email_verified === true || payload.email_verified === "true" };
    } catch {
      return null;
    }
  }
}
