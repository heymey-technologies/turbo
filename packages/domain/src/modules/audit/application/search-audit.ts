import type { Prisma, PrismaClient } from "@heymey/db";

/** Admin Desk audit log. Read-only: the log is append-only and nothing here can change it. */
export interface AuditFilter {
  action?: string | undefined;
  actorId?: string | undefined;
  target?: string | undefined;
  entityType?: string | undefined;
  severity?: string | undefined;
  /** Free text over the action, the target and the request id. */
  q?: string | undefined;
  from?: Date | undefined;
  to?: Date | undefined;
  /** Rows with id below this (newest first paging). */
  beforeId?: bigint | undefined;
  limit: number;
}

export interface AuditRow {
  id: bigint;
  at: Date;
  actorId: string | null;
  actorRole: string;
  action: string;
  target: string | null;
  before: unknown;
  after: unknown;
  severity: string;
  ipHash: string | null;
  userAgent: string | null;
  entityType: string | null;
  entityId: string | null;
  requestId: string | null;
}

const SELECT = {
  id: true, at: true, actorId: true, actorRole: true, action: true, target: true, before: true, after: true,
  severity: true, ipHash: true, userAgent: true, entityType: true, entityId: true, requestId: true,
} as const;

export function auditWhere(f: AuditFilter): Prisma.AuditLogWhereInput {
  const q = f.q?.trim();
  return {
    ...(f.action ? { action: { startsWith: f.action } } : {}),
    ...(f.actorId ? { actorId: f.actorId } : {}),
    ...(f.target ? { target: { startsWith: f.target } } : {}),
    ...(f.entityType ? { entityType: f.entityType } : {}),
    ...(f.severity ? { severity: f.severity } : {}),
    ...(q ? { OR: [{ action: { contains: q, mode: "insensitive" as const } }, { target: { contains: q, mode: "insensitive" as const } }, { requestId: q }] } : {}),
    ...(f.from || f.to ? { at: { ...(f.from ? { gte: f.from } : {}), ...(f.to ? { lte: f.to } : {}) } } : {}),
    ...(f.beforeId ? { id: { lt: f.beforeId } } : {}),
  };
}

export async function searchAudit(prisma: PrismaClient, f: AuditFilter): Promise<{ items: AuditRow[]; nextBeforeId: bigint | null }> {
  const rows = await prisma.auditLog.findMany({ where: auditWhere(f), orderBy: { id: "desc" }, take: f.limit + 1, select: SELECT });
  const items = rows.slice(0, f.limit);
  return { items, nextBeforeId: rows.length > f.limit ? (items.at(-1)?.id ?? null) : null };
}
