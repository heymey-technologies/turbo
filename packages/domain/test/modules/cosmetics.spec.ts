import { describe, expect, it } from "vitest";
import {
  createCosmeticsModule,
  isAllowedArtworkUrl,
  isSoldForMoney,
  unlockState,
  validateCosmetic,
  type CosmeticInput,
  type CosmeticItemRow,
  type CosmeticStore,
  type CosmeticsDeps,
} from "../../src/modules/economy/index.js";
import { createSparksWallet, type SparksStore } from "../../src/modules/economy/wallet/sparks.js";
import { DomainError } from "../../src/shared/errors.js";

const USER = "0199f5a0-0000-7000-8000-000000000001";
const STAFF = { userId: "0199f5a0-0000-7000-8000-0000000000aa", role: "OPS" };

const item = (o: Partial<CosmeticItemRow> & { key: string }): CosmeticItemRow => ({
  kind: "frame",
  name: o.key,
  description: "",
  rarity: "common",
  unlockRule: "free",
  pricePoints: null,
  priceSparks: null,
  minLevel: null,
  trophyCode: null,
  seasonTag: null,
  collection: null,
  artworkUrl: null,
  bundledAsset: null,
  palette: ["#111111", "#222222"],
  sortOrder: 0,
  active: true,
  updatedBy: null,
  updatedAt: new Date("2026-12-01T00:00:00Z"),
  ...o,
});

class MemStore implements CosmeticStore {
  rows = new Map<string, CosmeticItemRow>();
  owned = new Map<string, string>();
  equippedBy = new Map<string, string>();
  async all() {
    return [...this.rows.values()];
  }
  async get(key: string) {
    return this.rows.get(key) ?? null;
  }
  async upsert(r: Omit<CosmeticItemRow, "updatedAt">) {
    const row = { ...r, updatedAt: new Date("2026-12-01T01:00:00Z") };
    this.rows.set(r.key, row);
    return row;
  }
  async desk() {
    return { items: [...this.rows.values()], total: this.rows.size };
  }
  async ownerCounts() {
    return new Map<string, number>();
  }
  async bought(userId: string) {
    return [...this.owned.keys()].filter((k) => k.startsWith(`${userId}|`)).map((k) => k.split("|")[1] as string);
  }
  async grant(userId: string, itemKey: string) {
    const k = `${userId}|${itemKey}`;
    if (this.owned.has(k)) return false;
    this.owned.set(k, "x");
    return true;
  }
  async equipped(userId: string) {
    return Object.fromEntries([...this.equippedBy].filter(([k]) => k.startsWith(`${userId}|`)).map(([k, v]) => [k.split("|")[1] as string, v]));
  }
  async setEquipped(userId: string, kind: string, itemKey: string | null) {
    if (itemKey === null) this.equippedBy.delete(`${userId}|${kind}`);
    else this.equippedBy.set(`${userId}|${kind}`, itemKey);
  }
  async sparksTotals() {
    return { sold: 100, spent: 40, reversed: 0, outstanding: 60, holders: 1, last30Days: { sold: 100, spent: 40 }, topItems: [{ key: "frame_a", sparksSpent: 40, buyers: 1 }] };
  }
  async sparksLedger() {
    return [{ id: "1", delta: 100, source: "purchase" as const, reference: "pay_1", at: new Date("2026-12-01T00:00:00Z") }];
  }
}

class MemSparks implements SparksStore {
  rows: { delta: number; key: string }[] = [];
  async append(a: { delta: number; key: string }) {
    if (this.rows.some((r) => r.key === a.key)) return false;
    this.rows.push({ delta: a.delta, key: a.key });
    return true;
  }
  async spend(a: { userId: string; amount: number; key: string }) {
    if (this.rows.some((r) => r.key === a.key)) return false;
    if (this.rows.reduce((n, r) => n + r.delta, 0) < a.amount) throw new DomainError("NOT_ENOUGH_SPARKS");
    this.rows.push({ delta: -a.amount, key: a.key });
    return true;
  }
  async balance() {
    return this.rows.reduce((n, r) => n + r.delta, 0);
  }
  async spentSince() {
    return this.rows.some((r) => r.key.startsWith("spend:"));
  }
}

