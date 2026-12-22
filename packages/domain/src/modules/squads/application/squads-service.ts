/**
 * Squads (BOLT-0133): small study groups. Find one near you (same district) or for your exam, join, chat, and send a
 * friendly wake-up nudge. Display names only. Chat refuses phone numbers, links, emails and handles. Muted or
 * suspended users cannot post or join. Reports go to moderation with the message as the server stored it.
 */
import { DomainError } from "../../../shared/index.js";

export const MAX_SQUADS_PER_USER = 3;
export const DEFAULT_CAPACITY = 30;
export const NUDGE_GAP_HOURS = 6;

export interface SquadRow {
  id: string;
  name: string;
  description: string;
  examCode: string;
  district: string | null;
  language: string;
  isOpen: boolean;
  inviteCode: string;
  capacity: number;
  memberCount: number;
  ownerId: string;
  createdAt: Date;
}

export interface MemberRow {
  userId: string;
  role: string;
  showStudying: boolean;
  joinedAt: Date;
}

export interface MessageRow {
  id: string;
  squadId: string;
  userId: string;
  body: string;
  createdAt: Date;
  hiddenAt: Date | null;
}

export interface NudgeRow {
  id: string;
  squadId: string;
  fromUserId: string;
  createdAt: Date;
}

export interface SquadStore {
  create(s: Omit<SquadRow, "id" | "memberCount" | "createdAt">, at: Date): Promise<SquadRow>;
  get(id: string): Promise<SquadRow | null>;
  byInvite(code: string): Promise<SquadRow | null>;
  mine(userId: string): Promise<SquadRow[]>;
  open(filter: { examCode?: string | null; district?: string | null; q?: string | null; excludeUser: string; limit: number }): Promise<SquadRow[]>;
  members(squadId: string): Promise<MemberRow[]>;
  member(squadId: string, userId: string): Promise<MemberRow | null>;
  /** Adds the member if there is room; false when full. Keeps memberCount right. */
  join(squadId: string, userId: string, role: string, at: Date): Promise<boolean>;
  leave(squadId: string, userId: string): Promise<boolean>;
  setShowStudying(squadId: string, userId: string, show: boolean): Promise<void>;
  setCaptain(squadId: string, userId: string): Promise<void>;
  post(squadId: string, userId: string, body: string, at: Date): Promise<MessageRow>;
  messages(squadId: string, after: Date | null, before: Date | null, limit: number): Promise<MessageRow[]>;
  message(id: string): Promise<MessageRow | null>;
  hide(ids: string[], at: Date): Promise<void>;
  lastNudge(fromUserId: string, toUserId: string): Promise<Date | null>;
  nudge(squadId: string, fromUserId: string, toUserId: string, at: Date): Promise<void>;
  unseenNudges(userId: string): Promise<NudgeRow[]>;
  markNudgesSeen(userId: string, at: Date): Promise<void>;
  /** Squads of one exam with the members who show their study time (for squad rankings). */
  squadsForExam(examCode: string, limit: number): Promise<{ squad: SquadRow; visibleUserIds: string[] }[]>;
  /** Remember that this member read the chat up to `at`. */
  markRead(squadId: string, userId: string, at: Date): Promise<void>;
  /**
   * My squads, each with its newest message and how many visible messages from others arrived after I last read the
   * chat (or after I joined, if I never opened it).
   */
  inbox(userId: string): Promise<{ squad: SquadRow; last: MessageRow | null; unread: number }[]>;
}

export type JoinRequestStatus = "pending" | "accepted" | "rejected";

export interface JoinRequestRow {
  squadId: string;
  userId: string;
  status: JoinRequestStatus;
  createdAt: Date;
  decidedAt: Date | null;
}

/** Requests to join a squad that is not open. One row per person and squad. */
export interface JoinRequestStore {
  get(squadId: string, userId: string): Promise<JoinRequestRow | null>;
  /** Creates the request, or makes a declined one pending again. */
  upsertPending(squadId: string, userId: string, at: Date): Promise<void>;
  pending(squadId: string): Promise<JoinRequestRow[]>;
  decide(squadId: string, userId: string, status: "accepted" | "rejected", at: Date): Promise<void>;
  /** Every squad, open or not, whose name matches. People already in it are left out. */
  find(q: string, excludeUser: string, limit: number): Promise<SquadRow[]>;
}

/** A declined person waits this long before asking the same squad again. */
export const REJOIN_AFTER_DAYS = 7;

