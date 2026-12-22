import type { PrismaClient } from "@heymey/db";
import { DomainError } from "../../../shared/errors.js";
import type { SparksStore } from "./sparks.js";

export class PrismaSparksStore implements SparksStore {
  constructor(private readonly prisma: PrismaClient) {}

  async append(a: { userId: string; delta: number; source: "purchase" | "spend" | "reversal"; reference: string; key: string }) {
    const r = await this.prisma.sparksLedger.createMany({
      data: [{ userId: a.userId, delta: a.delta, source: a.source, reference: a.reference, idempotencyKey: a.key }],
      skipDuplicates: true,
    });
    return r.count > 0;
  }

  async spend(a: { userId: string; amount: number; reference: string; key: string }) {
    return this.prisma.$transaction(async (tx) => {
      // Serialises every spend of one user; the lock is released at commit.
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${a.userId}))`;
      if (await tx.sparksLedger.findFirst({ where: { idempotencyKey: a.key }, select: { userId: true } })) return false;
      const sum = await tx.sparksLedger.aggregate({ where: { userId: a.userId }, _sum: { delta: true } });
      if ((sum._sum.delta ?? 0) < a.amount) throw new DomainError("NOT_ENOUGH_SPARKS");
      const r = await tx.sparksLedger.createMany({
        data: [{ userId: a.userId, delta: -a.amount, source: "spend", reference: a.reference, idempotencyKey: a.key }],
        skipDuplicates: true,
      });
      return r.count > 0;
    });
  }

  async balance(userId: string) {
    const r = await this.prisma.sparksLedger.aggregate({ where: { userId }, _sum: { delta: true } });
    return r._sum.delta ?? 0;
  }

  async spentSince(userId: string, since: Date) {
    return (await this.prisma.sparksLedger.count({ where: { userId, source: "spend", createdAt: { gte: since } } })) > 0;
  }
}
