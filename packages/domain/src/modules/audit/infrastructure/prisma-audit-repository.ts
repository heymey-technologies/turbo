import type { Prisma, PrismaClient } from "@heymey/db";
import type { AuditRepository } from "../application/record-audit.js";
import type { AuditEntry } from "../domain/audit-entry.js";
import { coarseIpHash, entityOf, severityOf, summarizeUserAgent } from "../domain/audit-meta.js";

const json = (v: unknown) => (v === undefined ? undefined : (JSON.parse(JSON.stringify(v)) as object));

export class PrismaAuditRepository implements AuditRepository {
  constructor(
    private readonly prisma: PrismaClient | Prisma.TransactionClient,
    private readonly ipSalt = "heymey-audit",
  ) {}

  async append(entry: AuditEntry): Promise<void> {
    const entity = entityOf(entry.target);
    await this.prisma.auditLog.create({
      data: {
        actorId: entry.actor.userId,
        actorRole: entry.actor.role,
        action: entry.action,
        target: entry.target ?? null,
        before: json(entry.before),
        after: json(entry.after),
        // The raw address is not kept: only a coarse, salted hash and a browser summary.
        ip: null,
        ipHash: coarseIpHash(entry.actor.ip, this.ipSalt),
        userAgent: summarizeUserAgent(entry.actor.userAgent),
        severity: severityOf(entry.action),
        entityType: entity.entityType,
        entityId: entity.entityId,
        requestId: entry.actor.requestId ?? null,
      },
    });
  }
}
