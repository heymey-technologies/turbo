import { describe, expect, it } from "vitest";
import { SignJWT, createLocalJWKSet, exportJWK, generateKeyPair } from "jose";
import { GoogleJwksVerifier, SimpleWebAuthnService } from "../../src/modules/auth/index.js";

const NOW = new Date("2026-12-02T06:00:00Z");
const WEB = "123-web.apps.googleusercontent.com";
const ANDROID = "123-android.apps.googleusercontent.com";

async function googleKit() {
  const { privateKey, publicKey } = await generateKeyPair("RS256");
  const jwk = { ...(await exportJWK(publicKey)), kid: "k1", alg: "RS256" };
  const verifier = new GoogleJwksVerifier([WEB, ANDROID], createLocalJWKSet({ keys: [jwk] }), () => NOW);
  const sign = (claims: Record<string, unknown>, o: { iss?: string; aud?: string; exp?: number } = {}) =>
    new SignJWT(claims)
      .setProtectedHeader({ alg: "RS256", kid: "k1" })
      .setIssuer(o.iss ?? "https://accounts.google.com")
      .setAudience(o.aud ?? ANDROID)
      .setIssuedAt(Math.floor(NOW.getTime() / 1000) - 60)
      .setExpirationTime(o.exp ?? Math.floor(NOW.getTime() / 1000) + 3600)
      .sign(privateKey);
  return { verifier, sign };
}

describe("GoogleJwksVerifier", () => {
  it("accepts a token for any of our client IDs and returns the email and its verified flag", async () => {
    const { verifier, sign } = await googleKit();
    expect(await verifier.verify(await sign({ email: "a@example.com", email_verified: true }))).toEqual({ email: "a@example.com", emailVerified: true });
    expect(await verifier.verify(await sign({ email: "a@example.com", email_verified: false }, { aud: WEB }))).toEqual({
      email: "a@example.com",
      emailVerified: false,
    });
  });

  it("refuses another app's audience, a foreign issuer, an expired token and garbage", async () => {
    const { verifier, sign } = await googleKit();
    const claims = { email: "a@example.com", email_verified: true };
    expect(await verifier.verify(await sign(claims, { aud: "someone-else.apps.googleusercontent.com" }))).toBeNull();
    expect(await verifier.verify(await sign(claims, { iss: "https://evil.example" }))).toBeNull();
    expect(await verifier.verify(await sign(claims, { exp: Math.floor(NOW.getTime() / 1000) - 10 }))).toBeNull();
    expect(await verifier.verify("not.a.jwt")).toBeNull();
  });
});

describe("SimpleWebAuthnService", () => {
  const svc = new SimpleWebAuthnService({ rpId: "heymey.app", rpName: "HeyMey", origins: ["https://app.heymey.app"] });

  it("asks for a discoverable passkey with user verification on our RP ID, excluding existing ones", async () => {
    const { options, challenge } = await svc.registrationOptions({ userId: "u1", userName: "a@example.com", excludeIds: ["Y3JlZC0x"] });
    expect(options).toMatchObject({
      rp: { id: "heymey.app", name: "HeyMey" },
      user: { name: "a@example.com" },
      attestation: "none",
      authenticatorSelection: { residentKey: "required", userVerification: "required" },
      excludeCredentials: [expect.objectContaining({ id: "Y3JlZC0x" })],
    });
    expect(options.challenge).toBe(challenge);
    const auth = await svc.authenticationOptions();
    expect(auth.options).toMatchObject({ rpId: "heymey.app", userVerification: "required" });
    expect(auth.challenge).not.toBe(challenge);
  });

  it("returns null (never throws) for a malformed or forged response", async () => {
    expect(await svc.verifyRegistration({ response: { id: "x" }, challenge: "c" })).toBeNull();
    expect(
      await svc.verifyAuthentication({ response: { id: "x" }, challenge: "c", credential: { id: "x", publicKey: "AAAA", counter: 0, transports: [] } }),
    ).toBeNull();
    expect(svc.credentialIdOf({ id: "abc" })).toBe("abc");
    expect(svc.credentialIdOf({})).toBeNull();
  });
});
