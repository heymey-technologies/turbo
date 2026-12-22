/**
 * Desk notices (release 2.2). A notice says "N things are waiting in this queue" for the roles that can work the queue.
 * There is one notice per queue per IST day: its count is updated in place while the day lasts, and a changed count makes
 * it unread again for everyone. Read state is kept per staff member. Nothing here is invented: every count comes from a
 * queue summary the API read just now.
 */
import type { Clock } from "../../../shared/index.js";

export type NoticeType = "support" | "moderation" | "review" | "ops" | "content" | "system";

export interface NoticeSignal {
  /** Stable name of the queue and counter, e.g. "support.waitingOnUs". */
  key: string;
  type: NoticeType;
  /** The Desk section the notice opens. */
  section: string;
  /** Roles that see it. Admin always sees every notice. */
  roles: string[];
  count: number;
  /** Plain text for the count, e.g. "help tickets waiting on us". */
  text: string;
}

export interface NoticeRow {
  id: string;
  type: string;
  title: string;
  body: string;
  section: string;
  count: number;
  read: boolean;
  createdAt: Date;
  updatedAt: Date;
}

export interface NoticeQuery {
  state: "all" | "unread" | "read";
  type?: string | undefined;
  from?: Date | undefined;
  to?: Date | undefined;
  offset: number;
  limit: number;
}

export interface NoticeStore {
  /** Insert or update by dedupeKey. When the count or text changed, everyone's read marks are removed. */
  upsert(n: { dedupeKey: string; type: string; title: string; body: string; section: string; count: number; roles: string[]; at: Date }): Promise<void>;
  page(userId: string, roles: string[], q: NoticeQuery): Promise<{ items: NoticeRow[]; total: number; unread: number }>;
  unread(userId: string, roles: string[]): Promise<number>;
  /** Marks the notices (or every visible unread one when ids is null) as read. Returns how many were newly read. */
  markRead(userId: string, roles: string[], ids: string[] | null, at: Date): Promise<number>;
  toursSeen(userId: string): Promise<string[]>;
  markTour(userId: string, tour: string, at: Date): Promise<void>;
}

export interface InboxDeps {
  store: NoticeStore;
  clock: Clock;
}

/** IST calendar day, yyyy-mm-dd. */
export function istDayOf(at: Date): string {
  return new Date(at.getTime() + 5.5 * 3600 * 1000).toISOString().slice(0, 10);
}

const plural = (n: number, text: string) => `${n} ${text}`;

/** One notice per signal with something waiting. A queue that is empty today updates its notice to say so. */
export async function refreshNotices(d: InboxDeps, signals: NoticeSignal[]) {
  const at = d.clock.now();
  const day = istDayOf(at);
  for (const s of signals) {
    await d.store.upsert({
      dedupeKey: `${s.key}:${day}`,
      type: s.type,
      title: s.count > 0 ? plural(s.count, s.text) : `Cleared: ${s.text}`,
      body: s.count > 0 ? `${plural(s.count, s.text)}. Open the queue to work through them.` : "Nothing is waiting here now.",
      section: s.section,
      count: s.count,
      roles: s.roles,
      at,
    });
  }
}

export function listNotices(d: InboxDeps, userId: string, roles: string[], q: NoticeQuery) {
  return d.store.page(userId, roles, q);
}

export function unreadNotices(d: InboxDeps, userId: string, roles: string[]) {
  return d.store.unread(userId, roles);
}

export async function markNoticesRead(d: InboxDeps, userId: string, roles: string[], target: { ids?: string[] | undefined; all?: boolean | undefined }) {
  const updated = await d.store.markRead(userId, roles, target.all ? null : (target.ids ?? []), d.clock.now());
  return { updated, unread: await d.store.unread(userId, roles) };
}

/** The signals the API builds from the summaries a staff member can read. Kept here so the list is tested. */
export function noticeSignals(
  summaries: {
    support?: { waitingOnUs?: number } | null;
    moderation?: { autoFlagged?: number; waiting?: number; appealsOpen?: number } | null;
    review?: { questionsWaiting?: number; lessonsWaiting?: number; reportsOpen?: number } | null;
    ops?: { pendingChanges?: number; draftsWaiting?: number; switchesOn?: number } | null;
    papers?: { hidden?: number } | null;
  },
): NoticeSignal[] {
  const n = (v: number | undefined) => (typeof v === "number" && v > 0 ? v : 0);
  const out: NoticeSignal[] = [];
  const add = (key: string, type: NoticeType, section: string, roles: string[], count: number, text: string) =>
    out.push({ key, type, section, roles: [...roles, "ADMIN"], count, text });
  const s = summaries;
  if (s.support) add("support.waitingOnUs", "support", "support", ["SUPPORT_AGENT"], n(s.support.waitingOnUs), "help tickets waiting on us");
  if (s.moderation) {
    add("moderation.autoFlagged", "moderation", "moderation", ["MODERATOR"], n(s.moderation.autoFlagged), "auto-flagged reports");
    add("moderation.waiting", "moderation", "moderation", ["MODERATOR"], n(s.moderation.waiting), "reports waiting");
    add("moderation.appealsOpen", "moderation", "moderation", ["MODERATOR"], n(s.moderation.appealsOpen), "appeals open");
  }
  if (s.review) {
    add("review.questionsWaiting", "review", "review", ["REVIEWER"], n(s.review.questionsWaiting), "questions to review");
    add("review.lessonsWaiting", "review", "review", ["REVIEWER"], n(s.review.lessonsWaiting), "lessons to review");
    add("review.reportsOpen", "content", "corrections", ["REVIEWER"], n(s.review.reportsOpen), "mistake reports open");
  }
  if (s.ops) {
    add("ops.pendingChanges", "ops", "examChanges", ["OPS"], n(s.ops.pendingChanges), "exam changes to approve");
    add("ops.draftsWaiting", "ops", "examAlerts", ["OPS"], n(s.ops.draftsWaiting), "Exam Alerts waiting approval");
    add("ops.switchesOn", "system", "flags", ["OPS"], n(s.ops.switchesOn), "emergency switches on");
  }
  if (s.papers) add("papers.hidden", "content", "papers", ["OPS"], n(s.papers.hidden), "papers waiting to be published");
  return out;
}
