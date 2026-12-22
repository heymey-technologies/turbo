/**
 * The distracting apps list for Focus blocking (CLAUDE.md section 10a, item 10). Staff keep it in Desk; the app reads
 * it to sort installed apps into categories and preselect the ones blocked by default. Every change is audited.
 * Essential apps (phone, messages, maps, banking and payments, HeyMey) can never go on the list. The phone keeps its
 * own essential check as well, so a bad entry can never block a call.
 */
import type { AuditApi } from "../../audit/index.js";
import { DomainError, type Actor } from "../../../shared/index.js";

export const DISTRACTING_CATEGORIES = ["social", "games", "video", "shopping", "chat"] as const;
export type DistractingCategory = (typeof DISTRACTING_CATEGORIES)[number];

export interface DistractingAppRow {
  packageName: string;
  name: string;
  category: string;
  defaultBlocked: boolean;
  active: boolean;
  updatedBy: string | null;
  updatedAt: Date;
}

export interface DistractingAppStore {
  all(): Promise<DistractingAppRow[]>;
  get(packageName: string): Promise<DistractingAppRow | null>;
  upsert(row: Omit<DistractingAppRow, "updatedAt">): Promise<DistractingAppRow>;
  remove(packageName: string): Promise<boolean>;
}

export interface DistractingAppDeps {
  store: DistractingAppStore;
  audit: AuditApi;
}

/** Packages that are never blockable. Kept in step with the app's own list (hm_features focus_apps.dart). */
export const ESSENTIAL_PACKAGES: ReadonlySet<string> = new Set([
  "app.heymey.heymey_mobile",
  "com.android.settings",
  "com.android.systemui",
  "com.android.phone",
  "com.android.dialer",
  "com.google.android.dialer",
  "com.samsung.android.dialer",
  "com.android.contacts",
  "com.google.android.contacts",
  "com.android.mms",
  "com.google.android.apps.messaging",
  "com.samsung.android.messaging",
  "com.google.android.apps.maps",
  "com.google.android.apps.nbu.paisa.user",
  "net.one97.paytm",
  "com.phonepe.app",
  "in.org.npci.upiapp",
  "com.sbi.lotusintouch",
  "com.csam.icici.bank.imobile",
  "com.snapwork.hdfc",
  "com.axis.mobile",
]);

const PACKAGE = /^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$/;

export function isEssentialPackage(packageName: string): boolean {
  return ESSENTIAL_PACKAGES.has(packageName);
}

function isCategory(c: string): c is DistractingCategory {
  return (DISTRACTING_CATEGORIES as readonly string[]).includes(c);
}

const byCategoryThenName = (a: DistractingAppRow, b: DistractingAppRow) =>
  a.category.localeCompare(b.category) || a.name.localeCompare(b.name);

/** What the app gets: active entries with a known category, sorted by category then name. */
export async function publicList(d: DistractingAppDeps) {
  const rows = await d.store.all();
  const live = rows.filter((r) => r.active && isCategory(r.category) && !isEssentialPackage(r.packageName)).sort(byCategoryThenName);
  const newest = rows.reduce<Date | null>((m, r) => (m && m > r.updatedAt ? m : r.updatedAt), null);
  return {
    items: live.map((r) => ({
      packageName: r.packageName,
      name: r.name,
      category: r.category as DistractingCategory,
      defaultBlocked: r.defaultBlocked,
    })),
    updatedAt: newest,
  };
}

export async function deskList(d: DistractingAppDeps): Promise<DistractingAppRow[]> {
  return [...(await d.store.all())].sort(byCategoryThenName);
}

export async function save(
  d: DistractingAppDeps,
  actor: Actor,
  input: { packageName: string; name: string; category: string; defaultBlocked: boolean; active?: boolean },
): Promise<DistractingAppRow> {
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  const packageName = input.packageName.trim();
  const name = input.name.trim();
  if (packageName.length > 150 || !PACKAGE.test(packageName)) throw new DomainError("VALIDATION_FAILED", { field: "packageName" });
  if (!name || name.length > 80) throw new DomainError("VALIDATION_FAILED", { field: "name" });
  if (!isCategory(input.category)) throw new DomainError("VALIDATION_FAILED", { field: "category" });
  if (isEssentialPackage(packageName)) throw new DomainError("ESSENTIAL_APP");
  const before = await d.store.get(packageName);
  const row = await d.store.upsert({
    packageName,
    name,
    category: input.category,
    defaultBlocked: input.defaultBlocked,
    active: input.active ?? before?.active ?? true,
    updatedBy: actor.userId,
  });
  await d.audit.record({
    actor,
    action: before ? "focus_app.update" : "focus_app.add",
    target: `focus_app:${packageName}`,
    before: before ? snapshot(before) : undefined,
    after: snapshot(row),
  });
  return row;
}

export async function remove(d: DistractingAppDeps, actor: Actor, packageName: string): Promise<{ removed: boolean }> {
  if (!actor.userId) throw new DomainError("FORBIDDEN");
  const before = await d.store.get(packageName);
  if (!before) return { removed: false };
  const removed = await d.store.remove(packageName);
  if (removed) {
    await d.audit.record({ actor, action: "focus_app.remove", target: `focus_app:${packageName}`, before: snapshot(before) });
  }
  return { removed };
}

function snapshot(r: DistractingAppRow) {
  return { name: r.name, category: r.category, defaultBlocked: r.defaultBlocked, active: r.active };
}
