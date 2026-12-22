/**
 * The cosmetics store: catalogue, buying with Points or Sparks, equipping, and the Desk tools around it.
 *
 * Rules that never bend: Sparks are only ever spent here (never earned); Points are only ever spent through the Points
 * ledger with a `spend:` reason; items that unlock by level or trophy are never sold. Every Desk change is audited.
 */
import { DomainError, type Actor } from "../../../shared/index.js";
import type { AuditApi } from "../../audit/index.js";
import type { SparksWallet } from "../wallet/sparks.js";
import {
  EQUIPPABLE_KINDS,
  isSoldForMoney,
  unlockState,
  validateCosmetic,
  type CosmeticInput,
  type CosmeticItemRow,
  type Holdings,
} from "../domain/cosmetics.js";
import { levelFor } from "../domain/progression.js";
import type { EconomyRepository } from "../application/progression.js";

export interface DeskFilter {
  kind?: string;
  rule?: string;
  active?: boolean;
  q?: string;
  page: number;
  pageSize: number;
}

export interface SparksTotals {
  sold: number;
  spent: number;
  reversed: number;
  outstanding: number;
  holders: number;
  last30Days: { sold: number; spent: number };
  topItems: { key: string; sparksSpent: number; buyers: number }[];
}

export interface SparksEntry {
  id: string;
  delta: number;
  source: "purchase" | "milestone" | "spend" | "reversal";
  reference: string;
  at: Date;
}

export interface CosmeticStore {
  all(): Promise<CosmeticItemRow[]>;
  get(key: string): Promise<CosmeticItemRow | null>;
  upsert(row: Omit<CosmeticItemRow, "updatedAt">): Promise<CosmeticItemRow>;
  desk(f: DeskFilter): Promise<{ items: CosmeticItemRow[]; total: number }>;
  ownerCounts(keys: string[]): Promise<Map<string, number>>;
  /** Keys the user bought. */
  bought(userId: string): Promise<string[]>;
  /** false = already owned. */
  grant(userId: string, itemKey: string, source: "points" | "sparks"): Promise<boolean>;
  equipped(userId: string): Promise<Record<string, string>>;
  setEquipped(userId: string, kind: string, itemKey: string | null): Promise<void>;
  sparksTotals(now: Date): Promise<SparksTotals>;
  sparksLedger(userId: string, limit: number): Promise<SparksEntry[]>;
}

export interface CosmeticsDeps {
  store: CosmeticStore;
  repo: Pick<EconomyRepository, "xpTotal" | "pointsBalance" | "trophiesOf" | "trophyCatalogue" | "awardPoints" | "pointsByKey">;
  sparks: SparksWallet;
  audit: AuditApi;
  now: () => Date;
  /** Pro check for Pro-only items (avatar backgrounds). Omitted means nobody has Pro. */
  isPro?: (userId: string) => Promise<boolean>;
  /** Cloudinary cloud name, when artwork uploads are set up. Restricts artwork links to that account. */
  cloudName?: string | null;
}

export interface CosmeticViewRow extends CosmeticItemRow {
  proOnly: boolean;
  trophyTitle: string | null;
  owned: boolean;
  equipped: boolean;
  canBuy: boolean;
  lockedReason: string | null;
}

async function holdings(d: CosmeticsDeps, userId: string): Promise<Holdings & { points: number; sparks: number }> {
  const [xp, bought, trophies, points, sparks, catalogue, isPro] = await Promise.all([
    d.repo.xpTotal(userId),
    d.store.bought(userId),
    d.repo.trophiesOf(userId),
    d.repo.pointsBalance(userId),
    d.sparks.balance(userId),
    d.repo.trophyCatalogue(),
    d.isPro ? d.isPro(userId) : Promise.resolve(false),
  ]);
  return { level: levelFor(xp).level, trophies: new Set(trophies.map((t) => t.code)), bought: new Set(bought), trophyTitles: new Map(catalogue.map((t) => [t.code, t.title])), points, sparks, isPro };
}

function view(item: CosmeticItemRow, h: Holdings, equipped: Record<string, string>): CosmeticViewRow {
  const s = unlockState(item, h);
  return {
    ...item,
    trophyTitle: item.trophyCode ? (h.trophyTitles?.get(item.trophyCode) ?? item.trophyCode) : null,
    owned: s.owned,
    equipped: equipped[item.kind] === item.key,
    proOnly: item.proOnly === true,
    canBuy: s.canBuy,
    lockedReason: s.lockedReason,
  };
}

/** The catalogue as one learner sees it. Hidden items are left out. */
export async function catalogue(d: CosmeticsDeps, userId: string, kind?: string) {
  const [items, h, equipped] = await Promise.all([d.store.all(), holdings(d, userId), d.store.equipped(userId)]);
  const live = items.filter((i) => i.active && (!kind || i.kind === kind)).sort((a, b) => a.sortOrder - b.sortOrder || a.name.localeCompare(b.name));
  return { items: live.map((i) => view(i, h, equipped)), points: h.points, sparks: h.sparks, level: h.level, equipped };
}

async function viewOne(d: CosmeticsDeps, userId: string, item: CosmeticItemRow) {
  const [h, equipped] = await Promise.all([holdings(d, userId), d.store.equipped(userId)]);
  return { item: view(item, h, equipped), points: h.points, sparks: h.sparks };
}

