import { createHmac } from "node:crypto";
import { istDayKey } from "../../../shared/index.js";

/**
 * Desk "Email and OTP usage" (ADMIN). Pure: the API adapter reads the log table, the quota counters and the abuse log,
 * and this turns them into what the screen shows. Nothing here holds an email address, a code or a key.
 */

export const EMAIL_PROVIDERS = ["brevo", "smtp", "resend"] as const;
export type EmailProvider = (typeof EMAIL_PROVIDERS)[number];
/** What was being sent. `login` covers sign-up and sign-in codes. */
export const EMAIL_PURPOSES = ["login", "password_reset", "guardian", "delete_account", "desk", "other"] as const;
export type EmailPurpose = (typeof EMAIL_PURPOSES)[number];
export const EMAIL_OUTCOMES = ["sent", "failed", "quota_exhausted", "skipped"] as const;
export type EmailOutcome = (typeof EMAIL_OUTCOMES)[number];

/** Counted rows of "EmailSendLog", already grouped by IST day, provider, purpose and outcome. */
export interface EmailLogRow { dayKey: string; provider: string; purpose: string; outcome: string; count: number }
/** Rows of "EmailSendCount": the quota gate's own counters. Provider "otp" is the code budget. */
export interface EmailCounterRow { provider: string; dayKey: string; count: number }
export interface EmailFailureRow { at: Date; provider: string; purpose: string; errorCode: string }
export interface AbuseRefusalRow { dayKey: string; reason: string; count: number }

export interface EmailUsageInput {
  now: Date;
  rows: readonly EmailLogRow[];
  counters: readonly EmailCounterRow[];
  failures: readonly EmailFailureRow[];
  abuse: { refusals: readonly AbuseRefusalRow[]; blocksActive: number };
  config: {
    limits: Record<EmailProvider, number>;
    configured: Record<EmailProvider, boolean>;
    primary: EmailProvider;
    fallback: EmailProvider | "none";
    otpDailyBudget: number;
    /** Share of the budget sign-up codes may use (0.8). */
    signupShare: number;
    guardEnabled: boolean;
  };
  /** False when the log table does not exist yet (its SQL has not been run). */
  logReady: boolean;
}

export interface OutcomeCounts { sent: number; failed: number; quotaExhausted: number; skipped: number }
export type UsageLevel = "ok" | "warn" | "full" | "off";

export interface ProviderUsage {
  provider: EmailProvider;
  configured: boolean;
  role: "primary" | "fallback" | "unused";
  dailyLimit: number;
  /** Sends the quota gate has counted today (attempts it let through). */
  used: number;
  percentUsed: number | null;
  remaining: number;
  level: UsageLevel;
  today: OutcomeCounts;
  days: ({ dayKey: string } & OutcomeCounts)[];
  byPurpose: ({ purpose: string } & OutcomeCounts)[];
}

export interface EmailUsageReport {
  generatedAt: string;
  dayKey: string;
  recording: { tableReady: boolean; hasData: boolean };
  providers: ProviderUsage[];
  purposesToday: ({ purpose: string } & OutcomeCounts)[];
  abuse: {
    guardEnabled: boolean;
    refusedToday: number;
    refusedByReason: { reason: string; today: number; last7Days: number }[];
    blocksActive: number;
    disposableRefusalsToday: number;
    budget: { used: number; limit: number; percentUsed: number | null; signupStopAt: number; signupStopped: boolean };
  };
  failures: { at: string; provider: string; purpose: string; errorCode: string }[];
}

function slot<K, V>(m: Map<K, V>, key: K, make: () => V): V {
  const have = m.get(key);
  if (have !== undefined) return have;
  const made = make();
  m.set(key, made);
  return made;
}
const empty = (): OutcomeCounts => ({ sent: 0, failed: 0, quotaExhausted: 0, skipped: 0 });
const add = (c: OutcomeCounts, outcome: string, n: number) => {
  if (outcome === "sent") c.sent += n;
  else if (outcome === "failed") c.failed += n;
  else if (outcome === "quota_exhausted") c.quotaExhausted += n;
  else if (outcome === "skipped") c.skipped += n;
};
const pct = (used: number, limit: number) => (limit > 0 ? Math.min(100, Math.floor((used * 100) / limit)) : null);
const levelOf = (used: number, limit: number): UsageLevel => (limit <= 0 ? "off" : used >= limit ? "full" : used * 100 >= limit * 80 ? "warn" : "ok");

/** Seven IST day keys ending today, oldest first. */
export function lastSevenDays(now: Date): string[] {
  return Array.from({ length: 7 }, (_, i) => istDayKey(new Date(now.getTime() - (6 - i) * 86_400_000)));
}

