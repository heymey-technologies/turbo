import { afterEach, describe, expect, it, vi } from "vitest";
import { buildEvent, frames, parseDsn, reportError } from "../src/platform/error-report.js";

const ctx = { requestId: "req-1", method: "GET", route: "/v1/topics/:id" };
const DSN = "https://abc123@o1.ingest.de.sentry.io/42";

afterEach(() => {
  vi.unstubAllEnvs();
  vi.restoreAllMocks();
});

describe("error reports to Sentry", () => {
  it("reads a DSN and refuses anything that is not one", () => {
    expect(parseDsn(DSN)).toEqual({ endpoint: "https://o1.ingest.de.sentry.io/api/42/envelope/", key: "abc123" });
    for (const bad of [undefined, "", "nonsense", "http://a@b.io/1", "https://b.io/1", "https://a@b.io/x"]) expect(parseDsn(bad)).toBeNull();
  });

  it("sends nothing without a DSN", async () => {
    vi.stubEnv("SENTRY_DSN", "");
    const send = vi.fn();
    await reportError(new Error("x"), ctx, send);
    expect(send).not.toHaveBeenCalled();
  });

  it("never lets the message out, which can hold personal data", async () => {
    vi.stubEnv("SENTRY_DSN", DSN);
    const send = vi.fn().mockResolvedValue(new Response());
    const err = Object.assign(new Error("Unique failed for asha@example.com\ncode 123456"), { code: "P2002" });
    await reportError(err, ctx, send);
    const body = String((send.mock.calls[0] as [string, RequestInit])[1].body);
    expect(body).not.toMatch(/asha|123456|Unique failed/);
    expect(body).toContain("P2002");
    expect(body).toContain("GET /v1/topics/:id");
    expect(body.split("\n")).toHaveLength(3);
  });

  it("drops a code that is not a plain code", () => {
    expect(JSON.stringify(buildEvent(Object.assign(new Error("m"), { code: "asha@example.com" }), ctx))).not.toContain("asha");
  });

  it("reads code locations, oldest first", () => {
    const f = frames("Error: secret\n    at run (/var/task/a.js:1:2)\n    at /var/task/node_modules/x/b.js:3:4");
    expect(f.map((x) => [x.function, x.lineno, x.in_app])).toEqual([["?", 3, false], ["run", 1, true]]);
  });

  it("does not fail the request when Sentry is down, and stops after 20 a minute", async () => {
    vi.stubEnv("SENTRY_DSN", DSN);
    vi.spyOn(performance, "now").mockReturnValue(1e9);
    const send = vi.fn().mockRejectedValue(new Error("down"));
    for (let i = 0; i < 30; i++) await expect(reportError(new Error("x"), ctx, send)).resolves.toBeUndefined();
    expect(send).toHaveBeenCalledTimes(20);
  });
});
