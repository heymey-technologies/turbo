/**
 * Runtime settings (plan v2: "no static business values"). Only keys listed here exist: Desk cannot invent one, so no
 * setting can turn a game or referral prize into Sparks (money/game firewall). Every change is ADMIN-only and audited.
 * Defaults match the fallbacks the owning modules use in code.
 */
import type { AuditApi } from "../../audit/index.js";
import { AI_DOUBT_PLAN_LIMITS, DomainError, type Actor, type Clock, type SettingsPort } from "../../../shared/index.js";

export type SettingDef =
  | { kind: "int"; description: string; default: number; min: number; max: number }
  | { kind: "text"; description: string; default: string; maxLength: number };

export const KNOWN_SETTINGS: Record<string, SettingDef> = {
  "referrals.reward_points": { kind: "int", description: "Points each side gets when an invited friend qualifies.", default: 100, min: 0, max: 1000 },
  "referrals.days_to_qualify": { kind: "int", description: "Different study days the friend needs before both sides are rewarded.", default: 3, min: 1, max: 30 },
  "referrals.monthly_cap": { kind: "int", description: "Rewarded invites per learner per month.", default: 20, min: 0, max: 200 },
  "referrals.claim_window_days": { kind: "int", description: "Days after joining in which a friend can still use an invite code.", default: 14, min: 1, max: 90 },
  "economy.check_in_points": { kind: "int", description: "Points for the daily check-in.", default: 10, min: 0, max: 100 },
  "economy.check_in_xp": { kind: "int", description: "XP for the daily check-in.", default: 5, min: 0, max: 100 },
  "limits.mocks_per_month_free": { kind: "int", description: "Free plan: full mocks per exam per calendar month (IST). Sectional tests and State Mock Sunday are always free. Pro: every full mock.", default: 1, min: 0, max: 10 },
  "exam_hall.mock_target_full": { kind: "int", description: "Full mock tests the builder keeps ready per exam, made from reviewed questions in the exam's official pattern. 0 builds none.", default: 10, min: 0, max: 50 },
  "exam_hall.mock_target_sectional": { kind: "int", description: "Sectional tests the builder keeps ready per section of each exam's official pattern. 0 builds none.", default: 5, min: 0, max: 20 },
  "exam_hall.mock_free_full": { kind: "int", description: "How many of each exam's built full mocks are free for everyone. Later full mocks are Pro (free learners can still start one a week, see the weekly limit).", default: 2, min: 0, max: 10 },
  "exam_hall.mock_mix_easy": { kind: "int", description: "Difficulty mix of built full tests, easy share in percent (questions rated 1 or 2). Easy, medium and hard must add up to 100, or the default 20 / 50 / 30 is used.", default: 20, min: 0, max: 100 },
  "exam_hall.mock_mix_medium": { kind: "int", description: "Difficulty mix of built full tests, medium share in percent (questions rated 3).", default: 50, min: 0, max: 100 },
  "exam_hall.mock_mix_hard": { kind: "int", description: "Difficulty mix of built full tests, hard share in percent (questions rated 4 or 5). The test builder takes these first.", default: 30, min: 0, max: 100 },
  "limits.level_gate": { kind: "int", description: "Free plan: the last level that gets the larger daily practice allowance. From the next level the smaller one applies. Pro is never limited.", default: 10, min: 1, max: 100 },
  "limits.practice_daily_early": { kind: "int", description: "Free plan: practice questions counted per day up to the level gate.", default: 30, min: 0, max: 500 },
  "limits.practice_daily_later": { kind: "int", description: "Free plan: practice questions counted per day after the level gate.", default: 15, min: 0, max: 500 },
  "limits.tracks_free": { kind: "int", description: "Free plan: exams (tracks) a learner can follow.", default: 1, min: 1, max: 3 },
  "limits.tracks_pro": { kind: "int", description: "Pro: exams (tracks) a learner can follow.", default: 3, min: 1, max: 3 },
  "limits.free_pyq_years": { kind: "int", description: "Free plan: how many of the latest paper years per exam are open. Pro: all years.", default: 2, min: 0, max: 10 },
  "limits.mistakes_free": { kind: "int", description: "Free plan: how many of the latest mistakes can be opened. Older ones are kept, not deleted. Pro: all.", default: 20, min: 0, max: 1000 },
  "limits.ai_doubt_free": { kind: "int", description: "Free plan: AI doubt help questions per month.", default: AI_DOUBT_PLAN_LIMITS.freePerMonth, min: 0, max: 100 },
  "limits.ai_doubt_pro": { kind: "int", description: "Pro: AI doubt help questions per day.", default: AI_DOUBT_PLAN_LIMITS.proPerDay, min: 0, max: 500 },
  "limits.squad_size_free": { kind: "int", description: "Free plan: members in a squad you start.", default: 10, min: 2, max: 200 },
  "limits.stats_free_weeks": { kind: "int", description: "Free plan: weeks of practice history in study statistics. Pro: the full history.", default: 2, min: 1, max: 8 },
  "limits.squad_size_pro": { kind: "int", description: "Pro: members in a squad you start.", default: 50, min: 2, max: 200 },
  "chest.odds": { kind: "text", description: "Daily chest prizes as JSON, e.g. [{\"points\":5,\"weight\":50}]. Points only (1-100 each); a bad value falls back to the default.", default: '[{"points":5,"weight":50},{"points":10,"weight":30},{"points":20,"weight":15},{"points":50,"weight":5}]', maxLength: 500 },
  "feed.post_max_length": { kind: "int", description: "Longest feed post, in characters.", default: 1500, min: 200, max: 1500 },
  // Boost (r30). A spend of bought Sparks, never a reward. Off until the founder sets the price and switches it on.
  "boost.enabled": { kind: "int", description: "1 shows Boost on learners' own posts. 0 hides it (running boosts still finish). Set the price below first.", default: 0, min: 0, max: 1 },
  "boost.cost_sparks": { kind: "int", description: "Sparks one boost costs. Sparks are only bought; a boost is a spend.", default: 50, min: 0, max: 5000 },
  "boost.hours": { kind: "int", description: "Hours one boost runs.", default: 24, min: 1, max: 72 },
  "boost.max_live_slots": { kind: "int", description: "Most boosted posts lifted to the top of For you at once, per exam track. A boost never changes who may see a post or how it is moderated.", default: 2, min: 0, max: 5 },
  "feed.comment_max_length": { kind: "int", description: "Longest feed comment, in characters.", default: 600, min: 100, max: 600 },
  "institutions.seat_price_paise": { kind: "int", description: "Price of one institute seat for one month, in paise (the final price). Online checkout charges seats x months x this; a plan recorded by staff without a price uses seats x this. 0 keeps online purchase off and makes staff type the price.", default: 0, min: 0, max: 100_000_000 },
  "institutions.invite_expiry_days": { kind: "int", description: "Days a new batch invite code works for.", default: 30, min: 1, max: 365 },
  "institutions.max_seats_per_plan": { kind: "int", description: "Most seats one seat plan may hold.", default: 10000, min: 1, max: 100000 },
  "billing.price_note": { kind: "text", description: "The line shown under prices. Prices are final: nothing is added at checkout.", default: "The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and in the app.", maxLength: 300 },
  "billing.pro_features": { kind: "text", description: "What Pro gives, one line each (up to 8), shown on the Pro screen. Plain facts only.", default: "Unlimited practice and full mock tests\nFull Sunday Report and readiness trend\nAI doubt help\nOffline study packs\nDetailed study statistics", maxLength: 600 },
  "billing.seller_name": { kind: "text", description: "Seller name printed on receipts.", default: "HeyMey Technologies", maxLength: 120 },
  "billing.seller_registration": { kind: "text", description: "Registration line printed on receipts.", default: "MSME (Udyam) registration: UDYAM-TN-03-0218546", maxLength: 120 },
  "billing.support_email": { kind: "text", description: "Support email printed on receipts.", default: "support@heymey.app", maxLength: 120 },
  "billing.refund_window_days": { kind: "int", description: "Days after a payment in which a learner can refund their first Pro purchase or an unspent Sparks pack from the app.", default: 7, min: 0, max: 30 },
  "billing.refund_max_mocks": { kind: "int", description: "A first Pro purchase is refundable from the app only while the learner has started fewer full mock tests than this since paying.", default: 3, min: 0, max: 20 },
  // Cam study rooms (ADR 0016). Free public STUN only by default; TURN is optional and blank.
  "rooms.stun_urls": {
    kind: "text",
    description: "Comma separated STUN servers for cam study rooms (stun: URLs).",
    default: "stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302,stun:stun.cloudflare.com:3478",
    maxLength: 500,
  },
  "rooms.turn_url": { kind: "text", description: "Optional TURN server URLs (turn: or turns:, comma separated). Blank = none.", default: "", maxLength: 500 },
  "rooms.turn_username": { kind: "text", description: "Optional TURN username. Blank = none.", default: "", maxLength: 200 },
  "rooms.turn_credential": { kind: "text", description: "Optional TURN password. Shown to people in a room, so use a limited, rotating credential.", default: "", maxLength: 200 },
  "billing.autopay_enabled": { kind: "int", description: "1 lets learners start auto-renewing plans (UPI Autopay or card). 0 stops new ones; running ones are untouched.", default: 1, min: 0, max: 1 },
  "billing.track_addon_required": { kind: "int", description: "1 makes Pro features on a 2nd or 3rd track need the extra-tracks add-on. 0: Pro covers every track. Turn on together with the add-on product.", default: 0, min: 0, max: 1 },
  "billing.pre_debit_notice": { kind: "text", description: "Pre-debit notice text shown under auto-renewing plans.", default: "Before each auto-renew charge, your bank or UPI app sends you a pre-debit notice at least 24 hours ahead with the amount and date. Stop auto-renew here any time; the time you have paid for stays.", maxLength: 400 },
  // In-app updates (reworked 2026-12-03). Android apps compare build numbers (one ever-growing versionCode shared by
  // the GitHub APK and the Play build). The newest GitHub build is read from the release CI publishes, not typed here.
  "app.android.soft_update": { kind: "int", description: "1 offers the newest GitHub APK to older Android apps as a prompt they can dismiss. 0 offers nothing (a required update below still applies).", default: 1, min: 0, max: 1 },
  "app.android.min_build": { kind: "int", description: "Oldest GitHub APK build that may still run. Older apps must update before they continue. 0 = no requirement. Raise only for a breaking change; Desk's App updates card fills in the latest build for you.", default: 0, min: 0, max: 2_100_000_000 },
  "app.android.release_notes": { kind: "text", description: "What changed in the latest version, in plain words. Shown in the update prompt.", default: "Fixes and small improvements.", maxLength: 600 },
  "app.android.min_version": { kind: "text", description: "Only for apps installed before build numbers (December 2026): version names below this must update, e.g. 0.1.1. Leave 0.0.0 otherwise.", default: "0.0.0", maxLength: 20 },
  "app.play.latest_build": { kind: "int", description: "Build number live on Google Play. Play apps older than it are offered the update. 0 = no Play release yet.", default: 0, min: 0, max: 2_100_000_000 },
  "app.play.min_build": { kind: "int", description: "Oldest Google Play build that may still run. Never set it above the build live on Play. 0 = no requirement.", default: 0, min: 0, max: 2_100_000_000 },
  "institutions.max_checkout_paise": { kind: "int", description: "Most one online seat-plan checkout may charge, in paise.", default: 50000000, min: 100, max: 1000000000 },
  "ai.lesson_drafts_enabled": { kind: "int", description: "1 lets Studio ask the AI gateway for lesson drafts (free models first). A draft reaches learners only when someone submits it. 0 turns it off.", default: 0, min: 0, max: 1 },
  "content.auto_publish": { kind: "int", description: "1 puts a question or lesson live as soon as it is submitted in Studio and passes the automatic checks; it stays marked as not yet verified until a person checks it. 0 makes it wait for a reviewer.", default: 1, min: 0, max: 1 },
  "papers.auto_publish": { kind: "int", description: "1 publishes past-paper questions that pass every automatic check and have an official answer, and official papers. 0 makes them wait in Desk.", default: 1, min: 0, max: 1 },
  "exam_alerts.auto_publish": { kind: "int", description: "1 publishes an official notice as an Exam Alert when the exam and dates were read from the official page. 0 makes it wait in Desk.", default: 1, min: 0, max: 1 },
  "papers.publish_figures": { kind: "int", description: "1 shows cropped figure pictures from approved paper questions to learners. Keep 0 until the lawyer has confirmed how much of each exam body's papers may be shown.", default: 0, min: 0, max: 1 },
};

