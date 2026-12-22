 
import { describe, expect, it } from "vitest";
import { DESK_ROLES } from "@heymey/contracts";
import { canUseDesk } from "../../src/modules/roles/index.js";
import { ACTOR, identityHarness } from "./auth.fakes.js";

const UID = "0192f0c4-0000-7000-8000-000000000001";

describe("roles", () => {
  it("grant is idempotent and audited once", async () => {
    const h = identityHarness();
    expect(await h.roles.grant({ userId: UID, role: "OPS", actor: ACTOR })).toBe(true);
    expect(await h.roles.grant({ userId: UID, role: "OPS", actor: ACTOR })).toBe(false);
    expect(h.roleRepo.rows).toHaveLength(1);
    expect(h.auditRows.filter((a) => a.action === "role.grant")).toEqual([
      { actor: ACTOR, action: "role.grant", target: `user:${UID}`, after: { role: "OPS" } },
    ]);
  });

  it("system grants record the user as grantor", async () => {
    const h = identityHarness();
    await h.roles.grant({ userId: UID, role: "ASPIRANT", actor: { userId: null, role: "SYSTEM" } });
    expect(h.roleRepo.rows[0]!.grantedBy).toBe(UID);
  });

  it("lists roles in contract order", async () => {
    const h = identityHarness();
    await h.roles.grant({ userId: UID, role: "ADMIN", actor: ACTOR });
    await h.roles.grant({ userId: UID, role: "ASPIRANT", actor: ACTOR });
    await h.roles.grant({ userId: UID, role: "OPS", actor: ACTOR });
    expect(await h.roles.rolesOf(UID)).toEqual(["ASPIRANT", "OPS", "ADMIN"]);
  });

  it("Desk access needs a staff/partner role; aspirants never", async () => {
    const h = identityHarness();
    expect(canUseDesk(["ASPIRANT", "SUPPORTER", "MENTOR"])).toBe(false);
    expect(canUseDesk(["ASPIRANT", "REVIEWER"])).toBe(true);
    await h.roles.grant({ userId: UID, role: "ASPIRANT", actor: ACTOR });
    expect(await h.roles.canUseDesk(UID)).toBe(false);
    await h.roles.grant({ userId: UID, role: "MODERATOR", actor: ACTOR });
    expect(await h.roles.canUseDesk(UID)).toBe(true);
  });
});

