/**
 * First-party product events. The name list is fixed: anything else is dropped, so free text never reaches the table.
 * Props are short codes and numbers; keys and values that could carry personal data are stripped.
 */
export const EVENT_NAMES = [
  "app_open",
  "session_start",
  "screen_view",
  "onboarding_step",
  "onboarding_done",
  "lesson_start",
  "lesson_complete",
  "lit_check_pass",
  "practice_done",
  "mock_start",
  "mock_submit",
  "focus_start",
  "focus_done",
  "feature_open",
  "notification_open",
  "next_action_tap",
  "paywall_view",
  // Sent by the app today (dart/hm_features analytics.dart `Ev`).
  "action_start",
  "activity_done",
  "next_chosen",
  "done_for_today",
  "notify_prompt",
  "milestone",
  // Funnel: first launch after install, and the learner's first finished lesson.
  "app_first_open",
  "first_lesson_complete",
] as const;
export type EventName = (typeof EVENT_NAMES)[number];

/** The four core study actions (Desk "core action completion"). */
export const CORE_ACTIONS = ["lesson_complete", "lit_check_pass", "practice_done", "mock_submit"] as const;

export const MAX_EVENTS_PER_BATCH = 50;
export const MAX_PROPS = 8;
/** Events older than this when they arrive are dropped (offline queues are flushed within a day or two). */
export const MAX_EVENT_AGE_MS = 2 * 86_400_000;

const KEY = /^[a-z][a-z0-9_]{0,31}$/;
const DENY_KEYS = /^(email|e_mail|mail|phone|mobile|name|nickname|full_name|query|q|text|body|message|note|comment|address|dob|birth)/;
/** Only these prop keys are stored (the app's list plus `feature` and `level` used by the rollup). */
export const ALLOWED_PROP_KEYS: readonly string[] = ["screen", "kind", "step", "count", "minutes", "source", "result", "category", "exam", "feature", "level"];
const SAFE_VALUE = /^[A-Za-z0-9_\-.:/ ]{0,64}$/;
const LONG_DIGITS = /\d{7,}/;

export type PropValue = string | number | boolean;
export interface SanitizedEvent {
  name: EventName;
  at: Date;
  props: Record<string, PropValue>;
}

export function sanitizeEvent(e: { name: string; at: string; props?: Record<string, unknown> | undefined }, now: Date): SanitizedEvent | null {
  if (!(EVENT_NAMES as readonly string[]).includes(e.name)) return null;
  const t = new Date(e.at).getTime();
  if (Number.isNaN(t) || t < now.getTime() - MAX_EVENT_AGE_MS) return null;
  const props: Record<string, PropValue> = {};
  for (const [k, v] of Object.entries(e.props ?? {})) {
    if (Object.keys(props).length >= MAX_PROPS) break;
    if (!ALLOWED_PROP_KEYS.includes(k) || !KEY.test(k) || DENY_KEYS.test(k)) continue;
    if (typeof v === "boolean" || (typeof v === "number" && Number.isFinite(v))) props[k] = v;
    else if (typeof v === "string" && SAFE_VALUE.test(v) && !LONG_DIGITS.test(v)) props[k] = v;
  }
  return { name: e.name as EventName, at: new Date(Math.min(t, now.getTime())), props };
}
