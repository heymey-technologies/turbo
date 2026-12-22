/**
 * Unread counts for the app shell (release 2.1): the Alerts tab and the chat icon. Each count comes from the module
 * that owns the data, through a port; this module only owns when a learner last opened Alerts (BadgeSeen).
 */
export type BadgeKind = "alerts";

export interface BadgeSeenStore {
  seenAt(userId: string, kind: BadgeKind): Promise<Date | null>;
  markSeen(userId: string, kind: BadgeKind, at: Date): Promise<void>;
}

export interface BadgeDeps {
  seen: BadgeSeenStore;
  /** Published Exam Alerts for my exams, newest first, at most `limit`. */
  recentAlerts(userId: string, limit: number): Promise<{ publishedAt: Date }[]>;
  chatsUnread(userId: string): Promise<number>;
  notificationsUnseen(userId: string): Promise<number>;
  now: () => Date;
}

/** Enough to show "99+"; the app never needs the exact number above that. */
export const BADGE_CAP = 100;
/** A learner who never opened Alerts sees alerts from the last two weeks as new, not the whole history. */
const FIRST_LOOK_DAYS = 14;

const cap = (n: number) => Math.max(0, Math.min(BADGE_CAP, Math.floor(n)));

export async function badges(d: BadgeDeps, userId: string) {
  const [seen, alerts, chats, notifications] = await Promise.all([
    d.seen.seenAt(userId, "alerts"),
    d.recentAlerts(userId, BADGE_CAP),
    d.chatsUnread(userId).catch(() => 0),
    d.notificationsUnseen(userId).catch(() => 0),
  ]);
  const since = seen ?? new Date(d.now().getTime() - FIRST_LOOK_DAYS * 86_400_000);
  return {
    alerts: cap(alerts.filter((a) => a.publishedAt.getTime() > since.getTime()).length),
    chats: cap(chats),
    notifications: cap(notifications),
  };
}

export async function markSeen(d: BadgeDeps, userId: string, kind: BadgeKind) {
  await d.seen.markSeen(userId, kind, d.now());
  return badges(d, userId);
}
