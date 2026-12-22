/**
 * What an institute may see about a learner who joins one of its batches (DPDP: informed, specific consent).
 * Changing this text or the list means a new `version`: learners are then asked again before joining.
 * The wording needs founder approval before launch (legal text).
 */
export const NOTICE_VERSION = "2026-11-30.1";

export const SHARED_ITEMS = [
  { key: "display_name", label: "Your display name" },
  { key: "study_hours", label: "Hours you study each week" },
  { key: "lamps_lit", label: "How many lamps you have lit on your Study Map" },
  { key: "mock_scores", label: "Your mock test scores" },
] as const;

export const NOT_SHARED = [
  "Your chats, squad messages and posts",
  "Your email, phone number, date of birth, district or any other personal details",
  "Your answers to individual questions, your mistakes and your notes",
  "Anything you do before you join or after you leave",
] as const;

export const NOTICE_SUMMARY =
  "If you join, the people who run this batch can see the items below, only while you are in it. You can leave at any time and they stop seeing anything straight away. Joining gives you HeyMey Pro for as long as your institute's seat lasts.";

export function currentNotice() {
  return {
    version: NOTICE_VERSION,
    shared: SHARED_ITEMS.map((i) => ({ key: i.key, label: i.label })),
    notShared: [...NOT_SHARED],
    summary: NOTICE_SUMMARY,
  };
}
