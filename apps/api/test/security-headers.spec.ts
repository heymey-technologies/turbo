// Plan v2 security review: every API response carries the hardening headers, including 404s and guard rejections.
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { createApiApp, SECURITY_HEADERS } from "../src/bootstrap.js";
import { setTestEnv } from "./support/env.js";

let app: NestFastifyApplication;

beforeAll(async () => {
  setTestEnv();
  app = await createApiApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
});

afterAll(async () => {
  await app?.close();
});

describe("security headers", () => {
  it("are set on an unknown route", async () => {
    const res = await app.inject({ method: "GET", url: "/nope" });
    for (const [k, v] of Object.entries(SECURITY_HEADERS)) expect(res.headers[k.toLowerCase()]).toBe(v);
  });

  it("are set when a guard rejects the request", async () => {
    const res = await app.inject({ method: "GET", url: "/v1/me/subscription" });
    expect(res.statusCode).toBe(401);
    expect(res.headers["x-content-type-options"]).toBe("nosniff");
    expect(res.headers["x-frame-options"]).toBe("DENY");
  });

  it("allow same-site reads so the Flutter web app keeps working", () => {
    expect(SECURITY_HEADERS["Cross-Origin-Resource-Policy"]).toBe("same-site");
  });
});
