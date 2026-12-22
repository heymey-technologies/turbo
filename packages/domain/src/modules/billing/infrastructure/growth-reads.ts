import type { PrismaClient } from "@heymey/db";

/** Desk Growth (aggregate only): paid, verified Pro orders per IST day (by verification time) since `since`. */
export function proPurchasesPerDay(prisma: PrismaClient, since: Date): Promise<{ day: string; n: number }[]> {
  return prisma.$queryRaw<{ day: string; n: number }[]>`
    SELECT to_char("verifiedAt" + interval '330 minutes', 'YYYY-MM-DD') AS day, count(*)::int AS n
    FROM "Purchase"
    WHERE "verifiedAt" >= ${since} AND status = 'paid' AND left("productId", 4) = 'pro_'
    GROUP BY 1`;
}
