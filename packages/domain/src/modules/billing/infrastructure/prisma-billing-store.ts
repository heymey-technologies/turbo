import type { PrismaClient } from "@heymey/db";
import type { BillingStore, EntitlementRow, PurchaseRow, PurchaseStatus } from "../application/payments.js";
import type { ProductDef, ProductKind, ProductPatch } from "../domain/catalogue.js";

type Row = {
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

const toRow = (r: Row): PurchaseRow => ({
  id: r.id,
  userId: r.userId,
  productId: r.productId,
  orderId: r.storeTxnId,
  paymentId: r.paymentId,
  amountPaise: r.amountPaise,
  status: (["pending", "paid", "refunded", "failed"].includes(r.status) ? r.status : "pending") as PurchaseStatus,
  createdAt: r.createdAt,
  paidAt: r.verifiedAt,
});

const json = (v: unknown) => JSON.parse(JSON.stringify(v ?? {})) as object;

/** Razorpay purchases live in `Purchase` (store = razorpay, storeTxnId = Razorpay order id). */
export class PrismaBillingStore implements BillingStore {
  constructor(private readonly prisma: PrismaClient) {}

  async products(): Promise<ProductDef[]> {
    const rows = await this.prisma.product.findMany({ orderBy: [{ sortOrder: "asc" }, { id: "asc" }] });
    return rows.map((p) => ({ ...p, kind: p.kind as ProductKind, razorpayPlans: (p.razorpayPlans as Record<string, string> | null) ?? {} }));
  }

  async updateProduct(id: string, patch: Omit<ProductPatch, "confirm">, by: string, at: Date) {
    await this.prisma.product.update({ where: { id }, data: { ...patch, updatedBy: by, updatedAt: at } });
  }

  async createPending(p: { userId: string; productId: string; orderId: string; amountPaise: number; at: Date }) {
    const r = await this.prisma.purchase.create({
      data: { userId: p.userId, store: "razorpay", productId: p.productId, storeTxnId: p.orderId, status: "pending", amountPaise: p.amountPaise, rawPayload: {}, createdAt: p.at },
    });
    return toRow(r);
  }

  async byOrderId(orderId: string) {
    const r = await this.prisma.purchase.findUnique({ where: { storeTxnId: orderId } });
    return r ? toRow(r) : null;
  }

  async markPaid(orderId: string, paymentId: string, at: Date, raw: unknown) {
    const r = await this.prisma.purchase.updateMany({
      where: { storeTxnId: orderId, status: { in: ["pending", "failed"] } },
      data: { status: "paid", paymentId, verifiedAt: at, rawPayload: json(raw) },
    });
    return r.count > 0;
  }

  async pendingBefore(cutoff: Date, afterId: string | null, limit: number) {
    const rows = await this.prisma.purchase.findMany({
      where: { store: "razorpay", status: "pending", createdAt: { lt: cutoff }, ...(afterId ? { id: { gt: afterId } } : {}) },
      orderBy: { id: "asc" },
      take: limit,
    });
    return rows.map(toRow);
  }

  async markFailed(orderId: string, raw: unknown) {
    await this.prisma.purchase.updateMany({ where: { storeTxnId: orderId, status: "pending" }, data: { status: "failed", rawPayload: json(raw) } });
  }

  async markRefunded(orderId: string, _at: Date, raw: unknown) {
    const r = await this.prisma.purchase.updateMany({ where: { storeTxnId: orderId, status: "paid" }, data: { status: "refunded", rawPayload: json(raw) } });
    return r.count > 0;
  }

  async markRefundedUnpaid(orderId: string, paymentId: string | null, raw: unknown) {
    const r = await this.prisma.purchase.updateMany({
      where: { storeTxnId: orderId, status: { in: ["pending", "failed"] } },
      data: { status: "refunded", paymentId, rawPayload: json(raw) },
    });
    return r.count > 0;
  }

  async purchasesOf(userId: string, limit: number) {
    const rows = await this.prisma.purchase.findMany({ where: { userId }, orderBy: { createdAt: "desc" }, take: limit });
    return rows.map(toRow);
  }

  async entitlementsOf(userId: string): Promise<EntitlementRow[]> {
    const rows = await this.prisma.entitlement.findMany({ where: { userId, kind: { in: ["pro", "exam_pass", "track_addon"] } } });
    return rows.map((e) => ({ kind: e.kind as EntitlementRow["kind"], startsAt: e.startsAt, endsAt: e.endsAt, revokedAt: e.revokedAt, source: e.source }));
  }

  async addEntitlement(e: { userId: string; kind: EntitlementRow["kind"]; startsAt: Date; endsAt: Date; source: string }) {
    await this.prisma.entitlement.create({ data: e });
  }

  async extendEntitlement(source: string, endsAt: Date) {
    await this.prisma.entitlement.updateMany({ where: { source, revokedAt: null, endsAt: { lt: endsAt } }, data: { endsAt } });
  }

  async revokeBySource(source: string, at: Date) {
    await this.prisma.entitlement.updateMany({ where: { source, revokedAt: null }, data: { revokedAt: at } });
  }

  async recent(f: { status: PurchaseStatus | null; limit: number }) {
    const rows = await this.prisma.purchase.findMany({
      where: { store: "razorpay", ...(f.status ? { status: f.status } : {}) },
      orderBy: { createdAt: "desc" },
      take: f.limit,
    });
    // Emails belong to the users module; Desk shows the user id and looks the person up in Support.
    return rows.map((r) => ({ ...toRow(r), email: null }));
  }

  async totals(since: Date) {
    const [all, today] = await Promise.all([
      this.prisma.purchase.aggregate({ where: { store: "razorpay", status: "paid" }, _sum: { amountPaise: true }, _count: true }),
      this.prisma.purchase.aggregate({ where: { store: "razorpay", status: "paid", verifiedAt: { gte: since } }, _sum: { amountPaise: true }, _count: true }),
    ]);
    return { paidPaise: all._sum.amountPaise ?? 0, paidCount: all._count, todayPaise: today._sum.amountPaise ?? 0, todayCount: today._count };
  }
}
