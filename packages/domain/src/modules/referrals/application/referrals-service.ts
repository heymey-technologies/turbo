import { randomInt } from "node:crypto";
import type { MyReferral } from "@heymey/contracts";
import { DomainError } from "../../../shared/errors.js";
import { istDayKey, type Clock, type SettingsPort } from "../../../shared/index.js";

/**
 * Invite friends (plan v2 Phase 4). A learner shares a short code; a friend uses it once, in their first days.
 * When the friend has studied on enough different IST days, both get Points. Points buy cosmetics and are never money:
 * rewards go through the economy firewall API only (FW-030). Qualification is checked when either side opens their
 * referral page, when the code is claimed, and by the nightly sweep job.
 * The numbers are Desk settings (`referrals.*`); REFERRAL_RULES are the fallbacks.
 */
export const REFERRAL_RULES = {
  rewardPoints: 100,
  daysToQualify: 3,
  /** Rewarded invites per referrer per IST month. Friends past the cap are still paid; the referrer is paid later. */
  monthlyCap: 20,
  claimWindowDays: 14,
} as const;

/** No 0/O, 1/I/L: easy to read aloud and type. */
export const CODE_ALPHABET = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
export const CODE_LENGTH = 7;
export const INVITE_LINK_BASE = "https://heymey.app/try?ref=";

export function generateInviteCode(): string {
  let s = "";
  for (let i = 0; i < CODE_LENGTH; i++) s += CODE_ALPHABET[randomInt(CODE_ALPHABET.length)];
  return s;
}

export interface ReferralRow {
  id: string;
  referrerId: string;
  inviteeId: string;
  code: string;
  claimedAt: Date;
  qualifiedAt: Date | null;
  inviteeRewardedAt: Date | null;
  referrerRewardedAt: Date | null;
  referrerRewardMonth: string | null;
}

export interface ReferralStore {
  codeOf(userId: string): Promise<string | null>;
  /** false = the code is taken by someone else (try another). Keeps an existing code for this user. */
  saveCode(userId: string, code: string): Promise<boolean>;
  ownerOf(code: string): Promise<string | null>;
  /** null = this invitee already has a referrer. */
  create(r: { referrerId: string; inviteeId: string; code: string; claimedAt: Date }): Promise<ReferralRow | null>;
  byInvitee(inviteeId: string): Promise<ReferralRow | null>;
  byReferrer(referrerId: string): Promise<ReferralRow[]>;
  referrerRewardsIn(referrerId: string, month: string): Promise<number>;
  update(id: string, patch: Partial<Pick<ReferralRow, "qualifiedAt" | "inviteeRewardedAt" | "referrerRewardedAt" | "referrerRewardMonth">>): Promise<void>;
  /** Referrals claimed since `since` that still owe someone a reward, by id after `afterId`. */
  unsettled(since: Date, afterId: string | null, limit: number): Promise<ReferralRow[]>;
}

/** Facts from `users`, passed in by the composition root. */
export interface ReferralPeoplePort {
  account(userId: string): Promise<{ isGuest: boolean; createdAt: Date } | null>;
}

/** Facts from `economy` (distinct IST days with learning XP). */
export interface ReferralActivityPort {
  studyDays(userId: string): Promise<number>;
}

/** The economy firewall API: Points only (idempotent per referral and user), plus a badge trophy. */
export interface ReferralRewardsPort {
  awardPoints(a: { userId: string; referralId: string; amount: number }): Promise<boolean>;
  awardTrophy(userId: string): Promise<void>;
}

export interface ReferralsDeps {
  store: ReferralStore;
  clock: Clock;
  people: ReferralPeoplePort;
  activity: ReferralActivityPort;
  rewards: ReferralRewardsPort;
  randomCode: () => string;
  settings: SettingsPort;
}

type Status = "joined" | "studying" | "rewarded";

const monthKey = (at: Date) => istDayKey(at).slice(0, 7);

export interface Rules {
  rewardPoints: number;
  daysToQualify: number;
  monthlyCap: number;
  claimWindowDays: number;
}

async function rulesOf(d: ReferralsDeps): Promise<Rules> {
  const [rewardPoints, daysToQualify, monthlyCap, claimWindowDays] = await Promise.all([
    d.settings.int("referrals.reward_points", REFERRAL_RULES.rewardPoints),
    d.settings.int("referrals.days_to_qualify", REFERRAL_RULES.daysToQualify),
    d.settings.int("referrals.monthly_cap", REFERRAL_RULES.monthlyCap),
    d.settings.int("referrals.claim_window_days", REFERRAL_RULES.claimWindowDays),
  ]);
  return { rewardPoints, daysToQualify, monthlyCap, claimWindowDays };
}

async function ensureCode(d: ReferralsDeps, userId: string): Promise<string> {
  const existing = await d.store.codeOf(userId);
  if (existing) return existing;
  for (let i = 0; i < 8; i++) {
    if (await d.store.saveCode(userId, d.randomCode())) {
      const saved = await d.store.codeOf(userId);
      if (saved) return saved;
    }
  }
  throw new DomainError("INTERNAL_ERROR", { reason: "invite code space" });
}

