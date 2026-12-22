// Plan v2 Phase 7: every restriction on an approved under-18 account is enforced by the API platform, not the app.
import { describe, expect, it } from "vitest";
import type { ExecutionContext } from "@nestjs/common";
import { MINOR_ALLOWED_OPERATIONS, MINOR_BLOCKED_OPERATIONS, isMinorBlocked, routes } from "@heymey/contracts";
import { PlatformGuard } from "../src/platform/platform.guard.js";
import { toFastifyPath } from "../src/platform/route-policy.js";
import type { AuthContext } from "../src/platform/request-context.js";

const allowAll = { hit: async () => ({ allowed: true, retryAfterSeconds: 0 }) };
const asUser = (isMinor: boolean): AuthContext => ({ userId: "u1", sessionId: "s1", roles: ["ASPIRANT"], isDesk: false, isMinor });

async function call(operationId: string, auth: AuthContext) {
  const route = routes.find((r) => r.operationId === operationId);
  if (!route) throw new Error(`no route ${operationId}`);
  const guard = new PlatformGuard({ verify: async () => auth }, allowAll);
  const req = { method: route.method.toUpperCase(), routeOptions: { url: toFastifyPath(route.path) }, headers: { authorization: "Bearer t" }, ip: "203.0.113.7" };
  return guard.canActivate({ switchToHttp: () => ({ getRequest: () => req }) } as unknown as ExecutionContext);
}

const expected: Record<string, string[]> = {
  "no direct messages (r29)": ["listDirectChats", "openDirectChat", "listDirectMessages", "sendDirectMessage", "markDirectChatRead", "updateDirectChat", "deleteDirectChat", "reportDirectMessage", "createDirectChatImageUpload", "pinDirectMessage", "reactToDirectMessage", "starDirectMessage", "deleteDirectMessage"],
  "feed: no posting, commenting, reposting, sharing, liking or following": ["createPost", "sharePost", "repost", "addComment", "addReply", "likeComment", "likePost", "followPerson"],
  "no suggested accounts, privacy switches or follow requests (r29)": ["listSuggestedPeople", "getMySocialSettings", "putMySocialSettings", "listFollowRequests", "getFollowRequestCount", "answerFollowRequest"],
  "no search by name": ["search"],
  "no public profile": ["getPublicProfile"],
  "no nearby or public group discovery, no creating groups": ["discoverSquads", "createSquad"],
  // Kaaval sweep: searching groups by name is discovery, and asking to join a private group by id skips the invite-only rule.
  "no group search and no join requests (invite only)": ["searchSquads", "requestJoinSquad"],
  // Kaaval sweep: sharing the Expo result posts to the public feed, which is public posting.
  "no posting the Expo result to the feed": ["shareExpoResult"],
  "no Sparks purchase and no payments": ["createOrder", "verifyPayment"],
  "no referral claim or code": ["claimReferral", "getMyReferral"],
  "no rankings opt-in and no public leaderboards": ["getWeeklyLeaderboard", "putLeaderboardOptIn", "getMyStatewideRank", "rankings"],
  "no cam study rooms (live video and audio)": ["listRooms", "createRoom", "joinRoom", "getRoom", "listRoomSignals", "sendRoomSignal", "leaveRoom", "closeRoom", "removeRoomPeer", "reportRoom"],
};

