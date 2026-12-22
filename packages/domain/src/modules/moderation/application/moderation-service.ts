/**
 * Moderation (BOLT-0129): reports become cases; a human moderator decides; sanctions are time-boxed and appealable.
 * Every decision, lift and appeal outcome is audited. The reason shown to the user must come from the Community
 * Guidelines list. Self-harm reports are flagged first (helpline + human follow-up). AI may pre-sort later, never decide.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export const REPORT_REASONS = ["harassment", "spam", "hate", "self_harm", "cheating", "other"] as const;
export type ReportReason = (typeof REPORT_REASONS)[number];

export const ACTIONS = ["dismiss", "hide", "warn", "mute_24h", "mute_7d", "remove_from_squad", "suspend"] as const;
export type ModAction = (typeof ACTIONS)[number];

/** Reasons a user may be shown, matching heymey.app/community-guidelines. */
export const GUIDELINES = [
  "Be kind: no insults, bullying or harassment.",
  "No hate speech or attacks on any community.",
  "No spam, ads or links to other apps or groups.",
  "No sharing of exam papers, answers or cheating help during a live test.",
  "No personal details: phone numbers, addresses or social media handles.",
  "Keep it about studying: no off-topic or adult content.",
] as const;

export interface CaseRow {
  id: string;
  targetKind: string;
  targetId: string;
  targetUserId: string | null;
  snapshot: string;
  context: unknown;
  squadName: string | null;
  status: string;
  autoFlagged: boolean;
  reporterCount: number;
  action: string | null;
  reasonShown: string | null;
  internalNote: string | null;
  decidedBy: string | null;
  decidedAt: Date | null;
  createdAt: Date;
  reasons: string[];
}

export interface ReportRow {
  reason: string;
  note: string | null;
  createdAt: Date;
  automatic: boolean;
}

export interface SanctionRow {
  id: string;
  userId: string;
  kind: string;
  reason: string;
  until: Date | null;
  caseId: string | null;
  createdAt: Date;
  liftedAt: Date | null;
}

export interface AppealRow {
  id: string;
  sanctionId: string;
  userId: string;
  message: string;
  status: string;
  note: string | null;
  decidedAt: Date | null;
  createdAt: Date;
}

export interface ModerationStore {
  fileReport(input: {
    targetKind: string;
    targetId: string;
    targetUserId: string | null;
    snapshot: string;
    context: unknown;
    squadName: string | null;
    reporterId: string | null;
    reason: string;
    note: string | null;
    autoFlagged: boolean;
  }): Promise<{ caseId: string; isNew: boolean }>;
  counts(dayStart: Date): Promise<{ waiting: number; autoFlagged: number; actionedToday: number; appealsOpen: number }>;
  /** `kinds` limits the queue to these target kinds (e.g. the feed's post and post_comment). */
  cases(tab: "waiting" | "auto" | "done", offset: number, limit: number, kinds?: readonly string[] | null): Promise<{ items: CaseRow[]; total: number }>;
  case(id: string): Promise<CaseRow | null>;
  reports(caseId: string): Promise<ReportRow[]>;
  casesForUser(userId: string): Promise<CaseRow[]>;
  decide(id: string, d: { status: string; action: ModAction; reasonShown: string | null; internalNote: string | null; by: string | null; at: Date }): Promise<boolean>;
  addSanction(s: Omit<SanctionRow, "id" | "liftedAt"> & { createdBy: string | null }): Promise<SanctionRow>;
  sanction(id: string): Promise<SanctionRow | null>;
  sanctionsForUser(userId: string): Promise<SanctionRow[]>;
  liftSanction(id: string, by: string | null, at: Date): Promise<boolean>;
  appeals(status: string | null, offset: number, limit: number): Promise<{ items: AppealRow[]; total: number }>;
  appeal(id: string): Promise<AppealRow | null>;
  appealsForUser(userId: string): Promise<AppealRow[]>;
  createAppeal(a: { sanctionId: string; userId: string; message: string; at: Date }): Promise<AppealRow | null>;
  decideAppeal(id: string, status: "upheld" | "overturned", by: string | null, note: string | null, at: Date): Promise<boolean>;
  /** Target ids of one kind whose case ended in an action other than dismiss. */
  actionedTargets(kind: string, ids: string[]): Promise<string[]>;
  /** Every target id of one kind whose case has this status (waiting = reported and undecided, actioned = hidden). Capped. */
  targetsWithStatus(kind: string, status: "waiting" | "actioned", cap: number): Promise<string[]>;
  /** Moves an actioned case back to dismissed so the item shows again. False when there was no actioned case. */
  restoreTarget(kind: string, id: string, by: string | null, at: Date, note: string | null): Promise<boolean>;
}