export interface ModerationPort {
  activeRestrictions(userId: string): Promise<{ kind: string; until: Date | null }[]>;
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
  /** Message ids that a moderator acted on (anything but dismiss). */
  actionedTargets(kind: string, ids: string[]): Promise<Set<string>>;
}

export interface SquadDeps {
  store: SquadStore;
  moderation: ModerationPort;
  names: { displayNames(userIds: string[]): Promise<Map<string, string>> };
  now: () => Date;
  inviteCode: () => string;
  /** R31: members a squad this person starts can hold (Free or Pro size). Absent = DEFAULT_CAPACITY. Existing squads keep theirs. */
  capacityFor?: (userId: string) => Promise<number>;
  /** Join requests and group search. Absent = those features are off. */
  requests?: JoinRequestStore;
}

/** What blocks a chat message, or null. Keeps squads safe and stops sharing personal details. */
export function chatProblem(body: string): string | null {
  const b = body.trim();
  if (b.length === 0) return "Write a message.";
  if (b.length > 1000) return "Keep messages under 1000 characters.";
  const digits = b.replace(/[\s\-().+]/g, "");
  if (/\d{10,}/.test(digits) || /(\+?91)?[6-9]\d{9}/.test(digits)) return "Phone numbers are not allowed in squads.";
  if (/[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}/i.test(b)) return "Email addresses are not allowed in squads.";
  if (/(https?:\/\/|www\.|\b[a-z0-9-]+\.(com|in|net|org|io|me|link|ly|co)\b)/i.test(b)) return "Links are not allowed in squads.";
  if (/(^|\s)@[a-z0-9_.]{3,}/i.test(b) || /\b(telegram|whatsapp|insta(gram)?)\b/i.test(b)) {
    return "Please keep chat inside HeyMey. No handles or other apps.";
  }
  return null;
}

/** Suspended users cannot use squads; muted users can read and join but not post, create or nudge. */
async function assertCanTalk(d: SquadDeps, userId: string, muteBlocks = true) {
  const limits = await d.moderation.activeRestrictions(userId);
  if (limits.some((l) => l.kind === "suspend")) throw new DomainError("SQUAD_RESTRICTED", { kind: "suspend" });
  if (muteBlocks && limits.some((l) => l.kind === "mute")) throw new DomainError("SQUAD_RESTRICTED", { kind: "mute" });
}

async function requireMember(d: SquadDeps, squadId: string, userId: string) {
  const m = await d.store.member(squadId, userId);
  if (!m) throw new DomainError("SQUAD_NOT_MEMBER");
  return m;
}

/** Suggestions: same district first ("near you"), then same exam. Full squads and my squads are left out. */
export async function discover(
  d: SquadDeps,
  userId: string,
  pref: { district: string | null; examCode: string | null },
  scope: "nearby" | "exam" | "all",
  q: string | null,
) {
  const rows = await d.store.open({
    examCode: scope === "exam" || scope === "nearby" ? pref.examCode : null,
    district: scope === "nearby" ? pref.district : null,
    q,
    excludeUser: userId,
    limit: 60,
  });
  const score = (s: SquadRow) => (s.district && s.district === pref.district ? 3 : 0) + (s.examCode === pref.examCode ? 2 : 0);
  return rows
    .filter((s) => s.memberCount < s.capacity)
    .map((s) => ({ ...s, nearby: !!s.district && s.district === pref.district, sameExam: s.examCode === pref.examCode }))
    .sort((a, b) => score(b) - score(a) || b.memberCount - a.memberCount)
    .slice(0, 30);
}

export async function create(
  d: SquadDeps,
  userId: string,
  input: { name: string; description: string; examCode: string; district: string | null; language: "en" | "ta"; isOpen: boolean },
) {
  await assertCanTalk(d, userId);
  const name = input.name.trim();
  if (name.length < 3 || name.length > 40) throw new DomainError("VALIDATION_FAILED", { field: "name" });
  const problem = chatProblem(`${name} ${input.description}`);
  if (problem && input.description.trim()) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  if ((await d.store.mine(userId)).length >= MAX_SQUADS_PER_USER) throw new DomainError("SQUAD_LIMIT");
  const at = d.now();
  const s = await d.store.create(
    {
      name,
      description: input.description.trim().slice(0, 300),
      examCode: input.examCode,
      district: input.district,
      language: input.language,
      isOpen: input.isOpen,
      inviteCode: d.inviteCode(),
      capacity: d.capacityFor ? await d.capacityFor(userId) : DEFAULT_CAPACITY,
      ownerId: userId,
    },
    at,
  );
  await d.store.join(s.id, userId, "captain", at);
  return (await d.store.get(s.id)) ?? s;
}

