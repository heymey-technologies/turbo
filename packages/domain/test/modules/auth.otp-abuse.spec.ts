import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { OTP_ABUSE_POLICY as P, type ChallengeVerifier, type MxChecker } from "../../src/modules/auth/index.js";
import { identityHarness } from "./auth.fakes.js";

/** A code request as the API makes it: from a client address, with the app build header. */
const req = (h: ReturnType<typeof identityHarness>, email: string, extra: Record<string, unknown> = {}) =>
  h.auth.requestOtp({ email, purpose: "login", ip: "203.0.113.10", appBuild: "1.4.0+52", ...extra } as never);
const minutes = (h: ReturnType<typeof identityHarness>, n: number) => h.clock.advance(n * 60_000);
const guarded = () => identityHarness("2026-12-08T06:00:00.000Z", { abuse: true });

describe("per address: 3 an hour, 6 a day, with a resend gap that grows", () => {
  it("applies even without the other defences, to every spelling of one mailbox", async () => {
    const h = identityHarness();
    await h.auth.requestOtp({ email: "john.doe@gmail.com", purpose: "login" });
    await h.auth.requestOtp({ email: "johndoe+a@gmail.com", purpose: "login" });
    await h.auth.requestOtp({ email: "JOHN.DOE+b@googlemail.com", purpose: "login" });
    await expect(h.auth.requestOtp({ email: "j.o.h.n.d.o.e@gmail.com", purpose: "login" })).rejects.toMatchObject({ code: "RATE_LIMITED" });
    expect(h.mailbox).toHaveLength(3);
  });

  it("the 4th request in an hour is refused and nothing is sent", async () => {
    const h = guarded();
    for (let i = 0; i < 3; i++) {
      await req(h, "asha@example.com");
      minutes(h, 6);
    }
    await expect(req(h, "asha@example.com")).rejects.toMatchObject({ code: "RATE_LIMITED" });
    expect(h.mailbox).toHaveLength(3);
  });

  it("a second request inside 60 seconds is refused with the time left; after 60 seconds it goes out", async () => {
    const h = guarded();
    await req(h, "asha@example.com");
    h.clock.advance(20_000);
    const err = await req(h, "asha@example.com").catch((e: { code: string; details?: { retryAfterSeconds?: number } }) => e);
    expect(err).toMatchObject({ code: "RATE_LIMITED" });
    expect((err as { details: { retryAfterSeconds: number } }).details.retryAfterSeconds).toBeGreaterThan(30);
    expect((err as { details: { retryAfterSeconds: number } }).details.retryAfterSeconds).toBeLessThanOrEqual(40);
    h.clock.advance(41_000);
    await req(h, "asha@example.com");
    expect(h.mailbox).toHaveLength(2);
  });

  it("tells the app to wait 60 s, then 300 s, then an hour", async () => {
    const h = guarded();
    const first = await req(h, "asha@example.com");
    minutes(h, 1.1);
    const second = await req(h, "asha@example.com");
    minutes(h, 5);
    const third = await req(h, "asha@example.com");
    expect([first, second, third].map((r) => r.resendAfterSeconds)).toEqual([60, 300, 3600]);
  });

  it("6 a day: the hourly window reopens but the daily one does not", async () => {
    const h = guarded();
    for (let hour = 0; hour < 2; hour++) {
      for (let i = 0; i < 3; i++) {
        await req(h, "asha@example.com", { ip: `198.51.100.${hour * 10 + i}` });
        minutes(h, 6);
      }
      minutes(h, 60);
    }
    await expect(req(h, "asha@example.com", { ip: "198.51.100.200" })).rejects.toMatchObject({ code: "RATE_LIMITED" });
    expect(h.mailbox).toHaveLength(6);
  });
});

