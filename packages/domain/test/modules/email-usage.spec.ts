import { describe, expect, it } from "vitest";
import { composeEmailUsage, emailErrorCode, mailboxHash, type EmailUsageInput } from "../../src/modules/liveops/index.js";

// 2026-12-08 10:00 IST
const now = new Date("2026-12-08T04:30:00.000Z");

const base = (over: Partial<EmailUsageInput> = {}): EmailUsageInput => ({
  now,
  rows: [],
  counters: [],
  failures: [],
  abuse: { refusals: [], blocksActive: 0 },
  config: {
    limits: { brevo: 300, smtp: 500, resend: 100 },
    configured: { brevo: true, smtp: true, resend: false },
    primary: "brevo",
    fallback: "smtp",
    otpDailyBudget: 300,
    signupShare: 0.8,
    guardEnabled: true,
  },
  logReady: true,
  ...over,
});

describe("composeEmailUsage", () => {
  it("says nothing was recorded yet, with no invented numbers", () => {
    const r = composeEmailUsage(base());
    expect(r.recording).toEqual({ tableReady: true, hasData: false });
    const brevo = r.providers.find((p) => p.provider === "brevo")!;
    expect(brevo.today).toEqual({ sent: 0, failed: 0, quotaExhausted: 0, skipped: 0 });
    expect(brevo.days).toHaveLength(7);
    expect(brevo.days[6]!.dayKey).toBe("2026-12-08");
    expect(brevo.days[0]!.dayKey).toBe("2026-12-02");
    expect(brevo.percentUsed).toBe(0);
    expect(brevo.remaining).toBe(300);
  });

  it("flags a missing log table so the screen can name the SQL file", () => {
    expect(composeEmailUsage(base({ logReady: false })).recording).toEqual({ tableReady: false, hasData: false });
  });

  it("splits by provider, day and purpose, and keeps Brevo and SMTP apart", () => {
    const r = composeEmailUsage(
      base({
        rows: [
          { dayKey: "2026-12-08", provider: "brevo", purpose: "login", outcome: "sent", count: 40 },
          { dayKey: "2026-12-08", provider: "brevo", purpose: "password_reset", outcome: "sent", count: 5 },
          { dayKey: "2026-12-08", provider: "brevo", purpose: "login", outcome: "failed", count: 2 },
          { dayKey: "2026-12-08", provider: "smtp", purpose: "login", outcome: "sent", count: 3 },
          { dayKey: "2026-12-07", provider: "brevo", purpose: "login", outcome: "sent", count: 100 },
          { dayKey: "2026-12-08", provider: "brevo", purpose: "login", outcome: "quota_exhausted", count: 1 },
          { dayKey: "2026-12-08", provider: "resend", purpose: "login", outcome: "skipped", count: 4 },
        ],
      }),
    );
    const brevo = r.providers.find((p) => p.provider === "brevo")!;
    expect(brevo.today).toEqual({ sent: 45, failed: 2, quotaExhausted: 1, skipped: 0 });
    expect(brevo.days[5]).toMatchObject({ dayKey: "2026-12-07", sent: 100 });
    expect(brevo.byPurpose).toEqual([
      { purpose: "login", sent: 40, failed: 2, quotaExhausted: 1, skipped: 0 },
      { purpose: "password_reset", sent: 5, failed: 0, quotaExhausted: 0, skipped: 0 },
    ]);
    expect(r.providers.find((p) => p.provider === "smtp")!.today.sent).toBe(3);
    expect(r.recording.hasData).toBe(true);
    expect(r.purposesToday.find((p) => p.purpose === "login")).toMatchObject({ sent: 43, failed: 2 });
  });

  it("uses the quota counter for percent used, because that is what the gate enforces", () => {
    const r = composeEmailUsage(
      base({ rows: [{ dayKey: "2026-12-08", provider: "brevo", purpose: "login", outcome: "sent", count: 10 }], counters: [{ provider: "brevo", dayKey: "2026-12-08", count: 245 }] }),
    );
    const brevo = r.providers.find((p) => p.provider === "brevo")!;
    expect(brevo.used).toBe(245);
    expect(brevo.percentUsed).toBe(81);
    expect(brevo.remaining).toBe(55);
    expect(brevo.level).toBe("warn");
  });

  it("goes to full at 100% and never reports a negative remainder", () => {
    const r = composeEmailUsage(base({ counters: [{ provider: "brevo", dayKey: "2026-12-08", count: 340 }] }));
    const brevo = r.providers.find((p) => p.provider === "brevo")!;
    expect(brevo.level).toBe("full");
    expect(brevo.remaining).toBe(0);
    expect(brevo.percentUsed).toBe(100);
  });

  it("stays ok just below 80% and warns from exactly 80%", () => {
    const at = (count: number) => composeEmailUsage(base({ counters: [{ provider: "smtp", dayKey: "2026-12-08", count }] })).providers.find((p) => p.provider === "smtp")!;
    expect(at(399)).toMatchObject({ percentUsed: 79, level: "ok" });
    expect(at(400)).toMatchObject({ percentUsed: 80, level: "warn" });
    expect(at(500)).toMatchObject({ percentUsed: 100, level: "full" });
  });

  it("marks a provider with limit 0 as switched off, with no percent", () => {
    const r = composeEmailUsage(base({ config: { ...base().config, limits: { brevo: 0, smtp: 500, resend: 100 } } }));
    const brevo = r.providers.find((p) => p.provider === "brevo")!;
    expect(brevo.percentUsed).toBeNull();
    expect(brevo.level).toBe("off");
  });

  it("lists resend only when it is configured or has activity", () => {
    expect(composeEmailUsage(base()).providers.map((p) => p.provider)).toEqual(["brevo", "smtp"]);
    const r = composeEmailUsage(base({ rows: [{ dayKey: "2026-12-08", provider: "resend", purpose: "login", outcome: "sent", count: 1 }] }));
    expect(r.providers.map((p) => p.provider)).toEqual(["brevo", "smtp", "resend"]);
  });

  it("reports configuration as booleans and the role each provider plays", () => {
    const r = composeEmailUsage(base({ config: { ...base().config, configured: { brevo: true, smtp: false, resend: false } } }));
    expect(r.providers.map((p) => [p.provider, p.configured, p.role])).toEqual([
      ["brevo", true, "primary"],
      ["smtp", false, "fallback"],
    ]);
  });

  it("builds the abuse panel: refusals by reason, disposable domains, budget and the sign-up stop", () => {
    const r = composeEmailUsage(
      base({
        counters: [{ provider: "otp", dayKey: "2026-12-08", count: 250 }],
        abuse: {
          refusals: [
            { dayKey: "2026-12-08", reason: "email_limit", count: 7 },
            { dayKey: "2026-12-08", reason: "disposable_domain", count: 3 },
            { dayKey: "2026-12-07", reason: "disposable_domain", count: 9 },
            { dayKey: "2026-12-07", reason: "email_limit", count: 1 },
          ],
          blocksActive: 2,
        },
      }),
    );
    expect(r.abuse.guardEnabled).toBe(true);
    expect(r.abuse.blocksActive).toBe(2);
    expect(r.abuse.disposableRefusalsToday).toBe(3);
    expect(r.abuse.refusedByReason).toEqual([
      { reason: "disposable_domain", today: 3, last7Days: 12 },
      { reason: "email_limit", today: 7, last7Days: 8 },
    ]);
    expect(r.abuse.refusedToday).toBe(10);
    expect(r.abuse.budget).toEqual({ used: 250, limit: 300, percentUsed: 83, signupStopAt: 240, signupStopped: true });
  });

  it("does not stop sign-ups below 80% of the budget", () => {
    const r = composeEmailUsage(base({ counters: [{ provider: "otp", dayKey: "2026-12-08", count: 239 }] }));
    expect(r.abuse.budget.signupStopped).toBe(false);
  });

  it("returns at most 20 failures, newest first, with codes only", () => {
    const failures = Array.from({ length: 25 }, (_, i) => ({ at: new Date(now.getTime() - i * 60_000), provider: "brevo", purpose: "login", errorCode: "http_429" }));
    const r = composeEmailUsage(base({ failures: [...failures].reverse() }));
    expect(r.failures).toHaveLength(20);
    expect(r.failures[0]!.at).toBe(now.toISOString());
    expect(Object.keys(r.failures[0]!).sort()).toEqual(["at", "errorCode", "provider", "purpose"]);
  });
});

describe("emailErrorCode", () => {
  it("keeps only a short code and never an address or message text", () => {
    expect(emailErrorCode("brevo", new Error("mailer: brevo responded 429"))).toBe("http_429");
    expect(emailErrorCode("smtp", Object.assign(new Error("Invalid login for a@b.com"), { code: "EAUTH" }))).toBe("EAUTH");
    expect(emailErrorCode("smtp", new Error("Invalid login for a@b.com"))).toBe("send_failed");
    expect(emailErrorCode("brevo", new Error("mailer: BREVO_API_KEY is not set"))).toBe("not_configured");
    expect(emailErrorCode("brevo", Object.assign(new Error("x"), { code: "bad code with spaces and an a@b.com" }))).toBe("send_failed");
  });
});

describe("mailboxHash", () => {
  it("is 12 hex characters, stable, case-insensitive and does not contain the address", () => {
    const h = mailboxHash("pepper", "Ada@Example.com");
    expect(h).toMatch(/^[0-9a-f]{12}$/);
    expect(mailboxHash("pepper", "ada@example.com")).toBe(h);
    expect(mailboxHash("other", "ada@example.com")).not.toBe(h);
  });
});
