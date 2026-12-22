/**
 * What the server knows about one learner right now, read from the owning modules' tables by an adapter in the API
 * composition root. Every field is a real fact; null or zero means "nothing to say", never a made-up value.
 */
export interface LearnerState {
  userId: string;
  /** Approved under-18 account: no social nudges, no chance-based rewards, no behavioural profile. */
  minor: boolean;
  lastActiveAt: Date | null;
  /** Name of the topic the learner last studied. */
  lastTopicName: string | null;
  /** A lesson finished but its Lit check not yet passed. */
  litCheckPending: { topicId: string; topicName: string } | null;
  /** Lamps whose recall is due now (dimming), with the first one named. */
  recallDue: { count: number; topicName: string; topicId?: string } | null;
  /** Today's first pending plan item. */
  planStep: { title: string; minutes: number; topicId?: string | null } | null;
  mockInProgress: { attemptId: string; title: string } | null;
  /** The learner's main exam when its next known date is within the window. */
  examSoon: { examName: string; days: number } | null;
  /** New people-to-you activity since the learner last opened the app. */
  social: { newFollowers: number; newComments: number } | null;
  trophyClose: { title: string; remaining: number } | null;
  /** This week's Sunday report, when one exists. */
  weeklyReportId: string | null;
}

export function emptyLearnerState(userId: string): LearnerState {
  return {
    userId,
    minor: false,
    lastActiveAt: null,
    lastTopicName: null,
    litCheckPending: null,
    recallDue: null,
    planStep: null,
    mockInProgress: null,
    examSoon: null,
    social: null,
    trophyClose: null,
    weeklyReportId: null,
  };
}
