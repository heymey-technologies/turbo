import type { PrismaClient } from "@heymey/db";
import type { AttentionRow, FinanceDetail, FinanceListFilter, FinancePaymentRow, FinanceStore, ReconcileInput, RefundReason } from "../application/finance-desk.js";

const DAY_MS = 24 * 3600 * 1000;

type PurchaseWith = {
  id: string;
  userId: string;
  productId: string;
  storeTxnId: string;
  paymentId: string | null;
  amountPaise: number | null;
  status: string;
  createdAt: Date;
  verifiedAt: Date | null;
};

/** Prisma adapter for Desk Finance. Reads Purchase, Product, Invoice, Entitlement, Subscription and Refund (all billing-owned). */
export class PrismaFinanceStore implements FinanceStore {
  constructor(private readonly prisma: PrismaClient) {}

  private async decorate(rows: PurchaseWith[]): Promise<FinancePaymentRow[]> {
    if (!rows.length) return [];
    const ids = rows.map((r) => r.id);
    const [products, users, invoices, refunds] = await Promise.all([
      this.prisma.product.findMany({ where: { id: { in: [...new Set(rows.map((r) => r.productId))] } }, select: { id: true, title: true, kind: true } }),
      this.prisma.user.findMany({ where: { id: { in: [...new Set(rows.map((r) => r.userId))] } }, select: { id: true, email: true } }),
      this.prisma.invoice.findMany({ where: { purchaseId: { in: ids } }, select: { purchaseId: true, number: true } }),
      this.prisma.refund.findMany({ where: { purchaseId: { in: ids }, status: { not: "failed" } }, select: { purchaseId: true, amountPaise: true } }),
    ]);
    const product = new Map(products.map((p) => [p.id, p]));
    const email = new Map(users.map((u) => [u.id, u.email]));
    const inv = new Map(invoices.map((i) => [i.purchaseId, i.number]));
    const refunded = new Map<string, number>();
    for (const r of refunds) refunded.set(r.purchaseId, (refunded.get(r.purchaseId) ?? 0) + r.amountPaise);
    return rows.map((r) => ({
      id: r.id,
      userId: r.userId,
      email: email.get(r.userId) ?? null,
      productId: r.productId,
      productTitle: product.get(r.productId)?.title ?? r.productId,
      productKind: product.get(r.productId)?.kind ?? "unknown",
      orderId: r.storeTxnId,
      paymentId: r.paymentId,
      amountPaise: r.amountPaise,
      status: r.status,
      createdAt: r.createdAt,
      paidAt: r.verifiedAt,
      invoiceNumber: inv.get(r.id) ?? null,
      refundedPaise: refunded.get(r.id) ?? (r.status === "refunded" ? (r.amountPaise ?? 0) : 0),
    }));
  }

  async list(f: FinanceListFilter): Promise<FinancePaymentRow[]> {
    const rows = await this.prisma.purchase.findMany({
      where: {
        store: "razorpay",
        ...(f.status ? { status: f.status } : {}),
        ...(f.plan ? { productId: { startsWith: f.plan } } : {}),
        ...(f.from || f.to ? { createdAt: { ...(f.from ? { gte: f.from } : {}), ...(f.to ? { lte: f.to } : {}) } } : {}),
        ...(f.before ? { id: { lt: f.before } } : {}),
      },
      orderBy: { id: "desc" },
      take: f.limit + 1,
    });
    return this.decorate(rows);
  }

  async detail(purchaseId: string): Promise<FinanceDetail | null> {
    const p = await this.prisma.purchase.findUnique({ where: { id: purchaseId } });
    if (!p || p.store !== "razorpay") return null;
    const [[payment], invoice, ent, refunds, sub] = await Promise.all([
      this.decorate([p]),
      this.prisma.invoice.findUnique({ where: { purchaseId } }),
      this.prisma.entitlement.findFirst({ where: { source: p.storeTxnId }, orderBy: { startsAt: "desc" } }),
      this.prisma.refund.findMany({ where: { purchaseId }, orderBy: { createdAt: "desc" } }),
      p.storeTxnId.startsWith("sub:")
        ? this.prisma.subscription.findFirst({ where: { userId: p.userId, productId: p.productId }, orderBy: { createdAt: "desc" } })
        : Promise.resolve(null),
    ]);
    if (!payment) return null;
    return {
      payment,
      invoice: invoice
        ? { id: invoice.id, number: invoice.number, totalPaise: invoice.totalPaise }
        : null,
      entitlement: ent ? { kind: String(ent.kind), startsAt: ent.startsAt, endsAt: ent.endsAt, revokedAt: ent.revokedAt } : null,
      subscription: sub ? { razorpaySubscriptionId: sub.razorpaySubscriptionId, status: sub.status } : null,
      refunds: refunds.map((r) => ({
        id: r.id,
        amountPaise: r.amountPaise,
        reason: r.reason,
        note: r.note,
        status: r.status,
        razorpayRefundId: r.razorpayRefundId,
        error: r.error,
        createdAt: r.createdAt,
      })),
    };
  }

