// Kaaval: minors are governed by an allow-list. A new route must be classified on purpose, or it stays closed.
import { describe, expect, it } from "vitest";
import { MINOR_ALLOWED_OPERATIONS, MINOR_BLOCKED_OPERATIONS, isMinorBlocked, minorBlockedReason, routes } from "../src/index.js";

const ids = new Set(routes.map((r) => r.operationId));
const unclassified = routes.filter(
  (r) => r.auth !== "desk" && r.auth !== "public" && !MINOR_ALLOWED_OPERATIONS.has(r.operationId) && !Object.hasOwn(MINOR_BLOCKED_OPERATIONS, r.operationId),
);

describe("minors classification", () => {
  it("every signed-in route is classified as allowed or blocked for minors (add new routes to minors.ts)", () => {
    expect(unclassified.map((r) => `${r.operationId} ${r.method.toUpperCase()} ${r.path}`)).toEqual([]);
  });

  it("no operation is both allowed and blocked", () => {
    for (const op of MINOR_ALLOWED_OPERATIONS) expect(Object.hasOwn(MINOR_BLOCKED_OPERATIONS, op), op).toBe(false);
  });

  it("every listed operation exists in the contract (a rename cannot silently reopen or close a route)", () => {
    for (const op of MINOR_ALLOWED_OPERATIONS) expect(ids.has(op), op).toBe(true);
    for (const op of Object.keys(MINOR_BLOCKED_OPERATIONS)) expect(ids.has(op), op).toBe(true);
  });

  it("an unknown or unlisted operation is closed by default, with a reason", () => {
    expect(isMinorBlocked("someNewRoute")).toBe(true);
    expect(isMinorBlocked(undefined)).toBe(true);
    expect(minorBlockedReason("someNewRoute")).toBe("not_reviewed_for_minors");
    expect(minorBlockedReason("createPost")).toBe("feed_write");
  });

  it("no allowed operation is a cam room, a referral, or a billing write (own invoices stay readable)", () => {
    const bad = routes.filter((r) => MINOR_ALLOWED_OPERATIONS.has(r.operationId) && r.tags?.some((t) => ["rooms", "billing", "referrals"].includes(t)) && r.auth === "user" && (r.method !== "get" || r.tags?.includes("rooms") === true));
    expect(bad.map((r) => r.operationId)).toEqual([]);
  });
});