describe("per client address, range and device", () => {
  it("one address: 12 an hour (different mailboxes that sign in), the 13th is refused", async () => {
    const h = guarded();
    for (let i = 0; i < P.ip.hourLimit; i++) {
      const email = `student${i}@example.com`;
      await req(h, email);
      await h.auth.verifyOtp({ email, code: h.lastCode(email), deviceId: randomUUID(), platform: "android", client: "app" });
    }
    await expect(req(h, "student99@example.com")).rejects.toMatchObject({ code: "RATE_LIMITED" });
    expect(h.mailbox).toHaveLength(P.ip.hourLimit);
  });

  it("a request without the app build header gets the tighter limit", async () => {
    const h = guarded();
    for (let i = 0; i < P.ipNoBuild.hourLimit; i++) await req(h, `bot${i}@example.com`, { appBuild: null });
    await expect(req(h, "bot99@example.com", { appBuild: null })).rejects.toMatchObject({ code: "RATE_LIMITED" });
    // The same address with a build header still has room under the looser limit.
    await expect(req(h, "student@example.com")).resolves.toBeTruthy();
  });

  it("a /24 range has its own, wider limit", async () => {
    const h = guarded();
    for (let i = 0; i < P.range.hourLimit; i++) {
      const email = `s${i}@example.com`;
      await req(h, email, { ip: `203.0.113.${i + 1}` });
      await h.auth.verifyOtp({ email, code: h.lastCode(email), deviceId: randomUUID(), platform: "android", client: "app" });
    }
    await expect(req(h, "late@example.com", { ip: "203.0.113.250" })).rejects.toMatchObject({ code: "RATE_LIMITED" });
    // Another range is untouched.
    await expect(req(h, "other@example.com", { ip: "198.51.100.7" })).resolves.toBeTruthy();
  }, 30_000);

  it("one install (deviceId): 4 an hour", async () => {
    const h = guarded();
    const deviceId = randomUUID();
    for (let i = 0; i < P.device.hourLimit; i++) await req(h, `d${i}@example.com`, { ip: `192.0.2.${i + 1}`, deviceId });
    await expect(req(h, "d9@example.com", { ip: "192.0.2.99", deviceId })).rejects.toMatchObject({ code: "RATE_LIMITED" });
  });

  it("an IPv6 /64 counts as one client", async () => {
    const h = guarded();
    for (let i = 0; i < P.ip.hourLimit; i++) {
      const email = `v${i}@example.com`;
      await req(h, email, { ip: `2001:db8:1:2:${i + 1}::${i + 1}` });
      await h.auth.verifyOtp({ email, code: h.lastCode(email), deviceId: randomUUID(), platform: "android", client: "app" });
    }
    await expect(req(h, "v99@example.com", { ip: "2001:db8:1:2:ffff::1" })).rejects.toMatchObject({ code: "RATE_LIMITED" });
  });

  it("when the API cannot trust the client address, IP limits and blocks are skipped (nobody is locked out together)", async () => {
    const h = identityHarness("2026-12-08T06:00:00.000Z", { abuse: { config: { dailyBudget: 300, requireChallenge: false, ipSignalsTrusted: false } } });
    for (let i = 0; i < 12; i++) await req(h, `shared${i}@example.com`, { appBuild: null });
    expect(h.mailbox).toHaveLength(12);
  });
});

