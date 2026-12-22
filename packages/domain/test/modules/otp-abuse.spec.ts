import { describe, expect, it } from "vitest";
import {
  OTP_ABUSE_POLICY as P,
  blockSeconds,
  coarseCountry,
  ipKeys,
  isCriticalOtp,
  isPlausibleEmail,
  mailboxKey,
  onDomainList,
  parseDomainList,
  resendGapSeconds,
} from "../../src/modules/auth/domain/otp-abuse.js";
import { isDisposableEmail } from "../../src/modules/auth/domain/policy.js";

describe("mailboxKey: one mailbox, one budget", () => {
  it("folds case, plus tags and Gmail dots and googlemail.com", () => {
    const same = ["john.doe@gmail.com", "JohnDoe@gmail.com", "j.o.h.n.d.o.e+spam@gmail.com", "johndoe+a+b@googlemail.com", " johndoe@gmail.com "];
    expect(new Set(same.map(mailboxKey))).toEqual(new Set(["johndoe@gmail.com"]));
  });
  it("keeps dots for other providers (they can matter) but still drops +tags", () => {
    expect(mailboxKey("a.b@example.com")).toBe("a.b@example.com");
    expect(mailboxKey("a.b+x@example.com")).toBe("a.b@example.com");
    expect(mailboxKey("a.b@example.com.")).toBe("a.b@example.com");
  });
  it("does not let a leading plus swallow the whole local part", () => {
    expect(mailboxKey("+x@example.com")).toBe("+x@example.com");
  });
});

describe("ipKeys", () => {
  it("IPv4: exact address and its /24", () => {
    expect(ipKeys("203.0.113.77")).toEqual({ exact: "203.0.113.77", range: "203.0.113.0/24" });
  });
  it("IPv4-mapped IPv6 counts as IPv4", () => {
    expect(ipKeys("::ffff:203.0.113.77")?.exact).toBe("203.0.113.77");
  });
  it("IPv6: /64 exact and /48 range, however the address is written", () => {
    const a = ipKeys("2001:db8:abcd:12:1:2:3:4");
    const b = ipKeys("2001:0DB8:abcd:0012::9");
    expect(a).toEqual({ exact: "2001:db8:abcd:12::/64", range: "2001:db8:abcd::/48" });
    expect(b).toEqual(a);
  });
  it("returns null for anything that is not an IP address", () => {
    for (const bad of [null, undefined, "", "not-an-ip", "999.1.1.1", "1.2.3", "2001:db8::1::2", "12345::1", "a b"]) expect(ipKeys(bad)).toBeNull();
  });
});

describe("blocks back off exponentially, capped at a day", () => {
  it("1 h, 2 h, 4 h, 8 h, 16 h, then 24 h", () => {
    expect([1, 2, 3, 4, 5, 6, 7, 40].map((n) => blockSeconds(n) / 3600)).toEqual([1, 2, 4, 8, 16, 24, 24, 24]);
  });
  it("treats nonsense strike counts as the first", () => {
    expect(blockSeconds(0)).toBe(3600);
    expect(blockSeconds(-3)).toBe(3600);
  });
});

describe("resend gap", () => {
  it("is told to wait 60 s, then 5 minutes, then an hour", () => {
    expect([1, 2, 3, 9].map(resendGapSeconds)).toEqual([60, 300, 3600, 3600]);
  });
});

describe("limits are the numbers in the doc", () => {
  it("per address 3 an hour and 6 a day; per client 12 and 40; the tighter pair without a build header", () => {
    expect(P.email).toEqual({ hourLimit: 3, dayLimit: 6 });
    expect(P.ip).toEqual({ hourLimit: 12, dayLimit: 40 });
    expect(P.ipNoBuild.hourLimit).toBeLessThan(P.ip.hourLimit);
    expect(P.rangeNoBuild.hourLimit).toBeLessThan(P.range.hourLimit);
    expect(P.budget.nonCriticalShare).toBe(0.8);
  });
});

describe("addresses that cannot be real", () => {
  it("accepts ordinary addresses", () => {
    for (const ok of ["a@b.co", "first.last+tag@sub.example.in", "x_y-z@xn--bcher-kva.example"]) expect(isPlausibleEmail(ok)).toBe(true);
  });
  it("rejects broken shapes and control characters", () => {
    for (const bad of ["a@b", "a@@b.co", "a b@c.co", ".a@b.co", "a..b@c.co", "a@-b.co", "a@b..co", "a@b.c0", "<x>@b.co", "a@b.co\r\nBcc: x@y.z", `${"a".repeat(65)}@b.co`]) {
      expect(isPlausibleEmail(bad), bad).toBe(false);
    }
  });
  it("matches throwaway domains and their sub-domains, from the built-in lists and the Desk list", () => {
    expect(isDisposableEmail("x@mailinator.com")).toBe(true);
    expect(isDisposableEmail("x@inbox.mailinator.com")).toBe(true);
    expect(isDisposableEmail("x@1secmail.com")).toBe(true);
    expect(isDisposableEmail("x@gmail.com")).toBe(false);
    expect(isDisposableEmail("x@notmailinator.org")).toBe(false);
    expect(isDisposableEmail("x@new-burner.example", ["new-burner.example"])).toBe(true);
    expect(onDomainList("x@evil-mailinator.com", ["mailinator.com"])).toBe(false);
  });
  it("reads the Desk setting as a list or a text, ignoring junk", () => {
    expect(parseDomainList("A.com, @b.org\nnot a domain;c.co.in")).toEqual(["a.com", "b.org", "c.co.in"]);
    expect(parseDomainList(["x.io", 4, "y"])).toEqual(["x.io"]);
    expect(parseDomainList(null)).toEqual([]);
  });
});

describe("small helpers", () => {
  it("critical mail is everything except a sign-up code", () => {
    expect(isCriticalOtp("login", "app")).toBe(false);
    expect(isCriticalOtp("login", undefined)).toBe(false);
    expect(isCriticalOtp("login", "desk")).toBe(true);
    expect(isCriticalOtp("password_reset", "app")).toBe(true);
    expect(isCriticalOtp("guardian_action", undefined)).toBe(true);
    expect(isCriticalOtp("delete_account", undefined)).toBe(true);
  });
  it("country is two letters or nothing", () => {
    expect(coarseCountry("in")).toBe("IN");
    expect(coarseCountry("India")).toBeNull();
    expect(coarseCountry("")).toBeNull();
    expect(coarseCountry(undefined)).toBeNull();
  });
});
