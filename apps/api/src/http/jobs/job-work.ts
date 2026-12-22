import type { Actor } from "@heymey/domain/shared";

const SYSTEM: Actor = { userId: null, role: "SYSTEM" };
const HOUR_MS = 3_600_000;

/** Alerts older than this are not fanned out any more: a job that was down for two days must not push stale news. */
export const EXAM_ALERT_LOOKBACK_MS = 48 * HOUR_MS;
const FOLLOWERS_PER_CHUNK = 200;
const ALERTS_PER_CALL = 50;
const HELD_PER_CALL = 500;

export interface ExamAlertFanOutDeps {
  now: () => Date;
  exams: {
    recentAlerts(since: Date, limit: number): Promise<{ id: string; examCode: string }[]>;
    followersOf(examCode: string): Promise<string[]>;
  };
  notifications: {
    enqueueExamAlert(alertId: string, followerIds: readonly string[]): Promise<Record<string, number>>;
    releaseHeld(limit?: number): Promise<number>;
  };
  /** True once this call has used its time budget. */
  outOfTime: () => boolean;
}

/**
 * Job `exam-alert-fanout`: approved Exam Alerts of the last 48 hours reach everyone who follows the exam. Each
 * follower's SendLog row is keyed by alert and user, so repeating the call only picks up followers who joined since
 * and never sends twice. Alert settings and quiet hours are applied by notifications (a held alert goes out when the
 * quiet hours end, which the same call also releases). This replaces the BullMQ `notifications.exam-alert` and
 * `notifications.release-held` processors; exams and notifications stay independent of each other.
 */
export async function fanOutExamAlerts(d: ExamAlertFanOutDeps): Promise<{ done: boolean; counts: Record<string, number> }> {
  const counts: Record<string, number> = { alerts: 0, followers: 0, released: 0 };
  const alerts = await d.exams.recentAlerts(new Date(d.now().getTime() - EXAM_ALERT_LOOKBACK_MS), ALERTS_PER_CALL + 1);
  let done = alerts.length <= ALERTS_PER_CALL;
  for (const alert of alerts.slice(0, ALERTS_PER_CALL)) {
    const followers = await d.exams.followersOf(alert.examCode);
    for (let i = 0; i < followers.length; i += FOLLOWERS_PER_CHUNK) {
      if (d.outOfTime()) return { done: false, counts };
      const outcomes = await d.notifications.enqueueExamAlert(alert.id, followers.slice(i, i + FOLLOWERS_PER_CHUNK));
      for (const [status, n] of Object.entries(outcomes)) counts[status] = (counts[status] ?? 0) + n;
    }
    counts.alerts = (counts.alerts ?? 0) + 1;
    counts.followers = (counts.followers ?? 0) + followers.length;
  }
  counts.released = await d.notifications.releaseHeld(HELD_PER_CALL);
  if ((counts.released ?? 0) >= HELD_PER_CALL) done = false;
  return { done, counts };
}

export interface DeletionSweepDeps {
  users: {
    scheduleInactiveGuestErasure(): Promise<number>;
    eraseDueAccounts(hooks: { beforeErase(user: { id: string; email: string | null }): Promise<void> }): Promise<string[]>;
  };
  sessions: { revokeAllForUser(userId: string, reason: "deleted", actor: Actor): Promise<number> };
  otps: { purgeOtpCodesFor(email: string): Promise<number> };
  notifications: { forgetUser(userId: string): Promise<number> };
  /** Hides the person's posts and deletes their photos from storage. */
  feed: { forgetUser(userId: string): Promise<{ imagesRemoved: number }> };
  /** Ends the learner's institute seat (and its Pro) and with it the consent to share progress. */
  institutions: { eraseLearner(userId: string): Promise<void> };
  /** Stops every UPI Autopay mandate, so a deleted account is never charged again. */
  billing: { cancelAllSubscriptions(userId: string): Promise<number> };
  /**
   * DPDP: the person's own uploads outside the post-photo bucket: photos sent to squad chats (chat-images) and Help
   * request photos (help-images). One-to-one chat photos go with the chats (the engagement step). A storage failure
   * throws, so the account stays due and tomorrow's run retries it.
   */
  uploads?: { forgetUser(userId: string): Promise<number> };
  /** r23: engagement profile, milestones and product analytics events of the person. */
  engagement?: { forgetUser(userId: string): Promise<number> };
  /** AI usage, budget, abuse and in-flight rows under the person's pseudonym (ai module, SQL 080). */
  ai?: { forgetUser(userId: string): Promise<number> };
  /** Password hash, passkeys and Desk authenticator of the erased account (auth module). */
  credentials?: { purgeCredentialsFor(userId: string): Promise<number> };
  outOfTime: () => boolean;
}

/** One `eraseDueAccounts` call handles up to this many accounts (users module default). */
const ERASE_BATCH = 500;

/**
 * Job `deletion-sweep` (daily): guests idle for 30+ days enter the deletion path, then accounts past the 7-day grace
 * are erased. Before an account's email is replaced, its OTP rows go; afterwards no session or push token survives.
 * Repeating is safe: erased users are never picked again. Counts only, never ids or emails. Port of the BullMQ
 * `users.deletion` processor.
 */
export async function deletionSweep(d: DeletionSweepDeps): Promise<{ done: boolean; counts: Record<string, number> }> {
  const counts = { inactiveGuestsScheduled: 0, erased: 0, otpRowsPurged: 0, sessionsRevoked: 0, pushTokensRemoved: 0, mandatesCancelled: 0, imagesRemoved: 0, uploadsRemoved: 0, engagementRows: 0, aiRows: 0, credentialsRemoved: 0 };
  counts.inactiveGuestsScheduled = await d.users.scheduleInactiveGuestErasure();
  let done = false;
  while (!done) {
    if (d.outOfTime()) return { done: false, counts };
    const ids = await d.users.eraseDueAccounts({
      // Every step runs BEFORE the account is marked erased: an erased account is never listed again, so a step that
      // failed afterwards would be lost for good. If one throws, the account stays due and tomorrow's run retries it.
      // Each step is safe to repeat. Sign-in credentials go last, after every step that can fail.
      beforeErase: async (user) => {
        if (user.email) counts.otpRowsPurged += await d.otps.purgeOtpCodesFor(user.email);
        // No seat, no shared progress, no further debits.
        await d.institutions.eraseLearner(user.id);
        counts.mandatesCancelled += await d.billing.cancelAllSubscriptions(user.id);
        counts.sessionsRevoked += await d.sessions.revokeAllForUser(user.id, "deleted", SYSTEM);
        counts.pushTokensRemoved += await d.notifications.forgetUser(user.id);
        counts.imagesRemoved += (await d.feed.forgetUser(user.id)).imagesRemoved;
        counts.uploadsRemoved += (await d.uploads?.forgetUser(user.id)) ?? 0;
        counts.engagementRows += (await d.engagement?.forgetUser(user.id)) ?? 0;
        counts.aiRows += (await d.ai?.forgetUser(user.id)) ?? 0;
        counts.credentialsRemoved += (await d.credentials?.purgeCredentialsFor(user.id)) ?? 0;
      },
    });
    counts.erased += ids.length;
    done = ids.length < ERASE_BATCH;
  }
  return { done: true, counts };
}