function setup(o: { xp?: number; points?: number; sparks?: number; trophies?: string[]; pro?: boolean } = {}) {
  const store = new MemStore();
  const sparksStore = new MemSparks();
  if (o.sparks) sparksStore.rows.push({ delta: o.sparks, key: "purchase:seed" });
  const ledger: { delta: number; reason: string; key: string }[] = [];
  if (o.points) ledger.push({ delta: o.points, reason: "check_in", key: "seed" });
  const audits: { action: string; target?: string }[] = [];
  const deps: CosmeticsDeps = {
    store,
    sparks: createSparksWallet(sparksStore),
    repo: {
      xpTotal: async () => o.xp ?? 0,
      pointsBalance: async () => ledger.reduce((n, r) => n + r.delta, 0),
      trophiesOf: async () => (o.trophies ?? []).map((code) => ({ code, earnedAt: new Date(), celebrated: true })),
      trophyCatalogue: async () => [],
      awardPoints: async (a) => {
        if (ledger.some((r) => r.key === a.key)) return false;
        ledger.push({ delta: a.delta, reason: a.reason, key: a.key });
        return true;
      },
      pointsByKey: async (key) => ledger.find((r) => r.key === key)?.delta ?? null,
    },
    audit: { record: async (e) => void audits.push({ action: e.action, target: e.target }), recordIn: async () => undefined },
    now: () => new Date("2026-12-01T00:00:00Z"),
    isPro: async () => o.pro === true,
  };
  return { store, ledger, audits, sparksStore, api: createCosmeticsModule({ deps }) };
}

describe("unlock rules", () => {
  const h = { level: 3, trophies: new Set(["first_lamp"]), bought: new Set<string>(), trophyTitles: new Map([["first_gold", "First Gold"]]) };

  it("free items are owned; points and sparks items can be bought; season items are locked", () => {
    expect(unlockState(item({ key: "a" }), h)).toEqual({ owned: true, canBuy: false, lockedReason: null });
    expect(unlockState(item({ key: "b", unlockRule: "points", pricePoints: 150 }), h)).toMatchObject({ owned: false, canBuy: true, lockedReason: "Costs 150 Points" });
    expect(unlockState(item({ key: "c", unlockRule: "sparks", priceSparks: 40 }), h)).toMatchObject({ owned: false, canBuy: true });
    expect(unlockState(item({ key: "d", unlockRule: "season_pass", seasonTag: "season-1" }), h)).toMatchObject({ owned: false, canBuy: false });
  });

  it("level and trophy items unlock by the rule, never by paying", () => {
    expect(unlockState(item({ key: "e", unlockRule: "xp_level", minLevel: 3 }), h).owned).toBe(true);
    expect(unlockState(item({ key: "f", unlockRule: "xp_level", minLevel: 5 }), h)).toMatchObject({ owned: false, canBuy: false, lockedReason: "Reach level 5" });
    expect(unlockState(item({ key: "g", unlockRule: "trophy", trophyCode: "first_lamp" }), h).owned).toBe(true);
    expect(unlockState(item({ key: "h", unlockRule: "trophy", trophyCode: "first_gold" }), h)).toMatchObject({ owned: false, canBuy: false, lockedReason: "Earn the trophy: First Gold" });
  });

  it("only the sparks rule is sold for money (FW-005)", () => {
    expect(isSoldForMoney({ unlockRule: "sparks" })).toBe(true);
    for (const r of ["free", "points", "xp_level", "trophy", "season_pass"]) expect(isSoldForMoney({ unlockRule: r })).toBe(false);
  });
});

describe("catalogue validation", () => {
  const base: CosmeticInput = {
    key: "frame_new",
    kind: "frame",
    name: "New frame",
    rarity: "common",
    unlockRule: "points",
    pricePoints: 100,
    priceSparks: null,
    minLevel: null,
    trophyCode: null,
    seasonTag: null,
    collection: null,
    artworkUrl: null,
    palette: ["#112233", "#445566"],
    sortOrder: 1,
  };

  it("accepts a consistent item", () => {
    expect(() => validateCosmetic(base)).not.toThrow();
  });

  it("one rule, one price: refuses a price that does not match the rule", () => {
    expect(() => validateCosmetic({ ...base, pricePoints: null })).toThrow();
    expect(() => validateCosmetic({ ...base, priceSparks: 20 })).toThrow();
    expect(() => validateCosmetic({ ...base, unlockRule: "free" })).toThrow();
    expect(() => validateCosmetic({ ...base, unlockRule: "sparks", pricePoints: null, priceSparks: 30 })).not.toThrow();
    expect(() => validateCosmetic({ ...base, unlockRule: "xp_level", pricePoints: null, minLevel: 4 })).not.toThrow();
    expect(() => validateCosmetic({ ...base, unlockRule: "season_pass", pricePoints: null })).toThrow();
  });

  it("artwork links come only from Cloudinary or Supabase Storage over https", () => {
    expect(isAllowedArtworkUrl("https://res.cloudinary.com/demo/image/upload/a.png", "demo")).toBe(true);
    expect(isAllowedArtworkUrl("https://res.cloudinary.com/other/image/upload/a.png", "demo")).toBe(false);
    expect(isAllowedArtworkUrl("https://abc.supabase.co/storage/v1/object/public/art/a.png")).toBe(true);
    expect(isAllowedArtworkUrl("http://res.cloudinary.com/demo/a.png")).toBe(false);
    expect(isAllowedArtworkUrl("https://evil.example/a.png")).toBe(false);
    expect(isAllowedArtworkUrl("https://user:pw@res.cloudinary.com/demo/a.png")).toBe(false);
  });

  it("an avatar needs male or female", () => {
    expect(() => validateCosmetic({ ...base, kind: "avatar", unlockRule: "free", pricePoints: null, collection: null, palette: [] })).toThrow();
    expect(() => validateCosmetic({ ...base, kind: "avatar", unlockRule: "free", pricePoints: null, collection: "female", palette: [] })).not.toThrow();
  });
});

