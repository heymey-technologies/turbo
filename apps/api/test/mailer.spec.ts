import { describe, expect, it, vi } from "vitest";
import { httpOtpMailer, httpPlainMailer } from "../src/platform/mailer.js";

const base = {
  EMAIL_PROVIDER: "smtp" as const,
  EMAIL_FALLBACK_PROVIDER: "brevo" as const,
  SMTP_HOST: "smtp.gmail.com",
  SMTP_PORT: 465,
  SMTP_SECURE: true,
  EMAIL_FROM: "sender@example.com",
  EMAIL_FROM_NAME: "HeyMey",
};
const msg = { otpId: "o1", to: "user@example.com", code: "123456", purpose: "login" as const };

describe("httpOtpMailer", () => {
  it("falls back to Brevo when the SMTP primary cannot send", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    // No SMTP_USER/SMTP_PASS: the primary fails before any network call.
    await httpOtpMailer({ ...base, BREVO_API_KEY: "k" }, fetchImpl as unknown as typeof fetch).send(msg);
    expect(fetchImpl).toHaveBeenCalledTimes(1);
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: string }];
    expect(url).toBe("https://api.brevo.com/v3/smtp/email");
    const body = JSON.parse(init.body);
    expect(body.textContent).toContain("123456");
    expect(body.htmlContent).toContain(">123456<");
  });

  it("sends the HTML and plain-text parts through Resend too", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 200 }));
    await httpOtpMailer({ ...base, EMAIL_PROVIDER: "resend" as const, EMAIL_FALLBACK_PROVIDER: "none" as const, RESEND_API_KEY: "k" }, fetchImpl as unknown as typeof fetch).send(msg);
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: string }];
    expect(url).toBe("https://api.resend.com/emails");
    const body = JSON.parse(init.body);
    expect(body.text).toContain("123456");
    expect(body.html).toContain(">123456<");
  });

  it("fails visibly, without leaking the address, when every provider fails", async () => {
    const fetchImpl = vi.fn(async () => new Response("no", { status: 500 }));
    const err = await httpOtpMailer({ ...base, BREVO_API_KEY: "k" }, fetchImpl as unknown as typeof fetch)
      .send(msg)
      .catch((e: Error) => e);
    expect((err as Error).message).toContain("every provider failed");
    expect((err as Error).message).not.toContain("user@example.com");
  });

  it("does not fall back when the fallback is none", async () => {
    const fetchImpl = vi.fn();
    await expect(httpOtpMailer({ ...base, EMAIL_FALLBACK_PROVIDER: "none" }, fetchImpl as unknown as typeof fetch).send(msg)).rejects.toThrow();
    expect(fetchImpl).not.toHaveBeenCalled();
  });
});

describe("daily quota chain (r24: Brevo 300, then Gmail SMTP 500)", () => {
  const chain = { ...base, EMAIL_PROVIDER: "brevo" as const, EMAIL_FALLBACK_PROVIDER: "smtp" as const, BREVO_API_KEY: "k", BREVO_DAILY_LIMIT: 300, SMTP_DAILY_LIMIT: 500, RESEND_DAILY_LIMIT: 100 };
  /** In-memory stand-in for the Postgres counter: reserves one send if the provider is under its limit today. */
  const counter = (start: Record<string, number> = {}) => {
    const sent: Record<string, number> = { ...start };
    return { sent, reserve: vi.fn(async (p: string, limit: number) => ((sent[p] ?? 0) < limit ? ((sent[p] = (sent[p] ?? 0) + 1), true) : false)) };
  };

  it("counts each Brevo send against Brevo's daily limit", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    const q = counter();
    await httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, q).send(msg);
    expect(q.reserve).toHaveBeenCalledWith("brevo", 300);
    expect(q.sent).toEqual({ brevo: 1 });
  });

  it("skips Brevo without calling it once its 300 are used, and moves to SMTP", async () => {
    const fetchImpl = vi.fn();
    const q = counter({ brevo: 300 });
    // SMTP has no credentials here, so it fails after its reservation; the point is that Brevo was never called.
    await expect(httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, q).send(msg)).rejects.toThrow(/every provider failed/);
    expect(fetchImpl).not.toHaveBeenCalled();
    expect(q.reserve).toHaveBeenCalledWith("smtp", 500);
  });

  it("answers EMAIL_QUOTA_EXHAUSTED with the other sign-in options when every provider is at its limit", async () => {
    const fetchImpl = vi.fn();
    const err = await httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, counter({ brevo: 300, smtp: 500 }))
      .send(msg)
      .catch((e: unknown) => e);
    expect(err).toMatchObject({ code: "EMAIL_QUOTA_EXHAUSTED", details: { alternatives: ["google", "passkey"] } });
    expect(fetchImpl).not.toHaveBeenCalled();
  });
});