export async function buy(d: CosmeticsDeps, userId: string, key: string) {
  const item = await d.store.get(key);
  if (!item || !item.active) throw new DomainError("COSMETIC_NOT_FOUND");
  const h = await holdings(d, userId);
  const state = unlockState(item, h);
  if (state.owned) return { ...(await viewOne(d, userId, item)), alreadyOwned: true };
  if (!state.canBuy) throw new DomainError("NOT_FOR_SALE", { reason: state.lockedReason });
  const spendKey = `cosmetic:${userId}:${item.key}`;
  if (item.unlockRule === "points") {
    const price = item.pricePoints ?? 0;
    // A retry after the Points left but before the grant: the ledger row exists, so do not charge again.
    if ((await d.repo.pointsByKey(spendKey)) === null) {
      if (h.points < price) throw new DomainError("NOT_ENOUGH_POINTS");
      await d.repo.awardPoints({ userId, delta: -price, reason: `spend:cosmetic:${item.key}`, key: spendKey, at: d.now() });
    }
    await d.store.grant(userId, item.key, "points");
  } else {
    await d.sparks.spend(userId, item.priceSparks ?? 0, item.key, spendKey);
    await d.store.grant(userId, item.key, "sparks");
  }
  return { ...(await viewOne(d, userId, item)), alreadyOwned: false };
}

export async function equip(d: CosmeticsDeps, userId: string, kind: string, key: string | null) {
  if (!(EQUIPPABLE_KINDS as readonly string[]).includes(kind)) throw new DomainError("VALIDATION_FAILED", { field: "kind" });
  if (key === null) {
    await d.store.setEquipped(userId, kind, null);
    return { equipped: await d.store.equipped(userId) };
  }
  const item = await d.store.get(key);
  if (!item || !item.active || item.kind !== kind) throw new DomainError("COSMETIC_NOT_FOUND");
  const state = unlockState(item, await holdings(d, userId));
  if (!state.owned) throw new DomainError(item.proOnly ? "PRO_REQUIRED" : "NOT_OWNED", item.proOnly ? { feature: "avatar_background" } : undefined);
  await d.store.setEquipped(userId, kind, key);
  return { equipped: await d.store.equipped(userId) };
}

/** Can this learner use this avatar? Used by PATCH /v1/me before the account stores the key. */
export async function canUseAvatar(d: CosmeticsDeps, userId: string, key: string): Promise<boolean> {
  const item = await d.store.get(key);
  if (!item || !item.active || item.kind !== "avatar") return false;
  return unlockState(item, await holdings(d, userId)).owned;
}

// ---- Desk

export async function deskList(d: CosmeticsDeps, f: DeskFilter) {
  const { items, total } = await d.store.desk(f);
  const owners = await d.store.ownerCounts(items.map((i) => i.key));
  return { items: items.map((i) => ({ ...i, owners: owners.get(i.key) ?? 0 })), total, page: f.page, pageSize: f.pageSize };
}

const snapshot = (r: CosmeticItemRow | CosmeticInput) => ({
  kind: r.kind,
  name: r.name,
  rarity: r.rarity,
  unlockRule: r.unlockRule,
  pricePoints: r.pricePoints,
  priceSparks: r.priceSparks,
  minLevel: r.minLevel,
  trophyCode: r.trophyCode,
  seasonTag: r.seasonTag,
  artworkUrl: r.artworkUrl,
  active: r.active ?? true,
});

export async function deskSave(d: CosmeticsDeps, actor: Actor, input: CosmeticInput) {
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  validateCosmetic(input, d.cloudName);
  const before = await d.store.get(input.key);
  if (before && before.kind !== input.kind) throw new DomainError("KIND_CHANGE_REFUSED");
  const row = await d.store.upsert({
    key: input.key,
    kind: input.kind,
    name: input.name.trim(),
    description: (input.description ?? "").trim(),
    rarity: input.rarity,
    unlockRule: input.unlockRule,
    pricePoints: input.pricePoints,
    priceSparks: input.priceSparks,
    minLevel: input.minLevel,
    trophyCode: input.trophyCode,
    seasonTag: input.seasonTag,
    collection: input.collection,
    artworkUrl: input.artworkUrl,
    // The picture shipped inside the app only belongs to the seeded avatars; Desk never sets it.
    bundledAsset: before?.bundledAsset ?? null,
    palette: input.palette,
    sortOrder: input.sortOrder,
    proOnly: input.proOnly ?? before?.proOnly ?? false,
    active: input.active ?? before?.active ?? true,
    updatedBy: actor.userId,
  });
  await d.audit.record({
    actor,
    action: before ? "cosmetic.update" : "cosmetic.add",
    target: `cosmetic:${row.key}`,
    before: before ? snapshot(before) : undefined,
    after: snapshot(row),
  });
  const owners = await d.store.ownerCounts([row.key]);
  return { ...row, owners: owners.get(row.key) ?? 0 };
}

export async function sparksOverview(d: CosmeticsDeps) {
  const [t, items] = await Promise.all([d.store.sparksTotals(d.now()), d.store.all()]);
  const names = new Map(items.map((i) => [i.key, i.name]));
  return { ...t, topItems: t.topItems.map((i) => ({ ...i, name: names.get(i.key) ?? i.key })) };
}

/** Support reads one learner's Sparks ledger. Read-only. The lookup is audited because it is personal data. */
export async function sparksLedgerFor(d: CosmeticsDeps, actor: Actor, userId: string, nickname: string | null, limit: number) {
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  const [balance, entries] = await Promise.all([d.sparks.balance(userId), d.store.sparksLedger(userId, limit)]);
  await d.audit.record({ actor, action: "sparks.ledger_lookup", target: `user:${userId}` });
  return {
    userId,
    nickname,
    balance,
    entries: entries.map((e) => ({ id: e.id, delta: e.delta, source: e.source, reference: e.reference, at: e.at.toISOString() })),
  };
}

export { isSoldForMoney };