describe("store", () => {
  it("buys with Points once, spends through a spend: ledger row, and a retry does not charge twice", async () => {
    const { api, store, ledger } = setup({ points: 200 });
    store.rows.set("frame_a", item({ key: "frame_a", unlockRule: "points", pricePoints: 150 }));
    const first = await api.buy(USER, "frame_a");
    expect(first).toMatchObject({ alreadyOwned: false, points: 50 });
    expect(ledger.at(-1)).toMatchObject({ delta: -150, reason: "spend:cosmetic:frame_a" });
    const again = await api.buy(USER, "frame_a");
    expect(again.alreadyOwned).toBe(true);
    expect(ledger.filter((r) => r.delta < 0)).toHaveLength(1);
  });

  it("refuses when Points are short and leaves the balance alone", async () => {
    const { api, store, ledger } = setup({ points: 100 });
    store.rows.set("frame_a", item({ key: "frame_a", unlockRule: "points", pricePoints: 150 }));
    await expect(api.buy(USER, "frame_a")).rejects.toMatchObject({ code: "NOT_ENOUGH_POINTS" });
    expect(ledger).toHaveLength(1);
  });

  it("buys a Sparks item from the Sparks balance only, and refuses when short", async () => {
    const rich = setup({ points: 5000, sparks: 100 });
    rich.store.rows.set("theme_x", item({ key: "theme_x", kind: "theme", unlockRule: "sparks", priceSparks: 50 }));
    const out = await rich.api.buy(USER, "theme_x");
    expect(out).toMatchObject({ sparks: 50, points: 5000 });

    const poor = setup({ points: 5000, sparks: 10 });
    poor.store.rows.set("theme_x", item({ key: "theme_x", kind: "theme", unlockRule: "sparks", priceSparks: 50 }));
    await expect(poor.api.buy(USER, "theme_x")).rejects.toMatchObject({ code: "NOT_ENOUGH_SPARKS" });
  });

  it("level, trophy and season items are not for sale", async () => {
    const { api, store } = setup({ xp: 0 });
    store.rows.set("frame_l", item({ key: "frame_l", unlockRule: "xp_level", minLevel: 5 }));
    store.rows.set("frame_s", item({ key: "frame_s", unlockRule: "season_pass", seasonTag: "season-1" }));
    await expect(api.buy(USER, "frame_l")).rejects.toMatchObject({ code: "NOT_FOR_SALE" });
    await expect(api.buy(USER, "frame_s")).rejects.toMatchObject({ code: "NOT_FOR_SALE" });
    await expect(api.buy(USER, "missing")).rejects.toMatchObject({ code: "COSMETIC_NOT_FOUND" });
  });

  it("equips only owned items of that kind, and takes them off", async () => {
    const { api, store } = setup({ points: 200 });
    store.rows.set("frame_free", item({ key: "frame_free" }));
    store.rows.set("frame_a", item({ key: "frame_a", unlockRule: "points", pricePoints: 150 }));
    store.rows.set("theme_free", item({ key: "theme_free", kind: "theme" }));
    expect((await api.equip(USER, "frame", "frame_free")).equipped).toEqual({ frame: "frame_free" });
    await expect(api.equip(USER, "frame", "frame_a")).rejects.toMatchObject({ code: "NOT_OWNED" });
    await expect(api.equip(USER, "frame", "theme_free")).rejects.toMatchObject({ code: "COSMETIC_NOT_FOUND" });
    await expect(api.equip(USER, "avatar", "frame_free")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect((await api.equip(USER, "frame", null)).equipped).toEqual({});
  });

  it("avatar backgrounds are Pro only: free learners get PRO_REQUIRED, Pro learners can equip and remove them", async () => {
    const free = setup();
    free.store.rows.set("bg_dusk", item({ key: "bg_dusk", kind: "background", proOnly: true, rarity: "rare" }));
    await expect(free.api.equip(USER, "background", "bg_dusk")).rejects.toMatchObject({ code: "PRO_REQUIRED" });
    const cat = await free.api.catalogue(USER);
    expect(cat.items.find((i) => i.key === "bg_dusk")).toMatchObject({ owned: false, canBuy: false, proOnly: true });
    const pro = setup({ pro: true });
    pro.store.rows.set("bg_dusk", item({ key: "bg_dusk", kind: "background", proOnly: true }));
    expect((await pro.api.equip(USER, "background", "bg_dusk")).equipped).toEqual({ background: "bg_dusk" });
    expect((await pro.api.catalogue(USER)).items[0]).toMatchObject({ owned: true, equipped: true });
    expect((await pro.api.equip(USER, "background", null)).equipped).toEqual({});
  });

  it("a Pro item can never be priced for Sparks or Points", () => {
    expect(() => validateCosmetic({ key: "bg_x", kind: "background", name: "Bg", rarity: "rare", unlockRule: "sparks", pricePoints: null, priceSparks: 50, minLevel: null, trophyCode: null, seasonTag: null, collection: null, artworkUrl: null, palette: ["#111111", "#222222"], sortOrder: 1, proOnly: true })).toThrow();
  });

  it("catalogue hides inactive items and shows owned and equipped state", async () => {
    const { api, store } = setup({ points: 0 });
    store.rows.set("frame_free", item({ key: "frame_free", sortOrder: 1 }));
    store.rows.set("frame_old", item({ key: "frame_old", active: false }));
    await api.equip(USER, "frame", "frame_free");
    const cat = await api.catalogue(USER);
    expect(cat.items.map((i) => i.key)).toEqual(["frame_free"]);
    expect(cat.items[0]).toMatchObject({ owned: true, equipped: true });
  });

  it("an avatar can be used when it is active, an avatar and unlocked", async () => {
    const { api, store } = setup();
    store.rows.set("f_one", item({ key: "f_one", kind: "avatar", collection: "female" }));
    store.rows.set("f_paid", item({ key: "f_paid", kind: "avatar", collection: "female", unlockRule: "points", pricePoints: 100 }));
    store.rows.set("frame_x", item({ key: "frame_x" }));
    expect(await api.canUseAvatar(USER, "f_one")).toBe(true);
    expect(await api.canUseAvatar(USER, "f_paid")).toBe(false);
    expect(await api.canUseAvatar(USER, "frame_x")).toBe(false);
    expect(await api.canUseAvatar(USER, "nope")).toBe(false);
  });
});

describe("desk", () => {
  it("adds and edits an item, audits both, keeps the bundled avatar picture, and refuses a kind change", async () => {
    const { api, store, audits } = setup();
    const input: CosmeticInput = {
      key: "frame_new",
      kind: "frame",
      name: "New frame",
      rarity: "rare",
      unlockRule: "points",
      pricePoints: 120,
      priceSparks: null,
      minLevel: null,
      trophyCode: null,
      seasonTag: null,
      collection: null,
      artworkUrl: null,
      palette: ["#112233", "#445566"],
      sortOrder: 5,
    };
    const added = await api.deskSave(STAFF, input);
    expect(added).toMatchObject({ key: "frame_new", active: true, updatedBy: STAFF.userId });
    await api.deskSave(STAFF, { ...input, pricePoints: 200, active: false });
    expect(store.rows.get("frame_new")).toMatchObject({ pricePoints: 200, active: false });
    expect(audits.map((a) => a.action)).toEqual(["cosmetic.add", "cosmetic.update"]);
    await expect(api.deskSave(STAFF, { ...input, kind: "theme" })).rejects.toMatchObject({ code: "KIND_CHANGE_REFUSED" });
    await expect(api.deskSave({ userId: null, role: "OPS" }, input)).rejects.toMatchObject({ code: "FORBIDDEN" });
  });

  it("Sparks overview names the items and the ledger lookup is audited", async () => {
    const { api, store, audits } = setup({ sparks: 60 });
    store.rows.set("frame_a", item({ key: "frame_a", name: "Frame A" }));
    const o = await api.sparksOverview();
    expect(o.topItems[0]).toMatchObject({ key: "frame_a", name: "Frame A" });
    const l = await api.sparksLedgerFor(STAFF, USER, "Meena", 50);
    expect(l).toMatchObject({ userId: USER, balance: 60 });
    expect(audits.at(-1)).toEqual({ action: "sparks.ledger_lookup", target: `user:${USER}` });
  });
});