/** Checks one referral and pays what is due. Safe to call any number of times. */
async function settle(d: ReferralsDeps, r: ReferralRow, rules: Rules): Promise<{ row: ReferralRow; days: number }> {
  if (r.inviteeRewardedAt && r.referrerRewardedAt) return { row: r, days: Math.max(rules.daysToQualify, await d.activity.studyDays(r.inviteeId)) };
  const days = await d.activity.studyDays(r.inviteeId);
  if (!r.qualifiedAt && days < rules.daysToQualify) return { row: r, days };
  const at = d.clock.now();
  const row = { ...r };
  if (!row.qualifiedAt) {
    row.qualifiedAt = at;
    await d.store.update(r.id, { qualifiedAt: at });
  }
  if (!row.inviteeRewardedAt) {
    await d.rewards.awardPoints({ userId: r.inviteeId, referralId: r.id, amount: rules.rewardPoints });
    row.inviteeRewardedAt = at;
    await d.store.update(r.id, { inviteeRewardedAt: at });
  }
  if (!row.referrerRewardedAt) {
    const month = monthKey(at);
    if ((await d.store.referrerRewardsIn(r.referrerId, month)) < rules.monthlyCap) {
      await d.rewards.awardPoints({ userId: r.referrerId, referralId: r.id, amount: rules.rewardPoints });
      row.referrerRewardedAt = at;
      row.referrerRewardMonth = month;
      await d.store.update(r.id, { referrerRewardedAt: at, referrerRewardMonth: month });
      await d.rewards.awardTrophy(r.referrerId);
    }
  }
  return { row, days };
}

const statusFor = (row: ReferralRow, side: "referrer" | "invitee", days: number): Status => {
  const paid = side === "referrer" ? row.referrerRewardedAt : row.inviteeRewardedAt;
  return paid ? "rewarded" : days > 0 || row.qualifiedAt ? "studying" : "joined";
};

export async function mine(d: ReferralsDeps, userId: string): Promise<MyReferral> {
  const rules = await rulesOf(d);
  const code = await ensureCode(d, userId);
  const rows = await d.store.byReferrer(userId);
  rows.sort((a, b) => a.claimedAt.getTime() - b.claimedAt.getTime());
  const invites: MyReferral["invites"] = [];
  let qualified = 0;
  let pointsEarned = 0;
  for (const r of rows) {
    const { row, days } = await settle(d, r, rules);
    if (row.qualifiedAt) qualified++;
    if (row.referrerRewardedAt) pointsEarned += rules.rewardPoints;
    invites.push({ status: statusFor(row, "referrer", days), studyDays: days, joinedAt: row.claimedAt.toISOString() });
  }
  let invitedBy: MyReferral["invitedBy"] = null;
  const mineAsInvitee = await d.store.byInvitee(userId);
  if (mineAsInvitee) {
    const { row, days } = await settle(d, mineAsInvitee, rules);
    if (row.inviteeRewardedAt) pointsEarned += rules.rewardPoints;
    invitedBy = { status: statusFor(row, "invitee", days), studyDays: days };
  }
  return {
    code,
    link: `${INVITE_LINK_BASE}${code}`,
    rewardPoints: rules.rewardPoints,
    daysToQualify: rules.daysToQualify,
    monthlyCap: rules.monthlyCap,
    claimWindowDays: rules.claimWindowDays,
    joined: rows.length,
    qualified,
    pointsEarned,
    invites,
    invitedBy,
  };
}

export async function claim(d: ReferralsDeps, userId: string, rawCode: string): Promise<{ claimed: boolean; status: Status }> {
  const account = await d.people.account(userId);
  if (!account) throw new DomainError("USER_NOT_FOUND");
  if (account.isGuest) throw new DomainError("GUEST_NOT_ALLOWED");
  const code = rawCode.trim().toUpperCase();
  const owner = await d.store.ownerOf(code);
  if (!owner) throw new DomainError("REFERRAL_CODE_NOT_FOUND");
  if (owner === userId) throw new DomainError("REFERRAL_OWN_CODE");
  // Two people cannot invite each other: that would pay each side twice for one friendship.
  if ((await d.store.byInvitee(owner))?.referrerId === userId) throw new DomainError("REFERRAL_MUTUAL");
  if (await d.store.byInvitee(userId)) throw new DomainError("REFERRAL_ALREADY_CLAIMED");
  const rules = await rulesOf(d);
  const at = d.clock.now();
  if (at.getTime() - account.createdAt.getTime() > rules.claimWindowDays * 86_400_000) throw new DomainError("REFERRAL_CLAIM_CLOSED");
  const row = await d.store.create({ referrerId: owner, inviteeId: userId, code, claimedAt: at });
  if (!row) throw new DomainError("REFERRAL_ALREADY_CLAIMED");
  const { row: settled, days } = await settle(d, row, rules);
  return { claimed: true, status: statusFor(settled, "invitee", days) };
}

/** How far back the sweep looks: a friend who has not qualified in 90 days is left to the lazy check. */
const SWEEP_LOOKBACK_DAYS = 90;

/**
 * Job `referral-qualify` (nightly): settles one page of referrals nobody opened. Safe to repeat (rewards are
 * idempotent per referral and user). Returns the cursor for the next page, or null when done.
 */
export async function sweep(d: ReferralsDeps, opts: { after?: string | null; limit: number }) {
  const rules = await rulesOf(d);
  const since = new Date(d.clock.now().getTime() - SWEEP_LOOKBACK_DAYS * 86_400_000);
  const rows = await d.store.unsettled(since, opts.after ?? null, opts.limit);
  let rewarded = 0;
  for (const r of rows) {
    const inviteePaidBefore = r.inviteeRewardedAt;
    const referrerPaidBefore = r.referrerRewardedAt;
    const { row } = await settle(d, r, rules);
    if ((row.inviteeRewardedAt && !inviteePaidBefore) || (row.referrerRewardedAt && !referrerPaidBefore)) rewarded++;
  }
  return { checked: rows.length, rewarded, next: rows.length < opts.limit ? null : (rows.at(-1)?.id ?? null) };
}
