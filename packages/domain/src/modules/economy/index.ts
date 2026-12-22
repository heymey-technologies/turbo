/**
 * Public API of the `economy` module. Currencies with the money/game FIREWALL, cosmetics, check-in,
 * seasons, Season Pass. Export use cases and types only. Never export repositories or Prisma models.
 *
 * NOTE: `games` may import the firewall + Points/Trophy awarding from here, but never anything that
 * credits Sparks. dependency-cruiser enforces that games/** cannot import economy/application/sparks*.
 */
export const EconomyModule = { name: "economy" } as const;

export {
  CURRENCIES,
  MONEY_BACKED,
  GAME_REWARD_CURRENCIES,
  SPARKS_SOURCES,
  EARNED_SPARKS_MONTHLY_CAP,
  MONEY_VALUE_ITEMS,
  assertConversionAllowed,
  assertGameEntry,
  assertGameReward,
  assertSparksSource,
  assertPointsReason,
  assertReferralReward,
  assertTrophyReward,
  assertMilestoneReward,
  MILESTONE_REWARD_MAX_POINTS,
  TROPHY_REWARD_MAX_POINTS,
  REFERRAL_REWARD_POINTS,
  POINTS_REASON_PREFIXES,
  remainingEarnedSparks,
} from "./domain/firewall.js";
export type { Currency, SparksSource, GameReward, GameEntryPayment } from "./domain/firewall.js";

export {
  XP_RULES,
  CHECK_IN_REWARD,
  levelFor,
  istWeekRange,
} from "./domain/progression.js";
export { TROPHY_CRITERIA, mockPercent, trophyProgress, trophyRewardPoints } from "./domain/trophies.js";
export type { ExternalMetric, TrophyCriteria, TrophyDefRow } from "./domain/trophies.js";
export { DEFAULT_CHEST_ODDS, CHEST_MAX_POINTS, parseChestOdds, chestOddsPublic, drawChest } from "./domain/chest.js";
export type { XpReason } from "./domain/progression.js";

import { randomInt } from "node:crypto";
import type { PrismaClient } from "@heymey/db";
import { codeDefaults, type Clock, type DomainEvent, type SettingsPort } from "../../shared/index.js";
import * as progression from "./application/progression.js";
import * as chest from "./application/chest.js";
import type { EconomyRepository, LearningPort, PeoplePort, TrophyMetricsPort } from "./application/progression.js";
import { PrismaEconomyRepository } from "./infrastructure/prisma-economy-repository.js";

export type { EconomyRepository, LearningPort, PeoplePort, TrophyMetricsPort } from "./application/progression.js";

/** XP, Points, check-in, trophies and the opt-in leaderboard (BOLT-0113). */
export interface EconomyProgressionApi {
  progress(userId: string): ReturnType<typeof progression.getProgress>;
  checkIn(userId: string): ReturnType<typeof progression.checkIn>;
  weeklyLeaderboard(userId: string): ReturnType<typeof progression.weeklyLeaderboard>;
  setOptIn(userId: string, optIn: boolean): ReturnType<typeof progression.setOptIn>;
  /** Rankings (Phase 4): users who opted in to leaderboards. */
  optedInUserIds(): Promise<string[]>;
  /** Rankings (Phase 4): Points earned in [from, to) per user; spending never lowers it. */
  pointsEarned(userIds: string[], from: Date, to: Date): Promise<Map<string, number>>;
  /** Subscriber for learning events (mastery.lamp_changed, exam_hall.mock_submitted). Idempotent per source event. */
  onLearningEvent(event: DomainEvent): Promise<void>;
  /**
   * Award a trophy by catalogue code (e.g. `expo_challenge` when the Expo Challenge is finished). Idempotent: returns
   * false if the user already has it. Pays the catalogue's Points (never Sparks) in the same transaction.
   */
  awardTrophy(userId: string, code: string): Promise<boolean>;
  /** The trophy catalogue with my real progress, locked and unlocked. Evaluates first. */
  trophies(userId: string): ReturnType<typeof progression.listTrophies>;
  /** The app has shown the unlock celebration for everything unlocked so far. */
  markTrophiesSeen(userId: string): ReturnType<typeof progression.markTrophiesSeen>;
  /** Re-check real activity (after a follow, a post, a referral) and unlock what is now earned. Returns new codes. */
  evaluateTrophies(userId: string): Promise<string[]>;
  /** Games -> economy firewall API: Points only, positive integer, idempotent per sourceKey. false = already credited. */
  awardGamePoints(a: { userId: string; game: string; amount: number; sourceKey: string }): Promise<boolean>;
  /** Referrals -> economy firewall API: Points only, 1..REFERRAL_REWARD_POINTS, idempotent per (referral, user). */
  awardReferralPoints(a: { userId: string; referralId: string; amount: number }): Promise<boolean>;
  /** Engagement -> economy firewall API: milestone and surprise-bonus Points only, 1..50, idempotent per (code, user). */
  awardMilestonePoints(a: { userId: string; code: string; amount: number }): Promise<boolean>;
  /** Distinct IST days with learning XP (check-in excluded). */
  studyDays(userId: string): Promise<number>;
  /** Daily chest state for today (IST). */
  chest(userId: string): ReturnType<typeof chest.getChest>;
  /** Open today's chest: Points only, once per IST day, after a check-in or study task. */
  openChest(userId: string): ReturnType<typeof chest.openChest>;
}

