import { z } from "zod";
import { extendZodWithOpenApi } from "@asteasolutions/zod-to-openapi";

extendZodWithOpenApi(z);

/**
 * Cosmetics: avatars, frames, lamp skins, app themes and Study Map skins. The catalogue lives in the database and staff
 * edit it in Desk. Only `sparks` items are sold for money; every other rule is earned. No game pays out a Sparks item.
 */
export const CosmeticKind = z.enum(["avatar", "frame", "skin", "theme", "map_skin", "background"]).openapi("CosmeticKind");
export const CosmeticRarity = z.enum(["common", "rare", "epic", "legendary"]).openapi("CosmeticRarity");
export const CosmeticUnlockRule = z.enum(["free", "points", "xp_level", "trophy", "season_pass", "sparks"]).openapi("CosmeticUnlockRule");

const HexColour = z.string().regex(/^#[0-9A-Fa-f]{6}$/);
export const CosmeticKey = z.string().regex(/^[a-z][a-z0-9_]{2,47}$/).openapi("CosmeticKey");

const itemShape = {
  key: CosmeticKey,
  kind: CosmeticKind,
  name: z.string(),
  description: z.string(),
  rarity: CosmeticRarity,
  unlockRule: CosmeticUnlockRule,
  pricePoints: z.int().nullable(),
  priceSparks: z.int().nullable(),
  minLevel: z.int().nullable(),
  trophyCode: z.string().nullable(),
  seasonTag: z.string().nullable(),
  collection: z.string().nullable().openapi({ description: "Avatars: male or female" }),
  artworkUrl: z.string().nullable(),
  bundledAsset: z.string().nullable().openapi({ description: "Avatar picture shipped inside the app, e.g. female/braids_diya.webp" }),
  palette: z.array(HexColour).openapi({ description: "Two to four colours the app uses to draw a frame, theme or Map skin" }),
  sortOrder: z.int(),
  proOnly: z.boolean().openapi({ description: "Part of HeyMey Pro: free learners cannot use it, and it is never sold" }),
};

/** One catalogue item as a learner sees it, with their own state. */
export const CosmeticView = z
  .object({
    ...itemShape,
    trophyTitle: z.string().nullable(),
    owned: z.boolean().openapi({ description: "Free items, earned items and bought items are all owned" }),
    equipped: z.boolean(),
    canBuy: z.boolean().openapi({ description: "True when the item has a price and the learner has not bought it yet" }),
    lockedReason: z.string().nullable().openapi({ description: "Plain English: what to do to unlock it. null when owned" }),
  })
  .openapi("CosmeticView");

export const CosmeticCatalogue = z
  .object({
    items: z.array(CosmeticView),
    points: z.int(),
    sparks: z.int(),
    level: z.int(),
    equipped: z.record(z.string(), z.string()).openapi({ description: "Equipped item key by kind (frame, skin, theme, map_skin, background)" }),
  })
  .openapi("CosmeticCatalogue");

export const CosmeticBuyResult = z
  .object({ item: CosmeticView, points: z.int(), sparks: z.int(), alreadyOwned: z.boolean() })
  .openapi("CosmeticBuyResult");

export const CosmeticEquipBody = z
  .object({
    kind: CosmeticKind.exclude(["avatar"]),
    key: CosmeticKey.nullable().openapi({ description: "null takes the item off" }),
  })
  .openapi("CosmeticEquipBody");

export const CosmeticEquipResult = z
  .object({ equipped: z.record(z.string(), z.string()) })
  .openapi("CosmeticEquipResult");

// ---- Desk

export const DeskCosmeticItem = z
  .object({
    ...itemShape,
    active: z.boolean(),
    updatedBy: z.string().nullable(),
    updatedAt: z.iso.datetime(),
    owners: z.int().openapi({ description: "Learners who bought it with Points or Sparks" }),
  })
  .openapi("DeskCosmeticItem");

export const DeskCosmeticQuery = z.object({
  kind: CosmeticKind.optional(),
  rule: CosmeticUnlockRule.optional(),
  active: z.enum(["true", "false"]).optional(),
  q: z.string().trim().max(60).optional(),
  page: z.coerce.number().int().min(1).default(1),
  pageSize: z.coerce.number().int().min(5).max(100).default(25),
});

export const DeskCosmeticPage = z
  .object({ items: z.array(DeskCosmeticItem), total: z.int(), page: z.int(), pageSize: z.int() })
  .openapi("DeskCosmeticPage");

export const SaveCosmeticBody = z
  .object({
    key: CosmeticKey,
    kind: CosmeticKind,
    name: z.string().trim().min(2).max(60),
    description: z.string().trim().max(200).default(""),
    rarity: CosmeticRarity,
    unlockRule: CosmeticUnlockRule,
    pricePoints: z.int().min(1).max(100_000).nullable().default(null),
    priceSparks: z.int().min(1).max(10_000).nullable().default(null),
    minLevel: z.int().min(2).max(100).nullable().default(null),
    trophyCode: z.string().max(40).nullable().default(null),
    seasonTag: z.string().regex(/^[a-z0-9-]{2,30}$/).nullable().default(null),
    collection: z.string().max(30).nullable().default(null),
    artworkUrl: z.url().max(500).nullable().default(null),
    palette: z.array(HexColour).max(4).default([]),
    sortOrder: z.int().min(0).max(100_000).default(0),
    proOnly: z.boolean().default(false).openapi({ description: "Only for Pro learners. Must use the free unlock rule: Pro items are never priced" }),
    active: z.boolean().default(true),
  })
  .openapi("SaveCosmeticBody");

export const ArtworkTicketBody = z.object({ key: CosmeticKey }).openapi("ArtworkTicketBody");

export const ArtworkTicket = z
  .object({
    uploadUrl: z.url(),
    fields: z.record(z.string(), z.string()).openapi({ description: "Form fields to send with the file, in a multipart POST, field name `file`" }),
    maxBytes: z.int(),
  })
  .openapi("ArtworkTicket");

export const SparksOverview = z
  .object({
    sold: z.int().openapi({ description: "Sparks credited by verified purchases, all time" }),
    spent: z.int().openapi({ description: "Sparks spent on cosmetics, all time" }),
    reversed: z.int().openapi({ description: "Sparks taken back after refunds" }),
    outstanding: z.int().openapi({ description: "Sparks held by learners now" }),
    holders: z.int().openapi({ description: "Learners with a Sparks balance above zero" }),
    last30Days: z.object({ sold: z.int(), spent: z.int() }),
    topItems: z.array(z.object({ key: z.string(), name: z.string(), sparksSpent: z.int(), buyers: z.int() })),
  })
  .openapi("SparksOverview");

export const SparksLedgerQuery = z.object({
  userId: z.uuid().optional(),
  email: z.email().optional(),
  limit: z.coerce.number().int().min(1).max(200).default(50),
});

export const SparksLedgerEntry = z
  .object({ id: z.string(), delta: z.int(), source: z.enum(["purchase", "milestone", "spend", "reversal"]), reference: z.string(), at: z.iso.datetime() })
  .openapi("SparksLedgerEntry");

export const SparksLedger = z
  .object({ userId: z.uuid(), nickname: z.string().nullable(), balance: z.int(), entries: z.array(SparksLedgerEntry) })
  .openapi("SparksLedger");
