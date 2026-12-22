// Distracting apps list for Focus blocking (CLAUDE.md 10a, item 10): validation, essential apps refused, audit trail.
import { describe, expect, it } from "vitest";
import type { AuditEntry } from "../../src/modules/audit/index.js";
import {
  createDistractingAppsModule,
  isEssentialPackage,
  type DistractingAppRow,
  type DistractingAppStore,
} from "../../src/modules/focus/index.js";
import { DomainError } from "../../src/shared/index.js";

const STAFF = { userId: "00000000-0000-7000-8000-000000000001", role: "OPS" };

function setup(seed: Omit<DistractingAppRow, "updatedBy" | "updatedAt">[] = []) {
  let tick = Date.parse("2026-12-01T00:00:00Z");
  const rows = new Map<string, DistractingAppRow>(
    seed.map((r) => [r.packageName, { ...r, updatedBy: null, updatedAt: new Date(tick++) }]),
  );
  const audits: AuditEntry[] = [];
  const store: DistractingAppStore = {
    all: async () => [...rows.values()],
    get: async (p) => rows.get(p) ?? null,
    upsert: async (r) => {
      const row = { ...r, updatedAt: new Date(tick++) };
      rows.set(r.packageName, row);
      return row;
    },
    remove: async (p) => rows.delete(p),
  };
  const api = createDistractingAppsModule({
    store,
    audit: { record: async (e) => void audits.push(e), recordIn: async () => {} },
  });
  return { api, rows, audits };
}

const code = async (p: Promise<unknown>) => {
  try {
    await p;
    return null;
  } catch (e) {
    return e instanceof DomainError ? e.code : String(e);
  }
};

describe("distracting apps list", () => {
  it("lists only active entries with a known category, sorted by category then name", async () => {
    const { api } = setup([
      { packageName: "com.whatsapp", name: "WhatsApp", category: "chat", defaultBlocked: false, active: true },
      { packageName: "com.instagram.android", name: "Instagram", category: "social", defaultBlocked: true, active: true },
      { packageName: "com.facebook.katana", name: "Facebook", category: "social", defaultBlocked: true, active: true },
      { packageName: "com.old.app", name: "Old", category: "social", defaultBlocked: true, active: false },
      { packageName: "com.odd.app", name: "Odd", category: "news", defaultBlocked: true, active: true },
    ]);
    const out = await api.list();
    expect(out.items.map((i) => i.packageName)).toEqual(["com.whatsapp", "com.facebook.katana", "com.instagram.android"]);
    expect(out.items[0]).toEqual({ packageName: "com.whatsapp", name: "WhatsApp", category: "chat", defaultBlocked: false });
    expect(out.updatedAt).toEqual(new Date(Date.parse("2026-12-01T00:00:00Z") + 4));
  });

  it("returns an empty list with no date when nothing is stored", async () => {
    const { api } = setup();
    expect(await api.list()).toEqual({ items: [], updatedAt: null });
  });

  it("shows hidden entries to Desk", async () => {
    const { api } = setup([{ packageName: "com.old.app", name: "Old", category: "games", defaultBlocked: true, active: false }]);
    expect((await api.deskList()).map((r) => r.packageName)).toEqual(["com.old.app"]);
  });

  it("adds an entry and audits it", async () => {
    const { api, audits } = setup();
    const row = await api.save(STAFF, { packageName: " com.example.game ", name: " Example ", category: "games", defaultBlocked: true });
    expect(row).toMatchObject({ packageName: "com.example.game", name: "Example", active: true, updatedBy: STAFF.userId });
    expect(audits).toHaveLength(1);
    expect(audits[0]).toMatchObject({ action: "focus_app.add", target: "focus_app:com.example.game", before: undefined });
  });

  it("edits an entry, keeps it hidden unless told otherwise, and audits before and after", async () => {
    const { api, audits } = setup([{ packageName: "com.x.y", name: "XY", category: "video", defaultBlocked: true, active: false }]);
    const row = await api.save(STAFF, { packageName: "com.x.y", name: "XY TV", category: "video", defaultBlocked: false });
    expect(row.active).toBe(false);
    expect(audits[0]).toMatchObject({
      action: "focus_app.update",
      before: { name: "XY", defaultBlocked: true, active: false },
      after: { name: "XY TV", defaultBlocked: false, active: false },
    });
    expect((await api.save(STAFF, { packageName: "com.x.y", name: "XY TV", category: "video", defaultBlocked: false, active: true })).active).toBe(true);
  });

  it("refuses essential apps, bad package names, bad names, bad categories and anonymous actors", async () => {
    const { api, audits } = setup();
    const base = { name: "A", category: "social", defaultBlocked: true };
    expect(await code(api.save(STAFF, { ...base, packageName: "com.google.android.dialer" }))).toBe("ESSENTIAL_APP");
    expect(await code(api.save(STAFF, { ...base, packageName: "com.phonepe.app" }))).toBe("ESSENTIAL_APP");
    expect(await code(api.save(STAFF, { ...base, packageName: "nodots" }))).toBe("VALIDATION_FAILED");
    expect(await code(api.save(STAFF, { ...base, packageName: "com.a b" }))).toBe("VALIDATION_FAILED");
    expect(await code(api.save(STAFF, { ...base, packageName: `com.${"a".repeat(150)}` }))).toBe("VALIDATION_FAILED");
    expect(await code(api.save(STAFF, { ...base, packageName: "com.a.b", name: "  " }))).toBe("VALIDATION_FAILED");
    expect(await code(api.save(STAFF, { ...base, packageName: "com.a.b", name: "x".repeat(81) }))).toBe("VALIDATION_FAILED");
    expect(await code(api.save(STAFF, { ...base, packageName: "com.a.b", category: "news" }))).toBe("VALIDATION_FAILED");
    expect(await code(api.save({ userId: null, role: "SYSTEM" }, { ...base, packageName: "com.a.b" }))).toBe("FORBIDDEN");
    expect(audits).toHaveLength(0);
  });

  it("removes an entry once and audits it", async () => {
    const { api, rows, audits } = setup([{ packageName: "com.x.y", name: "XY", category: "video", defaultBlocked: true, active: true }]);
    expect(await api.remove(STAFF, "com.x.y")).toEqual({ removed: true });
    expect(rows.size).toBe(0);
    expect(await api.remove(STAFF, "com.x.y")).toEqual({ removed: false });
    expect(audits.map((a) => a.action)).toEqual(["focus_app.remove"]);
    expect(await code(api.remove({ userId: null, role: "SYSTEM" }, "com.x.y"))).toBe("FORBIDDEN");
  });

  it("never lists an essential app even if one is in the table", async () => {
    const { api } = setup([{ packageName: "com.google.android.apps.maps", name: "Maps", category: "video", defaultBlocked: true, active: true }]);
    expect((await api.list()).items).toEqual([]);
    expect(isEssentialPackage("app.heymey.heymey_mobile")).toBe(true);
    expect(isEssentialPackage("com.instagram.android")).toBe(false);
  });
});
