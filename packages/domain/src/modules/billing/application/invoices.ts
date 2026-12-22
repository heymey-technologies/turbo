import { DomainError } from "../../../shared/errors.js";
import type { Clock, SettingsPort } from "../../../shared/index.js";
import {
  SELLER_NAME,
  SELLER_REGISTRATION,
  SUPPORT_EMAIL,
  financialYear,
  renderInvoiceHtml,
  renderInvoiceText,
  rupeesText,
  signInvoiceToken,
  verifyInvoiceToken,
  type CreditNoteRecord,
  type InvoiceRecord,
  type SellerFacts,
} from "../domain/invoice.js";
import { renderInvoicePdf } from "../domain/invoice-pdf.js";

export type InvoiceDraft = Omit<InvoiceRecord, "id" | "seq" | "number">;

export interface InvoiceStore {
  byPurchase(purchaseId: string): Promise<InvoiceRecord | null>;
  byId(id: string): Promise<InvoiceRecord | null>;
  listOf(userId: string, limit: number): Promise<InvoiceRecord[]>;
  /**
   * Takes the next number of the invoice series for `draft.fy` and writes the row in ONE transaction, so a failed write
   * hands no number out and a number is never reused. If the purchase already has an invoice, returns that one.
   */
  create(draft: InvoiceDraft): Promise<InvoiceRecord>;
  creditNoteOf(invoiceId: string): Promise<CreditNoteRecord | null>;
  /** Same rules as `create`, for the credit note series; one per invoice. */
  createCreditNote(invoice: InvoiceRecord, at: Date): Promise<CreditNoteRecord>;
  /** Invoice numbers by purchase id, for Desk Finance. */
  numbersFor(purchaseIds: string[]): Promise<Map<string, string>>;
  buyerOf(userId: string): Promise<{ name: string | null; email: string | null }>;
}

export interface InvoiceDeps {
  invoices: InvoiceStore;
  settings: SettingsPort;
  clock: Clock;
  /** Secret for short-lived invoice links. Without it links are refused. */
  linkSecret: string | undefined;
  /** Razorpay test keys: the PDF says "TEST - not a tax invoice". */
  testMode?: boolean;
  /** Emails the receipt to the buyer once it is issued. Optional; a send failure never blocks the payment. */
  mailer?: { send(m: { to: string; subject: string; text: string; html: string }): Promise<void> };
}

export const LINK_TTL_MS = 10 * 60 * 1000;

export interface PaidPurchase {
  id: string;
  userId: string;
  title: string;
  totalPaise: number;
  paymentRef: string | null;
  /** Overrides the account name on the receipt, e.g. the institution for a seat plan. */
  buyerName?: string;
  paymentMethod?: string | null;
  periodStart?: Date | null;
  periodEnd?: Date | null;
}

export async function sellerFacts(settings: SettingsPort): Promise<SellerFacts> {
  const [registration, supportEmail] = await Promise.all([
    settings.text("billing.seller_registration", SELLER_REGISTRATION),
    settings.text("billing.support_email", SUPPORT_EMAIL),
  ]);
  return { registration: registration || SELLER_REGISTRATION, supportEmail: supportEmail || SUPPORT_EMAIL };
}

/** Issues the receipt for a paid purchase and emails it. Safe to call again: the second call returns the first receipt. */
export async function issueInvoice(d: InvoiceDeps, p: PaidPurchase): Promise<InvoiceRecord> {
  const existing = await d.invoices.byPurchase(p.id);
  if (existing) return existing;
  const [sellerName, buyer] = await Promise.all([d.settings.text("billing.seller_name", SELLER_NAME), d.invoices.buyerOf(p.userId)]);
  const now = d.clock.now();
  const inv = await d.invoices.create({
    purchaseId: p.id,
    userId: p.userId,
    fy: financialYear(now),
    issuedAt: now,
    sellerName: sellerName || SELLER_NAME,
    buyerName: p.buyerName ?? buyer.name,
    buyerEmail: buyer.email,
    title: p.title,
    totalPaise: p.totalPaise,
    paymentRef: p.paymentRef,
    paymentMethod: p.paymentMethod ?? null,
    periodStart: p.periodStart ?? null,
    periodEnd: p.periodEnd ?? null,
  });
  await mail(d, inv, null);
  return inv;
}

/** Emails a receipt (or, with `cn`, its refund receipt). The document is in the app either way; the email is a copy. */
async function mail(d: InvoiceDeps, inv: InvoiceRecord, cn: CreditNoteRecord | null): Promise<void> {
  if (!d.mailer || !inv.buyerEmail) return;
  try {
    const seller = await sellerFacts(d.settings);
    const amount = rupeesText(cn ? cn.totalPaise : inv.totalPaise);
    const lead = cn ? `Refund receipt ${cn.number}: ${amount} is on its way back to the way you paid. Banks usually take 5 to 7 working days.\n\n` : "";
    await d.mailer.send({
      to: inv.buyerEmail,
      subject: cn ? `Your HeyMey refund of ${amount}` : `Your HeyMey receipt for ${amount}`,
      text: lead + renderInvoiceText(inv, seller),
      html: renderInvoiceHtml(inv, cn, seller),
    });
  } catch {
    // A failed send never blocks a payment or a refund.
  }
}

