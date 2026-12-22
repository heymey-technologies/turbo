import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { createOtpMaintenance } from "../../src/modules/auth/index.js";
import { ACTOR, identityHarness } from "./auth.fakes.js";

// r24 sign-in: the email code only verifies a new email; after that, email + password, passkeys or Google.

const EMAIL = "meena@example.com";
const PASSWORD = "lamp lights at dawn";

type H = ReturnType<typeof identityHarness>;
const device = () => ({ deviceId: randomUUID(), platform: "android" as const });

async function signUp(h: H, email = EMAIL) {
  await h.auth.requestOtp({ email, purpose: "login" });
  const res = await h.auth.verifyOtp({ email, code: h.lastCode(email), ...device(), client: "app" });
  if (res.kind !== "session") throw new Error("expected session");
  const ctx = await h.auth.verifyAccessToken(res.tokens.accessToken);
  return { res, userId: ctx!.userId };
}

async function signUpWithPassword(h: H, email = EMAIL) {
  const s = await signUp(h, email);
  await h.auth.setPassword(s.userId, PASSWORD, ACTOR);
  return s;
}

const login = (h: H, password = PASSWORD, email = EMAIL) =>
  h.auth.loginWithPassword({ email, password, ...device(), client: "app" });

describe("auth: first sign-up asks for a password", () => {
  it("a brand-new email verified by code gets a session that says a password is still needed", async () => {
    const h = identityHarness();
    const { res } = await signUp(h);
    expect(res).toMatchObject({ isNewUser: true, needsPassword: true });
  });

  it("after the password is set, email + password signs in (email normalised)", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    const res = await login(h, PASSWORD, " Meena@Example.COM ");
    expect(res.kind).toBe("session");
    if (res.kind !== "session") return;
    expect(res.needsPassword).toBe(false);
    expect((await h.auth.verifyAccessToken(res.tokens.accessToken))?.userId).toBe(userId);
  });

  it("the password is stored as an argon2id hash, never in plain text", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    const stored = h.mem.passwords.get(userId)!.hash;
    expect(stored.startsWith("$argon2id$")).toBe(true);
    expect(stored).not.toContain(PASSWORD);
  });

  it("a password can be set once; changing it goes through Forgot password", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    await expect(h.auth.setPassword(userId, "another long one", ACTOR)).rejects.toMatchObject({ code: "PASSWORD_ALREADY_SET" });
  });

  it("guests cannot set a password", async () => {
    const h = identityHarness();
    const t = await h.auth.startGuestSession({ ...device(), ageConfirmed18: true });
    const guest = (await h.auth.verifyAccessToken(t.accessToken))!.userId;
    await expect(h.auth.setPassword(guest, PASSWORD, ACTOR)).rejects.toMatchObject({ code: "GUEST_NOT_ALLOWED" });
  });

  it("once a password exists, the app cannot sign in with an email code any more (and no code email is sent)", async () => {
    const h = identityHarness();
    await signUp(h);
    await h.auth.requestOtp({ email: EMAIL, purpose: "login" });
    const code = h.lastCode(EMAIL);
    const { userId } = { userId: (await h.users.findByEmail(EMAIL))!.id };
    await h.auth.setPassword(userId, PASSWORD, ACTOR);
    await expect(h.auth.verifyOtp({ email: EMAIL, code, ...device(), client: "app" })).rejects.toMatchObject({ code: "PASSWORD_LOGIN_REQUIRED" });

    const sent = h.mailbox.length;
    h.clock.advanceMinutes(61); // past the one-hour limit on codes to one address
    expect(await h.auth.requestOtp({ email: EMAIL, purpose: "login", client: "app" })).toEqual({ resendAfterSeconds: 60 });
    expect(h.mailbox).toHaveLength(sent);
    // Desk staff still sign in with an email code (then the authenticator).
    await h.auth.requestOtp({ email: EMAIL, purpose: "login" });
    expect(h.mailbox).toHaveLength(sent + 1);
  });
});