describe("auto block with back-off", () => {
  async function burn(h: ReturnType<typeof guarded>, ip: string, n = 20) {
    for (let i = 0; i < n; i++) await req(h, `x${i}@example.com`, { ip, appBuild: null }).catch(() => undefined);
  }

  it("a client that keeps being refused is blocked for an hour; after that nothing is sent and the answer looks like success", async () => {
    const h = guarded();
    await burn(h, "203.0.113.50");
    expect(h.abuseStore.blocks.has("ip:203.0.113.50")).toBe(true);
    const before = h.mailbox.length;
    // New mailbox, fresh address counters: still silently dropped.
    await expect(req(h, "fresh@example.com", { ip: "203.0.113.50" })).resolves.toEqual({ resendAfterSeconds: 60 });
    expect(h.mailbox).toHaveLength(before);
    expect(h.warnings.some((w) => w.event === "otp.request_dropped")).toBe(true);
  });

  it("an hour later the block is over; a repeat doubles it", async () => {
    const h = guarded();
    await burn(h, "203.0.113.51");
    const first = h.abuseStore.blocks.get("ip:203.0.113.51")!;
    expect(first.getTime() - h.clock.now().getTime()).toBe(3600_000);
    minutes(h, 61);
    await expect(req(h, "back@example.com", { ip: "203.0.113.51" })).resolves.toBeTruthy();
    expect(h.mailbox.at(-1)?.to).toBe("back@example.com");
    await burn(h, "203.0.113.51", 20);
    const second = h.abuseStore.blocks.get("ip:203.0.113.51")!;
    expect(second.getTime() - h.clock.now().getTime()).toBeGreaterThan(3600_000);
    expect(h.abuseStore.strikes.get("ip:203.0.113.51")?.n).toBe(2);
  });

  it("many different addresses that never enter a code: the client is blocked before the daily limit", async () => {
    const h = guarded();
    for (let i = 0; i < P.unverifiedEmailsBeforeBlock; i++) {
      await req(h, `nobody${i}@example.com`, { ip: "203.0.113.60" });
      minutes(h, 11); // spread out, so no hourly limit is hit
    }
    await req(h, "one-more@example.com", { ip: "203.0.113.60" });
    expect(h.abuseStore.blocks.has("ip:203.0.113.60")).toBe(true);
    expect(h.abuseStore.events.some((e) => e.reason === "unverified_pattern")).toBe(true);
    expect(h.mailbox.some((m) => m.to === "one-more@example.com")).toBe(false);
  });

  it("people who do enter their code are not counted as inbox filling (a stall on one Wi-Fi)", async () => {
    const h = guarded();
    for (let i = 0; i < 10; i++) {
      const email = `visitor${i}@example.com`;
      await req(h, email, { ip: "203.0.113.70" });
      await h.auth.verifyOtp({ email, code: h.lastCode(email), deviceId: randomUUID(), platform: "android", client: "app" });
      minutes(h, 8);
    }
    expect(h.abuseStore.blocks.size).toBe(0);
    expect(h.mailbox).toHaveLength(10);
  });

  it("repeated throwaway addresses block the client", async () => {
    const h = guarded();
    for (let i = 0; i < P.badAddressesBeforeBlock + 1; i++) {
      await expect(req(h, `u${i}@mailinator.com`, { ip: "203.0.113.80" })).rejects.toMatchObject({ code: "EMAIL_NOT_ALLOWED" });
    }
    expect(h.abuseStore.blocks.has("ip:203.0.113.80")).toBe(true);
  });

  it("a block on a range covers every address inside it", async () => {
    const h = guarded();
    h.abuseStore.blocks.set("range:203.0.113.0/24", new Date(h.clock.now().getTime() + 3600_000));
    await req(h, "inside@example.com", { ip: "203.0.113.99" });
    expect(h.mailbox).toHaveLength(0);
  });
});

