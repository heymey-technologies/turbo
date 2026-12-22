// Desk Users controller: role gate runs before the query or body is read, responses are private and carry no
// forbidden field, and the contract's response shapes accept what the controller sends.
import "reflect-metadata";
import { describe, expect, it } from "vitest";
import { DeskUserDetail, DeskUserPage, DeskUserRevealedEmail, DeskUsersQuery, DeskUserRevealBody, routes } from "@heymey/contracts";
import type { UserDirectoryApi } from "@heymey/domain/modules/support";
import { UserDirectoryController } from "../src/http/support/user-directory.controller.js";

const ID = "00000000-0000-4000-8000-000000000001";
const NOW = new Date("2026-12-08T10:00:00Z");
const req = (roles: string[] | null) => ({ auth: roles ? { userId: "00000000-0000-4000-8000-0000000000aa", sessionId: "s", roles, isDesk: true } : undefined, ip: "203.0.113.9", id: "r1", headers: {} }) as never;

function build() {
  const calls: string[] = [];
  const api: UserDirectoryApi = {
    list: async (_a, q) => {
      calls.push(`list:${q.sort}:${q.limit}`);
      return { items: [{ id: ID, displayName: "Asha", avatarKey: null, tracks: ["TNPSC_G4"], plan: "free", joinedAt: NOW, lastActiveAt: null, restricted: false }], nextCursor: null };
    },
    detail: async () => {
      calls.push("detail");
      return {
        profile: { id: ID, displayName: "Asha", avatarKey: null, joinedAt: NOW, lastActiveAt: NOW, plan: "pro", planEndsAt: null, ageBand: "25_34", onboarding: "complete", dailyGoalMinutes: null, maskedEmail: "a•••@gmail.com", isGuest: false, restricted: false },
        tracks: [{ examCode: "TNPSC_G4", isMain: true, readiness: null }],
        activity: {
          studyDays: [{ day: "2026-12-08", minutes: 5 }],
          totalStudyMinutes: 5,
          lamps: { lit: 1, steady: 0, gold: 0, bright: 1, dimming: 0, dim: 0 },
          practice: { answered: 0, correct: 0, accuracyPct: null },
          mocks: { taken: 1, recent: [{ id: ID, title: "Mock", submittedAt: NOW, scorePct: 50, correct: 1, wrong: 1 }] },
          activeDays30: 1,
          currentStreak: 1,
          timeline: [{ at: NOW, kind: "sign_in", label: "Signed in" }],
        },
        squads: [{ id: ID, name: "Owls", role: "member", joinedAt: NOW }],
        tickets: { total: 0, open: 0 },
      };
    },
    revealEmail: async (_a, _id, reason) => {
      calls.push(`reveal:${reason}`);
      return { email: "asha@example.com" };
    },
  };
  return { calls, c: new UserDirectoryController(api) };
}

describe("Desk Users controller", () => {
  it("OPS can list and open, but never unmask an email address", async () => {
    const { c, calls } = build();
    expect(DeskUserPage.safeParse(await c.list(req(["OPS"]), {})).success).toBe(true);
    expect(DeskUserDetail.safeParse(await c.detail(req(["OPS"]), ID)).success).toBe(true);
    await expect(Promise.resolve().then(() => c.reveal(req(["OPS"]), "bad", {}))).rejects.toMatchObject({ code: "FORBIDDEN" });
    expect(calls).toHaveLength(2);
  });

  for (const role of ["SUPPORT_AGENT", "ADMIN"]) {
    it(`${role} can list, open and reveal`, async () => {
      const { c, calls } = build();
      expect(DeskUserPage.safeParse(await c.list(req([role]), {})).success).toBe(true);
      expect(DeskUserDetail.safeParse(await c.detail(req([role]), ID)).success).toBe(true);
      expect(DeskUserRevealedEmail.safeParse(await c.reveal(req([role]), ID, { reason: "Learner asked on ticket 1405" })).success).toBe(true);
      expect(calls).toHaveLength(3);
    });
  }

  for (const role of ["ASPIRANT", "MODERATOR", "FINANCE", "REVIEWER", "CREATOR", "INSTITUTION_ADMIN", "PUBLISHER"]) {
    it(`${role} is refused before anything is parsed or read`, async () => {
      const { c, calls } = build();
      // A malformed query, id and body: a refused role must see FORBIDDEN, not a validation error.
      await expect(c.list(req([role]), { limit: "zzz" })).rejects.toMatchObject({ code: "FORBIDDEN" });
      await expect(c.detail(req([role]), "not-a-uuid")).rejects.toMatchObject({ code: "FORBIDDEN" });
      await expect(Promise.resolve().then(() => c.reveal(req([role]), "bad", {}))).rejects.toMatchObject({ code: "FORBIDDEN" });
      expect(calls).toEqual([]);
    });
  }

  it("anonymous callers are refused", async () => {
    const { c } = build();
    // The platform guard answers 401 for anonymous callers before any handler runs; the handler itself still refuses.
    await expect(c.list(req(null), {})).rejects.toThrow();
  });

  it("validates the id, the query and the reveal reason for allowed roles", async () => {
    const { c } = build();
    await expect(c.detail(req(["ADMIN"]), "nope")).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(c.list(req(["ADMIN"]), { limit: "500" })).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    expect(() => c.reveal(req(["ADMIN"]), ID, { reason: "x" })).toThrow();
    expect(() => c.reveal(req(["ADMIN"]), ID, { reason: "long enough", extra: 1 })).toThrow();
    expect(DeskUserRevealBody.safeParse({ reason: "  " }).success).toBe(false);
    expect(DeskUserRevealBody.safeParse({ reason: "send it to asha@x.com" }).success).toBe(false);
    expect(DeskUsersQuery.parse({}).sort).toBe("last_active");
  });

  it("responses are private and never contain a forbidden field", async () => {
    const { c } = build();
    const text = JSON.stringify([await c.list(req(["OPS"]), {}), await c.detail(req(["OPS"]), ID)]);
    expect(text).not.toMatch(/passwordHash|refreshToken|otp|pushToken|deviceId|ipHash|dateOfBirth|"email"|latitude|district/i);
    expect(text).not.toContain("@example.com");
    for (const name of ["list", "detail", "reveal"] as const) {
      const headers = Reflect.getMetadata("__headers__", UserDirectoryController.prototype[name]) as { name: string; value: string }[];
      expect(headers.find((h) => h.name === "Cache-Control")?.value, name).toBe("private, no-store");
    }
  });

  it("the three routes are Desk routes in the contract", () => {
    const mine = routes.filter((r) => r.path.startsWith("/v1/desk/users"));
    expect(mine.map((r) => r.operationId).sort()).toEqual(["deskUser", "deskUserRevealEmail", "deskUsers"]);
    expect(mine.every((r) => r.auth === "desk")).toBe(true);
    const reveal = mine.find((r) => r.operationId === "deskUserRevealEmail");
    expect(reveal?.idempotent).toBe(true);
    // The email must never be stored in the 24 hour idempotency copy.
    expect(reveal?.sensitiveResponse).toBe(true);
  });
});
