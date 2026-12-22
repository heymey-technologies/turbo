import { describe, expect, it } from "vitest";
import { disputeEvent, harness } from "./billing-harness.js";

describe("Razorpay disputes", () => {
  it("created: audited, nothing taken back yet", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(disputeEvent("payment.dispute.created", p.orderId), "sig");
    expect(h.audits.map((a) => a.action)).toContain("billing.dispute_created");
    expect(p.status).toBe("paid");
    expect(await h.billing.isPro(p.userId)).toBe(true);
  });

  it("lost: Pro ends, purchase refunded, repeat changes nothing", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(disputeEvent("payment.dispute.lost", p.orderId), "sig");
    expect(p.status).toBe("refunded");
    expect(await h.billing.isPro(p.userId)).toBe(false);
    expect(h.audits.map((a) => a.action)).toContain("billing.dispute_lost");
    const receipts = h.cns.length;
    await h.billing.webhook(disputeEvent("payment.dispute.lost", p.orderId), "sig");
    expect(h.cns.length).toBe(receipts);
  });

  it("lost on a Sparks pack: Sparks reversed exactly once", async () => {
    const h = harness();
    const p = await h.buy("sparks_100");
    await h.billing.webhook(disputeEvent("payment.dispute.lost", p.orderId), "sig");
    await h.billing.webhook(disputeEvent("payment.dispute.lost", p.orderId), "sig");
    expect(h.sparks.ledger.filter((l) => l.kind === "reversal")).toHaveLength(1);
  });

  it("won: audited only, access stays", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(disputeEvent("payment.dispute.won", p.orderId), "sig");
    expect(h.audits.map((a) => a.action)).toContain("billing.dispute_won");
    expect(p.status).toBe("paid");
    expect(await h.billing.isPro(p.userId)).toBe(true);
  });

  it("a row already refunded without its Sparks reversal is completed", async () => {
    const h = harness();
    const p = await h.buy("sparks_100");
    p.status = "refunded"; // crashed after markRefunded, before the reversal
    await h.billing.webhook(disputeEvent("payment.dispute.lost", p.orderId), "sig");
    expect(h.sparks.ledger.filter((l) => l.kind === "reversal")).toHaveLength(1);
  });

  it("a row already refunded without its revoke still ends Pro", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    p.status = "refunded";
    expect(await h.billing.isPro(p.userId)).toBe(true);
    await h.billing.webhook(disputeEvent("payment.dispute.lost", p.orderId), "sig");
    expect(await h.billing.isPro(p.userId)).toBe(false);
  });
});