export interface ModerationDeps {
  store: ModerationStore;
  audit: AuditApi;
  people: { person(userId: string): Promise<{ displayName: string | null; joinedAt: Date | null } | null>; idForEmail(email: string): Promise<string | null> };
  now: () => Date;
}

const HOUR = 3600 * 1000;

/** The sanction an action creates, or null (dismiss, hide). */
export function sanctionFor(action: ModAction, at: Date): { kind: string; until: Date | null } | null {
  switch (action) {
    case "warn":
      return { kind: "warn", until: null };
    case "mute_24h":
      return { kind: "mute", until: new Date(at.getTime() + 24 * HOUR) };
    case "mute_7d":
      return { kind: "mute", until: new Date(at.getTime() + 7 * 24 * HOUR) };
    case "remove_from_squad":
      return { kind: "remove_from_squad", until: null };
    case "suspend":
      return { kind: "suspend", until: new Date(at.getTime() + 30 * 24 * HOUR) };
    default:
      return null;
  }
}

/** Active = not lifted and not expired. Warnings and squad removals are records, not ongoing limits. */
export function isActive(s: SanctionRow, at: Date): boolean {
  if (s.liftedAt) return false;
  if (s.kind === "warn" || s.kind === "remove_from_squad") return false;
  return s.until === null || s.until > at;
}

// ------------------------------------------------------------------ used by owning modules (squads chat, help requests)

/** Files a report. Called by the module that owns the content, which supplies the trusted snapshot and author. */
export async function fileReport(d: ModerationDeps, input: Parameters<ModerationStore["fileReport"]>[0]) {
  if (!(REPORT_REASONS as readonly string[]).includes(input.reason)) throw new DomainError("VALIDATION_FAILED", { field: "reason" });
  const r = await d.store.fileReport({ ...input, autoFlagged: input.autoFlagged || input.reason === "self_harm" });
  return r;
}

/** Current limits on a user, for the owning modules to enforce (e.g. a muted user cannot post in squad chat). */
export async function activeRestrictions(d: ModerationDeps, userId: string) {
  const at = d.now();
  return (await d.store.sanctionsForUser(userId)).filter((s) => isActive(s, at));
}

// ------------------------------------------------------------------ aspirant

export async function mySanctions(d: ModerationDeps, userId: string) {
  const [sanctions, appeals] = await Promise.all([d.store.sanctionsForUser(userId), d.store.appealsForUser(userId)]);
  const at = d.now();
  return sanctions.map((s) => ({ ...s, active: isActive(s, at), appeal: appeals.find((a) => a.sanctionId === s.id) ?? null }));
}

export async function appealSanction(d: ModerationDeps, userId: string, sanctionId: string, message: string) {
  const s = await d.store.sanction(sanctionId);
  if (!s || s.userId !== userId) throw new DomainError("NOT_FOUND");
  if (message.trim().length < 10) throw new DomainError("VALIDATION_FAILED", { field: "message" });
  const a = await d.store.createAppeal({ sanctionId, userId, message: message.trim(), at: d.now() });
  if (!a) throw new DomainError("APPEAL_EXISTS");
  return a;
}

// ------------------------------------------------------------------ Desk

