import { afterEach, describe, expect, it, vi } from "vitest";
import { razorpayFromEnv } from "../../src/modules/billing/index.js";

describe("razorpayFromEnv", () => {
  afterEach(() => vi.restoreAllMocks());

  it("cleans pasted whitespace and quotes and never logs the secret", () => {
    const info = vi.spyOn(console, "info").mockImplementation(() => undefined);
    const secret = "q".repeat(24);
    razorpayFromEnv({ RAZORPAY_KEY_ID: ` "rzp_test_abcdefgh12" \n`, RAZORPAY_KEY_SECRET: `${secret}\n` });
    const line = String(info.mock.calls[0]?.[0]);
    expect(line).toContain("rzp_test_abc");
    expect(line).toContain("secretLength=24");
    expect(line).not.toContain(secret);
  });

  it("reports missing keys without throwing", () => {
    const info = vi.spyOn(console, "info").mockImplementation(() => undefined);
    razorpayFromEnv({});
    expect(String(info.mock.calls[0]?.[0])).toContain("keyId=missing");
  });
});