export function createEconomyProgression(
  deps: ({ prisma: PrismaClient } | { repository: EconomyRepository }) & { clock: Clock; people: PeoplePort; learning: LearningPort; metrics?: TrophyMetricsPort; settings?: SettingsPort; randomInt?: (maxExclusive: number) => number },
): EconomyProgressionApi {
  const d: progression.ProgressionDeps = {
    repo: "repository" in deps ? deps.repository : new PrismaEconomyRepository(deps.prisma),
    clock: deps.clock,
    people: deps.people,
    learning: deps.learning,
    ...(deps.metrics ? { metrics: deps.metrics } : {}),
    settings: deps.settings ?? codeDefaults,
    randomInt: deps.randomInt ?? ((max) => randomInt(max)),
  };
  return {
    progress: (userId) => progression.getProgress(d, userId),
    checkIn: (userId) => progression.checkIn(d, userId),
    weeklyLeaderboard: (userId) => progression.weeklyLeaderboard(d, userId),
    setOptIn: (userId, optIn) => progression.setOptIn(d, userId, optIn),
    optedInUserIds: () => d.repo.optedInUserIds(),
    pointsEarned: (ids, from, to) => d.repo.pointsEarned(ids, from, to),
    onLearningEvent: (e) => progression.onLearningEvent(d, e),
    awardTrophy: (userId, code) => progression.awardTrophy(d, userId, code),
    trophies: (userId) => progression.listTrophies(d, userId),
    markTrophiesSeen: (userId) => progression.markTrophiesSeen(d, userId),
    evaluateTrophies: (userId) => progression.evaluateTrophies(d, userId),
    awardGamePoints: (a) => progression.awardGamePoints(d, a),
    awardReferralPoints: (a) => progression.awardReferralPoints(d, a),
    awardMilestonePoints: (a) => progression.awardMilestonePoints(d, a),
    studyDays: (u) => progression.studyDays(d, u),
    chest: (u) => chest.getChest(d, u),
    openChest: (u) => chest.openChest(d, u),
  };
}

export { createSparksWallet, type SparksStore, type SparksWallet } from "./wallet/sparks.js";
export { PrismaSparksStore } from "./wallet/prisma-sparks-store.js";

// ---- Cosmetics store (avatars, frames, lamp skins, themes, Study Map skins). Kept in its own folder, apart from
// economy/application, so the progression firewall test (FW-024) still proves progression never touches Sparks.
import type { AuditApi } from "../audit/index.js";
import type { Actor } from "../../shared/ports.js";
import type { CosmeticInput } from "./domain/cosmetics.js";
import * as cosmeticsSvc from "./cosmetics/cosmetics.js";
import { PrismaCosmeticStore } from "./cosmetics/prisma-cosmetic-store.js";
import { createSparksWallet as makeSparksWallet } from "./wallet/sparks.js";
import { PrismaSparksStore as SparksPrisma } from "./wallet/prisma-sparks-store.js";

export type { CosmeticStore, CosmeticsDeps, CosmeticViewRow, DeskFilter, SparksTotals, SparksEntry } from "./cosmetics/cosmetics.js";
export {
  COSMETIC_KINDS,
  COSMETIC_RARITIES,
  UNLOCK_RULES,
  EQUIPPABLE_KINDS,
  isSoldForMoney,
  isAllowedArtworkUrl,
  unlockState,
  validateCosmetic,
} from "./domain/cosmetics.js";
export type { CosmeticItemRow, CosmeticInput, Holdings, UnlockState } from "./domain/cosmetics.js";

export interface CosmeticsApi {
  catalogue(userId: string, kind?: string): ReturnType<typeof cosmeticsSvc.catalogue>;
  buy(userId: string, key: string): ReturnType<typeof cosmeticsSvc.buy>;
  equip(userId: string, kind: string, key: string | null): ReturnType<typeof cosmeticsSvc.equip>;
  /** Used by `users` (through the composition root) before an avatar key is stored on the account. */
  canUseAvatar(userId: string, key: string): Promise<boolean>;
  deskList(f: cosmeticsSvc.DeskFilter): ReturnType<typeof cosmeticsSvc.deskList>;
  deskSave(actor: Actor, input: CosmeticInput): ReturnType<typeof cosmeticsSvc.deskSave>;
  sparksOverview(): ReturnType<typeof cosmeticsSvc.sparksOverview>;
  sparksLedgerFor(actor: Actor, userId: string, nickname: string | null, limit: number): ReturnType<typeof cosmeticsSvc.sparksLedgerFor>;
}

export function createCosmeticsModule(
  deps: ({ prisma: PrismaClient } | { deps: cosmeticsSvc.CosmeticsDeps }) & { audit?: AuditApi; cloudName?: string | null; now?: () => Date; isPro?: (userId: string) => Promise<boolean> },
): CosmeticsApi {
  const d: cosmeticsSvc.CosmeticsDeps =
    "deps" in deps
      ? deps.deps
      : {
          store: new PrismaCosmeticStore(deps.prisma),
          repo: new PrismaEconomyRepository(deps.prisma),
          sparks: makeSparksWallet(new SparksPrisma(deps.prisma)),
          audit: deps.audit as AuditApi,
          now: deps.now ?? (() => new Date()),
          cloudName: deps.cloudName ?? null,
          isPro: deps.isPro,
        };
  return {
    catalogue: (u, kind) => cosmeticsSvc.catalogue(d, u, kind),
    buy: (u, key) => cosmeticsSvc.buy(d, u, key),
    equip: (u, kind, key) => cosmeticsSvc.equip(d, u, kind, key),
    canUseAvatar: (u, key) => cosmeticsSvc.canUseAvatar(d, u, key),
    deskList: (f) => cosmeticsSvc.deskList(d, f),
    deskSave: (actor, input) => cosmeticsSvc.deskSave(d, actor, input),
    sparksOverview: () => cosmeticsSvc.sparksOverview(d),
    sparksLedgerFor: (actor, userId, nickname, limit) => cosmeticsSvc.sparksLedgerFor(d, actor, userId, nickname, limit),
  };
}