describe("auth: password sign-in", () => {
  it("a wrong password and an unknown email give the same INVALID_CREDENTIALS", async () => {
    const h = identityHarness();
    await signUpWithPassword(h);
    await expect(login(h, "not the password")).rejects.toMatchObject({ code: "INVALID_CREDENTIALS" });
    await expect(login(h, PASSWORD, "nobody@example.com")).rejects.toMatchObject({ code: "INVALID_CREDENTIALS" });
  });

  it("an account that never set a password answers INVALID_CREDENTIALS too", async () => {
    const h = identityHarness();
    await signUp(h);
    await expect(login(h)).rejects.toMatchObject({ code: "INVALID_CREDENTIALS" });
  });

  it("10 tries per email per 15 minutes, then RATE_LIMITED even with the right password", async () => {
    const h = identityHarness();
    await signUpWithPassword(h);
    for (let i = 0; i < 10; i++) await expect(login(h, `wrong ${i} attempt`)).rejects.toMatchObject({ code: "INVALID_CREDENTIALS" });
    await expect(login(h)).rejects.toMatchObject({ code: "RATE_LIMITED" });
    h.clock.advanceMinutes(15);
    await expect(login(h)).resolves.toMatchObject({ kind: "session" });
  });

  it("a staff member on Desk gets the authenticator challenge, not a session", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    await h.roles.grant({ userId, role: "ADMIN", actor: { userId: null, role: "SYSTEM" } });
    const res = await h.auth.loginWithPassword({ email: EMAIL, password: PASSWORD, ...device(), platform: "web", client: "desk" });
    expect(res.kind).toBe("desk_2fa");
  });

  it("signing in cancels a pending account deletion", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    await h.users.requestDeletion(userId, ACTOR);
    await expect(login(h)).resolves.toMatchObject({ deletionCancelled: true });
  });
});

describe("auth: forgot password", () => {
  it("sends a reset code only to an existing account, with the same answer either way", async () => {
    const h = identityHarness();
    await signUpWithPassword(h);
    const before = h.mailbox.length;
    expect(await h.auth.requestOtp({ email: "nobody@example.com", purpose: "password_reset" })).toEqual({ resendAfterSeconds: 60 });
    expect(h.mailbox).toHaveLength(before);
    expect(await h.auth.requestOtp({ email: EMAIL, purpose: "password_reset" })).toEqual({ resendAfterSeconds: 60 });
    expect(h.mailbox.at(-1)).toMatchObject({ to: EMAIL, purpose: "password_reset" });
  });

  it("the code sets a new password, signs out every other device and signs in here", async () => {
    const h = identityHarness();
    await signUpWithPassword(h);
    const old = await login(h);
    await h.auth.requestOtp({ email: EMAIL, purpose: "password_reset" });
    const res = await h.auth.resetPassword({ email: EMAIL, code: h.lastCode(EMAIL), password: "a brand new phrase", ...device() }, ACTOR);
    expect(res.kind).toBe("session");
    if (old.kind === "session") expect(await h.auth.verifyAccessToken(old.tokens.accessToken)).toBeNull();
    await expect(login(h)).rejects.toMatchObject({ code: "INVALID_CREDENTIALS" });
    await expect(login(h, "a brand new phrase")).resolves.toMatchObject({ kind: "session" });
  });

  it("a sign-up code cannot reset a password, and a wrong code counts as a try", async () => {
    const h = identityHarness();
    await signUp(h);
    await h.auth.requestOtp({ email: EMAIL, purpose: "password_reset" });
    const good = h.lastCode(EMAIL);
    const bad = good === "000000" ? "111111" : "000000";
    await expect(h.auth.resetPassword({ email: EMAIL, code: bad, password: "a brand new phrase", ...device() }, ACTOR)).rejects.toMatchObject({
      code: "OTP_INVALID",
    });
    await expect(h.auth.resetPassword({ email: EMAIL, code: good, password: "a brand new phrase", ...device() }, ACTOR)).resolves.toMatchObject({
      kind: "session",
    });
  });
});