describe("what a refused or dropped request reveals", () => {
  it("is the same answer and the same minimum wait whether or not a code goes out", async () => {
    const h = guarded();
    await h.users.findOrCreateByEmail("known@example.com");
    const unknown = await h.auth.requestOtp({ email: "nobody@example.com", purpose: "password_reset", ip: "203.0.113.90", appBuild: "1" });
    const known = await h.auth.requestOtp({ email: "known@example.com", purpose: "password_reset", ip: "203.0.113.91", appBuild: "1" });
    expect(unknown).toEqual(known);
    expect(h.mailbox.map((m) => m.to)).toEqual(["known@example.com"]);
    // Both paths waited for the response floor (the fake sleep records what was asked).
    expect(h.sleeps.length).toBe(2);
    expect(h.sleeps.every((ms) => ms > 0 && ms <= P.responseFloorMs)).toBe(true);
  });

  it("a Desk code is only mailed to a live account with a Desk role", async () => {
    const h = guarded();
    const { user } = await h.users.findOrCreateByEmail("ops@example.com");
    await h.roles.grant({ userId: user.id, role: "OPS", actor: { userId: null, role: "SYSTEM" } });
    await h.users.findOrCreateByEmail("learner@example.com");
    for (const [i, email] of ["ops@example.com", "learner@example.com", "stranger@example.com"].entries()) {
      await h.auth.requestOtp({ email, purpose: "login", client: "desk", ip: `203.0.113.${100 + i}`, appBuild: "1" });
    }
    expect(h.mailbox.map((m) => m.to)).toEqual(["ops@example.com"]);
  });

  it("a plain sign-up (no client named) still mails any new address, so existing apps keep working", async () => {
    const h = guarded();
    await req(h, "brand-new@example.com");
    expect(h.mailbox.map((m) => m.to)).toEqual(["brand-new@example.com"]);
  });

  it("logs refusals with hashes and codes, never the address or the client IP", async () => {
    const h = guarded();
    await req(h, "secret.person@example.com", { ip: "203.0.113.123", country: "es" });
    await req(h, "secret.person@example.com", { ip: "203.0.113.123", country: "es" }).catch(() => undefined);
    const logged = JSON.stringify(h.warnings);
    expect(h.warnings.length).toBeGreaterThan(0);
    expect(logged).not.toContain("secret.person");
    expect(logged).not.toContain("203.0.113.123");
    expect(h.warnings[0]?.fields).toMatchObject({ reason: "cooldown", country: "ES" });
    // Stored events carry a coarse country and the client key (the API hashes it before it reaches the table).
    expect(h.abuseStore.events[0]).toMatchObject({ reason: "cooldown", country: "ES" });
    expect(JSON.stringify(h.abuseStore.events)).not.toContain("secret.person");
  });

  it("never refuses by country: the same traffic from any country is treated alike", async () => {
    const h = guarded();
    for (const [i, country] of ["ES", "CN", "IN", "US", null].entries()) {
      await req(h, `traveller${i}@example.com`, { ip: `192.0.2.${i + 1}`, country });
    }
    expect(h.mailbox).toHaveLength(5);
  });
});

describe("addresses that cannot receive mail", () => {
  const mx = (answers: Record<string, "yes" | "no" | "unknown">): MxChecker => ({ check: async (d) => answers[d] ?? "unknown" });

  it("refuses a domain with no mail server before any send is spent", async () => {
    const h = identityHarness("2026-12-08T06:00:00.000Z", { abuse: { mx: mx({ "gmial.example": "no" }) } });
    await expect(req(h, "typo@gmial.example")).rejects.toMatchObject({ code: "EMAIL_NOT_ALLOWED" });
    expect(h.budget.used).toBe(0);
    expect(h.mailbox).toHaveLength(0);
  });

  it("lets the address through when DNS does not answer (fail open)", async () => {
    const h = identityHarness("2026-12-08T06:00:00.000Z", { abuse: { mx: mx({ "slow.example": "unknown" }) } });
    await req(h, "a@slow.example");
    expect(h.mailbox).toHaveLength(1);
  });
});

describe("bot check (Cloudflare Turnstile on the web app)", () => {
  const verifier = (verdict: "ok" | "failed" | "unknown"): ChallengeVerifier => ({ verify: async () => verdict });

  it("is off unless configured: a request without a token goes through", async () => {
    const h = guarded();
    await req(h, "a@example.com");
    expect(h.mailbox).toHaveLength(1);
  });

  it("a failed token is refused with CHALLENGE_REQUIRED and nothing is sent", async () => {
    const h = identityHarness("2026-12-08T06:00:00.000Z", { abuse: { challenge: verifier("failed") } });
    await expect(req(h, "a@example.com", { challengeToken: "bad" })).rejects.toMatchObject({ code: "CHALLENGE_REQUIRED" });
    expect(h.mailbox).toHaveLength(0);
  });

  it("a good token, or a Cloudflare outage, lets the request through", async () => {
    for (const v of ["ok", "unknown"] as const) {
      const h = identityHarness("2026-12-08T06:00:00.000Z", { abuse: { challenge: verifier(v) } });
      await req(h, "a@example.com", { challengeToken: "t" });
      expect(h.mailbox).toHaveLength(1);
    }
  });

  it("once the web app shows the widget, OTP_REQUIRE_CHALLENGE refuses tokenless requests that also lack the app build header", async () => {
    const h = identityHarness("2026-12-08T06:00:00.000Z", {
      abuse: { challenge: verifier("ok"), config: { dailyBudget: 300, requireChallenge: true, ipSignalsTrusted: true } },
    });
    await expect(req(h, "a@example.com", { appBuild: null })).rejects.toMatchObject({ code: "CHALLENGE_REQUIRED" });
    await expect(req(h, "b@example.com")).resolves.toBeTruthy(); // the app, with its build header, is not asked
    await expect(req(h, "c@example.com", { appBuild: null, challengeToken: "t" })).resolves.toBeTruthy();
  });
});

