// Kaaval sweep: PlatformGuard with a minor principal over the WHOLE route list, not a hand-picked sample. For every route
// the guard's answer must equal what the contract's allow-list says, so a route added to the contract without a minor
// decision (or a guard change that skips a class of routes) fails here. Plan v2 section 3, CLAUDE.md rule 3.
import { describe, expect, it } from "vitest";
import type { ExecutionContext } from "@nestjs/common";
import { MINOR_ALLOWED_OPERATIONS, MINOR_BLOCKED_OPERATIONS, routes } from "@heymey/contracts";
import { PlatformGuard } from "../src/platform/platform.guard.js";
import { toFastifyPath } from "../src/platform/route-policy.js";
import type { AuthContext } from "../src/platform/request-context.js";

const allowAll = { hit: async () => ({ allowed: true, retryAfterSeconds: 0 }) };
const learner = (extra: Partial<AuthContext>): AuthContext => ({ userId: "u1", sessionId: "s1", roles: ["ASPIRANT"], isDesk: false, ...extra }) as AuthContext;

async function run(route: (typeof routes)[number], auth: AuthContext): Promise<{ ok: true } | { code: string; reason?: string }> {
  const guard = new PlatformGuard({ verify: async () => auth }, allowAll);
  const req = { method: route.method.toUpperCase(), routeOptions: { url: toFastifyPath(route.path) }, headers: { authorization: "Bearer t" }, ip: "203.0.113.7" };
  try {
    await guard.canActivate({ switchToHttp: () => ({ getRequest: () => req }) } as unknown as ExecutionContext);
    return { ok: true };
  } catch (e) {
    const err = e as { code?: string; details?: { reason?: string } };
    return { code: err.code ?? "UNKNOWN", ...(err.details?.reason ? { reason: err.details.reason } : {}) };
  }
}

describe("a minor principal over every route", () => {
  it("covers the whole contract", () => {
    expect(routes.length).toBeGreaterThan(400);
    expect(new Set(routes.map((r) => r.auth))).toEqual(new Set(["public", "optional", "user", "desk"]));
  });

  it("every signed-in route is allowed only when listed, and every other one is MINOR_RESTRICTED", async () => {
    const wrong: string[] = [];
    for (const r of routes.filter((x) => x.auth === "user" || x.auth === "optional")) {
      const got = await run(r, learner({ isMinor: true }));
      const listed = MINOR_ALLOWED_OPERATIONS.has(r.operationId);
      if (listed && !("ok" in got)) wrong.push(`${r.operationId} is allow-listed but the guard refused: ${JSON.stringify(got)}`);
      if (!listed && !("code" in got && got.code === "MINOR_RESTRICTED")) wrong.push(`${r.operationId} is not allow-listed but a minor got ${JSON.stringify(got)}`);
    }
    expect(wrong).toEqual([]);
  });

  it("every Desk route refuses a minor, even one holding a staff role", async () => {
    const wrong: string[] = [];
    for (const r of routes.filter((x) => x.auth === "desk")) {
      const got = await run(r, learner({ isMinor: true, isDesk: true, roles: ["ADMIN"] }));
      if (!("code" in got) || got.code !== "MINOR_RESTRICTED" || got.reason !== "staff_only") wrong.push(`${r.operationId} -> ${JSON.stringify(got)}`);
    }
    expect(wrong).toEqual([]);
  });

  it("the allow-list holds no operation that is money, game stakes, public posting, discovery or analytics", () => {
    const risky = /pay|order|purchase|subscri|spark|checkout|cosmetic|referral|leaderboard|ranking|post|comment|repost|follow|people|search|discover|analytics|direct|room|boost|squads\/create/i;
    const bad = routes
      .filter((r) => r.auth === "user" && MINOR_ALLOWED_OPERATIONS.has(r.operationId) && r.method !== "get" && (risky.test(r.operationId) || risky.test(r.path)))
      .map((r) => `${r.method.toUpperCase()} ${r.path} (${r.operationId})`);
    // Reviewed exceptions: each is a safety or own-data action that must stay open to a minor.
    // postSquadMessage: invite-only squads (checked in the squads module). buyCosmetic and equipCosmetic: Points and cosmetics only; a minor cannot buy Sparks. putAnalyticsConsent: the users service refuses a grant for a minor (MINOR_RESTRICTED, reason consent).
    const reviewed = new Set(["reportPost", "deletePost", "deleteComment", "savePost", "postSquadMessage", "buyCosmetic", "equipCosmetic", "putAnalyticsConsent"]);
    expect(bad.filter((b) => ![...reviewed].some((o) => b.includes(`(${o})`)))).toEqual([]);
  });

  it("an adult without a date of birth is refused exactly the blocked operations, with PROFILE_REQUIRED", async () => {
    const wrong: string[] = [];
    for (const r of routes.filter((x) => x.auth === "user" || x.auth === "optional")) {
      const got = await run(r, learner({ profileRequired: true }));
      const blocked = !MINOR_ALLOWED_OPERATIONS.has(r.operationId);
      if (blocked && !("code" in got && got.code === "PROFILE_REQUIRED")) wrong.push(`${r.operationId} -> ${JSON.stringify(got)}`);
      if (!blocked && !("ok" in got)) wrong.push(`${r.operationId} refused though listed -> ${JSON.stringify(got)}`);
    }
    expect(wrong).toEqual([]);
  });

  it("an adult is never refused by the minor rules", async () => {
    const wrong: string[] = [];
    for (const r of routes.filter((x) => x.auth === "user" || x.auth === "optional")) {
      const got = await run(r, learner({ isMinor: false }));
      if (!("ok" in got)) wrong.push(`${r.operationId} -> ${JSON.stringify(got)}`);
    }
    expect(wrong).toEqual([]);
  });

  it("the deny list reasons are all set", () => {
    for (const [op, reason] of Object.entries(MINOR_BLOCKED_OPERATIONS)) expect(reason, op).toMatch(/^[a-z_]+$/);
  });
});