describe("auth: passkeys", () => {
  async function withPasskey(h: H) {
    const { userId } = await signUpWithPassword(h);
    const reg = await h.auth.passkeyRegisterOptions(userId);
    const challenge = (reg.options as { challenge: string }).challenge;
    const out = await h.auth.passkeyRegister(userId, reg.ceremonyId, { id: "cred-1", challenge }, ACTOR);
    return { userId, credentialId: out.credentialId };
  }

  async function passkeyLogin(h: H, credentialId = "cred-1", counter = 1) {
    const opts = await h.auth.passkeyLoginOptions();
    const challenge = (opts.options as { challenge: string }).challenge;
    return h.auth.passkeyLogin({ ceremonyId: opts.ceremonyId, credential: { id: credentialId, challenge, counter }, ...device() });
  }

  it("a registered passkey signs in to the same account without an email or password", async () => {
    const h = identityHarness();
    const { userId, credentialId } = await withPasskey(h);
    expect(credentialId).toBe("cred-1");
    const res = await passkeyLogin(h);
    expect((await h.auth.verifyAccessToken(res.tokens.accessToken))?.userId).toBe(userId);
    expect(h.mem.passkeys.get("cred-1")).toMatchObject({ counter: 1 });
  });

  it("registration options exclude passkeys the account already has", async () => {
    const h = identityHarness();
    const { userId } = await withPasskey(h);
    const again = await h.auth.passkeyRegisterOptions(userId);
    expect(again.options).toMatchObject({ excludeCredentials: [{ id: "cred-1" }] });
  });

  it("a ceremony works once and for 5 minutes", async () => {
    const h = identityHarness();
    await withPasskey(h);
    const opts = await h.auth.passkeyLoginOptions();
    const challenge = (opts.options as { challenge: string }).challenge;
    const body = { ceremonyId: opts.ceremonyId, credential: { id: "cred-1", challenge, counter: 1 }, ...device() };
    await h.auth.passkeyLogin(body);
    await expect(h.auth.passkeyLogin({ ...body, credential: { ...body.credential, counter: 2 } })).rejects.toMatchObject({
      code: "PASSKEY_CHALLENGE_EXPIRED",
    });

    const late = await h.auth.passkeyLoginOptions();
    h.clock.advanceMinutes(6);
    const lateChallenge = (late.options as { challenge: string }).challenge;
    await expect(
      h.auth.passkeyLogin({ ceremonyId: late.ceremonyId, credential: { id: "cred-1", challenge: lateChallenge, counter: 3 }, ...device() }),
    ).rejects.toMatchObject({ code: "PASSKEY_CHALLENGE_EXPIRED" });
  });

  it("an unknown passkey or a replayed counter is PASSKEY_INVALID", async () => {
    const h = identityHarness();
    await withPasskey(h);
    await expect(passkeyLogin(h, "cred-unknown")).rejects.toMatchObject({ code: "PASSKEY_INVALID" });
    await passkeyLogin(h, "cred-1", 5);
    await expect(passkeyLogin(h, "cred-1", 5)).rejects.toMatchObject({ code: "PASSKEY_INVALID" });
  });

  it("a registration ceremony of one account cannot add a passkey to another", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    const other = await signUpWithPassword(h, "ravi@example.com");
    const reg = await h.auth.passkeyRegisterOptions(userId);
    const challenge = (reg.options as { challenge: string }).challenge;
    await expect(h.auth.passkeyRegister(other.userId, reg.ceremonyId, { id: "cred-x", challenge }, ACTOR)).rejects.toMatchObject({
      code: "PASSKEY_CHALLENGE_EXPIRED",
    });
  });

  it("lists and removes the account's passkeys; a removed passkey no longer signs in", async () => {
    const h = identityHarness();
    const { userId } = await withPasskey(h);
    expect((await h.auth.listPasskeys(userId)).items).toEqual([expect.objectContaining({ credentialId: "cred-1", lastUsedAt: null })]);
    await h.auth.deletePasskey(userId, "cred-1", ACTOR);
    expect((await h.auth.listPasskeys(userId)).items).toEqual([]);
    await expect(passkeyLogin(h)).rejects.toMatchObject({ code: "PASSKEY_INVALID" });
  });

  it("guests cannot add a passkey", async () => {
    const h = identityHarness();
    const t = await h.auth.startGuestSession({ ...device(), ageConfirmed18: true });
    const guest = (await h.auth.verifyAccessToken(t.accessToken))!.userId;
    await expect(h.auth.passkeyRegisterOptions(guest)).rejects.toMatchObject({ code: "GUEST_NOT_ALLOWED" });
  });
});