const GROUPS: Record<string, string> = {
  limits: "Plans and limits",
  referrals: "Referrals",
  economy: "Rewards",
  chest: "Rewards",
  exam_hall: "Mocks",
  feed: "Feed",
  institutions: "Institutions",
  boost: "Post boost",
  billing: "Billing and invoices",
  rooms: "Study rooms",
  app: "App updates",
  ai: "AI",
  papers: "Papers",
  content: "Content",
  exam_alerts: "Exam Alerts",
};

/** The group a setting belongs to, from the part of its key before the first dot. */
export const settingGroup = (key: string) => GROUPS[key.split(".")[0] ?? ""] ?? "Other";

/** What changing it does. Every setting is read through the settings reader, which keeps values for up to a minute. */
export function settingEffect(key: string, def: SettingDef): string {
  const range = def.kind === "int" ? `Whole number from ${def.min} to ${def.max}; default ${def.default}.` : `Text up to ${def.maxLength} characters.`;
  const live = key.startsWith("app.")
    ? "Apps read it when they open or come back after a while, within a minute of the change."
    : "Takes effect within a minute, with no release needed.";
  return `${live} ${range}`;
}

export interface SettingRow {
  key: string;
  value: unknown;
  updatedBy: string | null;
  updatedAt: Date | null;
}

