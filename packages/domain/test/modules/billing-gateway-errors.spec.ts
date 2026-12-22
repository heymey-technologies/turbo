import { describe, expect, it } from "vitest";
import { RazorpayGateway } from "../../src/modules/billing/index.js";
import { logGatewayFailure } from "../../src/modules/billing/application/gateway-log.js";

const gw = (res: Response) =>
  new RazorpayGateway({ keyId: ["rzp", "test", "id"].join("_"), keySecret: "s".repeat(16) }, (async () => res) as unknown as typeof fetch);
const order = { amountPaise: 9900, receipt: "hm_x", notes: {} };

describe("Razorpay refusals carry their own reason", () => {
  it("keeps status, code and description from the response body", async () => {
    const body = JSON.stringify({ error: { code: "BAD_REQUEST_ERROR", description: "Authentication failed" } });
    const err = await gw(new Response(body, { status: 401 })).createOrder(order).catch((e: unknown) => e);
    expect(err).toMatchObject({ statusCode: 401, error: { code: "BAD_REQUEST_ERROR", description: "Authentication failed" } });
  });

  it("still reports the status when the body is not JSON", async () => {
    const err = await gw(new Response("<html>", { status: 502 })).createOrder(order).catch((e: unknown) => e);
    expect(err).toMatchObject({ statusCode: 502 });
  });

  it("logs the description but never the secret", async () => {
    const seen: string[] = [];
    const orig = console.error;
    console.error = (m: string) => void seen.push(m);
    try {
      const body = JSON.stringify({ error: { code: "BAD_REQUEST_ERROR", description: "Authentication failed" } });
      logGatewayFailure("createOrder", await gw(new Response(body, { status: 401 })).createOrder(order).catch((e: unknown) => e));
    } finally {
      console.error = orig;
    }
    expect(seen[0]).toContain("description=Authentication failed");
    expect(seen[0]).not.toContain("s".repeat(16));
  });
});
