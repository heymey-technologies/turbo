import type { LearnerState } from "./state.js";

export type NextKind = "mock_resume" | "lit_check" | "recall" | "plan_step" | "weak_topic" | "first_lesson" | "study_map" | "quick_quiz";

export interface NextAction {
  kind: NextKind;
  title: string;
  /** Plain words, always starting "Because ...". */
  reason: string;
  minutes: number;
  /** App route to open. */
  route: string;
  topicId: string | null;
}

export interface ProfileSignals {
  preferredSessionMinutes: number | null;
  weakTopics: { topicId: string; topicName: string }[];
}

/**
 * The single best next action, two alternatives and a 2-minute option, from real state only. Never empty: a learner
 * with nothing started is pointed at a first lesson and the Study Map.
 */
export function nextActions(s: LearnerState, p: ProfileSignals): { best: NextAction; alternatives: NextAction[]; quick: NextAction } {
  const list: NextAction[] = [];
  const weak = p.weakTopics[0] ?? null;
  if (s.mockInProgress)
    list.push({ kind: "mock_resume", title: `Finish ${s.mockInProgress.title}`, reason: "Because your mock is still open and your report comes when you submit.", minutes: 30, route: `/exam-hall/attempts/${s.mockInProgress.attemptId}`, topicId: null });
  if (s.litCheckPending)
    list.push({ kind: "lit_check", title: `Lit check: ${s.litCheckPending.topicName}`, reason: `Because you finished the lesson on ${s.litCheckPending.topicName} and a short check lights its lamp.`, minutes: 5, route: `/topic/${s.litCheckPending.topicId}`, topicId: s.litCheckPending.topicId });
  if (s.recallDue && s.recallDue.count > 0)
    list.push({ kind: "recall", title: `Recall: ${s.recallDue.topicName}`, reason: `Because ${s.recallDue.count === 1 ? "1 lamp is" : `${s.recallDue.count} lamps are`} due for recall and a recall keeps them bright.`, minutes: 5, route: "/relight", topicId: s.recallDue.topicId ?? null });
  if (s.planStep)
    list.push({ kind: "plan_step", title: s.planStep.title, reason: "Because it is the next step in today's plan.", minutes: s.planStep.minutes, route: "/today", topicId: s.planStep.topicId ?? null });
  if (weak)
    list.push({ kind: "weak_topic", title: `Practise ${weak.topicName}`, reason: `Because ${weak.topicName} is where you have missed the most lately.`, minutes: p.preferredSessionMinutes ?? 15, route: `/topic/${weak.topicId}`, topicId: weak.topicId });
  if (list.length === 0 || !s.lastActiveAt)
    list.push({ kind: "first_lesson", title: "Start your first lesson", reason: "Because one lesson is the quickest way to light your first lamp.", minutes: 10, route: "/map", topicId: null });
  if (list.length < 3) list.push({ kind: "study_map", title: "Open the Study Map", reason: "Because the map shows every topic in your syllabus and where you stand.", minutes: 2, route: "/map", topicId: null });

  const quickTopic = weak ?? (s.recallDue?.topicId ? { topicId: s.recallDue.topicId, topicName: s.recallDue.topicName } : null);
  const quick: NextAction = quickTopic
    ? { kind: "quick_quiz", title: `2-minute quiz: ${quickTopic.topicName}`, reason: `Because two minutes on ${quickTopic.topicName} still counts.`, minutes: 2, route: `/practice?topic=${quickTopic.topicId}&quick=1`, topicId: quickTopic.topicId }
    : { kind: "quick_quiz", title: "2-minute quiz", reason: "Because two minutes of questions still counts on a busy day.", minutes: 2, route: "/practice?quick=1", topicId: null };

  const [best, ...rest] = list as [NextAction, ...NextAction[]];
  return { best, alternatives: rest.slice(0, 2), quick };
}
