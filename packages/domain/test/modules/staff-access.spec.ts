import { describe, expect, it } from "vitest";
import {
  roleMatrix,
  setRolePermissions,
  setStaffEnabled,
  type StaffAccessRepository,
} from "../../src/modules/roles/application/staff-access.js";
import { assertAdminSurvives, hasPermission, permissionProblem } from "../../src/modules/roles/domain/permissions.js";

const ADMIN = "0192f0c4-0000-7000-8000-0000000000a1";
const OTHER_ADMIN = "0192f0c4-0000-7000-8000-0000000000a2";
const OPS = "0192f0c4-0000-7000-8000-0000000000b1";

function fake() {
  const m = new Map<string, Set<string>>([["OPS", new Set(["ops.alerts"])], ["ADMIN", new Set(["staff.manage", "audit.view"])]]);
  const off = new Map<string, { at: Date; reason: string | null }>();
  const admins = new Set([ADMIN]);
  const rows: Record<string, unknown>[] = [];
  const repo: StaffAccessRepository = {
    matrix: async () => m,
    replacePermissions: async (role, keys) => void m.set(role, new Set(keys)),
    activeAdminIds: async () => [...admins].filter((a) => !off.has(a)),
    disabledAmong: async () => off,
    setDisabled: async (id, _by, at, reason) => (off.has(id) ? false : (off.set(id, { at, reason }), true)),
    clearDisabled: async (id) => off.delete(id),
    holdsDeskRole: async (id) => [ADMIN, OTHER_ADMIN, OPS].includes(id),
  };
  const audit = { record: async (e: unknown) => void rows.push(e as Record<string, unknown>), recordIn: async () => {} };
  return { repo, audit, rows, admins, off };
}
const actor = { userId: ADMIN, role: "ADMIN" };
const at = new Date("2026-12-01T00:00:00Z");

describe("role permissions", () => {
  it("rejects unknown keys and an Admin without staff or audit access", () => {
    expect(permissionProblem("OPS", ["nope"])).toMatch(/Unknown/);
    expect(permissionProblem("ADMIN", ["ops.alerts"])).toMatch(/Admin always holds/);
    expect(permissionProblem("ASPIRANT", [])).toMatch(/no editable/);
    expect(permissionProblem("OPS", ["ops.alerts", "ops.alerts"])).toMatch(/twice/);
    expect(permissionProblem("OPS", ["ops.alerts", "growth.view"])).toBeNull();
  });

  it("no role but ADMIN can be given staff management or the audit log", () => {
    for (const key of ["staff.manage", "audit.view", "audit.export"]) {
      for (const role of ["OPS", "FINANCE", "SUPPORT_AGENT", "MODERATOR", "REVIEWER", "PUBLISHER", "CREATOR", "INSTITUTION_ADMIN"]) {
        expect(permissionProblem(role, [key]), `${role} ${key}`).toMatch(/Admins only/);
      }
    }
  });

  it("gives Admin every permission even if the table is empty", () => {
    expect(hasPermission(new Map(), ["ADMIN"], "staff.manage")).toBe(true);
    expect(hasPermission(new Map(), ["ADMIN"], "finance.refund")).toBe(true);
    expect(hasPermission(new Map(), ["OPS"], "finance.refund")).toBe(false);
    expect(hasPermission(new Map([["OPS", new Set(["ops.alerts"])]]), ["OPS"], "ops.alerts")).toBe(true);
  });

  it("changes a role and audits before and after", async () => {
    const f = fake();
    const r = await setRolePermissions(f.repo, f.audit, actor, "OPS", ["growth.view", "ops.alerts"], at);
    expect(r.permissions).toEqual(["growth.view", "ops.alerts"]);
    expect(f.rows).toEqual([
      { actor, action: "permission.update", target: "role:OPS", before: { permissions: ["ops.alerts"] }, after: { permissions: ["growth.view", "ops.alerts"] } },
    ]);
    await setRolePermissions(f.repo, f.audit, actor, "OPS", ["ops.alerts", "growth.view"], at);
    expect(f.rows).toHaveLength(1);
    expect((await roleMatrix(f.repo)).roles.find((x) => x.role === "OPS")?.permissions).toEqual(["growth.view", "ops.alerts"]);
  });

  it("lists Admin with every permission, locked", async () => {
    const f = fake();
    const admin = (await roleMatrix(f.repo)).roles.find((x) => x.role === "ADMIN");
    expect(admin?.permissions.length).toBeGreaterThan(15);
  });

  it("refuses an invalid set", async () => {
    const f = fake();
    await expect(setRolePermissions(f.repo, f.audit, actor, "ADMIN", [], at)).rejects.toMatchObject({ code: "PERMISSION_INVALID" });
  });
});

describe("disabling staff", () => {
  it("disables and re-enables, audited", async () => {
    const f = fake();
    expect(await setStaffEnabled(f.repo, f.audit, actor, OPS, false, "left the team", at)).toEqual({ changed: true });
    expect(await setStaffEnabled(f.repo, f.audit, actor, OPS, false, null, at)).toEqual({ changed: false });
    expect(await setStaffEnabled(f.repo, f.audit, actor, OPS, true, null, at)).toEqual({ changed: true });
    expect(f.rows.map((r) => r.action)).toEqual(["staff.disable", "staff.enable"]);
  });

  it("never lets someone disable themselves or the last Admin", async () => {
    const f = fake();
    await expect(setStaffEnabled(f.repo, f.audit, actor, ADMIN, false, null, at)).rejects.toMatchObject({ code: "SELF_LOCKOUT" });
    await expect(setStaffEnabled(f.repo, f.audit, { userId: OPS, role: "ADMIN" }, ADMIN, false, null, at)).rejects.toMatchObject({ code: "LAST_ADMIN" });
    f.admins.add(OTHER_ADMIN);
    expect(await setStaffEnabled(f.repo, f.audit, { userId: OTHER_ADMIN, role: "ADMIN" }, ADMIN, false, null, at)).toEqual({ changed: true });
    expect(f.rows).toHaveLength(1);
  });

  it("refuses someone with no Desk role", async () => {
    const f = fake();
    await expect(setStaffEnabled(f.repo, f.audit, actor, "0192f0c4-0000-7000-8000-0000000000ff", false, null, at)).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
  });

  it("assertAdminSurvives ignores non-admins", () => {
    expect(() => assertAdminSurvives("disable", { actorId: ADMIN, targetId: OPS, activeAdminIds: [ADMIN] })).not.toThrow();
  });
});
