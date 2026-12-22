import { CORE_ACTIONS } from "./events.js";

export interface DailyRow {
  istDay: string;
  metric: string;
  key: string;
  value: number;
}

export interface EngagementCard {
  key: string;
  ok: boolean;
  reason: string | null;
  data: Record<string, unknown> | null;
}

/** Smallest group Desk may show. A count below this could point at one person, so it is hidden (null). */
export const MIN_GROUP_SIZE = 5;
const visible = (n: number) => n >= MIN_GROUP_SIZE;

const rate = (num: number, den: number) => (den > 0 ? Math.round((num / den) * 1000) / 1000 : null);

/**
 * Desk Growth engagement cards from the daily rollup (aggregates only). Every rate is null until it has a base.
 * `days` is the IST day list of the range, oldest first.
 */
export function engagementCards(rows: readonly DailyRow[], days: readonly string[], opens: readonly { templateKey: string; sent: number; opened: number }[]): EngagementCard[] {
  const inRange = new Set(days);
  const r = rows.filter((x) => inRange.has(x.istDay));
  // Daily group counts under MIN_GROUP_SIZE are left out of every sum.
  const sum = (metric: string) => r.filter((x) => x.metric === metric && visible(x.value)).reduce((a, x) => a + x.value, 0);
  const on = (metric: string, day: string) => {
    const v = r.find((x) => x.metric === metric && x.istDay === day && x.key === "")?.value ?? 0;
    return visible(v) ? v : null;
  };
  const last = days[days.length - 1] ?? "";

  const cohortSize = new Map(rows.filter((x) => x.metric === "cohort_size").map((x) => [x.key, x.value]));
  const retention = (n: number) => {
    const ret = r.filter((x) => x.metric === `ret_d${n}`);
    return rate(
      ret.reduce((a, x) => a + x.value, 0),
      ret.reduce((a, x) => a + (cohortSize.get(x.key) ?? 0), 0),
    );
  };

  const byKey = (metric: string) => {
    const m = new Map<string, number>();
    for (const x of r.filter((y) => y.metric === metric && visible(y.value))) m.set(x.key, (m.get(x.key) ?? 0) + x.value);
    return [...m.entries()].sort((a, b) => b[1] - a[1]);
  };
  const features: Record<string, number> = {};
  for (const x of r.filter((y) => y.metric.startsWith("feature:") && visible(y.value))) {
    const f = x.metric.slice("feature:".length);
    features[f] = (features[f] ?? 0) + x.value;
  }

  const started = sum("users:onboarding_step");
  const completed = sum("users:onboarding_done");
  const card = (key: string, data: Record<string, unknown>): EngagementCard => ({ key, ok: true, reason: null, data });
  const funnel = ["app_first_open", "first_lesson_complete", "paywall_view"];
  const base = sum(`users:${funnel[0]}`);
  const conversion = funnel.map((event, i) => {
    const users = sum(`users:${event}`);
    return { event, users: visible(users) ? users : null, rate: i > 0 && visible(users) ? rate(users, base) : null };
  });
  return [
    card("engagement_active", { dau: days.map((d) => on("dau", d)), wau: on("wau", last), sessionsPerActive: rate(on("sessions", last) ?? 0, on("dau", last) ?? 0) }),
    card("engagement_retention", { d1: retention(1), d3: retention(3), d7: retention(7), d30: retention(30) }),
    card("engagement_onboarding", { started, completed, rate: rate(completed, started), steps: byKey("funnel:onboarding").map(([step, users]) => ({ step, users })) }),
    card("engagement_core_actions", Object.fromEntries(CORE_ACTIONS.map((a) => [a, sum(`users:${a}`)]))),
    card("engagement_features", features),
    card("engagement_screens", { minGroup: MIN_GROUP_SIZE, screens: byKey("screen").slice(0, 10).map(([screen, users]) => ({ screen, users })) }),
    card("engagement_conversion", { minGroup: MIN_GROUP_SIZE, steps: conversion }),
    card("engagement_notifications", { templates: opens.map((o) => ({ ...o, openRate: rate(o.opened, o.sent) })) }),
  ];
}
