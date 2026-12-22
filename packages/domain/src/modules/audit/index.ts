/**
 * Public API of the `audit` module: append-only audit log of every staff and system action.
 *
 * REFERENCE IMPLEMENTATION of the module pattern every module follows:
 *   domain/          pure rules           (validateAuditEntry)
 *   application/     use cases + ports    (recordAudit, AuditRepository)
 *   infrastructure/  adapters             (PrismaAuditRepository)
 *   index.ts         a factory taking its dependencies and returning a small API object.
 * Apps call `createAuditModule({ prisma })` once in their composition root and pass the result to
 * the modules that declare `audit` in module.json.
 */
import type { Prisma, PrismaClient } from "@heymey/db";
import { recordAudit, type AuditRepository } from "./application/record-audit.js";
import type { AuditEntry } from "./domain/audit-entry.js";
import { PrismaAuditRepository } from "./infrastructure/prisma-audit-repository.js";

export const AuditModule = { name: "audit" } as const;

export type { AuditEntry } from "./domain/audit-entry.js";
export type { AuditRepository } from "./application/record-audit.js";

export interface AuditApi {
  record(entry: AuditEntry): Promise<void>;
  /** Append inside the caller's transaction, so the action and its audit row commit or roll back together (SEC-P2-M1). */
  recordIn(tx: Prisma.TransactionClient, entry: AuditEntry): Promise<void>;
  /** True when this request already wrote an audit row in this process (used by the Desk write safety net). */
  wasRecorded?(requestId: string): boolean;
}

export function createAuditModule(deps: ({ prisma: PrismaClient } | { repository: AuditRepository }) & { ipSalt?: string }): AuditApi {
  const salt = deps.ipSalt;
  const repo = "repository" in deps ? deps.repository : new PrismaAuditRepository(deps.prisma, salt);
  /** Request ids that already have an audit row, so the Desk write safety net does not add a duplicate. */
  const seen = new Set<string>();
  const mark = (e: AuditEntry) => {
    const id = e.actor.requestId;
    if (!id) return;
    seen.add(id);
    if (seen.size > 2000) seen.delete(seen.values().next().value as string);
  };
  return {
    record: async (entry) => {
      await recordAudit(repo, entry);
      mark(entry);
    },
    recordIn: async (tx, entry) => {
      await recordAudit(new PrismaAuditRepository(tx, salt), entry);
      mark(entry);
    },
    wasRecorded: (requestId) => seen.has(requestId),
  };
}

// ---- BOLT-0130 (Admin Desk): read-only search over the append-only log.
import { searchAudit, type AuditFilter, type AuditRow } from "./application/search-audit.js";
export type { AuditFilter, AuditRow } from "./application/search-audit.js";
export { csvCell, csvLine, coarseIpHash, entityOf, severityOf, summarizeUserAgent, type AuditSeverity } from "./domain/audit-meta.js";

export interface AuditReader {
  search(f: AuditFilter): Promise<{ items: AuditRow[]; nextBeforeId: bigint | null }>;
}

export function createAuditReader(deps: { prisma: PrismaClient }): AuditReader {
  return { search: (f) => searchAudit(deps.prisma, f) };
}