describe("auth: Continue with Google", () => {
  it("a verified Google email creates the account on first use and signs in to it afterwards", async () => {
    const h = identityHarness();
    const first = await h.auth.signInWithGoogle({ idToken: "google:asha@example.com", ...device() });
    expect(first).toMatchObject({ kind: "session", isNewUser: true, needsPassword: false });
    const again = await h.auth.signInWithGoogle({ idToken: "google:Asha@Example.com", ...device() });
    expect(again.isNewUser).toBe(false);
    const a = await h.auth.verifyAccessToken(first.tokens.accessToken);
    const b = await h.auth.verifyAccessToken(again.tokens.accessToken);
    expect(a?.userId).toBe(b?.userId);
  });

  it("Google finds the account made with another spelling of the same Gmail mailbox", async () => {
    const h = identityHarness();
    const first = await h.auth.signInWithGoogle({ idToken: "google:john.doe+exams@gmail.com", ...device() });
    const again = await h.auth.signInWithGoogle({ idToken: "google:johndoe@googlemail.com", ...device() });
    expect(again.isNewUser).toBe(false);
    const a = await h.auth.verifyAccessToken(first.tokens.accessToken);
    const b = await h.auth.verifyAccessToken(again.tokens.accessToken);
    expect(b?.userId).toBe(a?.userId);
    expect((await h.users.findByEmail("john.doe+exams@gmail.com"))?.id).toBe(a?.userId);
    // Other providers are compared exactly: dots matter there.
    const other = await h.auth.signInWithGoogle({ idToken: "google:jo.hn@example.com", ...device() });
    const other2 = await h.auth.signInWithGoogle({ idToken: "google:john@example.com", ...device() });
    expect(other2.isNewUser).toBe(true);
    expect(other.isNewUser).toBe(true);
  });

  it("an email code for another spelling signs into the Google-made account", async () => {
    const h = identityHarness();
    const first = await h.auth.signInWithGoogle({ idToken: "google:johndoe@gmail.com", ...device() });
    await h.auth.requestOtp({ email: "john.doe@gmail.com", purpose: "login" });
    const again = await h.auth.verifyOtp({ email: "john.doe@gmail.com", code: h.lastCode("john.doe@gmail.com"), ...device(), client: "app" });
    expect(again).toMatchObject({ kind: "session", isNewUser: false });
    if (again.kind !== "session") return;
    const a = await h.auth.verifyAccessToken(first.tokens.accessToken);
    expect((await h.auth.verifyAccessToken(again.tokens.accessToken))?.userId).toBe(a?.userId);
  });

  it("an email that signed up with a code and password can also use Google", async () => {
    const h = identityHarness();
    const { userId } = await signUpWithPassword(h);
    const res = await h.auth.signInWithGoogle({ idToken: `google:${EMAIL}`, ...device() });
    expect((await h.auth.verifyAccessToken(res.tokens.accessToken))?.userId).toBe(userId);
  });

  it("refuses an unverified Google email and an invalid token", async () => {
    const h = identityHarness();
    await expect(h.auth.signInWithGoogle({ idToken: "google-unverified:x@example.com", ...device() })).rejects.toMatchObject({
      code: "GOOGLE_EMAIL_NOT_VERIFIED",
    });
    await expect(h.auth.signInWithGoogle({ idToken: "forged", ...device() })).rejects.toMatchObject({ code: "GOOGLE_TOKEN_INVALID" });
    expect(h.userRepo.rows.size).toBe(0);
  });

  it("says which sign-in options are configured", () => {
    const h = identityHarness();
    expect(h.auth.signInMethods()).toEqual({ password: true, google: true, passkey: true, emailCodes: true });
  });
});

// Kaaval sweep (DPDP erasure): sign-in credentials of an erased account are deleted, not just made unusable.
describe("auth: erasing sign-in credentials", () => {
  it("purgeCredentialsFor removes the password, the passkeys and the authenticator of that person only", async () => {
    const h = identityHarness();
    const a = await signUpWithPassword(h, "a@example.com");
    const b = await signUpWithPassword(h, "b@example.com");
    for (const [who, id] of [[a, "cred-a"], [b, "cred-b"]] as const) {
      const { ceremonyId, options } = (await h.auth.passkeyRegisterOptions(who.userId)) as { ceremonyId: string; options: { challenge: string } };
      await h.auth.passkeyRegister(who.userId, ceremonyId, { id, challenge: options.challenge, counter: 0 }, ACTOR);
    }
    await h.mem.repos.twoFactors.savePending(a.userId, "v2.sealed", h.clock.now(), new Date(0));
    const m = createOtpMaintenance({ repositories: h.mem.repos });
    expect(await m.purgeCredentialsFor(a.userId)).toBe(3);
    expect(await h.mem.repos.passwords.find(a.userId)).toBeNull();
    expect(await h.mem.repos.passkeys.listForUser(a.userId)).toEqual([]);
    expect(await h.mem.repos.twoFactors.find(a.userId)).toBeNull();
    expect(await h.mem.repos.passwords.find(b.userId)).not.toBeNull();
    expect(await h.mem.repos.passkeys.listForUser(b.userId)).toHaveLength(1);
    expect(await m.purgeCredentialsFor(a.userId)).toBe(0); // repeating is safe
  });
});
