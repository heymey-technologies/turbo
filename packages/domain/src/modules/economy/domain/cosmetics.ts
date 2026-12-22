/**
 * Cosmetics rules (avatars, frames, lamp skins, themes, Study Map skins). Pure: no I/O.
 *
 * FIREWALL: only the `sparks` rule is sold for money. Every other rule is earned (Points, XP level, Trophy, Season Pass
 * progress) or free. A game may pay out only items that are not sold for money (FW-005).
 */
import { DomainError } from "../../../shared/errors.js";

export const COSMETIC_KINDS = ["avatar", "frame", "skin", "theme", "map_skin", "background"] as const;
export type CosmeticKind = (typeof COSMETIC_KINDS)[number];
export const COSMETIC_RARITIES = ["common", "rare", "epic", "legendary"] as const;
export const UNLOCK_RULES = ["free", "points", "xp_level", "trophy", "season_pass", "sparks"] as const;
export type UnlockRule = (typeof UNLOCK_RULES)[number];

/** Kinds a learner puts on through the store. Avatars are chosen on the profile and stored on the account. */
export const EQUIPPABLE_KINDS = ["frame", "skin", "theme", "map_skin", "background"] as const;

export interface CosmeticItemRow {
  key: string;
  kind: string;
  name: string;
  description: string;
  rarity: string;
  unlockRule: string;
  pricePoints: number | null;
  priceSparks: number | null;
  minLevel: number | null;
  trophyCode: string | null;
  seasonTag: string | null;
  collection: string | null;
  artworkUrl: string | null;
  bundledAsset: string | null;
  palette: string[];
  sortOrder: number;
  /** Only learners with Pro can use it. Never sold, so never priced. */
  proOnly?: boolean;
  active: boolean;
  updatedBy: string | null;
  updatedAt: Date;
}

/** What a learner holds: the facts the rules look at. */
export interface Holdings {
  level: number;
  trophies: ReadonlySet<string>;
  /** Keys bought with Points or Sparks. */
  bought: ReadonlySet<string>;
  /** Trophy code to title, from the database catalogue. */
  trophyTitles?: ReadonlyMap<string, string>;
  /** The learner has Pro. Unlocks Pro-only items. */
  isPro?: boolean;
}

export interface UnlockState {
  owned: boolean;
  canBuy: boolean;
  /** Plain English, null when owned. */
  lockedReason: string | null;
}

export const isSoldForMoney = (item: Pick<CosmeticItemRow, "unlockRule">): boolean => item.unlockRule === "sparks";

export function unlockState(item: CosmeticItemRow, h: Holdings): UnlockState {
  if (item.proOnly) {
    return h.isPro ? { owned: true, canBuy: false, lockedReason: null } : { owned: false, canBuy: false, lockedReason: "Part of HeyMey Pro" };
  }
  if (item.unlockRule === "free" || h.bought.has(item.key)) return { owned: true, canBuy: false, lockedReason: null };
  switch (item.unlockRule) {
    case "points":
      return { owned: false, canBuy: item.pricePoints !== null, lockedReason: `Costs ${item.pricePoints ?? 0} Points` };
    case "sparks":
      return { owned: false, canBuy: item.priceSparks !== null, lockedReason: `Costs ${item.priceSparks ?? 0} Sparks` };
    case "xp_level": {
      const need = item.minLevel ?? 2;
      return h.level >= need
        ? { owned: true, canBuy: false, lockedReason: null }
        : { owned: false, canBuy: false, lockedReason: `Reach level ${need}` };
    }
    case "trophy": {
      const code = item.trophyCode ?? "";
      const title = h.trophyTitles?.get(code) ?? code;
      return h.trophies.has(code)
        ? { owned: true, canBuy: false, lockedReason: null }
        : { owned: false, canBuy: false, lockedReason: `Earn the trophy: ${title}` };
    }
    case "season_pass":
      return { owned: false, canBuy: false, lockedReason: "Comes with a Season Pass. No season is open yet." };
    default:
      return { owned: false, canBuy: false, lockedReason: "Not available" };
  }
}