describe("Admin Desk staff (BOLT-0123)", () => {
  /** A live ADMIN who signed up, and the actor record the controller would build for them. */
  function withAdmin() {
    const h = identityHarness();
    const adminId = h.roleRepo.signUp("boss@example.com");
    h.roleRepo.rows.push({ userId: adminId, role: "ADMIN", grantedBy: adminId });
    const admin = { ...ACTOR, userId: adminId, role: "ADMIN" as const };
    return { h, adminId, admin };
  }

  it("gives a Desk role by email to an existing account, lists staff, and audits", async () => {
    const { h, admin } = withAdmin();
    h.roleRepo.signUp("staff@example.com");
    expect(await h.roles.grantByEmail(admin, " Staff@Example.com ", "OPS")).toBe(true);
    expect(await h.roles.grantByEmail(admin, "staff@example.com", "OPS")).toBe(false);
    await h.roles.grantByEmail(admin, "staff@example.com", "SUPPORT_AGENT");
    const staff = (await h.roles.listStaff()).find((m) => m.email === "staff@example.com")!;
    expect(staff.roles.map((r) => r.role)).toEqual(["SUPPORT_AGENT", "OPS"]);
    expect(h.auditRows.filter((a) => a.action === "role.grant")).toHaveLength(2);
  });

  it("never creates an account: a typo or a teammate who has not signed up yet is USER_NOT_FOUND", async () => {
    const { h, admin } = withAdmin();
    await expect(h.roles.grantByEmail(admin, "nobody@example.com", "OPS")).rejects.toMatchObject({ code: "USER_NOT_FOUND" });
    expect(h.roleRepo.emails.has("nobody@example.com")).toBe(false);
  });

  it("refuses roles that are not Desk roles, and an under-18 account", async () => {
    const { h, admin } = withAdmin();
    h.roleRepo.signUp("a@example.com");
    await expect(h.roles.grantByEmail(admin, "a@example.com", "ASPIRANT")).rejects.toMatchObject({ code: "ROLE_NOT_ALLOWED" });
    h.roleRepo.signUp("kid@example.com");
    h.roleRepo.minors.add("kid@example.com");
    await expect(h.roles.grantByEmail(admin, "kid@example.com", "OPS")).rejects.toMatchObject({ code: "ROLE_NOT_ALLOWED" });
  });

  it("every Desk role can be given and taken away from Desk, PUBLISHER and FINANCE included", async () => {
    const { h, admin } = withAdmin();
    const id = h.roleRepo.signUp("money@example.com");
    for (const role of DESK_ROLES.filter((r) => r !== "ADMIN")) {
      expect(await h.roles.grantByEmail(admin, "money@example.com", role), role).toBe(true);
      expect(await h.roles.revoke(admin, id, role), role).toBe(true);
    }
  });

  it("only a live ADMIN changes roles: a non-admin, a system actor, and an ADMIN whose role was already removed are all refused", async () => {
    const { h, adminId, admin } = withAdmin();
    const opsId = h.roleRepo.signUp("ops@example.com");
    h.roleRepo.rows.push({ userId: opsId, role: "OPS", grantedBy: adminId });
    h.roleRepo.signUp("x@example.com");
    const ops = { ...ACTOR, userId: opsId, role: "OPS" as const };
    for (const who of [ops, ACTOR]) {
      await expect(h.roles.grantByEmail(who, "x@example.com", "SUPPORT_AGENT")).rejects.toMatchObject({ code: "FORBIDDEN" });
      await expect(h.roles.grantByEmail(who, "x@example.com", "ADMIN", "a long enough reason")).rejects.toMatchObject({ code: "FORBIDDEN" });
      await expect(h.roles.revoke(who, adminId, "OPS")).rejects.toMatchObject({ code: "FORBIDDEN" });
      await expect(h.roles.lookupByEmail(who, "x@example.com")).rejects.toMatchObject({ code: "FORBIDDEN" });
    }
    // A stale token: the database no longer lists ADMIN for this caller.
    h.roleRepo.rows = h.roleRepo.rows.filter((r) => r.role !== "ADMIN");
    await expect(h.roles.grantByEmail(admin, "x@example.com", "OPS")).rejects.toMatchObject({ code: "FORBIDDEN" });
    expect(h.roleRepo.rows.some((r) => r.userId === h.roleRepo.emails.get("x@example.com"))).toBe(false);
  });

  it("nobody edits their own roles, ADMIN or not", async () => {
    const { h, adminId, admin } = withAdmin();
    await expect(h.roles.grantByEmail(admin, "boss@example.com", "FINANCE")).rejects.toMatchObject({ code: "SELF_ROLE_EDIT" });
    h.roleRepo.rows.push({ userId: adminId, role: "OPS", grantedBy: adminId });
    await expect(h.roles.revoke(admin, adminId, "OPS")).rejects.toMatchObject({ code: "SELF_ROLE_EDIT" });
    await expect(h.roles.revoke(admin, adminId, "ADMIN", "stepping down for a while")).rejects.toMatchObject({ code: "SELF_LOCKOUT" });
    expect((await h.roles.rolesOf(adminId)).sort()).toEqual(["ADMIN", "OPS"]);
  });

  it("giving ADMIN needs a written reason, and the reason is audited", async () => {
    const { h, admin } = withAdmin();
    h.roleRepo.signUp("second@example.com");
    await expect(h.roles.grantByEmail(admin, "second@example.com", "ADMIN")).rejects.toMatchObject({ code: "REASON_REQUIRED" });
    await expect(h.roles.grantByEmail(admin, "second@example.com", "ADMIN", "short")).rejects.toMatchObject({ code: "REASON_REQUIRED" });
    expect(await h.roles.grantByEmail(admin, "second@example.com", "ADMIN", "  Runs finance and ops cover  ")).toBe(true);
    expect(h.auditRows.filter((a) => a.action === "role.grant").at(-1)).toMatchObject({
      actor: admin,
      after: { role: "ADMIN", reason: "Runs finance and ops cover" },
    });
  });

  it("revokes and audits; removing ADMIN needs a reason, and the last Admin can never be removed", async () => {
    const { h, adminId, admin } = withAdmin();
    h.roleRepo.signUp("second@example.com");
    await h.roles.grantByEmail(admin, "second@example.com", "ADMIN", "second pair of keys for cover");
    const second = h.roleRepo.emails.get("second@example.com")!;
    const secondActor = { ...ACTOR, userId: second, role: "ADMIN" as const };
    await expect(h.roles.revoke(admin, second, "ADMIN")).rejects.toMatchObject({ code: "REASON_REQUIRED" });
    expect(await h.roles.revoke(admin, second, "ADMIN", "left the team, access closed")).toBe(true);
    expect(await h.roles.revoke(admin, second, "ADMIN", "left the team, access closed")).toBe(false);
    expect(h.auditRows.filter((a) => a.action === "role.revoke")).toEqual([
      { actor: admin, action: "role.revoke", target: `user:${second}`, before: { role: "ADMIN" }, after: { reason: "left the team, access closed" } },
    ]);
    // One Admin left. Another Admin cannot be reached any more, and the last one cannot remove themselves.
    await expect(h.roles.revoke(secondActor, adminId, "ADMIN", "trying to remove the last one")).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(h.roles.revoke(admin, adminId, "ADMIN", "removing myself please")).rejects.toMatchObject({ code: "SELF_LOCKOUT" });
  });

  it("the last Admin is protected even when the caller is a different live Admin who is switched off elsewhere", async () => {
    const { h, adminId, admin } = withAdmin();
    // A second Admin exists only on paper: countActive says one, so the removal of the other is refused.
    const second = h.roleRepo.signUp("second@example.com");
    h.roleRepo.rows.push({ userId: second, role: "ADMIN", grantedBy: adminId });
    h.roleRepo.countActive = async () => 1;
    await expect(h.roles.revoke(admin, second, "ADMIN", "cleaning up old admin")).rejects.toMatchObject({ code: "LAST_ADMIN" });
  });

  it("only Desk roles can be revoked from Desk", async () => {
    const { h, adminId, admin } = withAdmin();
    await expect(h.roles.revoke(admin, adminId, "ASPIRANT")).rejects.toMatchObject({ code: "ROLE_NOT_ALLOWED" });
  });

  it("looks up one account by exact email, audited without the email, and refuses a non-admin", async () => {
    const { h, admin } = withAdmin();
    const id = h.roleRepo.signUp("new@example.com");
    expect(await h.roles.lookupByEmail(admin, " New@Example.com ")).toEqual({ found: true, userId: id, email: "new@example.com", roles: [], canHoldStaffRole: true });
    expect(await h.roles.lookupByEmail(admin, "missing@example.com")).toEqual({ found: false, userId: null, email: null, roles: [], canHoldStaffRole: false });
    const rows = h.auditRows.filter((a) => a.action === "staff.lookup");
    expect(rows).toHaveLength(2);
    expect(JSON.stringify(rows)).not.toContain("example.com");
  });
});