describe("minor restrictions are enforced by PlatformGuard", () => {
  for (const [rule, ops] of Object.entries(expected)) {
    for (const op of ops) {
      it(`${rule}: ${op} is refused for a minor with MINOR_RESTRICTED`, async () => {
        expect(isMinorBlocked(op)).toBe(true);
        await expect(call(op, asUser(true))).rejects.toMatchObject({ code: "MINOR_RESTRICTED", details: { reason: MINOR_BLOCKED_OPERATIONS[op as keyof typeof MINOR_BLOCKED_OPERATIONS] } });
      });
      it(`${op} is still open to an adult`, async () => {
        await expect(call(op, asUser(false))).resolves.toBe(true);
      });
    }
  }

  it("every direct chat write route needs an Idempotency-Key and a per-user rate limit (r32)", () => {
    const writes = routes.filter((r) => r.path.startsWith("/v1/chats/direct") && r.method !== "get");
    expect(writes.length).toBeGreaterThanOrEqual(10);
    for (const r of writes) {
      expect(r.idempotent, r.operationId).toBe(true);
      expect(r.auth, r.operationId).toBe("user");
      expect(r.rateLimit?.some((l) => l.scope === "user"), r.operationId).toBe(true);
      expect(isMinorBlocked(r.operationId), r.operationId).toBe(true);
    }
  });

  it("a route nobody has classified is closed to a minor and to an unprofiled account (default deny)", async () => {
    const op = "getMe";
    (MINOR_ALLOWED_OPERATIONS as Set<string>).delete(op);
    try {
      await expect(call(op, asUser(true))).rejects.toMatchObject({ code: "MINOR_RESTRICTED", details: { reason: "not_reviewed_for_minors" } });
      await expect(call(op, { ...asUser(false), profileRequired: true })).rejects.toMatchObject({ code: "PROFILE_REQUIRED" });
      await expect(call(op, asUser(false))).resolves.toBe(true);
    } finally {
      (MINOR_ALLOWED_OPERATIONS as Set<string>).add(op);
    }
  });

  it("Desk routes are refused for a minor", async () => {
    const desk = routes.find((r) => r.auth === "desk");
    if (!desk) throw new Error("no desk route");
    const staffMinor = { ...asUser(true), isDesk: true, roles: ["ADMIN"] } as unknown as AuthContext;
    const guard = new PlatformGuard({ verify: async () => staffMinor }, allowAll);
    const req = { method: desk.method.toUpperCase(), routeOptions: { url: toFastifyPath(desk.path) }, headers: { authorization: "Bearer t" }, ip: "203.0.113.7" };
    await expect(guard.canActivate({ switchToHttp: () => ({ getRequest: () => req }) } as unknown as ExecutionContext)).rejects.toMatchObject({ code: "MINOR_RESTRICTED", details: { reason: "staff_only" } });
  });

  it("every blocked operation exists in the contract (a rename cannot silently drop a restriction)", () => {
    const ids = new Set(routes.map((r) => r.operationId));
    for (const op of Object.keys(MINOR_BLOCKED_OPERATIONS)) expect(ids.has(op), op).toBe(true);
  });

  it("every feed write route is either blocked for minors or a safety, private or delete action", () => {
    const safe = new Set(["deletePost", "deleteComment", "savePost", "reportPost", "mySavedPosts", "getFeed", "getPost", "listComments"]);
    const feedWrites = routes.filter((r) => r.tags?.includes("feed") && !r.tags.includes("desk") && r.method !== "get");
    for (const r of feedWrites) {
      expect(isMinorBlocked(r.operationId) || safe.has(r.operationId ?? ""), `${r.operationId} must be blocked for minors or listed as safe`).toBe(true);
    }
  });

  it("every learner route of cam study rooms is blocked for minors", () => {
    const roomRoutes = routes.filter((r) => r.tags?.includes("rooms") && r.auth === "user");
    expect(roomRoutes.length).toBeGreaterThan(0);
    for (const r of roomRoutes) expect(isMinorBlocked(r.operationId), r.operationId).toBe(true);
  });

  it("every billing purchase route is blocked for minors", () => {
    const purchases = routes.filter((r) => r.tags?.includes("billing") && r.method === "post" && r.auth === "user");
    for (const r of purchases) expect(isMinorBlocked(r.operationId), r.operationId).toBe(true);
  });

  it("study, guardian-link and safety routes stay open to a minor (restrictions are not a lockout)", async () => {
    for (const op of ["getFeed", "getToday", "getMyMastery", "reportPost", "getMyGuardian", "joinSquad", "getMe"]) {
      await expect(call(op, asUser(true)), op).resolves.toBe(true);
    }
  });
});

// An email account with no saved date of birth (no 18+ check yet) gets the same closed list, with PROFILE_REQUIRED.
const unprofiled: AuthContext = { ...asUser(false), profileRequired: true };

describe("accounts with no saved date of birth are refused the restricted operations", () => {
  for (const [rule, ops] of Object.entries(expected)) {
    for (const op of ops) {
      it(`${rule}: ${op} is refused with PROFILE_REQUIRED`, async () => {
        await expect(call(op, unprofiled)).rejects.toMatchObject({ code: "PROFILE_REQUIRED", details: { reason: MINOR_BLOCKED_OPERATIONS[op as keyof typeof MINOR_BLOCKED_OPERATIONS] } });
      });
    }
  }

  it("an approved minor without a profile still gets MINOR_RESTRICTED", async () => {
    await expect(call("createPost", { ...unprofiled, isMinor: true })).rejects.toMatchObject({ code: "MINOR_RESTRICTED" });
  });

  it("study, profile save and safety routes stay open, so the user can add the date of birth", async () => {
    for (const op of ["getFeed", "getToday", "getMyMastery", "reportPost", "getMe", "putProfile", "joinSquad"]) {
      await expect(call(op, unprofiled), op).resolves.toBe(true);
    }
  });
});
