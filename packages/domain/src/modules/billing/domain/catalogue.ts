/**
 * What HeyMey sells (plan v2 §7). Products live in the `Product` table and are edited in Desk Finance (ADMIN, audited).
 * CATALOGUE below is only the seed: the founder-approved proposal prices that infra/supabase/sql/014_seed_settings.sql
 * inserts once. Prices are integer paise and final: no tax or fee is added at checkout (docs/PRICING.md). Pro is prepaid and never renews on its own.
 * Sparks buy cosmetics only and are never a prize (money/game firewall).
 */
export type ProductId = string;
export type ProductKind = "pro" | "exam_pass" | "sparks" | "pro_sub" | "track_addon";

export interface ProductDef {
  id: ProductId;
  kind: ProductKind;
  title: string;
  description: string;
  pricePaise: number;
  days: number | null;
  sparks: number | null;
  badge: string | null;
  active: boolean;
  sortOrder: number;
  updatedBy: string | null;
  updatedAt: Date | null;
  /** Recurring products only: the Razorpay plan, created on first use and cleared when the price changes. */
  razorpayPlanId?: string | null;
  /** Razorpay plans by `<mode>:<amountPaise>`: a promo price gets its own plan, the normal price keeps its plan. */
  razorpayPlans?: Record<string, string> | null;
  /** The real original price. A promo exists only while this is above `pricePaise` (and the end time, if any, is ahead). */
  listPricePaise?: number | null;
  promoLabel?: string | null;
  promoEndsAt?: Date | null;
}

/** What the learner sees while a real promo runs. Every number comes from the two stored prices. */
export interface PromoState {
  listPricePaise: number;
  pricePaise: number;
  percentOff: number;
  label: string | null;
  endsAt: Date | null;
}

/** Whole percent off, rounded down so a discount is never overstated. */
export const percentOffOf = (listPaise: number, pricePaise: number): number =>
  listPaise > 0 && pricePaise < listPaise ? Math.floor(((listPaise - pricePaise) * 100) / listPaise) : 0;

/**
 * The promo running now, or null. Active only when a list price is set above the current price and the end time, if
 * any, is still in the future (the end instant itself is already over).
 */
export function promoOf(p: Pick<ProductDef, "pricePaise" | "listPricePaise" | "promoLabel" | "promoEndsAt">, now: Date): PromoState | null {
  const list = p.listPricePaise;
  if (list == null || !(list > p.pricePaise)) return null;
  if (p.promoEndsAt && !(p.promoEndsAt.getTime() > now.getTime())) return null;
  const percentOff = percentOffOf(list, p.pricePaise);
  if (percentOff < 1) return null;
  return { listPricePaise: list, pricePaise: p.pricePaise, percentOff, label: p.promoLabel?.trim() || null, endsAt: p.promoEndsAt ?? null };
}

/**
 * The price charged right now: the promo price while a promo runs, the list price once an expired promo is left behind,
 * otherwise the stored price. The server reads this once when an order or subscription is created.
 */
export function effectivePricePaise(p: Pick<ProductDef, "pricePaise" | "listPricePaise" | "promoLabel" | "promoEndsAt">, now: Date): number {
  if (promoOf(p, now)) return p.pricePaise;
  const list = p.listPricePaise;
  return list != null && list > p.pricePaise ? list : p.pricePaise;
}

/** Price per month for a plan of `days` days; null for a one-time product with no period. Rounded to the nearest paisa. */
export function perMonthPaise(pricePaise: number, days: number | null): number | null {
  const months = days === 30 ? 1 : days === 90 ? 3 : days === 365 ? 12 : null;
  return months ? Math.round(pricePaise / months) : null;
}

/** Kinds sold as a Razorpay subscription (UPI Autopay or card mandate). Never sold as a one-time order. */
export const RECURRING_KINDS: readonly ProductKind[] = ["pro_sub", "track_addon"];
export const isRecurring = (kind: ProductKind) => RECURRING_KINDS.includes(kind);

/** Razorpay plan period for a recurring product's `days`. Only these three lengths are sold. */
export function planPeriodOf(days: number | null): { period: "monthly" | "yearly"; interval: number; months: number } | null {
  if (days === 30) return { period: "monthly", interval: 1, months: 1 };
  if (days === 90) return { period: "monthly", interval: 3, months: 3 };
  if (days === 365) return { period: "yearly", interval: 1, months: 12 };
  return null;
}

/** Order product code for an institute seat plan. Not a catalogue row: the amount is seats x the Desk seat price. */
export const SEAT_PLAN_PRODUCT = "seat_plan";

const seed = (p: Omit<ProductDef, "active" | "updatedBy" | "updatedAt">): ProductDef => ({ ...p, active: true, updatedBy: null, updatedAt: null });