export async function join(d: SquadDeps, userId: string, by: { squadId?: string; inviteCode?: string }, opts: { minor?: boolean } = {}) {
  // An approved under-18 account joins only a group someone invited them to (plan v2 section 3), never a public one.
  if (opts.minor && !by.inviteCode) throw new DomainError("MINOR_RESTRICTED", { reason: "group_invite_only" });
  await assertCanTalk(d, userId, false);
  const s = by.inviteCode ? await d.store.byInvite(by.inviteCode.trim().toUpperCase()) : by.squadId ? await d.store.get(by.squadId) : null;
  if (!s) throw new DomainError("SQUAD_NOT_FOUND");
  if (await d.store.member(s.id, userId)) return s;
  if (!s.isOpen && !by.inviteCode) throw new DomainError("SQUAD_INVITE_ONLY");
  if ((await d.store.mine(userId)).length >= MAX_SQUADS_PER_USER) throw new DomainError("SQUAD_LIMIT");
  if (!(await d.store.join(s.id, userId, "member", d.now()))) throw new DomainError("SQUAD_FULL");
  return (await d.store.get(s.id)) ?? s;
}

/** Leaving as the captain hands the role to the longest-standing member. */
export async function leave(d: SquadDeps, userId: string, squadId: string) {
  const m = await requireMember(d, squadId, userId);
  await d.store.leave(squadId, userId);
  if (m.role === "captain") {
    const next = (await d.store.members(squadId)).sort((a, b) => a.joinedAt.getTime() - b.joinedAt.getTime())[0];
    if (next) await d.store.setCaptain(squadId, next.userId);
  }
  return { left: true };
}

export function mySquads(d: SquadDeps, userId: string) {
  return d.store.mine(userId);
}

export async function squadDetail(d: SquadDeps, userId: string, squadId: string) {
  const s = await d.store.get(squadId);
  if (!s) throw new DomainError("SQUAD_NOT_FOUND");
  const me = await requireMember(d, squadId, userId);
  const members = await d.store.members(squadId);
  const names = await d.names.displayNames(members.map((m) => m.userId));
  return {
    squad: s,
    me,
    members: members.map((m) => ({ ...m, displayName: names.get(m.userId) ?? "Aspirant", isMe: m.userId === userId })),
  };
}

export async function setShowStudying(d: SquadDeps, userId: string, squadId: string, show: boolean) {
  await requireMember(d, squadId, userId);
  await d.store.setShowStudying(squadId, userId, show);
  return { showStudying: show };
}

export async function messages(d: SquadDeps, userId: string, squadId: string, after: Date | null, before: Date | null) {
  await requireMember(d, squadId, userId);
  const rows = await d.store.messages(squadId, after, before, 50);
  const actioned = await d.moderation.actionedTargets("chat_message", rows.filter((r) => !r.hiddenAt).map((r) => r.id));
  if (actioned.size) await d.store.hide([...actioned], d.now());
  const names = await d.names.displayNames([...new Set(rows.map((r) => r.userId))]);
  return rows.map((r) => {
    const hidden = !!r.hiddenAt || actioned.has(r.id);
    return {
      id: r.id,
      userId: r.userId,
      displayName: names.get(r.userId) ?? "Aspirant",
      body: hidden ? null : r.body,
      hidden,
      mine: r.userId === userId,
      createdAt: r.createdAt,
    };
  });
}

export async function post(d: SquadDeps, userId: string, squadId: string, body: string) {
  await requireMember(d, squadId, userId);
  await assertCanTalk(d, userId);
  const problem = chatProblem(body);
  if (problem) throw new DomainError("SQUAD_MESSAGE_BLOCKED", { reason: problem });
  const m = await d.store.post(squadId, userId, body.trim(), d.now());
  return m;
}

