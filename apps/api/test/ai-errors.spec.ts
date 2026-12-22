// AI errors leave the API in the one envelope, with the right status and a Retry-After the app can honour.
import "reflect-metadata";
import { describe, expect, it } from "vitest";
import type { ArgumentsHost } from "@nestjs/common";
import { ERROR_CODES } from "@heymey/contracts";
import { DomainError } from "@heymey/domain/shared";
import { DomainErrorFilter } from "../src/platform/domain-error.filter.js";

function run(error: unknown) {
  const sent: { status?: number; body?: unknown; headers: Record<string, string> } = { headers: {} };
  const reply = {
    header: (k: string, v: string) => ((sent.headers[k] = v), reply),
    status: (n: number) => ((sent.status = n), reply),
    send: (b: unknown) => ((sent.body = b), reply),
  };
  const host = { switchToHttp: () => ({ getResponse: () => reply, getRequest: () => ({ id: "r1" }) }) } as unknown as ArgumentsHost;
  new DomainErrorFilter().catch(error, host);
  return sent;
}

describe("AI errors", () => {
  it("AI_LIMIT_REACHED is a 429 with Retry-After and a plain message", () => {
    const r = run(new DomainError("AI_LIMIT_REACHED", { period: "month", retryAfterSeconds: 3600 }));
    expect(r.status).toBe(429);
    expect(r.headers["Retry-After"]).toBe("3600");
    expect((r.body as { error: { message: string } }).error.message).toBe(ERROR_CODES.AI_LIMIT_REACHED);
  });
  it("AI_SLOW_DOWN is a 429 with Retry-After", () => {
    const r = run(new DomainError("AI_SLOW_DOWN", { retryAfterSeconds: 13 }));
    expect(r.status).toBe(429);
    expect(r.headers["Retry-After"]).toBe("13");
  });
  it("AI_TOO_LARGE is a 422 and AI_BUSY a 503, never a 500", () => {
    expect(run(new DomainError("AI_TOO_LARGE", { reason: "too_large" })).status).toBe(422);
    expect(run(new DomainError("AI_BUSY", { reason: "circuit_open" })).status).toBe(503);
  });
});
