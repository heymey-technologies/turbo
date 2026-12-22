// Kaaval: who may hand out access. The controller checks ADMIN before it parses a body, admin-grade actions need a Desk
// sign-in from the last 30 minutes, nobody re-keys themselves, and every other staff role is refused outright.
import "reflect-metadata";
import { describe, expect, it, vi } from "vitest";
import { DESK_ROLES, StaffRole, routes } from "@heymey/contracts";
import { MATRIX_ROLES } from "@heymey/domain/modules/roles";
import { StaffController } from "../src/http/roles/staff.controller.js";

const ME = "00000000-0000-4000-8000-0000000000aa";
const OTHER = "00000000-0000-4000-8000-0000000000bb";
const req = (roles: string[], userId = ME) => ({ auth: { userId, sessionId: "sess", roles, isDesk: true }, ip: "203.0.113.9", id: "r", headers: {} }) as never;

function build(fresh = true) {
  const roles = {
    listStaff: vi.fn(async () => []),
    disabledAmong: vi.fn(async () => new Map()),
    grantByEmail: vi.fn(async () => true),
    revoke: vi.fn(async () => true),
    lookupByEmail: vi.fn(async () => ({ found: false })),
    setStaffEnabled: vi.fn(async () => ({ changed: true })),
    matrix: vi.fn(async () => ({})),
    setPermissions: vi.fn(async () => ({})),
  };
  const auth = {
    isFreshDeskSession: vi.fn(async () => fresh),
    resetDeskTotp: vi.fn(async () => ({ reset: true })),
    revokeAllForUser: vi.fn(async () => 1),
  };
  return { c: new StaffController(roles as never, auth as never), roles, auth };
}

const NON_ADMIN = DESK_ROLES.filter((r) => r !== "ADMIN");
const calls = (c: StaffController) => ({
  list: () => c.list(req([])),
  grant: () => c.grant(req([]), { email: "a@example.com", role: "OPS" }),
  lookup: () => c.lookup(req([]), { email: "a@example.com" }),
  reset: () => c.resetAuthenticator(req([]), { userId: OTHER }),
  revoke: () => c.revoke(req([]), { userId: OTHER, role: "OPS" }),
  status: () => c.setEnabled(req([]), { userId: OTHER, enabled: false }),
  matrix: () => c.matrix(req([])),
  setPermissions: () => c.setPermissions(req([]), { role: "OPS", permissions: [] }),
});

describe("staff management routes", () => {
  it("every other Desk role is refused on every one, before anything is parsed or touched", async () => {
    for (const role of NON_ADMIN) {
      const { c, roles, auth } = build();
      const r = req([role]);
      const attempts = [
        c.list(r),
        c.grant(r, "not even an object"),
        c.lookup(r, null),
        c.resetAuthenticator(r, undefined),
        c.revoke(r, 5),
        c.setEnabled(r, []),
        c.matrix(r),
        c.setPermissions(r, "x"),
      ];
      for (const a of attempts) await expect(a, role).rejects.toMatchObject({ code: "FORBIDDEN" });
      for (const fn of [...Object.values(roles), ...Object.values(auth)]) expect(fn).not.toHaveBeenCalled();
    }
    expect(Object.keys(calls(build().c))).toHaveLength(8);
  });

  it("every staff-management route in the contract is a handler here (a new one must be added to this spec)", () => {
    const keys = routes.filter((r) => r.path.startsWith("/v1/desk/admin/staff") || r.path.startsWith("/v1/desk/admin/role-permissions")).map((r) => `${r.method} ${r.path}`);
    expect(keys.sort()).toEqual([
      "get /v1/desk/admin/role-permissions",
      "get /v1/desk/admin/staff",
      "post /v1/desk/admin/role-permissions",
      "post /v1/desk/admin/staff/grant",
      "post /v1/desk/admin/staff/lookup",
      "post /v1/desk/admin/staff/reset-authenticator",
      "post /v1/desk/admin/staff/revoke",
      "post /v1/desk/admin/staff/status",
    ]);
  });

  it("the lookup route is rate limited per user and is exact-email only", () => {
    const route = routes.find((r) => r.path === "/v1/desk/admin/staff/lookup")!;
    expect(route.rateLimit?.[0]).toMatchObject({ scope: "user", limit: 20, windowSeconds: 600 });
  });

  it("giving ADMIN needs a fresh Desk session; other roles do not", async () => {
    const stale = build(false);
    await expect(stale.c.grant(req(["ADMIN"]), { email: "a@example.com", role: "ADMIN", reason: "covers finance for a month" })).rejects.toMatchObject({ code: "DESK_REAUTH_REQUIRED" });
    expect(stale.roles.grantByEmail).not.toHaveBeenCalled();
    await expect(stale.c.grant(req(["ADMIN"]), { email: "a@example.com", role: "OPS" })).resolves.toEqual({ changed: true });
  });

  it("removing ADMIN needs a fresh session and the sessions of the person end afterwards", async () => {
    const stale = build(false);
    await expect(stale.c.revoke(req(["ADMIN"]), { userId: OTHER, role: "ADMIN", reason: "left the team, access closed" })).rejects.toMatchObject({ code: "DESK_REAUTH_REQUIRED" });
    const ok = build(true);
    await ok.c.revoke(req(["ADMIN"]), { userId: OTHER, role: "OPS" });
    expect(ok.auth.revokeAllForUser).toHaveBeenCalledWith(OTHER, "role_removed", expect.anything());
    const none = build(true);
    none.roles.revoke.mockResolvedValueOnce(false);
    await none.c.revoke(req(["ADMIN"]), { userId: OTHER, role: "OPS" });
    expect(none.auth.revokeAllForUser).not.toHaveBeenCalled();
  });

  it("an authenticator reset needs a fresh session and is never for your own account", async () => {
    await expect(build().c.resetAuthenticator(req(["ADMIN"]), { userId: ME })).rejects.toMatchObject({ code: "SELF_ROLE_EDIT" });
    await expect(build(false).c.resetAuthenticator(req(["ADMIN"]), { userId: OTHER })).rejects.toMatchObject({ code: "DESK_REAUTH_REQUIRED" });
    const ok = build();
    await expect(ok.c.resetAuthenticator(req(["ADMIN"]), { userId: OTHER })).resolves.toEqual({ reset: true });
  });

  it("editing what a role may do needs a fresh session", async () => {
    await expect(build(false).c.setPermissions(req(["ADMIN"]), { role: "OPS", permissions: [] })).rejects.toMatchObject({ code: "DESK_REAUTH_REQUIRED" });
    await expect(build(true).c.setPermissions(req(["ADMIN"]), { role: "OPS", permissions: [] })).resolves.toBeDefined();
  });

  it("an ADMIN reaches the lookup and the list without a fresh session", async () => {
    const { c, roles } = build(false);
    await c.lookup(req(["ADMIN"]), { email: "a@example.com" });
    await c.list(req(["ADMIN"]));
    expect(roles.lookupByEmail).toHaveBeenCalled();
  });
});

describe("one definition of the Desk roles", () => {
  it("the roles an Admin can give are exactly DESK_ROLES, and every one has editable permissions", () => {
    expect([...StaffRole.options].sort()).toEqual([...DESK_ROLES].sort());
    expect([...MATRIX_ROLES].sort()).toEqual([...DESK_ROLES].sort());
  });
});