export function composeEmailUsage(input: EmailUsageInput): EmailUsageReport {
  const { now, config } = input;
  const today = istDayKey(now);
  const days = lastSevenDays(now);
  const inWindow = (d: string) => days.includes(d);
  const rows = input.rows.filter((r) => inWindow(r.dayKey));
  const providersSeen = new Set(rows.map((r) => r.provider));

  const shown = EMAIL_PROVIDERS.filter((p) => p !== "resend" || config.configured.resend || providersSeen.has("resend") || config.primary === "resend" || config.fallback === "resend");

  const providers: ProviderUsage[] = shown.map((provider) => {
    const mine = rows.filter((r) => r.provider === provider);
    const todayCounts = empty();
    const byPurpose = new Map<string, OutcomeCounts>();
    for (const r of mine.filter((x) => x.dayKey === today)) {
      add(todayCounts, r.outcome, r.count);
      add(slot(byPurpose, r.purpose, empty), r.outcome, r.count);
    }
    const perDay = days.map((dayKey) => {
      const c = empty();
      for (const r of mine.filter((x) => x.dayKey === dayKey)) add(c, r.outcome, r.count);
      return { dayKey, ...c };
    });
    const limit = config.limits[provider];
    const counter = input.counters.find((c) => c.provider === provider && c.dayKey === today)?.count ?? 0;
    const used = Math.max(counter, todayCounts.sent);
    return {
      provider,
      configured: config.configured[provider],
      role: provider === config.primary ? "primary" : provider === config.fallback ? "fallback" : "unused",
      dailyLimit: limit,
      used,
      percentUsed: pct(used, limit),
      remaining: Math.max(0, limit - used),
      level: levelOf(used, limit),
      today: todayCounts,
      days: perDay,
      byPurpose: purposeList(byPurpose),
    };
  });

  const all = new Map<string, OutcomeCounts>();
  for (const r of rows.filter((x) => x.dayKey === today)) add(slot(all, r.purpose, empty), r.outcome, r.count);

  const reasons = new Map<string, { today: number; last7Days: number }>();
  for (const r of input.abuse.refusals.filter((x) => inWindow(x.dayKey))) {
    const e = slot(reasons, r.reason, () => ({ today: 0, last7Days: 0 }));
    e.last7Days += r.count;
    if (r.dayKey === today) e.today += r.count;
  }
  const refusedByReason = [...reasons].map(([reason, v]) => ({ reason, ...v })).sort((a, b) => b.last7Days - a.last7Days || a.reason.localeCompare(b.reason));
  const budgetUsed = input.counters.find((c) => c.provider === "otp" && c.dayKey === today)?.count ?? 0;
  const signupStopAt = Math.floor(Math.max(0, config.otpDailyBudget) * config.signupShare);

  return {
    generatedAt: now.toISOString(),
    dayKey: today,
    recording: { tableReady: input.logReady, hasData: input.logReady && rows.length > 0 },
    providers,
    purposesToday: purposeList(all),
    abuse: {
      guardEnabled: config.guardEnabled,
      refusedToday: refusedByReason.reduce((n, r) => n + r.today, 0),
      refusedByReason,
      blocksActive: input.abuse.blocksActive,
      disposableRefusalsToday: reasons.get("disposable_domain")?.today ?? 0,
      budget: { used: budgetUsed, limit: config.otpDailyBudget, percentUsed: pct(budgetUsed, config.otpDailyBudget), signupStopAt, signupStopped: budgetUsed >= signupStopAt },
    },
    failures: [...input.failures]
      .sort((a, b) => b.at.getTime() - a.at.getTime())
      .slice(0, 20)
      .map((f) => ({ at: f.at.toISOString(), provider: f.provider, purpose: f.purpose, errorCode: f.errorCode })),
  };
}

function purposeList(m: Map<string, OutcomeCounts>) {
  const rank = (p: string) => EMAIL_PURPOSES.indexOf(p as EmailPurpose);
  return [...m]
    .map(([purpose, c]) => ({ purpose, ...c }))
    .sort((a, b) => (rank(a.purpose) === -1 ? 99 : rank(a.purpose)) - (rank(b.purpose) === -1 ? 99 : rank(b.purpose)));
}

/**
 * A short, safe code for a failed send: an HTTP status, a transport code like EAUTH, "not_configured", or "send_failed".
 * Never message text, so an address or a key can not end up in the log.
 */
export function emailErrorCode(provider: string, err: unknown): string {
  const message = err instanceof Error ? err.message : "";
  const status = /responded (\d{3})/.exec(message);
  if (status) return `http_${status[1]}`;
  if (/(?:is|are) not set/.test(message)) return "not_configured";
  const code = (err as { code?: unknown } | null)?.code;
  if (typeof code === "string" && /^[A-Za-z0-9_]{2,24}$/.test(code)) return code;
  void provider;
  return "send_failed";
}

/** First 12 hex characters of a keyed hash of the lower-cased address: enough to see one mailbox repeating, not enough to learn it. */
export const mailboxHash = (pepper: string, email: string): string =>
  createHmac("sha256", pepper).update(`email-log:${email.trim().toLowerCase()}`).digest("hex").slice(0, 12);