/** A refunded purchase gets a refund receipt against its receipt (the receipt is issued first if it was missing). One per receipt. */
export async function issueCreditNote(d: InvoiceDeps, p: PaidPurchase): Promise<CreditNoteRecord> {
  const inv = await issueInvoice(d, p);
  const existing = await d.invoices.creditNoteOf(inv.id);
  if (existing) return existing;
  const cn = await d.invoices.createCreditNote(inv, d.clock.now());
  await mail(d, inv, cn);
  return cn;
}

export function invoiceView(inv: InvoiceRecord, cn: CreditNoteRecord | null, seller: SellerFacts) {
  return {
    id: inv.id,
    purchaseId: inv.purchaseId,
    number: inv.number,
    issuedAt: inv.issuedAt.toISOString(),
    title: inv.title,
    totalPaise: inv.totalPaise,
    sellerName: inv.sellerName || SELLER_NAME,
    sellerRegistration: seller.registration,
    supportEmail: seller.supportEmail,
    buyerName: inv.buyerName,
    buyerEmail: inv.buyerEmail,
    paymentRef: inv.paymentRef,
    paymentMethod: inv.paymentMethod,
    periodStart: inv.periodStart ? inv.periodStart.toISOString() : null,
    periodEnd: inv.periodEnd ? inv.periodEnd.toISOString() : null,
    refundReceipt: cn ? { number: cn.number, issuedAt: cn.issuedAt.toISOString(), totalPaise: cn.totalPaise } : null,
  };
}

export async function listMyInvoices(d: InvoiceDeps, userId: string) {
  const [rows, seller] = await Promise.all([d.invoices.listOf(userId, 100), sellerFacts(d.settings)]);
  const items = await Promise.all(rows.map(async (r) => invoiceView(r, await d.invoices.creditNoteOf(r.id), seller)));
  return { items };
}

async function owned(d: InvoiceDeps, userId: string, id: string): Promise<InvoiceRecord> {
  const inv = await d.invoices.byId(id);
  // Not found and not yours look the same, so ids cannot be probed.
  if (!inv || inv.userId !== userId) throw new DomainError("NOT_FOUND");
  return inv;
}

export async function getMyInvoice(d: InvoiceDeps, userId: string, id: string) {
  const inv = await owned(d, userId, id);
  return invoiceView(inv, await d.invoices.creditNoteOf(inv.id), await sellerFacts(d.settings));
}

/** A signed, 10 minute link to the printable page, so the phone's browser can open it without a bearer token. */
export async function invoiceLink(d: InvoiceDeps, userId: string, id: string) {
  if (!d.linkSecret) throw new DomainError("PAYMENTS_NOT_SET_UP");
  const inv = await owned(d, userId, id);
  const expiresAt = d.clock.now().getTime() + LINK_TTL_MS;
  const token = signInvoiceToken(d.linkSecret, inv.id, userId, expiresAt);
  return { path: `/v1/invoices/doc/${token}`, expiresAt: new Date(expiresAt).toISOString() };
}

/** The page behind a link token. Checks signature, expiry and that the invoice still belongs to the signed user. */
export async function renderByToken(d: InvoiceDeps, token: string): Promise<string> {
  if (!d.linkSecret) throw new DomainError("NOT_FOUND");
  const t = verifyInvoiceToken(d.linkSecret, token, d.clock.now().getTime());
  if (!t) throw new DomainError("NOT_FOUND");
  const inv = await owned(d, t.userId, t.invoiceId);
  return renderInvoiceHtml(inv, await d.invoices.creditNoteOf(inv.id), await sellerFacts(d.settings));
}

async function pdfOf(d: InvoiceDeps, inv: InvoiceRecord): Promise<{ filename: string; data: Buffer }> {
  const data = renderInvoicePdf(inv, await d.invoices.creditNoteOf(inv.id), await sellerFacts(d.settings), { testMode: d.testMode ?? false });
  return { filename: `heymey-receipt-${inv.number.replace(/[^A-Za-z0-9]+/g, "-")}.pdf`, data };
}

/** The receipt as a PDF, for its owner only (not found and not yours look the same). */
export async function invoicePdf(d: InvoiceDeps, userId: string, id: string): Promise<{ filename: string; data: Buffer }> {
  return pdfOf(d, await owned(d, userId, id));
}

/** The same PDF behind a link token, so the phone's browser can download it without a bearer token. */
export async function pdfByToken(d: InvoiceDeps, token: string): Promise<{ filename: string; data: Buffer }> {
  if (!d.linkSecret) throw new DomainError("NOT_FOUND");
  const t = verifyInvoiceToken(d.linkSecret, token, d.clock.now().getTime());
  if (!t) throw new DomainError("NOT_FOUND");
  return pdfOf(d, await owned(d, t.userId, t.invoiceId));
}
