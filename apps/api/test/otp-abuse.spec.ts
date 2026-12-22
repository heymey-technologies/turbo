import { describe, expect, it, vi } from "vitest";
import type { PrismaClient } from "@heymey/db";
import { buildOtpAbuse, dnsMxChecker, jsonAbuseLog, pgExtraDisposableDomains, pgOtpAbuseStore, subjectHash, turnstileVerifier, type DnsResolver } from "../src/platform/otp-abuse.js";

const err = (code: string) => Object.assign(new Error(code), { code });
const resolver = (over: Partial<DnsResolver> = {}): DnsResolver => ({
  resolveMx: async () => [{ exchange: "mx.example.net", priority: 10 }],
  resolve4: async () => {
    throw err("ENODATA");
  },
  resolve6: async () => {
    throw err("ENODATA");
  },
  ...over,
});

describe("MX check", () => {
  it("yes for a domain with an MX record", async () => {
    expect(await dnsMxChecker({ resolver: resolver() }).check("school.example")).toBe("yes");
  });

  it("no for a domain with no MX and no address record, so a typo does not get a code", async () => {
    const r = resolver({
      resolveMx: async () => {
        throw err("ENOTFOUND");
      },
    });
    expect(await dnsMxChecker({ resolver: r }).check("gmial.example")).toBe("no");
  });

  it("falls back to the address record when there is no MX (what mail rules allow)", async () => {
    const r = resolver({
      resolveMx: async () => {
        throw err("ENODATA");
      },
      resolve4: async () => ["192.0.2.1"],
    });
    expect(await dnsMxChecker({ resolver: r }).check("bare.example")).toBe("yes");
  });

  it("no for a null MX (the domain says it takes no mail)", async () => {
    const r = resolver({ resolveMx: async () => [{ exchange: "", priority: 0 }] });
    expect(await dnsMxChecker({ resolver: r }).check("nomail.example")).toBe("no");
  });

  it("unknown, not no, when DNS times out or fails: the address is allowed", async () => {
    for (const code of ["ETIMEOUT", "ESERVFAIL", "ECONNREFUSED"]) {
      const r = resolver({
        resolveMx: async () => {
          throw err(code);
        },
      });
      expect(await dnsMxChecker({ resolver: r }).check("slow.example")).toBe("unknown");
    }
  });

  it("gives up after the timeout and answers unknown", async () => {
    const r = resolver({ resolveMx: () => new Promise(() => undefined) });
    expect(await dnsMxChecker({ resolver: r, timeoutMs: 20 }).check("hang.example")).toBe("unknown");
  });

  it("skips the lookup for the big providers", async () => {
    const resolveMx = vi.fn(async () => []);
    expect(await dnsMxChecker({ resolver: resolver({ resolveMx }) }).check("Gmail.com")).toBe("yes");
    expect(resolveMx).not.toHaveBeenCalled();
  });

  it("caches answers (yes for 6 hours, no for 1) but never an unknown", async () => {
    let t = 0;
    const resolveMx = vi.fn(async () => [{ exchange: "mx", priority: 1 }]);
    const c = dnsMxChecker({ resolver: resolver({ resolveMx }), now: () => t });
    await c.check("cached.example");
    await c.check("cached.example");
    expect(resolveMx).toHaveBeenCalledTimes(1);
    t = 6 * 3600_000 + 1;
    await c.check("cached.example");
    expect(resolveMx).toHaveBeenCalledTimes(2);

    const flaky = vi.fn(async () => {
      throw err("ETIMEOUT");
    });
    const c2 = dnsMxChecker({ resolver: resolver({ resolveMx: flaky }), now: () => t });
    await c2.check("flaky.example");
    await c2.check("flaky.example");
    expect(flaky).toHaveBeenCalledTimes(2);
  });
});

describe("Turnstile", () => {
  const verify = (res: Response | Error) => {
    const fetchImpl = vi.fn(async () => {
      if (res instanceof Error) throw res;
      return res;
    });
    return { fetchImpl, v: turnstileVerifier("secret-key-123", fetchImpl as unknown as typeof fetch) };
  };

  it("ok when Cloudflare says success, and sends the secret, the token and the client address", async () => {
    const { v, fetchImpl } = verify(new Response(JSON.stringify({ success: true }), { status: 200 }));
    expect(await v.verify("tok", "203.0.113.5")).toBe("ok");
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: URLSearchParams }];
    expect(url).toBe("https://challenges.cloudflare.com/turnstile/v0/siteverify");
    expect(init.body.get("secret")).toBe("secret-key-123");
    expect(init.body.get("response")).toBe("tok");
    expect(init.body.get("remoteip")).toBe("203.0.113.5");
  });

  it("failed when Cloudflare says the token is not valid", async () => {
    expect(await verify(new Response(JSON.stringify({ success: false }), { status: 200 })).v.verify("tok", null)).toBe("failed");
  });

  it("unknown on a network error or a 5xx, so an outage never locks people out", async () => {
    expect(await verify(new Error("network")).v.verify("tok", null)).toBe("unknown");
    expect(await verify(new Response("", { status: 503 })).v.verify("tok", null)).toBe("unknown");
  });
});

