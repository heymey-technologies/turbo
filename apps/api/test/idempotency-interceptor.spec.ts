import { describe, expect, it } from "vitest";
import { lastValueFrom, of } from "rxjs";
import type { CallHandler, ExecutionContext } from "@nestjs/common";
import { IdempotencyInterceptor } from "../src/platform/idempotency.interceptor.js";

const KEY = "0199f5a0-0000-7000-8000-000000000001";

function setup(opts: { completeFails?: boolean } = {}) {
  const begins: { scope: string; hash: string }[] = [];
  const store = {
    begin: async (scope: string, _key: string, hash: string) => {
      begins.push({ scope, hash });
      return { kind: "fresh" as const };
    },
    complete: async () => {
      if (opts.completeFails) throw new Error("db blip");
    },
    abandon: async () => {},
  };
  const interceptor = new IdempotencyInterceptor(store as never);
  const run = (url: string) => {
    const req = { headers: { "idempotency-key": KEY }, body: { a: 1 }, ip: "1.1.1.1", url, auth: { userId: "u1" }, hmRoute: { idempotent: true, method: "POST", path: "/v1/things/:id/do", responses: { 200: {} } } };
    const ctx = { switchToHttp: () => ({ getRequest: () => req, getResponse: () => ({ status: () => ({ header: () => {} }) }) }) } as unknown as ExecutionContext;
    const next: CallHandler = { handle: () => of({ ok: true }) };
    return lastValueFrom(interceptor.intercept(ctx, next));
  };
  return { begins, run };
}

describe("IdempotencyInterceptor", () => {
  it("scopes a key to the resolved path, so the same key on another :id is not replayed", async () => {
    const s = setup();
    await s.run("/v1/things/aaa/do");
    await s.run("/v1/things/bbb/do");
    expect(s.begins[0]!.scope).not.toBe(s.begins[1]!.scope);
  });

  it("ignores the query string in the scope", async () => {
    const s = setup();
    await s.run("/v1/things/aaa/do?token=secret");
    await s.run("/v1/things/aaa/do?token=other");
    expect(s.begins[0]!.scope).toBe(s.begins[1]!.scope);
    expect(s.begins[0]!.scope).not.toContain("secret");
  });

  it("a failing store.complete does not reject the response or leak an unhandled rejection", async () => {
    const unhandled: unknown[] = [];
    const on = (e: unknown) => void unhandled.push(e);
    process.on("unhandledRejection", on);
    const s = setup({ completeFails: true });
    await expect(s.run("/v1/things/aaa/do")).resolves.toEqual({ ok: true });
    await new Promise((r) => setTimeout(r, 20));
    process.off("unhandledRejection", on);
    expect(unhandled).toHaveLength(0);
  });
});