const HEX = /^#[0-9A-Fa-f]{6}$/;
const KEY = /^[a-z][a-z0-9_]{2,47}$/;

/** Hosts staff may take artwork from: our Cloudinary account and Supabase Storage public files. */
export function isAllowedArtworkUrl(raw: string, cloudName?: string | null): boolean {
  let u: URL;
  try {
    u = new URL(raw);
  } catch {
    return false;
  }
  if (u.protocol !== "https:" || u.username || u.password) return false;
  if (u.hostname === "res.cloudinary.com") return cloudName ? u.pathname.startsWith(`/${cloudName}/`) : true;
  return u.hostname.endsWith(".supabase.co") && u.pathname.startsWith("/storage/v1/object/public/");
}

export interface CosmeticInput {
  key: string;
  kind: string;
  name: string;
  description?: string;
  rarity: string;
  unlockRule: string;
  pricePoints: number | null;
  priceSparks: number | null;
  minLevel: number | null;
  trophyCode: string | null;
  seasonTag: string | null;
  collection: string | null;
  artworkUrl: string | null;
  palette: string[];
  sortOrder: number;
  proOnly?: boolean;
  active?: boolean;
}

const bad = (field: string, reason: string): never => {
  throw new DomainError("VALIDATION_FAILED", { field, reason });
};

/** One rule, one price: the price fields must match the rule exactly. Throws VALIDATION_FAILED with the field. */
export function validateCosmetic(i: CosmeticInput, cloudName?: string | null): void {
  if (!KEY.test(i.key)) bad("key", "Use lower-case letters, digits and underscores, starting with a letter");
  if (!(COSMETIC_KINDS as readonly string[]).includes(i.kind)) bad("kind", "Unknown kind");
  if (!(COSMETIC_RARITIES as readonly string[]).includes(i.rarity)) bad("rarity", "Unknown rarity");
  if (!(UNLOCK_RULES as readonly string[]).includes(i.unlockRule)) bad("unlockRule", "Unknown unlock rule");
  if (!i.name.trim() || i.name.trim().length > 60) bad("name", "Name must be 1 to 60 characters");
  if (i.proOnly && i.unlockRule !== "free") bad("proOnly", "A Pro item is free to Pro learners and is never priced");
  const wantsPoints = i.unlockRule === "points";
  const wantsSparks = i.unlockRule === "sparks";
  if (wantsPoints !== (i.pricePoints !== null)) bad("pricePoints", wantsPoints ? "Set a Points price" : "Only a Points item has a Points price");
  if (wantsSparks !== (i.priceSparks !== null)) bad("priceSparks", wantsSparks ? "Set a Sparks price" : "Only a Sparks item has a Sparks price");
  const wantsLevel = i.unlockRule === "xp_level";
  if (wantsLevel !== (i.minLevel !== null)) bad("minLevel", wantsLevel ? "Set the level" : "Only a level item has a level");
  const wantsTrophy = i.unlockRule === "trophy";
  if (wantsTrophy !== (i.trophyCode !== null)) bad("trophyCode", wantsTrophy ? "Pick a trophy" : "Only a trophy item has a trophy");
  if (i.unlockRule === "season_pass" && !i.seasonTag) bad("seasonTag", "A Season Pass item needs a season tag");
  if (i.kind === "avatar" && !i.collection) bad("collection", "An avatar belongs to male or female");
  if (i.kind === "avatar" && i.collection !== null && !["male", "female"].includes(i.collection)) bad("collection", "Use male or female");
  if (i.palette.some((c) => !HEX.test(c))) bad("palette", "Colours look like #A1B2C3");
  if (i.kind !== "avatar" && i.artworkUrl === null && (i.palette.length < 2 || i.palette.length > 4)) {
    bad("palette", "Give two to four colours, or artwork");
  }
  if (i.artworkUrl !== null && !isAllowedArtworkUrl(i.artworkUrl, cloudName)) bad("artworkUrl", "Use an https link from Cloudinary or Supabase Storage");
}
