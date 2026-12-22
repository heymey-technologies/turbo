import { describe, expect, it } from "vitest";
import { renderInvoicePdf, TEST_BANNER, pdfText } from "../../src/modules/billing/domain/invoice-pdf.js";
import type { InvoiceRecord } from "../../src/modules/billing/domain/invoice.js";
import { U, V, harness } from "./billing-harness.js";

const BS = String.fromCharCode(92);
const inv: InvoiceRecord = {
  id: "i1", purchaseId: "p1", userId: U, fy: "2026-27", seq: 7, number: "HM/2026-27/000007", issuedAt: new Date("2026-11-30T06:00:00Z"),
  sellerName: "HeyMey Technologies", buyerName: `Asha (A${BS}B)`, buyerEmail: "a@example.com", title: "Pro for 1 month", totalPaise: 12900,
  paymentRef: "pay_ABC", paymentMethod: "upi", periodStart: new Date("2026-11-30T06:00:00Z"), periodEnd: new Date("2026-12-30T06:00:00Z"),
};
const seller = { registration: "MSME (Udyam) registration: UDYAM-TN-03-0218546", supportEmail: "support@heymey.app" };
const cn = { id: "c1", invoiceId: "i1", fy: "2026-27", seq: 1, number: "HM/CN/2026-27/000001", issuedAt: new Date("2026-12-01T06:00:00Z"), totalPaise: 12900 };

describe("receipt PDF", () => {
  it("is a well-formed PDF with a correct xref table and the receipt facts", () => {
    const buf = renderInvoicePdf(inv, null, seller, { testMode: false });
    const s = buf.toString("latin1");
    expect(s.startsWith("%PDF-1.4")).toBe(true);
    expect(s.trimEnd().endsWith("%%EOF")).toBe(true);
    const start = Number(/startxref\n(\d+)/.exec(s)![1]);
    expect(s.slice(start, start + 4)).toBe("xref");
    const offsets = [...s.slice(start).matchAll(/(\d{10}) 00000 n /g)].map((m) => Number(m[1]));
    offsets.forEach((o, i) => expect(s.slice(o, o + `${i + 1} 0 obj`.length)).toBe(`${i + 1} 0 obj`));
    const len = Number(/\/Length (\d+)/.exec(s)![1]);
    const body = s.slice(s.indexOf("stream\n") + 7, s.indexOf("\nendstream"));
    expect(body.length).toBe(len);
    expect(s).toContain("Rs 129.00");
    expect(s).toContain("HM/2026-27/000007");
    expect(s).toContain("pay_ABC");
    expect(s).toContain("UDYAM-TN-03-0218546");
    expect(s).toContain(`Asha ${BS}(A${BS}${BS}B${BS})`);
    expect(s).not.toContain(TEST_BANNER);
    expect(s).not.toMatch(/GST|taxable/i);
  });
  it("says TEST - not a tax invoice in test mode, and shows a refund", () => {
    const s = renderInvoicePdf(inv, cn, seller, { testMode: true }).toString("latin1");
    expect(s).toContain(TEST_BANNER);
    expect(s).toContain(`Payment receipt ${BS}(refunded${BS})`);
    expect(s).toContain("HM/CN/2026-27/000001");
  });
  it("wraps long values and drops characters outside Latin-1", () => {
    const long = { ...inv, title: `${"word ".repeat(40)}${"x".repeat(80)} க₹`, periodStart: null, periodEnd: null, buyerName: null, buyerEmail: null, paymentRef: null, paymentMethod: null, sellerName: "" };
    const s = renderInvoicePdf(long, null, seller, { testMode: false }).toString("latin1");
    expect(s).toContain("?");
    expect(s).toContain("Rs ");
    expect(pdfText("café")).toBe(`caf${BS}351`);
  });
});

describe("receipt PDF access", () => {
  it("returns the owner's PDF right after a purchase, marked as test with test keys, and hides it from others", async () => {
    const h = harness();
    await h.buy("pro_1m");
    const pdf = await h.billing.invoicePdf(U, h.invs[0]!.id);
    expect(pdf.filename).toBe("heymey-receipt-HM-2026-27-000001.pdf");
    expect(pdf.data.subarray(0, 5).toString()).toBe("%PDF-");
    expect(pdf.data.toString("latin1")).toContain(TEST_BANNER);
    await expect(h.billing.invoicePdf(V, h.invs[0]!.id)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(h.billing.invoicePdf(U, "0199f5a0-0000-7000-8000-0000000000ff")).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});

describe("receipt PDF by link token", () => {
  it("opens with a fresh link, refuses a bad or expired one", async () => {
    const h = harness();
    await h.buy("pro_1m");
    const link = await h.billing.invoiceLink(U, h.invs[0]!.id);
    const token = link.path.split("/").pop()!;
    const pdf = await h.billing.invoicePdfByToken(token);
    expect(pdf.data.subarray(0, 5).toString()).toBe("%PDF-");
    await expect(h.billing.invoicePdfByToken("x".repeat(40))).rejects.toMatchObject({ code: "NOT_FOUND" });
    h.clock.advance(11 * 60_000);
    await expect(h.billing.invoicePdfByToken(token)).rejects.toMatchObject({ code: "NOT_FOUND" });
  });
});