  async paidBetween(from: Date, to: Date): Promise<FinancePaymentRow[]> {
    const rows = await this.prisma.purchase.findMany({
      where: { store: "razorpay", status: { in: ["paid", "refunded"] }, verifiedAt: { gte: from, lte: to } },
      orderBy: { id: "desc" },
      take: 20000,
    });
    return this.decorate(rows);
  }

  async attention(now: Date): Promise<AttentionRow[]> {
    const stuckBefore = new Date(now.getTime() - 30 * 60 * 1000);
    const failedSince = new Date(now.getTime() - 7 * DAY_MS);
    const [pending, failed, refundFailed] = await Promise.all([
      this.prisma.purchase.findMany({ where: { store: "razorpay", status: "pending", createdAt: { lt: stuckBefore } }, orderBy: { createdAt: "asc" }, take: 50 }),
      this.prisma.purchase.findMany({ where: { store: "razorpay", status: "failed", createdAt: { gte: failedSince } }, orderBy: { createdAt: "desc" }, take: 50 }),
      this.prisma.refund.findMany({ where: { status: "failed", createdAt: { gte: failedSince } }, orderBy: { createdAt: "desc" }, take: 50 }),
    ]);
    const titles = new Map((await this.prisma.product.findMany({ select: { id: true, title: true } })).map((p) => [p.id, p.title]));
    const out: AttentionRow[] = [
      ...pending.map((p) => ({ kind: "pending_stuck" as const, purchaseId: p.id, title: titles.get(p.productId) ?? p.productId, amountPaise: p.amountPaise, at: p.createdAt })),
      ...failed.map((p) => ({ kind: "failed_recent" as const, purchaseId: p.id, title: titles.get(p.productId) ?? p.productId, amountPaise: p.amountPaise, at: p.createdAt })),
      ...refundFailed.map((r) => ({ kind: "refund_failed" as const, purchaseId: r.purchaseId, title: "Refund not accepted by Razorpay", amountPaise: r.amountPaise, at: r.createdAt })),
    ];
    return out;
  }

  async addRefund(r: { purchaseId: string; amountPaise: number; reason: RefundReason; note: string; requestedBy: string; at: Date }): Promise<string> {
    const row = await this.prisma.refund.create({
      data: { purchaseId: r.purchaseId, amountPaise: r.amountPaise, reason: r.reason, note: r.note, requestedBy: r.requestedBy, createdAt: r.at },
      select: { id: true },
    });
    return row.id;
  }

  async refundedPaise(purchaseId: string): Promise<number> {
    const r = await this.prisma.refund.aggregate({ where: { purchaseId, status: { not: "failed" } }, _sum: { amountPaise: true } });
    return r._sum.amountPaise ?? 0;
  }

  async finishRefund(id: string, r: { status: "processed" | "failed"; razorpayRefundId: string | null; error: string | null }): Promise<void> {
    await this.prisma.refund.update({ where: { id }, data: r });
  }

  async reconcileRows(from: Date, to: Date): Promise<ReconcileInput[]> {
    const rows = await this.prisma.purchase.findMany({ where: { store: "razorpay", createdAt: { gte: from, lte: to } }, orderBy: { id: "desc" }, take: 20000 });
    if (!rows.length) return [];
    const [products, ents, refunds] = await Promise.all([
      this.prisma.product.findMany({ select: { id: true, kind: true } }),
      this.prisma.entitlement.findMany({ where: { source: { in: rows.map((r) => r.storeTxnId) } }, select: { source: true, revokedAt: true } }),
      this.prisma.refund.findMany({ where: { purchaseId: { in: rows.map((r) => r.id) }, status: { not: "failed" } }, select: { purchaseId: true, amountPaise: true } }),
    ]);
    const kind = new Map(products.map((p) => [p.id, p.kind]));
    const ent = new Map(ents.map((e) => [e.source, e]));
    const refunded = new Map<string, number>();
    for (const r of refunds) refunded.set(r.purchaseId, (refunded.get(r.purchaseId) ?? 0) + r.amountPaise);
    return rows.map((r) => ({
      purchaseId: r.id,
      status: r.status,
      productKind: kind.get(r.productId) ?? "unknown",
      orderId: r.storeTxnId,
      hasEntitlement: ent.has(r.storeTxnId),
      entitlementRevoked: ent.get(r.storeTxnId)?.revokedAt != null,
      amountPaise: r.amountPaise,
      refundedPaise: refunded.get(r.id) ?? 0,
      createdAt: r.createdAt,
    }));
  }
}
