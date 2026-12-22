import type { PrismaClient } from "@heymey/db";
import type { InvoiceDraft, InvoiceStore } from "../application/invoices.js";
import { creditNoteNumber, invoiceNumber, type CreditNoteRecord, type InvoiceRecord } from "../domain/invoice.js";

type Row = InvoiceRecord & Record<string, unknown>;
/** Only the receipt fields; the legacy tax columns stay in the table. */
const receipt = (r: Row | null): InvoiceRecord | null =>
  r && {
    id: r.id, purchaseId: r.purchaseId, userId: r.userId, fy: r.fy, seq: r.seq, number: r.number, issuedAt: r.issuedAt,
    sellerName: r.sellerName, buyerName: r.buyerName, buyerEmail: r.buyerEmail, title: r.title, totalPaise: r.totalPaise,
    paymentRef: r.paymentRef, paymentMethod: r.paymentMethod ?? null, periodStart: r.periodStart ?? null, periodEnd: r.periodEnd ?? null,
  };
const note = (r: (CreditNoteRecord & Record<string, unknown>) | null): CreditNoteRecord | null =>
  r && { id: r.id, invoiceId: r.invoiceId, fy: r.fy, seq: r.seq, number: r.number, issuedAt: r.issuedAt, totalPaise: r.totalPaise };
/** HeyMey has no GSTIN (2026-12-02): the old tax columns are kept for history and written as empty or zero. */
const NO_TAX = { taxablePaise: 0, cgstPaise: 0, sgstPaise: 0, igstPaise: 0 };
const NO_GST_SELLER = { sellerGstin: "", sellerAddress: "", sellerState: "", buyerState: null, sac: "", gstRatePct: 0 };

const isUnique = (e: unknown) => typeof e === "object" && e !== null && (e as { code?: string }).code === "P2002";

/** Numbers come from DocumentCounter, bumped in the same transaction as the document row: no gaps from failures, no reuse. */
export class PrismaInvoiceStore implements InvoiceStore {
  constructor(private readonly prisma: PrismaClient) {}

  async byPurchase(purchaseId: string): Promise<InvoiceRecord | null> {
    return receipt(await this.prisma.invoice.findUnique({ where: { purchaseId } }));
  }

  async byId(id: string): Promise<InvoiceRecord | null> {
    return receipt(await this.prisma.invoice.findUnique({ where: { id } }));
  }

  async listOf(userId: string, limit: number): Promise<InvoiceRecord[]> {
    const rows = await this.prisma.invoice.findMany({ where: { userId }, orderBy: { issuedAt: "desc" }, take: limit });
    return rows.map((r) => receipt(r) as InvoiceRecord);
  }

  async create(draft: InvoiceDraft): Promise<InvoiceRecord> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const c = await tx.documentCounter.upsert({
          where: { series: `INV-${draft.fy}` },
          create: { series: `INV-${draft.fy}`, last: 1 },
          update: { last: { increment: 1 } },
        });
        return receipt(await tx.invoice.create({ data: { ...draft, ...NO_GST_SELLER, ...NO_TAX, seq: c.last, number: invoiceNumber(draft.fy, c.last) } })) as InvoiceRecord;
      });
    } catch (e) {
      // A parallel webhook won the race: the transaction rolled back (so no number was used) and we return its invoice.
      if (isUnique(e)) {
        const won = await this.byPurchase(draft.purchaseId);
        if (won) return won;
      }
      throw e;
    }
  }

  async creditNoteOf(invoiceId: string): Promise<CreditNoteRecord | null> {
    return note(await this.prisma.creditNote.findUnique({ where: { invoiceId } }));
  }

  async createCreditNote(inv: InvoiceRecord, at: Date): Promise<CreditNoteRecord> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const c = await tx.documentCounter.upsert({
          where: { series: `CN-${inv.fy}` },
          create: { series: `CN-${inv.fy}`, last: 1 },
          update: { last: { increment: 1 } },
        });
        const row = await tx.creditNote.create({
          data: {
            invoiceId: inv.id,
            fy: inv.fy,
            seq: c.last,
            number: creditNoteNumber(inv.fy, c.last),
            issuedAt: at,
            totalPaise: inv.totalPaise,
            ...NO_TAX,
          },
        });
        return note(row) as CreditNoteRecord;
      });
    } catch (e) {
      if (isUnique(e)) {
        const won = await this.creditNoteOf(inv.id);
        if (won) return won;
      }
      throw e;
    }
  }

  async numbersFor(purchaseIds: string[]): Promise<Map<string, string>> {
    if (purchaseIds.length === 0) return new Map();
    const rows = await this.prisma.invoice.findMany({ where: { purchaseId: { in: purchaseIds } }, select: { purchaseId: true, number: true } });
    return new Map(rows.map((r) => [r.purchaseId, r.number]));
  }

  async buyerOf(userId: string) {
    const u = await this.prisma.user.findUnique({ where: { id: userId }, select: { email: true, nickname: true } });
    return { name: u?.nickname ?? null, email: u?.email ?? null };
  }
}
