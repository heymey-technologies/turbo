import type { PrismaClient } from "@heymey/db";
import type { CosmeticItemRow } from "../domain/cosmetics.js";
import type { CosmeticStore, DeskFilter, SparksEntry, SparksTotals } from "./cosmetics.js";

/** The catalogue, ownership and equipped items over the economy-owned tables, plus read-only Sparks reports. */
export class PrismaCosmeticStore implements CosmeticStore {
  constructor(private readonly prisma: PrismaClient) {}

  all(): Promise<CosmeticItemRow[]> {
    return this.prisma.cosmeticItem.findMany();
  }

  get(key: string): Promise<CosmeticItemRow | null> {
    return this.prisma.cosmeticItem.findUnique({ where: { key } });
  }

  upsert(row: Omit<CosmeticItemRow, "updatedAt">): Promise<CosmeticItemRow> {
    const { key, ...rest } = row;
    return this.prisma.cosmeticItem.upsert({ where: { key }, create: row, update: rest });
  }

  async desk(f: DeskFilter): Promise<{ items: CosmeticItemRow[]; total: number }> {
    const where = {
      ...(f.kind ? { kind: f.kind } : {}),
      ...(f.rule ? { unlockRule: f.rule } : {}),
      ...(f.active === undefined ? {} : { active: f.active }),
      ...(f.q ? { OR: [{ name: { contains: f.q, mode: "insensitive" as const } }, { key: { contains: f.q.toLowerCase() } }] } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.cosmeticItem.findMany({
        where,
        orderBy: [{ kind: "asc" }, { sortOrder: "asc" }, { key: "asc" }],
        skip: (f.page - 1) * f.pageSize,
        take: f.pageSize,
      }),
      this.prisma.cosmeticItem.count({ where }),
    ]);
    return { items, total };
  }

  async ownerCounts(keys: string[]): Promise<Map<string, number>> {
    if (keys.length === 0) return new Map();
    const rows = await this.prisma.userCosmetic.groupBy({ by: ["itemKey"], where: { itemKey: { in: keys } }, _count: { _all: true } });
    return new Map(rows.map((r) => [r.itemKey, r._count._all]));
  }

  async bought(userId: string): Promise<string[]> {
    return (await this.prisma.userCosmetic.findMany({ where: { userId }, select: { itemKey: true } })).map((r) => r.itemKey);
  }

  async grant(userId: string, itemKey: string, source: "points" | "sparks"): Promise<boolean> {
    const r = await this.prisma.userCosmetic.createMany({ data: [{ userId, itemKey, source }], skipDuplicates: true });
    return r.count === 1;
  }

  async equipped(userId: string): Promise<Record<string, string>> {
    const rows = await this.prisma.userEquipped.findMany({ where: { userId } });
    return Object.fromEntries(rows.map((r) => [r.kind, r.itemKey]));
  }

  async setEquipped(userId: string, kind: string, itemKey: string | null): Promise<void> {
    if (itemKey === null) {
      await this.prisma.userEquipped.deleteMany({ where: { userId, kind } });
      return;
    }
    await this.prisma.userEquipped.upsert({
      where: { userId_kind: { userId, kind } },
      create: { userId, kind, itemKey },
      update: { itemKey },
    });
  }

  async sparksTotals(now: Date): Promise<SparksTotals> {
    const since = new Date(now.getTime() - 30 * 86_400_000);
    const sum = async (where: object) => (await this.prisma.sparksLedger.aggregate({ where, _sum: { delta: true } }))._sum.delta ?? 0;
    const [sold, spent, reversed, outstanding, sold30, spent30, holders, top] = await Promise.all([
      sum({ source: "purchase" }),
      sum({ source: "spend" }),
      sum({ source: "reversal" }),
      sum({}),
      sum({ source: "purchase", createdAt: { gte: since } }),
      sum({ source: "spend", createdAt: { gte: since } }),
      this.prisma.$queryRaw<{ n: number }[]>`
        SELECT COUNT(*)::int AS n FROM (SELECT "userId" FROM "SparksLedger" GROUP BY "userId" HAVING SUM("delta") > 0) h`,
      this.prisma.$queryRaw<{ reference: string; spent: number; buyers: number }[]>`
        SELECT "reference", (-SUM("delta"))::int AS spent, COUNT(DISTINCT "userId")::int AS buyers
        FROM "SparksLedger" WHERE "source" = 'spend' GROUP BY "reference" ORDER BY spent DESC LIMIT 10`,
    ]);
    return {
      sold,
      spent: -spent,
      reversed: -reversed,
      outstanding,
      holders: holders[0]?.n ?? 0,
      last30Days: { sold: sold30, spent: -spent30 },
      topItems: top.map((t) => ({ key: t.reference, sparksSpent: t.spent, buyers: t.buyers })),
    };
  }

  async sparksLedger(userId: string, limit: number): Promise<SparksEntry[]> {
    const rows = await this.prisma.sparksLedger.findMany({ where: { userId }, orderBy: { createdAt: "desc" }, take: limit });
    return rows.map((r) => ({ id: String(r.id), delta: r.delta, source: r.source, reference: r.reference, at: r.createdAt }));
  }
}