export async function summary(d: ModerationDeps) {
  const now = d.now();
  // Midnight India time.
  const ist = new Date(now.getTime() + 5.5 * HOUR);
  const dayStart = new Date(Date.UTC(ist.getUTCFullYear(), ist.getUTCMonth(), ist.getUTCDate()) - 5.5 * HOUR);
  return d.store.counts(dayStart);
}

/** Target kinds filed by the learners' feed. */
export const FEED_KINDS = ["post", "post_comment"] as const;

export function listCases(d: ModerationDeps, tab: "waiting" | "auto" | "done", offset: number, limit: number, scope: "all" | "feed" = "all") {
  return d.store.cases(tab, offset, limit, scope === "feed" ? FEED_KINDS : null);
}

export async function caseDetail(d: ModerationDeps, id: string) {
  const c = await d.store.case(id);
  if (!c) throw new DomainError("CASE_NOT_FOUND");
  const [reports, history] = await Promise.all([
    d.store.reports(id),
    c.targetUserId ? d.store.casesForUser(c.targetUserId) : Promise.resolve([]),
  ]);
  const author = c.targetUserId ? await d.people.person(c.targetUserId) : null;
  return {
    case: c,
    reports,
    authorName: author?.displayName ?? "Aspirant",
    previous: history.filter((h) => h.id !== id),
  };
}

export async function decideCase(
  d: ModerationDeps,
  actor: Actor,
  id: string,
  input: { action: ModAction; reasonShown?: string | null; internalNote?: string | null },
) {
  const c = await d.store.case(id);
  if (!c) throw new DomainError("CASE_NOT_FOUND");
  if (c.status !== "waiting") throw new DomainError("CASE_ALREADY_DECIDED");
  const reason = input.reasonShown?.trim() || null;
  if (input.action !== "dismiss" && (!reason || !(GUIDELINES as readonly string[]).includes(reason))) {
    throw new DomainError("MODERATION_REASON_REQUIRED");
  }
  const at = d.now();
  const ok = await d.store.decide(id, {
    status: input.action === "dismiss" ? "dismissed" : "actioned",
    action: input.action,
    reasonShown: reason,
    internalNote: input.internalNote?.trim() || null,
    by: actor.userId,
    at,
  });
  if (!ok) throw new DomainError("CASE_ALREADY_DECIDED");
  const s = sanctionFor(input.action, at);
  let sanction: SanctionRow | null = null;
  if (s && c.targetUserId && reason) {
    sanction = await d.store.addSanction({ userId: c.targetUserId, kind: s.kind, reason, until: s.until, caseId: id, createdAt: at, createdBy: actor.userId });
  }
  await d.audit.record({ actor, action: `moderation.${input.action}`, target: `case:${id}`, after: { sanctionId: sanction?.id ?? null } });
  return { id, status: input.action === "dismiss" ? "dismissed" : "actioned", sanction };
}

export async function userRecord(d: ModerationDeps, userId: string) {
  const person = await d.people.person(userId);
  if (!person) throw new DomainError("USER_NOT_FOUND");
  const at = d.now();
  const [cases, sanctions, appeals] = await Promise.all([
    d.store.casesForUser(userId),
    d.store.sanctionsForUser(userId),
    d.store.appealsForUser(userId),
  ]);
  return {
    user: { id: userId, displayName: person.displayName ?? "Aspirant", joinedAt: person.joinedAt },
    cases,
    sanctions: sanctions.map((s) => ({ ...s, active: isActive(s, at) })),
    appeals,
  };
}

export async function lookupUser(d: ModerationDeps, actor: Actor, email: string) {
  const id = await d.people.idForEmail(email.trim().toLowerCase());
  await d.audit.record({ actor, action: "moderation.lookup_user", target: id ? `user:${id}` : "user:none" });
  if (!id) throw new DomainError("USER_NOT_FOUND");
  return { userId: id };
}

export async function liftSanction(d: ModerationDeps, actor: Actor, id: string, note: string | null) {
  if (!(await d.store.liftSanction(id, actor.userId, d.now()))) throw new DomainError("NOT_FOUND");
  await d.audit.record({ actor, action: "moderation.lift", target: `sanction:${id}`, after: { note } });
  return { lifted: true };
}