export const CATALOGUE: readonly ProductDef[] = [
  seed({ id: "pro_1m", kind: "pro", title: "Pro for 1 month", description: "Unlimited practice and mocks, full reports, AI doubt help, offline packs. Does not renew on its own.", pricePaise: 12_900, days: 30, sparks: null, badge: null, sortOrder: 10 }),
  seed({ id: "pro_3m", kind: "pro", title: "Pro for 3 months", description: "Everything in Pro for 90 days. Does not renew on its own.", pricePaise: 33_900, days: 90, sparks: null, badge: null, sortOrder: 20 }),
  seed({ id: "pro_12m", kind: "pro", title: "Pro for 12 months", description: "Everything in Pro for 365 days. Does not renew on its own.", pricePaise: 84_900, days: 365, sparks: null, badge: "Best value", sortOrder: 30 }),
  seed({ id: "exam_pass", kind: "exam_pass", title: "Exam Pass", description: "Pro until your exam date, up to 12 months. Pay once.", pricePaise: 42_900, days: 365, sparks: null, badge: null, sortOrder: 40 }),
  seed({ id: "sparks_100", kind: "sparks", title: "100 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 2_900, days: null, sparks: 100, badge: null, sortOrder: 50 }),
  seed({ id: "sparks_300", kind: "sparks", title: "300 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 6_900, days: null, sparks: 300, badge: null, sortOrder: 60 }),
  seed({ id: "sparks_800", kind: "sparks", title: "800 Sparks", description: "For avatar frames, themes and Map skins. Cosmetic only.", pricePaise: 16_900, days: null, sparks: 800, badge: null, sortOrder: 70 }),
];

/**
 * Recurring products, seeded by infra/supabase/sql/014_seed_settings.sql. Pro autopay uses the same prices as prepaid Pro
 * (founder to confirm). The track add-on starts switched off: it takes effect only once the founder turns on both the
 * product and the `billing.track_addon_required` setting, so nobody can pay for something that does nothing.
 */
export const RECURRING_SEED: readonly ProductDef[] = [
  seed({ id: "pro_sub_1m", kind: "pro_sub", title: "Pro monthly, auto-renew", description: "Everything in Pro. Renews every month by UPI Autopay or card until you stop it. Stop any time in one tap.", pricePaise: 12_900, days: 30, sparks: null, badge: null, sortOrder: 15 }),
  seed({ id: "pro_sub_3m", kind: "pro_sub", title: "Pro every 3 months, auto-renew", description: "Everything in Pro. Renews every 3 months by UPI Autopay or card until you stop it.", pricePaise: 33_900, days: 90, sparks: null, badge: null, sortOrder: 25 }),
  seed({ id: "pro_sub_12m", kind: "pro_sub", title: "Pro yearly, auto-renew", description: "Everything in Pro. Renews every year by UPI Autopay or card until you stop it.", pricePaise: 84_900, days: 365, sparks: null, badge: null, sortOrder: 35 }),
  { ...seed({ id: "track_addon_1m", kind: "track_addon", title: "Extra tracks add-on", description: "Pro readiness bars and trend on your 2nd and 3rd track, not only your main one. Renews monthly until you stop it.", pricePaise: 4_900, days: 30, sparks: null, badge: null, sortOrder: 45 }), active: false },
];

/** Fallback for the `billing.pro_features` setting: what Pro gives, one line each. Plain facts, no pressure words. */
export const DEFAULT_PRO_FEATURES: readonly string[] = [
  "Unlimited practice and full mock tests",
  "Full Sunday Report and readiness trend",
  "AI doubt help",
  "Offline study packs",
  "Detailed study statistics",
];
export const PRO_FEATURES_MAX = 8;

/** Fallback for the `billing.price_note` setting. */
export const PRICE_NOTE = "The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and in the app.";

/** Desk price bounds: 1 rupee to 1,00,000 rupees. */
export const PRICE_MIN_PAISE = 100;
export const PRICE_MAX_PAISE = 10_000_000;

export interface ProductPatch {
  title?: string;
  description?: string;
  pricePaise?: number;
  badge?: string | null;
  active?: boolean;
  listPricePaise?: number | null;
  promoLabel?: string | null;
  promoEndsAt?: Date | null;
  /** Must equal the product id when the price changes. */
  confirm?: string;
}

/** Desk promo editor input. `endsAt` null means no end time. */
export interface PromoInput {
  listPricePaise: number;
  pricePaise: number;
  label: string | null;
  endsAt: Date | null;
  /** The product id typed back. */
  confirm?: string;
}

export const PROMO_LABEL_MAX = 30;
