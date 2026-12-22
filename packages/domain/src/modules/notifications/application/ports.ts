import type { AlertCategory, AlertPrefs, SendStatus } from "../domain/policy.js";

export interface PushTokenRow {
  deviceId: string;
  platform: "android" | "ios";
  token: string;
}

/** Port: device push tokens, one per (user, device). */
export interface PushTokenRepository {
  /**
   * Inside one transaction: if the token is held by another (user, device), call `canTakeFrom(owner)`; when it says
   * no, change nothing and return "refused". Otherwise drop the other row and upsert (SEC-P2-L1).
   */
  upsert(
    input: { userId: string; deviceId: string; platform: "android" | "ios"; token: string; at: Date },
    canTakeFrom: (owner: { userId: string; deviceId: string }) => boolean,
  ): Promise<"ok" | "refused">;
  /** Hard delete of the device's token. Returns true when a row existed. */
  remove(userId: string, deviceId: string): Promise<boolean>;
  removeAllForUser(userId: string): Promise<number>;
  activeForUser(userId: string): Promise<PushTokenRow[]>;
  revokeToken(token: string, at: Date): Promise<void>;
}

export interface AlertPreferenceRepository {
  get(userId: string): Promise<AlertPrefs | null>;
  put(userId: string, prefs: AlertPrefs): Promise<void>;
  /**
   * Study reminders: users who can receive a push (an active device) and whose morning minute, saved or default, falls in
   * [fromMinute, toMinute], with study reminders on. Keyset by userId, ascending.
   */
  usersDueForMorning(w: { fromMinute: number; toMinute: number; defaultMinute: number }, after: string | null, limit: number): Promise<string[]>;
}

export interface SendLogRow {
  id: string;
  userId: string;
  category: AlertCategory;
  templateKey: string;
  dedupeKey: string;
  istDay: string;
  status: SendStatus;
  title?: string | null;
  body?: string | null;
  route?: string | null;
}

export interface SendLogRepository {
  /**
   * Atomically (per user): if dedupeKey exists return it unchanged; else count today's counted non-exam rows,
   * ask `decide` for a status and insert. Serialised per user so the 3-a-day budget holds under concurrency.
   */
  record(
    input: { userId: string; category: AlertCategory; templateKey: string; dedupeKey: string; istDay: string; title?: string; body?: string; route?: string },
    decide: (nonExamCountedToday: number) => SendStatus,
  ): Promise<{ row: SendLogRow; created: boolean }>;
  get(id: string): Promise<SendLogRow | null>;
  /** Moves `from` -> `to` only if the row is still in `from`. Returns true when it moved. */
  transition(id: string, from: SendStatus, to: SendStatus, sentAt?: Date): Promise<boolean>;
  listHeld(limit: number): Promise<SendLogRow[]>;
  /** Planned nudges (templateKey nudge.*) queued or sent since `since`. */
  countPlannedSince?(userId: string, since: Date): Promise<number>;
  /** Sets openedAt once. */
  markOpened?(userId: string, dedupeKey: string, at: Date): Promise<boolean>;
  forgetUser?(userId: string): Promise<number>;
}

/** Port filled by the composition root from the users module (offers consent purpose). */
export interface OffersConsentReader {
  offersGranted(userId: string): Promise<boolean>;
}

/** Port: FCM/APNs. Until D-2026-10-22-33 the adapter only logs ids. */
export interface PushSender {
  send(msg: {
    sendLogId: string;
    deviceId: string;
    platform: "android" | "ios";
    token: string;
    templateKey: string;
    title?: string | null;
    body?: string | null;
    route?: string | null;
    noticeId?: string | null;
  }): Promise<"sent" | "invalid_token" | "failed">;
}

/** Port: hands a queued SendLog id to the `push.send` queue. */
export interface SendDispatcher {
  dispatch(sendLogId: string): Promise<void>;
}

export interface NoticeRow {
  id: string;
  userId: string;
  kind: string;
  actorId: string | null;
  title: string;
  body: string;
  dedupeKey: string;
  createdAt: Date;
  readAt: Date | null;
  route?: string | null;
}

/** Port: the in-app inbox. One row per dedupeKey. */
export interface NoticeRepository {
  /** false = this dedupeKey already exists (nothing written). */
  create(n: Omit<NoticeRow, "id" | "readAt">): Promise<boolean>;
  /** Newest first, keyset on (createdAt, id). `kinds` limits the kinds returned (older apps know only some). */
  page(userId: string, before: { at: Date; id: string } | null, limit: number, kinds?: readonly string[]): Promise<NoticeRow[]>;
  unread(userId: string, kinds?: readonly string[]): Promise<number>;
  /** Marks one of my rows read (no-op when already read). null = not mine or not found. */
  markOneRead?(userId: string, id: string, at: Date): Promise<NoticeRow | null>;
  /** The row with this dedupeKey (to link a push to its inbox row). */
  byDedupeKey?(dedupeKey: string): Promise<NoticeRow | null>;
  /** Marks every unread row read. Returns how many changed. */
  markRead(userId: string, at: Date): Promise<number>;
  /** Account erasure: the person's inbox and the rows other people got because of them. */
  forgetUser(userId: string): Promise<number>;
}
