import type { ConsentPurpose, District, ProfileAnswers, Role, z } from "@heymey/contracts";

export type Profile = z.infer<typeof ProfileAnswers>;
export type Purpose = z.infer<typeof ConsentPurpose>;

export interface UserRecord {
  id: string;
  /** null for a guest (no email yet). */
  email: string | null;
  isGuest: boolean;
  nickname: string | null;
  avatarId: number | null;
  /** DiceBear seed drawn on the device (release 2.1). Set by a database default for new accounts. */
  avatarKey?: string | null;
  district: District | null;
  calmMode: boolean;
  liteMode: boolean | null;
  hideFromLeaderboards: boolean;
  /** The 18th birthday (YYYY-MM-DD) of an approved under-18 account; null for an adult. Restricted until that day. */
  minorUntil: string | null;
  /** Set while a guardian has paused the account. */
  pausedByGuardianAt: Date | null;
  /**
   * True once the onboarding profile (with the date of birth) is saved. An email account without it is "unprofiled":
   * PlatformGuard refuses the restricted operations with PROFILE_REQUIRED until the 18+ check has run.
   */
  hasProfile: boolean;
  createdAt: Date;
  deletionRequestedAt: Date | null;
  deletedAt: Date | null;
}

export interface SettingsPatch {
  nickname?: string;
  avatarId?: number;
  avatarKey?: string;
  district?: District;
  calmMode?: boolean;
  liteMode?: boolean | null;
  hideFromLeaderboards?: boolean;
}

export interface ConsentRow {
  purpose: Purpose;
  granted: boolean;
  noticeVersion: string;
  at: Date;
}

/** Port: the users table + profile (Prisma in production, in-memory in unit tests). */
export interface UserRepository {
  findById(id: string): Promise<UserRecord | null>;
  /** Live (not deleted, not guest) users whose nickname contains q, case-insensitive (feed search, plan v2). */
  searchByNickname(q: string, limit: number): Promise<UserRecord[]>;
  findByEmail(email: string): Promise<UserRecord | null>;
  /** The oldest live account whose Gmail address is this mailbox (dots, +alias and googlemail.com ignored). */
  findByGmailMailbox(mailbox: string): Promise<UserRecord | null>;
  /** Creates the user; if the email already exists (race), returns the existing one with created=false. */
  create(email: string): Promise<{ user: UserRecord; created: boolean }>;
  update(id: string, patch: SettingsPatch): Promise<UserRecord>;
  /** Guardian module only: mark an account as an approved minor / paused. */
  setMinorState(id: string, state: { minorUntil?: string | null; pausedByGuardianAt?: Date | null }): Promise<void>;
  /** A new guest: no email, isGuest = true. */
  createGuest(): Promise<UserRecord>;
  /** Gives a live guest this email and makes it a normal account. null if not a live guest or the email is taken. */
  attachEmail(id: string, email: string): Promise<UserRecord | null>;
  /** Sets deletionRequestedAt = requestedAt on live guests created at or before createdBefore. Returns how many. */
  requestDeletionForGuestsCreatedBefore(createdBefore: Date, requestedAt: Date): Promise<number>;
  getProfile(userId: string): Promise<Profile | null>;
  saveProfile(userId: string, profile: Profile): Promise<void>;
  setDeletionRequestedAt(id: string, at: Date | null): Promise<void>;
  /** Users with a deletion request at or before `cutoff` and not yet erased. */
  dueForErasure(cutoff: Date, limit: number): Promise<string[]>;
  /**
   * Erases personal data (email, nickname, district, profile, consents) and sets deletedAt, atomically and ONLY if
   * the user is still due (deletion requested at or before `cutoff`, not erased). False = skipped (SEC-M3).
   */
  erase(id: string, erasedEmail: string, at: Date, cutoff: Date): Promise<boolean>;
}

/**
 * Called for each due account just before its email is replaced (filled by the composition root; users does not
 * depend on auth). The worker purges the account's OTP rows here (SEC-M3, §38.7).
 */
export interface ErasureHooks {
  beforeErase?(user: { id: string; email: string | null }): Promise<void>;
}

/** Port: append-only consent rows. */
export interface ConsentRepository {
  append(userId: string, rows: ConsentRow[]): Promise<void>;
  /** Latest row per purpose. */
  latest(userId: string): Promise<ConsentRow[]>;
}

/** Port filled by the composition root with the roles API (users does not depend on roles). */
export interface RolesReader {
  rolesOf(userId: string): Promise<Role[]>;
}