export interface SettingStore {
  all(): Promise<SettingRow[]>;
  set(key: string, value: unknown, by: string, at: Date): Promise<void>;
}

export interface SettingDeps {
  store: SettingStore;
  audit: AuditApi;
  clock: Clock;
  onChange?: () => void;
}

function valid(def: SettingDef, v: unknown): boolean {
  if (def.kind === "int") return typeof v === "number" && Number.isInteger(v) && v >= def.min && v <= def.max;
  return typeof v === "string" && v.trim().length > 0 && v.length <= def.maxLength;
}

export async function listSettings(d: SettingDeps) {
  const rows = new Map((await d.store.all()).map((r) => [r.key, r]));
  return Object.entries(KNOWN_SETTINGS).map(([key, def]) => {
    const row = rows.get(key);
    return {
      key,
      ...def,
      group: settingGroup(key),
      effect: settingEffect(key, def),
      value: row && valid(def, row.value) ? (row.value as number | string) : def.default,
      updatedBy: row?.updatedBy ?? null,
      updatedAt: row?.updatedAt ?? null,
    };
  });
}

export async function setSetting(d: SettingDeps, actor: Actor, key: string, value: unknown) {
  if (actor.role !== "ADMIN" || !actor.userId) throw new DomainError("FORBIDDEN");
  const def = KNOWN_SETTINGS[key];
  if (!def) throw new DomainError("NOT_FOUND");
  const v = typeof value === "string" ? value.trim() : value;
  if (!valid(def, v)) throw new DomainError("VALIDATION_FAILED", { field: "value" });
  const before = (await listSettings(d)).find((s) => s.key === key)?.value;
  await d.store.set(key, v, actor.userId, d.clock.now());
  d.onChange?.();
  await d.audit.record({ actor, action: "setting.set", target: `setting:${key}`, before: { value: before }, after: { value: v } });
  return { key, value: v as number | string };
}

const CACHE_MS = 60_000;

/** The port other modules read through. One query per instance per minute; a failed read serves the fallback. */
export function createSettingsReader(d: { store: SettingStore; clock: Clock }): SettingsPort & { invalidate(): void } {
  let cache: { at: number; values: Map<string, unknown> } | null = null;
  const values = async () => {
    const now = d.clock.now().getTime();
    if (!cache || now - cache.at >= CACHE_MS) {
      try {
        cache = { at: now, values: new Map((await d.store.all()).map((r) => [r.key, r.value])) };
      } catch {
        return new Map<string, unknown>();
      }
    }
    return cache.values;
  };
  return {
    int: async (key, fallback) => {
      const v = (await values()).get(key);
      return typeof v === "number" && Number.isInteger(v) ? v : fallback;
    },
    text: async (key, fallback) => {
      const v = (await values()).get(key);
      return typeof v === "string" && v.trim() ? v : fallback;
    },
    invalidate: () => void (cache = null),
  };
}
