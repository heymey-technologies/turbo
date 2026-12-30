import { createHmac } from "node:crypto";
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

  it("while the webhook secret is rotated, events signed with the new or the old secret pass and others do not", () => {
    vi.spyOn(console, "info").mockImplementation(() => undefined);
    const sign = (secret: string) => createHmac("sha256", secret).update("{}").digest("hex");
    const [now, before] = ["n".repeat(32), "b".repeat(32)];
    const both = razorpayFromEnv({ RAZORPAY_WEBHOOK_SECRET: now, RAZORPAY_WEBHOOK_SECRET_PREVIOUS: before });
    expect([sign(now), sign(before), sign("x".repeat(32))].map((s) => both.verifyWebhook("{}", s))).toEqual([true, true, false]);
    const one = razorpayFromEnv({ RAZORPAY_WEBHOOK_SECRET: now });
    expect([sign(now), sign(before), sign("")].map((s) => one.verifyWebhook("{}", s))).toEqual([true, false, false]);
  });

  it("reports missing keys without throwing", () => {
    const info = vi.spyOn(console, "info").mockImplementation(() => undefined);
    razorpayFromEnv({});
    expect(String(info.mock.calls[0]?.[0])).toContain("keyId=missing");
  });
});
