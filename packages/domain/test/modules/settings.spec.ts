import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import {
  createLiveopsModule,
  createSettingsReader,
  KNOWN_SETTINGS,
  type FlagStore,
  type SettingRow,
  type SettingStore,
} from "../../src/modules/liveops/index.js";

const ADMIN = { userId: "00000000-0000-7000-8000-00000000000a", role: "ADMIN" };

class FakeSettings implements SettingStore {
  rows = new Map<string, SettingRow>();
  reads = 0;
  async all() {
    this.reads++;
    return [...this.rows.values()];
  }
  async set(key: string, value: unknown, by: string, at: Date) {
    this.rows.set(key, { key, value, updatedBy: by, updatedAt: at });
  }
}

const noFlags: FlagStore = { flags: async () => [], setFlag: async () => {}, switches: async () => [], setSwitch: async () => {} };

function setup() {
  const settings = new FakeSettings();
  const audit: { action: string; target?: string; before?: unknown; after?: unknown }[] = [];
  const clock = new FakeClock("2026-11-30T06:00:00.000Z");
  const live = createLiveopsModule({
    store: noFlags,
    settingsStore: settings,
    clock,
    audit: { record: async (e) => void audit.push(e), recordIn: async () => {} },
  });
  return { live, settings, audit, clock };
}

describe("runtime settings", () => {
  it("lists every known setting with its default until someone changes it", async () => {
    const { live } = setup();
    const view = await live.settings();
    const cap = view.find((s) => s.key === "referrals.monthly_cap");
    expect(cap).toMatchObject({ value: 20, default: 20, min: 0, max: 200, kind: "int", updatedAt: null });
    expect(view.find((s) => s.key === "billing.price_note")?.value).toBe("The price you see is what you pay. Nothing is added at checkout. You get a receipt by email and in the app.");
  });

  it("an admin changes a value inside its range; the change is audited with before and after", async () => {
    const { live, audit } = setup();
    await live.setSetting(ADMIN, "referrals.reward_points", 150);
    expect((await live.settings()).find((s) => s.key === "referrals.reward_points")?.value).toBe(150);
    expect(audit).toEqual([{ actor: ADMIN, action: "setting.set", target: "setting:referrals.reward_points", before: { value: 100 }, after: { value: 150 } }]);
  });

  it("refuses unknown keys, values out of range and the wrong type", async () => {
    const { live } = setup();
    await expect(live.setSetting(ADMIN, "games.prize_sparks", 10)).rejects.toMatchObject({ code: "NOT_FOUND" });
    await expect(live.setSetting(ADMIN, "referrals.reward_points", 5000)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(live.setSetting(ADMIN, "referrals.reward_points", 1.5)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(live.setSetting(ADMIN, "billing.price_note", 7)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(live.setSetting(ADMIN, "billing.price_note", "  ")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
  });

  it("only admins change settings", async () => {
    const { live } = setup();
    await expect(live.setSetting({ userId: ADMIN.userId, role: "OPS" }, "feed.post_max_length", 1000)).rejects.toMatchObject({ code: "FORBIDDEN" });
  });

  it("no setting can name Sparks as a game or referral prize (money/game firewall)", () => {
    for (const key of Object.keys(KNOWN_SETTINGS)) {
      if (/^(games|referrals|economy)\./.test(key)) expect(key).not.toMatch(/spark|price|money|cash/i);
    }
  });
});

describe("settings reader", () => {
  it("falls back to the code default when a key is unset or holds the wrong type", async () => {
    const store = new FakeSettings();
    store.rows.set("referrals.monthly_cap", { key: "referrals.monthly_cap", value: "lots", updatedBy: null, updatedAt: null });
    const read = createSettingsReader({ store, clock: new FakeClock("2026-11-30T06:00:00.000Z") });
    expect(await read.int("referrals.monthly_cap", 20)).toBe(20);
    expect(await read.int("referrals.reward_points", 100)).toBe(100);
    expect(await read.text("billing.price_note", "x")).toBe("x");
  });

  it("caches values for 60 seconds", async () => {
    const store = new FakeSettings();
    const clock = new FakeClock("2026-11-30T06:00:00.000Z");
    const read = createSettingsReader({ store, clock });
    await store.set("referrals.reward_points", 120, ADMIN.userId!, clock.now());
    expect(await read.int("referrals.reward_points", 100)).toBe(120);
    await store.set("referrals.reward_points", 130, ADMIN.userId!, clock.now());
    expect(await read.int("referrals.reward_points", 100)).toBe(120);
    clock.advance(61_000);
    expect(await read.int("referrals.reward_points", 100)).toBe(130);
    expect(store.reads).toBe(2);
  });
});

describe("seed SQL", () => {
  it("infra/supabase/sql/014_seed_settings.sql seeds every known setting with its default", async () => {
    const { readFileSync } = await import("node:fs");
    const sql = readFileSync(new URL("../../../../infra/supabase/sql/014_seed_settings.sql", import.meta.url), "utf8")
      .split(/;\s*$/m)
      .filter((s) => s.includes('INSERT INTO "Setting"'))
      .join("\n");
    const seeded = Object.fromEntries([...sql.matchAll(/^\s*\('([a-z_.]+)',\s*'(.*)'\)/gm)].map((m) => [m[1], JSON.parse(m[2]!)]));
    expect(seeded).toEqual(Object.fromEntries(Object.entries(KNOWN_SETTINGS).map(([k, d]) => [k, d.default])));
  });
});