describe("fresh Desk session (admin-grade actions)", () => {
  const MIN = 60_000;
  async function deskSession(h: ReturnType<typeof identityHarness>, isDesk: boolean) {
    const s = await h.mem.repos.sessions.create({ userId: UID, deviceId: "0192f0c4-0000-7000-8000-0000000000d1", isDesk, expiresAt: new Date(h.clock.now().getTime() + 12 * 60 * MIN), at: h.clock.now() });
    return s.id;
  }

  it("is fresh for 30 minutes after the authenticator sign-in, then not", async () => {
    const h = identityHarness();
    const id = await deskSession(h, true);
    expect(await h.auth.isFreshDeskSession(id, 30 * MIN)).toBe(true);
    h.clock.set(new Date(h.clock.now().getTime() + 31 * MIN));
    expect(await h.auth.isFreshDeskSession(id, 30 * MIN)).toBe(false);
  });

  it("is never fresh for an app session, a revoked session or an unknown one", async () => {
    const h = identityHarness();
    expect(await h.auth.isFreshDeskSession(await deskSession(h, false), 30 * MIN)).toBe(false);
    const id = await deskSession(h, true);
    await h.mem.repos.sessions.revoke(id, "logout", h.clock.now());
    expect(await h.auth.isFreshDeskSession(id, 30 * MIN)).toBe(false);
    expect(await h.auth.isFreshDeskSession("0192f0c4-0000-7000-8000-0000000000ff", 30 * MIN)).toBe(false);
  });
});