export function listAppeals(d: ModerationDeps, status: string | null, offset: number, limit: number) {
  return d.store.appeals(status, offset, limit);
}

/** Overturn lifts the sanction. The moderator who imposed it should not decide its appeal: enforced here. */
export async function decideAppeal(d: ModerationDeps, actor: Actor, id: string, decision: "uphold" | "overturn", note: string | null) {
  const a = await d.store.appeal(id);
  if (!a) throw new DomainError("NOT_FOUND");
  if (a.status !== "open") throw new DomainError("CASE_ALREADY_DECIDED");
  const s = await d.store.sanction(a.sanctionId);
  if (s?.caseId) {
    const c = await d.store.case(s.caseId);
    if (c?.decidedBy && c.decidedBy === actor.userId) throw new DomainError("APPEAL_SAME_MODERATOR");
  }
  const at = d.now();
  if (!(await d.store.decideAppeal(id, decision === "uphold" ? "upheld" : "overturned", actor.userId, note, at))) {
    throw new DomainError("CASE_ALREADY_DECIDED");
  }
  if (decision === "overturn") await d.store.liftSanction(a.sanctionId, actor.userId, at);
  await d.audit.record({ actor, action: `moderation.appeal_${decision}`, target: `appeal:${id}`, after: { note } });
  return { id, status: decision === "uphold" ? "upheld" : "overturned" };
}

/** For owning modules: which of these items a moderator acted on (they hide them). */
export async function actionedTargets(d: ModerationDeps, kind: string, ids: string[]) {
  return new Set(ids.length ? await d.store.actionedTargets(kind, ids) : []);
}

/**
 * A moderator hides an item they found themselves (the Desk feed view), without waiting for a learner report.
 * It takes the same path as a report: a case is filed with no reporter and decided as "hide", so the owning
 * module hides the item through actionedTargets, the author sees the guideline reason, and the decision is audited.
 * The owning module supplies the trusted snapshot and author.
 */
export async function staffHide(
  d: ModerationDeps,
  actor: Actor,
  input: { targetKind: string; targetId: string; targetUserId: string | null; snapshot: string; reasonShown: string; internalNote?: string | null },
) {
  const reason = input.reasonShown.trim();
  if (!(GUIDELINES as readonly string[]).includes(reason)) throw new DomainError("MODERATION_REASON_REQUIRED");
  if ((await actionedTargets(d, input.targetKind, [input.targetId])).has(input.targetId)) throw new DomainError("CASE_ALREADY_DECIDED");
  const filed = await d.store.fileReport({
    targetKind: input.targetKind,
    targetId: input.targetId,
    targetUserId: input.targetUserId,
    snapshot: input.snapshot,
    context: null,
    squadName: null,
    reporterId: null,
    reason: "other",
    note: "Hidden by a moderator from the Desk feed",
    autoFlagged: false,
  });
  return decideCase(d, actor, filed.caseId, {
    action: "hide",
    reasonShown: reason,
    internalNote: input.internalNote?.trim() || "Hidden from the Desk feed",
  });
}

/** Posts a moderator can filter the Desk feed by: ids of one kind in a case state. */
export async function targetsWithStatus(d: ModerationDeps, kind: string, status: "waiting" | "actioned") {
  return d.store.targetsWithStatus(kind, status, 5000);
}

/**
 * Undo a hide: the case is dismissed, so the owning module shows the item again. The author is not sanctioned by a
 * hide, so nothing else needs undoing. Audited.
 */
export async function restoreTarget(d: ModerationDeps, actor: Actor, kind: string, id: string, note?: string | null) {
  const ok = await d.store.restoreTarget(kind, id, actor.userId, d.now(), note?.trim() || null);
  if (!ok) throw new DomainError("CASE_NOT_FOUND");
  await d.audit.record({ actor, action: "moderation.restore", target: `${kind}:${id}` });
  return { restored: true };
}
