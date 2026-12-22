import type { NudgeTemplate, PlannedNudge } from "../domain/nudges.js";
import type { ProfileFacts } from "../domain/profile.js";
import type { MilestoneFacts } from "../domain/rewards.js";
import type { LearnerState } from "../domain/state.js";

export interface EngagementProfileRow {
  userId: string;
  notifyMinute: number | null;
  preferredSessionMinutes: number | null;
  activeHours: number[];
  weakTopicIds: string[];
  favouriteSubjectIds: string[];
  lastActiveAt: Date | null;
  minor: boolean;
  updatedAt: Date;
}

export interface MilestoneRow {
  code: string;
  kind: "milestone" | "surprise";
  points: number;
  at: Date;
}

/** Port: the engagement module's own tables. */
export interface EngagementRepository {
  /** Every template row; empty when the table has not been seeded (the defaults are used then). */
  templates(): Promise<NudgeTemplate[]>;
  profile(userId: string): Promise<EngagementProfileRow | null>;
  upsertProfile(p: EngagementProfileRow): Promise<void>;
  /** Of these learners, those whose profile was refreshed at or after `since`. */
  refreshedSince(userIds: readonly string[], since: Date): Promise<Set<string>>;
  /**
   * Learners active since `activeSince` whose nudge minute (learned, or `defaultMinute` when not learned) falls in
   * [fromMinute, toMinute]. Keyset by userId ascending.
   */
  dueForWindow(w: { fromMinute: number; toMinute: number; defaultMinute: number; activeSince: Date }, after: string | null, limit: number): Promise<string[]>;
  milestones(userId: string): Promise<MilestoneRow[]>;
  /** false = already recorded (idempotent on (userId, code)). */
  addMilestone(userId: string, m: MilestoneRow): Promise<boolean>;
  forgetUser(userId: string): Promise<number>;
}

/** Port (filled in the composition root): reads other modules' facts. Batch reads are one query per fact, never per user. */
export interface LearnerFactsReader {
  states(userIds: readonly string[], now: Date): Promise<Map<string, LearnerState>>;
  /** Users with any study activity since `since`, keyset by id. */
  activeUserIds(since: Date, after: string | null, limit: number): Promise<string[]>;
  profileFacts(userIds: readonly string[], now: Date): Promise<Map<string, ProfileFacts & { weakTopicIds: string[]; favouriteSubjectIds: string[]; lastActiveAt: Date | null; minor: boolean }>>;
  weakTopics(userId: string, limit: number): Promise<{ topicId: string; topicName: string }[]>;
  milestoneFacts(userId: string, now: Date): Promise<MilestoneFacts & { completedToday: boolean; latestMockAttemptId: string | null }>;
}

/** Port: hands a nudge to the notifications module (inbox row + push through its budget and quiet hours). */
export interface NudgeNotifier {
  deliver(a: { userId: string; dedupeKey: string; nudge: PlannedNudge }): Promise<string>;
}

/** Port: the economy firewall API. Points only, bounded, idempotent per (user, code). */
export interface PointsAwarder {
  award(a: { userId: string; code: string; amount: number }): Promise<boolean>;
}
