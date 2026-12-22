import { describe, expect, it } from "vitest";
import { financialYear, invoiceNumber, methodLabel, receiptLines, renderInvoiceHtml, signInvoiceToken, verifyInvoiceToken } from "../../src/modules/billing/index.js";
import type { InvoiceRecord } from "../../src/modules/billing/domain/invoice.js";
import { SECRET, U, V, captured, harness, refundEvent } from "./billing-harness.js";

describe("receipt numbers and dates", () => {
  it("financial year starts on 1 April IST", () => {
    expect(financialYear(new Date("2026-11-30T06:00:00Z"))).toBe("2026-27");
    expect(financialYear(new Date("2027-03-31T18:29:00Z"))).toBe("2026-27");
    expect(financialYear(new Date("2027-03-31T18:30:00Z"))).toBe("2027-28");
    expect(invoiceNumber("2026-27", 1)).toBe("HM/2026-27/000001");
  });
  it("names payment methods in plain words", () => {
    expect(methodLabel("upi")).toBe("UPI");
    expect(methodLabel("netbanking")).toBe("Net banking");
    expect(methodLabel("cardless_emi")).toBe("Cardless_emi");
    expect(methodLabel(null)).toBe("Razorpay");
  });
});

describe("receipt link token", () => {
  it("verifies, expires and rejects tampering", () => {
    const t = signInvoiceToken(SECRET, "inv1", U, 2000);
    expect(verifyInvoiceToken(SECRET, t, 1000)).toEqual({ invoiceId: "inv1", userId: U });
    expect(verifyInvoiceToken(SECRET, t, 2001)).toBeNull();
    expect(verifyInvoiceToken("y".repeat(40), t, 1000)).toBeNull();
    expect(verifyInvoiceToken(SECRET, `${t}x`, 1000)).toBeNull();
    expect(verifyInvoiceToken(SECRET, "garbage", 1000)).toBeNull();
  });
});