/** Report a message: moderation receives the stored text and two messages either side, never the client's copy. */
export async function report(d: SquadDeps, userId: string, messageId: string, reason: string, note: string | null) {
  const m = await d.store.message(messageId);
  if (!m) throw new DomainError("NOT_FOUND");
  await requireMember(d, m.squadId, userId);
  if (m.userId === userId) throw new DomainError("VALIDATION_FAILED", { field: "messageId" });
  const [before, after, squad] = await Promise.all([
    d.store.messages(m.squadId, null, m.createdAt, 2),
    d.store.messages(m.squadId, m.createdAt, null, 2),
    d.store.get(m.squadId),
  ]);
  const names = await d.names.displayNames([...new Set([...before, ...after].map((x) => x.userId))]);
  const line = (x: MessageRow) => `${names.get(x.userId) ?? "Aspirant"}: ${x.body}`;
  const r = await d.moderation.fileReport({
    targetKind: "chat_message",
    targetId: m.id,
    targetUserId: m.userId,
    snapshot: m.body,
    context: { before: before.map(line), after: after.map(line) },
    squadName: squad?.name ?? null,
    reporterId: userId,
    reason,
    note: note?.trim() || null,
    autoFlagged: false,
  });
  return { reported: true, caseId: r.caseId };
}

export async function nudge(d: SquadDeps, userId: string, squadId: string, toUserId: string) {
  if (toUserId === userId) throw new DomainError("VALIDATION_FAILED", { field: "toUserId" });
  await requireMember(d, squadId, userId);
  await requireMember(d, squadId, toUserId);
  await assertCanTalk(d, userId);
  const last = await d.store.lastNudge(userId, toUserId);
  const at = d.now();
  if (last && at.getTime() - last.getTime() < NUDGE_GAP_HOURS * 3600 * 1000) throw new DomainError("NUDGE_TOO_SOON");
  await d.store.nudge(squadId, userId, toUserId, at);
  return { nudged: true };
}

export async function myNudges(d: SquadDeps, userId: string) {
  const rows = await d.store.unseenNudges(userId);
  const names = await d.names.displayNames([...new Set(rows.map((r) => r.fromUserId))]);
  const squads = new Map<string, string>();
  for (const r of rows) if (!squads.has(r.squadId)) squads.set(r.squadId, (await d.store.get(r.squadId))?.name ?? "your squad");
  return rows.map((r) => ({ id: r.id, from: names.get(r.fromUserId) ?? "A squad mate", squadName: squads.get(r.squadId) ?? "", createdAt: r.createdAt }));
}

export async function seenNudges(d: SquadDeps, userId: string) {
  await d.store.markNudgesSeen(userId, d.now());
  return { ok: true };
}

/** Members of my squads who chose to show when they study (for "studying now" and rankings). */
export async function visibleMates(d: SquadDeps, userId: string, squadId: string) {
  await requireMember(d, squadId, userId);
  return (await d.store.members(squadId)).filter((m) => m.showStudying || m.userId === userId);
}

/** Inputs for the exam-wide squad ranking: each squad and the members who share their study time. */
export function rankingInputs(d: SquadDeps, examCode: string) {
  return d.store.squadsForExam(examCode, 100);
}

/**
 * The chats list: my squads with the newest message (hidden if moderated) and my unread count, newest chat first.
 * Polled by the app; there is no socket.
 */
export async function chats(d: SquadDeps, userId: string) {
  const rows = await d.store.inbox(userId);
  const lasts = rows.flatMap((r) => (r.last && !r.last.hiddenAt ? [r.last.id] : []));
  const actioned = lasts.length ? await d.moderation.actionedTargets("chat_message", lasts) : new Set<string>();
  const names = await d.names.displayNames([...new Set(rows.flatMap((r) => (r.last ? [r.last.userId] : [])))]);
  const items = rows
    .map((r) => {
      // Rows from the database also carry the r30 fields: a message deleted for everyone shows no text, a photo or shared item shows a label.
      const extra = r.last as (MessageRow & { kind?: string; deletedAt?: Date | null }) | null;
      const hidden = !!r.last && (!!r.last.hiddenAt || actioned.has(r.last.id) || !!extra?.deletedAt);
      const label = extra?.kind === "image" ? "Photo" : extra?.kind === "share" ? "Shared an item" : null;
      return {
        squad: r.squad,
        unread: r.unread,
        last: r.last
          ? {
              displayName: names.get(r.last.userId) ?? "Aspirant",
              body: hidden ? null : (label ?? r.last.body),
              hidden,
              mine: r.last.userId === userId,
              createdAt: r.last.createdAt,
            }
          : null,
      };
    })
    .sort((a, b) => (b.last?.createdAt.getTime() ?? 0) - (a.last?.createdAt.getTime() ?? 0));
  return { items, totalUnread: items.reduce((s, i) => s + i.unread, 0) };
}

