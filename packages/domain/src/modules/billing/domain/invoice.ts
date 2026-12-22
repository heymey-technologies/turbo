import { createHmac, timingSafeEqual } from "node:crypto";

/**
 * Payment receipts (founder decision 2026-12-02). HeyMey Technologies is below the GST registration threshold and has no
 * GSTIN, so a receipt is a plain record of payment: no tax lines, no SAC, no GST split. A refund gets a refund receipt.
 * The database table is still called Invoice; its old tax columns are written as zero and never shown.
 */
const IST_MS = 5.5 * 60 * 60 * 1000;

/** Printed on every receipt. Settings `billing.seller_registration` and `billing.support_email` override the last two. */
export const SELLER_NAME = "HeyMey Technologies";
export const SELLER_REGISTRATION = "MSME (Udyam) registration: UDYAM-TN-03-0218546";
export const SUPPORT_EMAIL = "support@heymey.app";

/** Financial year label for a moment in time. India's year starts on 1 April (IST). "2026-27" for 30 Nov 2026. */
export function financialYear(at: Date): string {
  const ist = new Date(at.getTime() + IST_MS);
  const y = ist.getUTCFullYear();
  const start = ist.getUTCMonth() >= 3 ? y : y - 1;
  return `${start}-${String((start + 1) % 100).padStart(2, "0")}`;
}

export const invoiceNumber = (fy: string, seq: number) => `HM/${fy}/${String(seq).padStart(6, "0")}`;
export const creditNoteNumber = (fy: string, seq: number) => `HM/CN/${fy}/${String(seq).padStart(6, "0")}`;

/** A receipt for one paid purchase. */
export interface InvoiceRecord {
  id: string;
  purchaseId: string;
  userId: string;
  fy: string;
  seq: number;
  number: string;
  issuedAt: Date;
  sellerName: string;
  buyerName: string | null;
  buyerEmail: string | null;
  title: string;
  totalPaise: number;
  /** Razorpay payment id. */
  paymentRef: string | null;
  /** upi | card | netbanking | wallet | emi ... as Razorpay reports it; null when unknown. */
  paymentMethod: string | null;
  /** The paid time a Pro purchase covers; null for Sparks. */
  periodStart: Date | null;
  periodEnd: Date | null;
}

/** A refund receipt: the full amount of the receipt it reverses. One per receipt. */
export interface CreditNoteRecord {
  id: string;
  invoiceId: string;
  fy: string;
  seq: number;
  number: string;
  issuedAt: Date;
  totalPaise: number;
}

export interface SellerFacts {
  registration: string;
  supportEmail: string;
}