describe("the receipt template", () => {
  const inv: InvoiceRecord = {
    id: "i1", purchaseId: "p1", userId: U, fy: "2026-27", seq: 7, number: "HM/2026-27/000007", issuedAt: new Date("2026-11-30T06:00:00Z"),
    sellerName: "HeyMey Technologies", buyerName: "Asha", buyerEmail: "a@example.com", title: "Pro for 1 month", totalPaise: 12900,
    paymentRef: "pay_ABC", paymentMethod: "upi", periodStart: new Date("2026-11-30T06:00:00Z"), periodEnd: new Date("2026-12-30T06:00:00Z"),
  };
  const seller = { registration: "MSME (Udyam) registration: UDYAM-TN-03-0218546", supportEmail: "support@heymey.app" };
  it("lists every fact the founder asked for, in order", () => {
    expect(receiptLines(inv)).toEqual([
      ["Receipt number", "HM/2026-27/000007"],
      ["Date", "30 Nov 2026"],
      ["Billed to", "Asha, a@example.com"],
      ["Item", "Pro for 1 month"],
      ["Period", "30 Nov 2026 to 30 Dec 2026"],
      ["Paid by", "UPI"],
      ["Razorpay payment ID", "pay_ABC"],
    ]);
  });
  it("has no tax wording at all, and shows the seller's Udyam registration", () => {
    const html = renderInvoiceHtml(inv, null, seller);
    expect(html).toContain("Payment receipt");
    expect(html).toContain("₹129.00");
    expect(html).toContain("UDYAM-TN-03-0218546");
    expect(html).toContain("support@heymey.app");
    expect(html).not.toMatch(/GST|SAC|tax invoice|taxable/i);
    expect(html).not.toContain("<script");
    expect(html).not.toMatch(/https?:\/\//);
  });
  it("leaves out the period for Sparks and names an unknown buyer plainly", () => {
    const lines = receiptLines({ ...inv, buyerName: null, buyerEmail: null, periodStart: null, periodEnd: null, paymentRef: null, paymentMethod: null });
    expect(lines.map(([k]) => k)).toEqual(["Receipt number", "Date", "Billed to", "Item", "Paid by"]);
    expect(lines[2]![1]).toBe("HeyMey learner");
  });
});

describe("receipts on payment", () => {
  it("issues one receipt with the period, the method and the payment id, and emails it", async () => {
    const h = harness();
    const order = await h.billing.createOrder({ userId: U, email: "a@example.com", isGuest: false }, "pro_1m");
    await h.billing.webhook(captured(order.orderId, order.amountPaise, "pay_1", "upi"), "sig");
    expect(h.invs).toHaveLength(1);
    const inv = h.invs[0]!;
    expect(inv).toMatchObject({ number: "HM/2026-27/000001", totalPaise: 12_900, paymentRef: "pay_1", paymentMethod: "upi", sellerName: "HeyMey Technologies" });
    expect(inv.periodStart?.toISOString()).toBe("2026-11-30T06:00:00.000Z");
    expect(inv.periodEnd?.toISOString()).toBe("2026-12-30T06:00:00.000Z");
    expect(h.mail).toHaveLength(1);
    expect(h.mail[0]).toMatchObject({ to: "a@example.com", subject: "Your HeyMey receipt for ₹129.00" });
    expect(h.mail[0]!.text).toContain("Razorpay payment ID: pay_1");
    const view = await h.billing.myInvoice(U, inv.id);
    expect(view).toMatchObject({ sellerRegistration: "MSME (Udyam) registration: UDYAM-TN-03-0218546", supportEmail: "support@heymey.app", paymentMethod: "upi", refundReceipt: null });
    expect(JSON.stringify(view)).not.toMatch(/gst|sac|igst|cgst|taxable/i);
  });

  it("asks Razorpay for the method when the webhook did not carry one", async () => {
    const h = harness();
    await h.buy("sparks_100");
    expect(h.invs[0]).toMatchObject({ paymentMethod: "card", periodStart: null, periodEnd: null });
  });

  it("webhook replays and checkout verify never make a second receipt or a second email", async () => {
    const h = harness();
    const o = await h.billing.createOrder({ userId: U, email: "a@example.com", isGuest: false }, "pro_1m");
    await h.billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    await h.billing.webhook(captured(o.orderId, o.amountPaise), "sig");
    await h.billing.verify(U, o.orderId, "pay_1", "s".repeat(20));
    expect(h.invs).toHaveLength(1);
    expect(h.mail).toHaveLength(1);
  });

  it("a failed email never blocks the payment", async () => {
    const h = harness({ mailFails: true });
    await h.buy("pro_1m");
    expect(h.invs).toHaveLength(1);
    expect(await h.billing.isPro(U)).toBe(true);
  });

  it("numbers run in sequence across orders", async () => {
    const h = harness();
    for (const i of [0, 1, 2]) await h.buy("sparks_100", U, `pay_${i}`);
    expect(h.invs.map((i) => i.number)).toEqual(["HM/2026-27/000001", "HM/2026-27/000002", "HM/2026-27/000003"]);
  });

  it("a full refund adds one refund receipt linked to the receipt, once", async () => {
    const h = harness();
    const p = await h.buy("pro_1m");
    await h.billing.webhook(refundEvent(p.orderId, { pay: p.paymentId! }), "sig");
    await h.billing.webhook(refundEvent(p.orderId, { pay: p.paymentId! }), "sig");
    expect(h.cns).toHaveLength(1);
    expect(h.cns[0]!.invoiceId).toBe(h.invs[0]!.id);
    const v = await h.billing.myInvoice(U, h.invs[0]!.id);
    expect(v.refundReceipt).toEqual({ number: h.cns[0]!.number, issuedAt: h.cns[0]!.issuedAt.toISOString(), totalPaise: 12_900 });
    expect(h.mail.map((m) => m.subject)).toEqual(["Your HeyMey receipt for ₹129.00", "Your HeyMey refund of ₹129.00"]);
    expect(h.mail[1]!.html).toContain("Refunded in full.");
  });

  it("Desk payments show the receipt number", async () => {
    const h = harness();
    await h.buy("pro_1m");
    const d = await h.billing.desk({ status: null, limit: 10 });
    expect(d.items[0]?.invoiceNumber).toBe(h.invs[0]!.number);
  });

  it("uses the seller settings when staff change them", async () => {
    const h = harness({ settings: { "billing.seller_registration": "Udyam: X", "billing.support_email": "help@example.com" } });
    await h.buy("pro_1m");
    const v = await h.billing.myInvoice(U, h.invs[0]!.id);
    expect(v).toMatchObject({ sellerRegistration: "Udyam: X", supportEmail: "help@example.com" });
  });
});

describe("receipt access", () => {
  it("lists only my receipts and hides other people's", async () => {
    const h = harness();
    await h.buy("pro_1m");
    expect((await h.billing.myInvoices(U)).items).toHaveLength(1);
    expect((await h.billing.myInvoices(V)).items).toHaveLength(0);
    await expect(h.billing.myInvoice(V, h.invs[0]!.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(h.billing.invoiceLink(V, h.invs[0]!.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });

  it("link opens an escaped HTML page and expires after 10 minutes", async () => {
    const h = harness();
    await h.buy("pro_1m");
    const link = await h.billing.invoiceLink(U, h.invs[0]!.id);
    const token = link.path.split("/").pop()!;
    const html = await h.billing.invoiceDocument(token);
    expect(html).toContain("HM/2026-27/000001");
    expect(html).toContain("Asha &lt;b&gt;");
    expect(html).not.toContain("<script");
    h.clock.advance(11 * 60 * 1000);
    await expect(h.billing.invoiceDocument(token)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});
