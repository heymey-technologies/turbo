import type { LearnerState } from "./state.js";

/** The internal state a nudge answers (Hooked model step 2). Stored on each template so Desk can see the mix. */
export type NudgeTrigger = "behind" | "curious" | "motivated" | "uncertain" | "lonely" | "bored";
export type NudgeCategory = "study" | "exam" | "social";

/** A nudge template. Text lives in the database (NotifyTemplate) so staff can edit it; these are the defaults. */
export interface NudgeTemplate {
  key: string;
  trigger: NudgeTrigger;
  category: NudgeCategory;
  /** {placeholders} are filled from real state; a template whose placeholder has no value is skipped. */
  title: string;
  body: string;
  active: boolean;
}

/** Copy rules: specific, honest, no guilt, no urgency, no "we miss you", nothing about losing a streak. */
export const DEFAULT_TEMPLATES: readonly NudgeTemplate[] = [
  { key: "nudge.return_pickup", trigger: "bored", category: "study", title: "Pick up where you left off", body: "Your last topic was {topic}. One short session is enough to get going again.", active: true },
  { key: "nudge.mock_in_progress", trigger: "behind", category: "study", title: "Your mock is still open", body: "{mock} is where you left it. Finish it to see your score and report.", active: true },
  { key: "nudge.lit_check_pending", trigger: "motivated", category: "study", title: "Ready to light {topic}?", body: "You finished the lesson on {topic}. A short Lit check turns its lamp on.", active: true },
  { key: "nudge.recall_due", trigger: "behind", category: "study", title: "Time for a quick recall", body: "{lamps} due for recall, starting with {topic}. A recall keeps them bright.", active: true },
  { key: "nudge.exam_soon", trigger: "uncertain", category: "exam", title: "{exam} in {days}", body: "{exam} is {days} away. Today's plan shows what to cover first.", active: true },
  { key: "nudge.plan_next", trigger: "uncertain", category: "study", title: "Today's next step", body: "{step}, about {minutes} minutes.", active: true },
  { key: "nudge.weekly_report", trigger: "curious", category: "study", title: "Your week in study", body: "Your Sunday report is ready: what you lit, what dimmed and what to do next.", active: true },
  { key: "nudge.trophy_close", trigger: "motivated", category: "study", title: "Close to {trophy}", body: "{remaining} more to unlock {trophy}.", active: true },
  { key: "nudge.social_new", trigger: "lonely", category: "social", title: "New on your profile", body: "{social} in the last day.", active: true },
];

export interface PlannedNudge {
  templateKey: string;
  trigger: NudgeTrigger;
  category: NudgeCategory;
  title: string;
  body: string;
  /** App route opened when the nudge is tapped. */
  route: string;
}

const DAY_MS = 86_400_000;
const plural = (n: number, one: string, many: string) => `${n} ${n === 1 ? one : many}`;

function socialText(s: { newFollowers: number; newComments: number }): string | null {
  const parts = [
    s.newFollowers > 0 ? plural(s.newFollowers, "new follower", "new followers") : null,
    s.newComments > 0 ? plural(s.newComments, "new comment", "new comments") : null,
  ].filter((p): p is string => p !== null);
  return parts.length ? parts.join(" and ") : null;
}

/** Candidates in priority order: [templateKey, placeholder values, route]. A null value drops the candidate. */
function candidates(s: LearnerState, now: Date, returnAfterDays: number): [string, Record<string, string | null>, string][] {
  const out: [string, Record<string, string | null>, string][] = [];
  const away = s.lastActiveAt ? (now.getTime() - s.lastActiveAt.getTime()) / DAY_MS : 0;
  if (s.lastActiveAt && away >= returnAfterDays && s.lastTopicName) out.push(["nudge.return_pickup", { topic: s.lastTopicName }, "/today"]);
  if (s.mockInProgress) out.push(["nudge.mock_in_progress", { mock: s.mockInProgress.title }, `/exam-hall/attempts/${s.mockInProgress.attemptId}`]);
  if (s.litCheckPending) out.push(["nudge.lit_check_pending", { topic: s.litCheckPending.topicName }, `/topic/${s.litCheckPending.topicId}`]);
  if (s.recallDue && s.recallDue.count > 0)
    out.push(["nudge.recall_due", { lamps: plural(s.recallDue.count, "lamp", "lamps"), topic: s.recallDue.topicName }, "/relight"]);
  if (s.examSoon) out.push(["nudge.exam_soon", { exam: s.examSoon.examName, days: plural(s.examSoon.days, "day", "days") }, "/today"]);
  if (s.planStep) out.push(["nudge.plan_next", { step: s.planStep.title, minutes: String(s.planStep.minutes) }, "/today"]);
  // Sunday, IST.
  if (s.weeklyReportId && new Date(now.getTime() + 330 * 60_000).getUTCDay() === 0) out.push(["nudge.weekly_report", {}, `/reports/${s.weeklyReportId}`]);
  if (s.trophyClose && s.trophyClose.remaining > 0) out.push(["nudge.trophy_close", { trophy: s.trophyClose.title, remaining: String(s.trophyClose.remaining) }, "/trophies"]);
  if (!s.minor && s.social) out.push(["nudge.social_new", { social: socialText(s.social) }, "/notifications"]);
  return out;
}

function fill(text: string, vars: Record<string, string | null>): string | null {
  let missing = false;
  const r = text.replace(/\{(\w+)\}/g, (_, k: string) => {
    const v = vars[k];
    if (v === null || v === undefined || v === "") missing = true;
    return v ?? "";
  });
  return missing ? null : r;
}

/**
 * The single most meaningful nudge for this learner now, or null when there is nothing real to say.
 * Pure: no I/O, no clock, no randomness.
 */
export function pickNudge(s: LearnerState, templates: readonly NudgeTemplate[], o: { now: Date; returnAfterDays?: number }): PlannedNudge | null {
  const byKey = new Map(templates.filter((t) => t.active).map((t) => [t.key, t]));
  for (const [key, vars, route] of candidates(s, o.now, o.returnAfterDays ?? 3)) {
    const t = byKey.get(key);
    if (!t || (s.minor && t.category === "social")) continue;
    const title = fill(t.title, vars);
    const body = fill(t.body, vars);
    if (title && body) return { templateKey: t.key, trigger: t.trigger, category: t.category, title, body, route };
  }
  return null;
}
