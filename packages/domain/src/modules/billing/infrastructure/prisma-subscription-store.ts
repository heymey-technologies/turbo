import type { PrismaClient } from "@heymey/db";
import type { SubPatch, SubscriptionRow, SubscriptionStore, SubStatus } from "../application/subscriptions.js";

const ENDED = ["cancelled", "completed", "expired"];

const toRow = (r: Omit<SubscriptionRow, "status"> & { status: string }): SubscriptionRow => ({ ...r, status: r.status as SubStatus });

/** Razorpay subscriptions (table `Subscription`) and the plan id cached on `Product`. */
export class PrismaSubscriptionStore implements SubscriptionStore {
  constructor(private readonly prisma: PrismaClient) {}

  async setPlanId(productId: string, planId: string | null) {
    await this.prisma.product.update({ where: { id: productId }, data: { razorpayPlanId: planId } });
  }

  async setPlanFor(productId: string, key: string, planId: string) {
    const p = await this.prisma.product.findUnique({ where: { id: productId }, select: { razorpayPlans: true } });
    const plans = { ...((p?.razorpayPlans as Record<string, string> | null) ?? {}), [key]: planId };
    await this.prisma.product.update({ where: { id: productId }, data: { razorpayPlans: plans } });
  }

  async createSubscription(r: Omit<SubscriptionRow, "id" | "updatedAt">) {
    return toRow(await this.prisma.subscription.create({ data: { ...r, updatedAt: r.createdAt } }));
  }

  async subscription(id: string) {
    const r = await this.prisma.subscription.findUnique({ where: { id } });
    return r ? toRow(r) : null;
  }

  async byRazorpayId(razorpaySubscriptionId: string) {
    const r = await this.prisma.subscription.findUnique({ where: { razorpaySubscriptionId } });
    return r ? toRow(r) : null;
  }

  async subscriptionsOf(userId: string) {
    return (await this.prisma.subscription.findMany({ where: { userId }, orderBy: { createdAt: "desc" }, take: 100 })).map(toRow);
  }

  async updateSubscription(id: string, patch: SubPatch, at: Date) {
    await this.prisma.subscription.update({ where: { id }, data: { ...patch, updatedAt: at } });
  }

  async stale(before: Date, limit: number, createdSince: Date) {
    const oldest = { orderBy: { updatedAt: "asc" as const } };
    const running = await this.prisma.subscription.findMany({ where: { status: { notIn: [...ENDED, "created"] }, updatedAt: { lt: before } }, ...oldest, take: limit });
    if (running.length >= limit) return running.map(toRow);
    const unfinished = await this.prisma.subscription.findMany({
      where: { status: "created", createdAt: { gte: createdSince }, updatedAt: { lt: before } },
      ...oldest,
      take: limit - running.length,
    });
    return [...running, ...unfinished].map(toRow);
  }
}