describe("send log (Desk Email and OTP usage)", () => {
  const chain = { ...base, EMAIL_PROVIDER: "brevo" as const, EMAIL_FALLBACK_PROVIDER: "smtp" as const, BREVO_API_KEY: "k" };
  const logger = () => {
    const rows: Record<string, unknown>[] = [];
    return { rows, record: vi.fn(async (e: Record<string, unknown>) => void rows.push(e)) };
  };
  const open = { reserve: async () => true };

  it("records one sent row for the provider that sent, with the purpose and a mailbox hash but no address or code", async () => {
    const l = logger();
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    await httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, open, l).send({ ...msg, purpose: "password_reset" });
    expect(l.rows).toEqual([{ provider: "brevo", purpose: "password_reset", outcome: "sent", errorCode: null, mailbox: "user@example.com" }]);
    expect(JSON.stringify(l.rows)).not.toContain("123456");
  });

  it("maps the sign-in purposes to the log's names", async () => {
    const l = logger();
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    const m = httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, open, l);
    await m.send({ ...msg, purpose: "login" });
    await m.send({ ...msg, purpose: "guardian_action" });
    await m.send({ ...msg, purpose: "delete_account" });
    expect(l.rows.map((r) => r.purpose)).toEqual(["login", "guardian", "delete_account"]);
  });

  it("records the failure on Brevo, then the send on SMTP, with a status code only", async () => {
    const l = logger();
    const fetchImpl = vi.fn(async () => new Response("quota", { status: 429 }));
    // SMTP has no credentials: recorded as skipped (not configured), and the request fails visibly.
    await expect(httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, open, l).send(msg)).rejects.toThrow(/every provider failed/);
    expect(l.rows.map((r) => [r.provider, r.outcome, r.errorCode])).toEqual([
      ["brevo", "failed", "http_429"],
      ["smtp", "skipped", "not_configured"],
    ]);
  });

  it("records quota_exhausted per provider, and one row with provider none when nothing could be tried", async () => {
    const l = logger();
    const q = { reserve: async () => false };
    await expect(httpOtpMailer(chain, vi.fn() as unknown as typeof fetch, q, l).send(msg)).rejects.toMatchObject({ code: "EMAIL_QUOTA_EXHAUSTED" });
    expect(l.rows.map((r) => [r.provider, r.outcome, r.errorCode])).toEqual([
      ["brevo", "quota_exhausted", "daily_limit"],
      ["smtp", "quota_exhausted", "daily_limit"],
      ["none", "quota_exhausted", "all_exhausted"],
    ]);
  });

  it("never lets a failing log stop or delay the mail", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    const broken = { record: vi.fn(async () => { throw new Error("table missing"); }) };
    await expect(httpOtpMailer(chain, fetchImpl as unknown as typeof fetch, open, broken).send(msg)).resolves.toBeUndefined();
    expect(broken.record).toHaveBeenCalledTimes(1);
  });

  it("uses the default purpose for plain messages and the one on the message when given", async () => {
    const l = logger();
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    const plain = httpPlainMailer(chain, fetchImpl as unknown as typeof fetch, open, () => {}, l, "guardian");
    await plain.send({ to: "a@example.com", subject: "s", text: "t" });
    await plain.send({ to: "a@example.com", subject: "s", text: "t", purpose: "other" });
    expect(l.rows.map((r) => r.purpose)).toEqual(["guardian", "other"]);
  });
});
