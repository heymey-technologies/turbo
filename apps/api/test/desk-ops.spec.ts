import { lastValueFrom, of } from "rxjs";
import { describe, expect, it, vi } from "vitest";
import { DomainError } from "@heymey/domain/shared";
import { DeskWriteAuditInterceptor, snakeOf } from "../src/platform/desk-audit.interceptor.js";
import { httpPlainMailer } from "../src/platform/mailer.js";
import { requirePermission } from "../src/platform/permission.js";

const base = {
  EMAIL_PROVIDER: "brevo" as const,
  EMAIL_FALLBACK_PROVIDER: "none" as const,
  SMTP_HOST: "x",
  SMTP_PORT: 465,
  SMTP_SECURE: true,
  EMAIL_FROM: "sender@example.com",
  EMAIL_FROM_NAME: "HeyMey",
  BREVO_API_KEY: "k",
};

describe("mailer with an HTML part", () => {
  it("sends text and HTML together through Brevo", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    await httpPlainMailer(base, fetchImpl as unknown as typeof fetch).send({ to: "a@b.in", subject: "Hi", text: "plain", html: "<p>rich</p>" });
    const [, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: string }];
    expect(JSON.parse(init.body)).toMatchObject({ textContent: "plain", htmlContent: "<p>rich</p>" });
  });
  it("sends no HTML field when there is none", async () => {
    const fetchImpl = vi.fn(async () => new Response("{}", { status: 201 }));
    await httpPlainMailer(base, fetchImpl as unknown as typeof fetch).send({ to: "a@b.in", subject: "Hi", text: "plain" });
    const [, init] = fetchImpl.mock.calls[0] as unknown as [string, { body: string }];
    expect(JSON.parse(init.body)).not.toHaveProperty("htmlContent");
  });
});

describe("permission check", () => {
  const req = (roles: string[]) => ({ auth: { userId: "u", sessionId: "s", roles, isDesk: true } }) as never;
  it("lets a role through only when the matrix says so", async () => {
    const roles = { can: async (r: string[], key: string) => r.includes("FINANCE") && key === "finance.view" } as never;
    await expect(requirePermission(roles, req(["FINANCE"]), "finance.view")).resolves.toMatchObject({ userId: "u" });
    await expect(requirePermission(roles, req(["MODERATOR"]), "finance.view")).rejects.toBeInstanceOf(DomainError);
    await expect(requirePermission(roles, req(["FINANCE"]), "finance.refund")).rejects.toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("Desk write safety net", () => {
  const ctx = (route: object | undefined) => ({ switchToHttp: () => ({ getRequest: () => ({ id: "req-1", ip: "1.2.3.4", headers: {}, auth: { userId: "u", roles: ["OPS"] }, hmRoute: route }) }) }) as never;
  const run = async (route: object | undefined, recorded = false) => {
    const rows: { action: string; target?: string }[] = [];
    const audit = { record: async (e: { action: string; target?: string }) => void rows.push(e), recordIn: async () => {}, wasRecorded: () => recorded };
    await lastValueFrom(new DeskWriteAuditInterceptor(audit as never).intercept(ctx(route), { handle: () => of("ok") }));
    await new Promise((r) => setTimeout(r, 0));
    return rows;
  };
  it("names the action from the operation id", () => {
    expect(snakeOf("refundFinancePayment")).toBe("refund_finance_payment");
  });
  it("records a Desk write that wrote no audit row of its own", async () => {
    const rows = await run({ auth: "desk", method: "post", operationId: "setSetting", path: "/v1/desk/ops/settings" });
    expect(rows).toEqual([{ actor: expect.anything(), action: "desk.set_setting", target: "route:setSetting", after: { path: "/v1/desk/ops/settings" } }]);
  });
  it("adds nothing when the request already wrote its own row, or for reads and learner routes", async () => {
    expect(await run({ auth: "desk", method: "post", operationId: "x", path: "/p" }, true)).toEqual([]);
    expect(await run({ auth: "desk", method: "get", operationId: "x", path: "/p" })).toEqual([]);
    expect(await run({ auth: "user", method: "post", operationId: "x", path: "/p" })).toEqual([]);
    expect(await run(undefined)).toEqual([]);
  });
});
