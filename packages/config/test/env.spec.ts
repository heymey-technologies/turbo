import { describe, expect, it, vi } from "vitest";
import { baseEnv, databaseEnv, databaseTlsIssues, httpEnv, loadEnv } from "../src/env.js";

// SEC-P2-M3: staging/production refuse a remote DB URL without TLS; the error names the variable, never the value.
const schema = baseEnv.extend(databaseEnv.shape);
const REMOTE = "postgresql://u:s3cretPw@aws-0-ap-south-1.pooler.supabase.com:6543/postgres";

describe("database TLS validation", () => {
  it("production refuses a remote DATABASE_URL without sslmode, naming the variable only", () => {
    let msg = "";
    try {
      loadEnv(schema, { HEYMEY_ENV: "production", DATABASE_URL: REMOTE });
    } catch (e) {
      msg = (e as Error).message;
    }
    expect(msg).toContain("DATABASE_URL");
    expect(msg).not.toContain("s3cretPw");
    expect(msg).not.toContain("supabase.com");
  });

  it("staging refuses DIRECT_URL with sslmode=disable or prefer", () => {
    expect(databaseTlsIssues({ HEYMEY_ENV: "staging", DATABASE_URL: `${REMOTE}?sslmode=require`, DIRECT_URL: `${REMOTE}?sslmode=prefer` })).toEqual([
      expect.stringContaining("DIRECT_URL"),
    ]);
    expect(databaseTlsIssues({ HEYMEY_ENV: "staging", DATABASE_URL: `${REMOTE}?sslmode=disable` })).toHaveLength(1);
  });

  it("accepts require / verify-full remotely, localhost without TLS, and any URL locally", () => {
    expect(loadEnv(schema, { HEYMEY_ENV: "production", DATABASE_URL: `${REMOTE}?pgbouncer=true&sslmode=require`, DIRECT_URL: `${REMOTE}?sslmode=verify-full` }).HEYMEY_ENV).toBe("production");
    expect(databaseTlsIssues({ HEYMEY_ENV: "production", DATABASE_URL: "postgresql://u:p@localhost:4580/heymey" })).toEqual([]);
    expect(databaseTlsIssues({ HEYMEY_ENV: "production", DATABASE_URL: "postgresql://u:p@127.0.0.1:4580/heymey" })).toEqual([]);
    expect(databaseTlsIssues({ HEYMEY_ENV: "local", DATABASE_URL: REMOTE })).toEqual([]);
    expect(databaseTlsIssues({ HEYMEY_ENV: "test", DATABASE_URL: REMOTE })).toEqual([]);
  });
});

describe("trusted proxy hops", () => {
  const http = baseEnv.extend(httpEnv.shape);
  it("production with TRUST_PROXY_HOPS unset or 0 still boots but warns loudly", () => {
    const warn = vi.spyOn(console, "warn").mockImplementation(() => undefined);
    expect(() => loadEnv(http, { HEYMEY_ENV: "production" })).not.toThrow();
    expect(warn).toHaveBeenCalledWith(expect.stringMatching(/TRUST_PROXY_HOPS must be 1 or more in production/));
    warn.mockClear();
    expect(() => loadEnv(http, { HEYMEY_ENV: "production", TRUST_PROXY_HOPS: "0" })).not.toThrow();
    expect(warn).toHaveBeenCalled();
    warn.mockRestore();
  });
  it("production with 1, and local, staging and test with 0, boot", () => {
    expect(loadEnv(http, { HEYMEY_ENV: "production", TRUST_PROXY_HOPS: "1" }).TRUST_PROXY_HOPS).toBe(1);
    for (const e of ["local", "test", "staging"]) expect(loadEnv(http, { HEYMEY_ENV: e }).TRUST_PROXY_HOPS).toBe(0);
  });
  it("a schema without the proxy setting is unaffected", () => {
    expect(loadEnv(baseEnv, { HEYMEY_ENV: "production" }).HEYMEY_ENV).toBe("production");
  });
});