describe("global daily send budget below the provider quota", () => {
  const withBudget = (dailyBudget: number) =>
    identityHarness("2026-12-08T06:00:00.000Z", { abuse: { config: { dailyBudget, requireChallenge: false, ipSignalsTrusted: true } } });

  it("sign-up codes stop at 80% of the budget", async () => {
    const h = withBudget(10); // 8 for sign-up
    for (let i = 0; i < 8; i++) await req(h, `s${i}@example.com`, { ip: `192.0.2.${i + 1}` });
    await expect(req(h, "s8@example.com", { ip: "192.0.2.99" })).rejects.toMatchObject({ code: "EMAIL_QUOTA_EXHAUSTED" });
    expect(h.mailbox).toHaveLength(8);
  });

  it("password reset and guardian codes use the reserved rest", async () => {
    const h = withBudget(10);
    for (let i = 0; i < 8; i++) await req(h, `s${i}@example.com`, { ip: `192.0.2.${i + 1}` });
    await h.users.findOrCreateByEmail("forgot@example.com");
    await h.auth.requestOtp({ email: "forgot@example.com", purpose: "password_reset", ip: "198.51.100.1", appBuild: "1" });
    await h.auth.requestOtp({ email: "forgot@example.com", purpose: "password_reset", ip: "198.51.100.2", appBuild: "1" }).catch(() => undefined);
    expect(h.mailbox.at(-1)).toMatchObject({ to: "forgot@example.com", purpose: "password_reset" });
    expect(h.budget.used).toBeGreaterThanOrEqual(9);
  });

  it("the answer when the budget is gone is the same for an address with an account and one without", async () => {
    const h = withBudget(0);
    await h.users.findOrCreateByEmail("known@example.com");
    const a = await h.auth.requestOtp({ email: "known@example.com", purpose: "login", ip: "198.51.100.1", appBuild: "1" }).catch((e) => e);
    const b = await h.auth.requestOtp({ email: "unknown@example.com", purpose: "login", ip: "198.51.100.2", appBuild: "1" }).catch((e) => e);
    expect(a).toMatchObject({ code: "EMAIL_QUOTA_EXHAUSTED" });
    expect(b).toMatchObject({ code: "EMAIL_QUOTA_EXHAUSTED" });
  });

  it("a request that is silently skipped (reset for an unknown address) spends no budget", async () => {
    const h = guarded();
    await h.auth.requestOtp({ email: "nobody@example.com", purpose: "password_reset", ip: "198.51.100.3", appBuild: "1" });
    expect(h.budget.used).toBe(0);
  });
});

describe("signed-in people confirming their own address", () => {
  it("delete-account codes ignore client-address blocks", async () => {
    const h = guarded();
    const { user } = await h.users.findOrCreateByEmail("me@example.com");
    h.abuseStore.blocks.set("ip:203.0.113.5", new Date(h.clock.now().getTime() + 3600_000));
    await h.auth.requestOtp({ email: "me@example.com", purpose: "delete_account", callerUserId: user.id, ip: "203.0.113.5" });
    expect(h.mailbox.map((m) => m.purpose)).toEqual(["delete_account"]);
  });
});