describe("abuse store", () => {
  it("hashes the subject with the pepper: the stored value is not the address and changes with the pepper", () => {
    const a = subjectHash("pepper-one-pepper-one-pepper-one!!", "ip:203.0.113.5");
    expect(a).toMatch(/^[0-9a-f]{32}$/);
    expect(a).not.toContain("203");
    expect(subjectHash("pepper-two-pepper-two-pepper-two!!", "ip:203.0.113.5")).not.toBe(a);
  });

  it("fails open and warns once when the tables do not exist yet (SQL 082 not run)", async () => {
    const boom = vi.fn(async () => {
      throw new Error('relation "OtpAbuseBlock" does not exist');
    });
    const lines: string[] = [];
    const store = pgOtpAbuseStore({ $queryRaw: boom, $executeRaw: boom } as unknown as PrismaClient, "p".repeat(32), (l) => lines.push(l));
    const now = new Date("2026-12-08T06:00:00Z");
    expect(await store.blockedUntil(["ip:1.2.3.4"], now)).toBeNull();
    expect(await store.addStrike("ip:1.2.3.4", now, 100)).toBe(1);
    await store.blockUntil("ip:1.2.3.4", now);
    await store.record({ reason: "x", subjectKind: "ip", subject: "1.2.3.4", country: null, at: now });
    expect(lines).toHaveLength(1);
    expect(lines[0]).toContain("082_otp_abuse");
    expect(lines[0]).not.toContain("1.2.3.4");
  });
});

describe("Desk-editable throwaway domains", () => {
  it("reads the setting, cleans it, and caches it for 5 minutes", async () => {
    let t = 0;
    const q = vi.fn(async () => [{ value: ["New-Burner.example", "junk", "@x.org"] }]);
    const read = pgExtraDisposableDomains({ $queryRaw: q } as unknown as PrismaClient, () => t);
    expect(await read()).toEqual(["new-burner.example", "x.org"]);
    await read();
    expect(q).toHaveBeenCalledTimes(1);
    t = 5 * 60_000 + 1;
    await read();
    expect(q).toHaveBeenCalledTimes(2);
  });

  it("is empty, not an error, when the setting cannot be read", async () => {
    const read = pgExtraDisposableDomains({ $queryRaw: async () => { throw new Error("down"); } } as unknown as PrismaClient);
    expect(await read()).toEqual([]);
  });
});

describe("wiring", () => {
  const prisma = {} as PrismaClient;
  const clock = { now: () => new Date("2026-12-08T06:00:00Z") };
  const env = { OTP_PEPPER: "p".repeat(32), TRUST_PROXY_HOPS: 1 };

  it("trusts client addresses only when a proxy hop is configured", () => {
    expect(buildOtpAbuse(env, prisma, clock).config.ipSignalsTrusted).toBe(true);
    expect(buildOtpAbuse({ ...env, TRUST_PROXY_HOPS: 0 }, prisma, clock).config.ipSignalsTrusted).toBe(false);
  });

  it("budget defaults to 300; the bot check is off without a secret and never required by default", () => {
    const d = buildOtpAbuse(env, prisma, clock);
    expect(d.config).toMatchObject({ dailyBudget: 300, requireChallenge: false });
    expect(d.challenge).toBeUndefined();
    expect(buildOtpAbuse({ ...env, TURNSTILE_SECRET: "x".repeat(12), OTP_REQUIRE_CHALLENGE: true, OTP_DAILY_BUDGET: 120 }, prisma, clock)).toMatchObject({
      config: { dailyBudget: 120, requireChallenge: true },
      challenge: expect.any(Object),
    });
  });

  it("writes one JSON line per warning", () => {
    const lines: string[] = [];
    jsonAbuseLog((l) => lines.push(l)).warn("otp.request_refused", { reason: "ip_limit", country: "ES" });
    expect(JSON.parse(lines[0] ?? "{}")).toEqual({ level: "warn", event: "otp.request_refused", reason: "ip_limit", country: "ES" });
  });
});