/** Opening a chat marks it read up to now. */
export async function markRead(d: SquadDeps, userId: string, squadId: string) {
  await requireMember(d, squadId, userId);
  await d.store.markRead(squadId, userId, d.now());
  return { ok: true };
}

function requestsOf(d: SquadDeps): JoinRequestStore {
  if (!d.requests) throw new DomainError("NOT_FOUND");
  return d.requests;
}

async function requireAdmin(d: SquadDeps, squadId: string, userId: string) {
  const m = await requireMember(d, squadId, userId);
  if (m.role !== "captain" && m.role !== "admin") throw new DomainError("FORBIDDEN");
  return m;
}

export type JoinState = "none" | "pending" | "declined";

/**
 * Search for groups by name or topic (2 or more letters). Open and private groups both show, with only the name, icon,
 * member count and whether anyone can join. `joinState` says whether I already asked.
 */
export async function findSquads(d: SquadDeps, userId: string, q: string) {
  const term = q.trim().slice(0, 40);
  if (term.length < 2) return [];
  const store = requestsOf(d);
  const rows = await store.find(term, userId, 20);
  return Promise.all(
    rows.map(async (s) => {
      const r = s.isOpen ? null : await store.get(s.id, userId);
      const joinState: JoinState = r?.status === "pending" ? "pending" : r?.status === "rejected" ? "declined" : "none";
      return { squad: s, joinState };
    }),
  );
}

/**
 * Ask to join a squad that is not open. The captain and admins are told. Asking twice changes nothing; a declined
 * person waits REJOIN_AFTER_DAYS before asking again.
 */
export async function requestJoin(d: SquadDeps, userId: string, squadId: string) {
  await assertCanTalk(d, userId, false);
  const store = requestsOf(d);
  const s = await d.store.get(squadId);
  if (!s) throw new DomainError("SQUAD_NOT_FOUND");
  if (await d.store.member(squadId, userId)) throw new DomainError("VALIDATION_FAILED", { field: "squadId", reason: "already a member" });
  if (s.isOpen) throw new DomainError("VALIDATION_FAILED", { field: "squadId", reason: "open squad, join directly" });
  if ((await d.store.mine(userId)).length >= MAX_SQUADS_PER_USER) throw new DomainError("SQUAD_LIMIT");
  if (s.memberCount >= s.capacity) throw new DomainError("SQUAD_FULL");
  const at = d.now();
  const prev = await store.get(squadId, userId);
  if (prev?.status === "pending") return { status: "pending" as const, created: false, squad: s, admins: [] as string[] };
  if (prev?.status === "rejected" && prev.decidedAt && at.getTime() - prev.decidedAt.getTime() < REJOIN_AFTER_DAYS * 86_400_000) {
    throw new DomainError("JOIN_REQUEST_DECLINED", { retryAfterDays: REJOIN_AFTER_DAYS });
  }
  await store.upsertPending(squadId, userId, at);
  const admins = (await d.store.members(squadId)).filter((m) => m.role === "captain" || m.role === "admin").map((m) => m.userId);
  return { status: "pending" as const, created: true, squad: s, admins, requestedAt: at };
}

/** Pending requests with display names only. Captain and admins only. */
export async function pendingRequests(d: SquadDeps, userId: string, squadId: string) {
  await requireAdmin(d, squadId, userId);
  const rows = await requestsOf(d).pending(squadId);
  const names = await d.names.displayNames(rows.map((r) => r.userId));
  return rows.map((r) => ({ userId: r.userId, displayName: names.get(r.userId) ?? "Aspirant", createdAt: r.createdAt }));
}

/** Accept (the person becomes a member, if there is room) or reject. The caller tells the requester. */
export async function decideRequest(d: SquadDeps, userId: string, squadId: string, requesterId: string, accept: boolean) {
  await requireAdmin(d, squadId, userId);
  const store = requestsOf(d);
  const r = await store.get(squadId, requesterId);
  if (!r || r.status !== "pending") throw new DomainError("NOT_FOUND");
  const s = await d.store.get(squadId);
  if (!s) throw new DomainError("SQUAD_NOT_FOUND");
  const at = d.now();
  if (accept && !(await d.store.member(squadId, requesterId))) {
    if (!(await d.store.join(squadId, requesterId, "member", at))) throw new DomainError("SQUAD_FULL");
  }
  await store.decide(squadId, requesterId, accept ? "accepted" : "rejected", at);
  return { accepted: accept, squadName: s.name, requesterId };
}