const METHOD: Record<string, string> = { upi: "UPI", card: "Card", netbanking: "Net banking", wallet: "Wallet", emi: "EMI", paylater: "Pay later" };
export const methodLabel = (m: string | null) => (m ? (METHOD[m] ?? m.charAt(0).toUpperCase() + m.slice(1)) : "Razorpay");

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;");
export const rupeesText = (paise: number) => `₹${(paise / 100).toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
/** "30 Nov 2026", in IST. */
export const dateText = (d: Date) => {
  const ist = new Date(d.getTime() + IST_MS);
  return `${ist.getUTCDate()} ${MONTHS[ist.getUTCMonth()]} ${ist.getUTCFullYear()}`;
};

const SANS = "'Nunito','Segoe UI',Helvetica,Arial,sans-serif";

/** Label and value rows on the receipt, in order. Shared by the page, the email text and the tests. */
export function receiptLines(inv: InvoiceRecord): [string, string][] {
  const rows: [string, string][] = [
    ["Receipt number", inv.number],
    ["Date", dateText(inv.issuedAt)],
    ["Billed to", [inv.buyerName, inv.buyerEmail].filter(Boolean).join(", ") || "HeyMey learner"],
    ["Item", inv.title],
  ];
  if (inv.periodStart && inv.periodEnd) rows.push(["Period", `${dateText(inv.periodStart)} to ${dateText(inv.periodEnd)}`]);
  rows.push(["Paid by", methodLabel(inv.paymentMethod)]);
  if (inv.paymentRef) rows.push(["Razorpay payment ID", inv.paymentRef]);
  return rows;
}

/**
 * One receipt page, used as the printable page behind a link and as the email body. Table layout with inline styles so
 * mail clients render it, plus a dark-mode block where the client honours it. Every dynamic value is escaped; there is
 * no script and no outside resource. Colours are the HeyMey tokens in dart/hm_design (ivory, night indigo, temple gold).
 */
export function renderInvoiceHtml(inv: InvoiceRecord, cn: CreditNoteRecord | null, seller: SellerFacts): string {
  const cell = `font-family:${SANS};font-size:14px;line-height:20px;padding:8px 0;vertical-align:top;`;
  const row = ([k, v]: [string, string]) =>
    `<tr><td class="hm-muted" style="${cell}color:#5f5b55;width:42%;">${esc(k)}</td><td class="hm-ink" style="${cell}color:#1c1c1e;font-weight:700;text-align:right;word-break:break-word;">${esc(v)}</td></tr>`;
  const refund = cn
    ? `<tr><td colspan="2" style="padding:16px 0 0 0;"><div class="hm-code" style="background-color:#fff8ec;border:1px solid #f2b33d;border-radius:12px;padding:12px 14px;font-family:${SANS};font-size:14px;line-height:20px;color:#1c1c1e;"><b>Refunded in full.</b> Refund receipt ${esc(cn.number)}, ${esc(dateText(cn.issuedAt))}: ${esc(rupeesText(cn.totalPaise))} back to the way you paid.</div></td></tr>`
    : "";
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light dark"><meta name="robots" content="noindex,nofollow"><title>Receipt ${esc(inv.number)}</title>
<style>@media (prefers-color-scheme: dark){.hm-bg{background-color:#0f1230 !important}.hm-card{background-color:#1a1e45 !important;border-color:#2c3170 !important}.hm-code{background-color:#0f1230 !important;color:#fff8ec !important}.hm-ink{color:#fff8ec !important}.hm-muted{color:#b9bcd9 !important}.hm-gold{color:#f2b33d !important}}@media print{.hm-bg{background-color:#ffffff !important}}</style></head>
<body class="hm-bg" style="margin:0;padding:0;background-color:#fff8ec;">
<table role="presentation" class="hm-bg" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#fff8ec;"><tr><td align="center" style="padding:32px 12px;">
<table role="presentation" class="hm-card" width="520" cellpadding="0" cellspacing="0" border="0" style="width:100%;max-width:520px;background-color:#ffffff;border:1px solid #e8e0d2;border-radius:20px;">
<tr><td style="padding:28px 32px 0 32px;font-family:${SANS};"><span class="hm-ink" style="font-size:20px;font-weight:800;color:#0f1230;">Hey</span><span class="hm-gold" style="font-size:20px;font-weight:800;color:#9a5800;">Mey</span></td></tr>
<tr><td class="hm-ink" style="padding:16px 32px 0 32px;font-family:${SANS};font-size:24px;line-height:32px;font-weight:800;color:#1c1c1e;">${cn ? "Payment receipt (refunded)" : "Payment receipt"}</td></tr>
<tr><td style="padding:12px 32px 4px 32px;font-family:${SANS};"><span class="hm-muted" style="font-size:14px;color:#5f5b55;">Amount paid</span><br><span class="hm-ink" style="font-size:34px;line-height:44px;font-weight:800;color:#0f1230;">${esc(rupeesText(inv.totalPaise))}</span></td></tr>
<tr><td style="padding:8px 32px 0 32px;"><table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">${receiptLines(inv).map(row).join("")}${refund}</table></td></tr>
<tr><td style="padding:20px 32px 0 32px;"><div class="hm-card" style="border-top:1px solid #e8e0d2;height:1px;line-height:1px;font-size:0;">&nbsp;</div></td></tr>
<tr><td class="hm-muted" style="padding:16px 32px 28px 32px;font-family:${SANS};font-size:13px;line-height:20px;color:#5f5b55;"><b class="hm-ink" style="color:#1c1c1e;">${esc(inv.sellerName || SELLER_NAME)}</b><br>${esc(seller.registration)}<br>Questions: ${esc(seller.supportEmail)}<br>This receipt is made by computer and needs no signature.</td></tr>
</table></td></tr></table>
</body></html>`;
}

/** The plain-text part of the receipt email. */
export function renderInvoiceText(inv: InvoiceRecord, seller: SellerFacts): string {
  return [
    `Payment receipt: ${rupeesText(inv.totalPaise)}`,
    "",
    ...receiptLines(inv).map(([k, v]) => `${k}: ${v}`),
    "",
    inv.sellerName || SELLER_NAME,
    seller.registration,
    `Questions: ${seller.supportEmail}`,
  ].join("\n");
}

/** Short-lived link token: base64url(`invoiceId.userId.expiresAtMs`) + "." + HMAC-SHA256. */
export function signInvoiceToken(secret: string, invoiceId: string, userId: string, expiresAtMs: number): string {
  const body = Buffer.from(`${invoiceId}.${userId}.${expiresAtMs}`).toString("base64url");
  const sig = createHmac("sha256", secret).update(body).digest("base64url");
  return `${body}.${sig}`;
}

export function verifyInvoiceToken(secret: string, token: string, nowMs: number): { invoiceId: string; userId: string } | null {
  const [body, sig, extra] = token.split(".");
  if (!body || !sig || extra !== undefined) return null;
  const want = createHmac("sha256", secret).update(body).digest("base64url");
  const a = Buffer.from(sig);
  const b = Buffer.from(want);
  if (a.length !== b.length || !timingSafeEqual(a, b)) return null;
  const [invoiceId, userId, exp] = Buffer.from(body, "base64url").toString("utf8").split(".");
  if (!invoiceId || !userId || !exp || Number(exp) < nowMs) return null;
  return { invoiceId, userId };
}
