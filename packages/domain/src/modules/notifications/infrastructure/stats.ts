import type { PrismaClient } from "@heymey/db";

/**
 * Desk Growth: per template, nudges and alerts that went out since `sinceDay` (IST, YYYY-MM-DD) and how many were opened.
 * Aggregates only: no user ids leave this function.
 */
export async function notificationOpenStats(prisma: PrismaClient, sinceDay: string): Promise<{ templateKey: string; sent: number; opened: number }[]> {
  const rows = await prisma.$queryRaw<{ templateKey: string; sent: bigint; opened: bigint }[]>`
    SELECT split_part("templateKey", ':', 1) AS "templateKey",
           count(*) FILTER (WHERE status = 'sent') AS sent,
           count(*) FILTER (WHERE "openedAt" IS NOT NULL) AS opened
    FROM "SendLog"
    WHERE "istDay" >= ${sinceDay}
    GROUP BY 1
    ORDER BY 2 DESC
    LIMIT 50`;
  return rows.map((r) => ({ templateKey: r.templateKey, sent: Number(r.sent), opened: Number(r.opened) }));
}
