import "reflect-metadata";
import { describe, expect, it, vi } from "vitest";
import { EmailUsage } from "@heymey/contracts";
import { EmailUsageController } from "../src/http/ops/email-usage.controller.js";
import { pgEmailSendLog, pgEmailUsage } from "../src/platform/email-log.js";

const req = (roles: string[]) => ({ auth: { userId: "u", sessionId: "s", roles, isDesk: true } }) as never;
const clock = { now: () => new Date("2026-12-08T04:30:00.000Z") };
const env = { EMAIL_PROVIDER: "brevo" as const, EMAIL_FALLBACK_PROVIDER: "smtp" as const, BREVO_API_KEY: "secret-brevo-key", SMTP_USER: "u@example.com", SMTP_PASS: "secret-smtp-pass", RESEND_API_KEY: undefined };

/** Prisma stand-in: tagged templates and the two raw-query forms answer by what the SQL mentions. */
function fakePrisma(opts: { logMissing?: boolean } = {}) {
  const answer = (sql: string) => {
    if (sql.includes('FROM "EmailSendLog"') && opts.logMissing) throw new Error('relation "EmailSendLog" does not exist');
    if (sql.includes('GROUP BY') && sql.includes('"EmailSendLog"')) return [{ dayKey: "2026-12-08", provider: "brevo", purpose: "login", outcome: "sent", count: 12n }];
    if (sql.includes('"EmailSendLog"')) return [{ sentAt: new Date("2026-12-08T03:00:00Z"), provider: "brevo", purpose: "login", errorCode: "http_429" }];
    if (sql.includes('"EmailSendCount"')) return [{ provider: "brevo", dayKey: "2026-12-08", count: 12 }, { provider: "otp", dayKey: "2026-12-08", count: 20 }];
    if (sql.includes('GROUP BY')) return [{ dayKey: "2026-12-08", reason: "disposable_domain", count: 4n }];
    if (sql.includes('"OtpAbuseBlock"')) return [{ n: 1n }];
    return [];
  };
  const calls: string[] = [];
  return {
    calls,
    $queryRaw: async (parts: TemplateStringsArray) => (calls.push(parts.join("?")), answer(parts.join("?"))),
    $queryRawUnsafe: async (sql: string) => (calls.push(sql), answer(sql)),
    $executeRaw: vi.fn(async () => 1),
  } as never;
}

describe("GET /v1/desk/admin/email-usage", () => {
  it("refuses every role but ADMIN before reading anything", async () => {
    const usage = { report: vi.fn() };
    const c = new EmailUsageController(usage);
    for (const role of ["SUPPORT_AGENT", "MODERATOR", "REVIEWER", "PUBLISHER", "OPS", "FINANCE", "INSTITUTION_ADMIN"]) {
      await expect(c.emailUsage(req([role]))).rejects.toMatchObject({ code: "FORBIDDEN" });
    }
    expect(usage.report).not.toHaveBeenCalled();
  });

  it("is private and never cached", () => {
    const headers = Reflect.getMetadata("__headers__", EmailUsageController.prototype.emailUsage) as { name: string; value: string }[];
    expect(headers).toEqual(expect.arrayContaining([{ name: "Cache-Control", value: "private, no-store" }]));
  });

  it("returns a report that matches the contract, with counts only", async () => {
    const report = await pgEmailUsage(fakePrisma(), clock, env).report();
    expect(EmailUsage.safeParse(report).success).toBe(true);
    const c = new EmailUsageController({ report: async () => report });
    await expect(c.emailUsage(req(["ADMIN"]))).resolves.toBe(report);
    expect(report.providers.find((p) => p.provider === "brevo")).toMatchObject({ configured: true, used: 12, today: { sent: 12 }, percentUsed: 4 });
    expect(report.providers.find((p) => p.provider === "smtp")).toMatchObject({ configured: true, role: "fallback" });
    expect(report.abuse).toMatchObject({ blocksActive: 1, disposableRefusalsToday: 4, budget: { used: 20, limit: 300 } });
    expect(report.failures).toEqual([{ at: "2026-12-08T03:00:00.000Z", provider: "brevo", purpose: "login", errorCode: "http_429" }]);
    const text = JSON.stringify(report);
    expect(text).not.toContain("secret-brevo-key");
    expect(text).not.toContain("secret-smtp-pass");
    expect(text).not.toContain("u@example.com");
  });

  it("still answers when the log table is not there yet, and says recording has not started", async () => {
    const report = await pgEmailUsage(fakePrisma({ logMissing: true }), clock, env).report();
    expect(report.recording).toEqual({ tableReady: false, hasData: false });
    expect(report.failures).toEqual([]);
    expect(EmailUsage.safeParse(report).success).toBe(true);
  });
});

describe("pgEmailSendLog", () => {
  it("stores a short hash, never the address, and survives a missing table", async () => {
    const seen: unknown[][] = [];
    const prisma = { $executeRaw: async (_p: unknown, ...v: unknown[]) => void seen.push(v) } as never;
    await pgEmailSendLog(prisma, clock, "pepper-pepper-pepper-pepper-pepper!").record({ provider: "brevo", purpose: "login", outcome: "sent", errorCode: null, mailbox: "Ada@Example.com" });
    const flat = JSON.stringify(seen);
    expect(flat).not.toMatch(/ada@example/i);
    expect(seen[0]!.some((v) => typeof v === "string" && /^[0-9a-f]{12}$/.test(v))).toBe(true);

    const warn = vi.fn();
    const broken = { $executeRaw: async () => { throw new Error("no table"); } } as never;
    const log = pgEmailSendLog(broken, clock, "pepper", warn);
    await expect(log.record({ provider: "smtp", purpose: "other", outcome: "failed", errorCode: "x", mailbox: "a@b.c" })).resolves.toBeUndefined();
    await log.record({ provider: "smtp", purpose: "other", outcome: "failed", errorCode: "x", mailbox: "a@b.c" });
    expect(warn).toHaveBeenCalledTimes(1);
    expect(warn.mock.calls[0]![0]).not.toContain("a@b.c");
  });
});
