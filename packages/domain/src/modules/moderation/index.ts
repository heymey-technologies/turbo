/**
 * Public API of the `moderation` module. Reports, cases, sanctions, appeals (BOLT-0129).
 * Export use cases and types only. Never export repositories or Prisma models.
 */
import type { PrismaClient } from "@heymey/db";
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/index.js";
import * as svc from "./application/moderation-service.js";
import { PrismaModerationStore } from "./infrastructure/prisma-moderation-store.js";

export const ModerationModule = { name: "moderation" } as const;

export type { AppealRow, CaseRow, ModAction, ModerationStore, ReportReason, ReportRow, SanctionRow } from "./application/moderation-service.js";
export { ACTIONS, FEED_KINDS, GUIDELINES, isActive, REPORT_REASONS, sanctionFor } from "./application/moderation-service.js";

export interface ModerationApi {
  /** For owning modules (squads chat, help requests): they pass the trusted snapshot and author. */
  fileReport(input: Parameters<svc.ModerationStore["fileReport"]>[0]): Promise<{ caseId: string; isNew: boolean }>;
  activeRestrictions(userId: string): Promise<svc.SanctionRow[]>;
  /** Items of this kind a moderator acted on; the owning module hides them. */
  actionedTargets(kind: string, ids: string[]): Promise<Set<string>>;
  /** Target ids of one kind that are reported and waiting, or hidden by a moderator. For the Desk feed filters. */
  targetsWithStatus(kind: string, status: "waiting" | "actioned"): Promise<string[]>;
  /** Undo a hide so the item shows again. Audited. */
  restoreTarget(actor: Actor, kind: string, id: string, note?: string | null): ReturnType<typeof svc.restoreTarget>;
  mySanctions(userId: string): ReturnType<typeof svc.mySanctions>;
  appeal(userId: string, sanctionId: string, message: string): Promise<svc.AppealRow>;
  summary(): ReturnType<typeof svc.summary>;
  cases(tab: "waiting" | "auto" | "done", offset: number, limit: number, scope?: "all" | "feed"): Promise<{ items: svc.CaseRow[]; total: number }>;
  /** Hide an item a moderator found themselves: files and decides a "hide" case. Audited. */
  staffHide(actor: Actor, input: Parameters<typeof svc.staffHide>[2]): ReturnType<typeof svc.staffHide>;
  caseDetail(id: string): ReturnType<typeof svc.caseDetail>;
  decide(actor: Actor, id: string, input: { action: svc.ModAction; reasonShown?: string | null; internalNote?: string | null }): ReturnType<typeof svc.decideCase>;
  userRecord(userId: string): ReturnType<typeof svc.userRecord>;
  lookupUser(actor: Actor, email: string): Promise<{ userId: string }>;
  lift(actor: Actor, sanctionId: string, note: string | null): Promise<{ lifted: boolean }>;
  appeals(status: string | null, offset: number, limit: number): Promise<{ items: svc.AppealRow[]; total: number }>;
  decideAppeal(actor: Actor, id: string, decision: "uphold" | "overturn", note: string | null): ReturnType<typeof svc.decideAppeal>;
}

export function createModerationModule(
  deps: ({ prisma: PrismaClient } | { store: svc.ModerationStore }) & {
    audit: AuditApi;
    people: svc.ModerationDeps["people"];
    now?: () => Date;
  },
): ModerationApi {
  const d: svc.ModerationDeps = {
    store: "store" in deps ? deps.store : new PrismaModerationStore(deps.prisma),
    audit: deps.audit,
    people: deps.people,
    now: deps.now ?? (() => new Date()),
  };
  return {
    fileReport: (i) => svc.fileReport(d, i),
    activeRestrictions: (u) => svc.activeRestrictions(d, u),
    actionedTargets: (k, ids) => svc.actionedTargets(d, k, ids),
    targetsWithStatus: (k, s) => svc.targetsWithStatus(d, k, s),
    restoreTarget: (a, k, id, n) => svc.restoreTarget(d, a, k, id, n),
    mySanctions: (u) => svc.mySanctions(d, u),
    appeal: (u, s, m) => svc.appealSanction(d, u, s, m),
    summary: () => svc.summary(d),
    cases: (t, o, l, s) => svc.listCases(d, t, o, l, s),
    staffHide: (a, i) => svc.staffHide(d, a, i),
    caseDetail: (id) => svc.caseDetail(d, id),
    decide: (a, id, i) => svc.decideCase(d, a, id, i),
    userRecord: (u) => svc.userRecord(d, u),
    lookupUser: (a, e) => svc.lookupUser(d, a, e),
    lift: (a, id, n) => svc.liftSanction(d, a, id, n),
    appeals: (s, o, l) => svc.listAppeals(d, s, o, l),
    decideAppeal: (a, id, dec, n) => svc.decideAppeal(d, a, id, dec, n),
  };
}
