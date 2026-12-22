// Kaaval security sweep: PlatformGuard only proves "this caller is a Desk user with some Desk role". Every Desk route
// must then check the role it needs. This test calls every `auth: "desk"` handler as a Desk caller whose role is not
// in any allow-list and fails when a handler goes on to touch the domain instead of refusing.
import "reflect-metadata";
import { describe, expect, it } from "vitest";
import { routes } from "@heymey/contracts";
import { DomainError } from "@heymey/domain/shared";
import { toFastifyPath } from "../src/platform/route-policy.js";

const modules = import.meta.glob("../src/http/**/*.controller.ts", { eager: true }) as Record<string, Record<string, unknown>>;

const METHODS = ["GET", "POST", "PUT", "DELETE", "PATCH"];
const ARGS = "__routeArguments__";
// Nest RouteParamtypes: REQUEST 0, RESPONSE 1, BODY 3, QUERY 4, PARAM 5, HEADERS 6.
const argValue = (type: number) => (type === 0 ? REQ : type === 1 ? {} : type === 3 || type === 4 ? {} : type === 5 ? "00000000-0000-4000-8000-000000000000" : undefined);

const REQ = {
  auth: { userId: "00000000-0000-4000-8000-0000000000aa", sessionId: "s", roles: ["NO_SUCH_ROLE"], isDesk: true },
  ip: "203.0.113.9",
  id: "req-gate",
  headers: {},
};

/** Every call the handler makes on an injected dependency, as "dep.method" paths. */
let calls: string[] = [];
/** Any property is a function that resolves to undefined, so a role-matrix lookup answers "no". */
const stub = (path = "dep"): unknown =>
  new Proxy(function () {}, {
    get: (_t, p) => (p === "then" || typeof p === "symbol" ? undefined : stub(`${path}.${p}`)),
    apply: async () => {
      calls.push(path);
      return undefined;
    },
  });

// Desk routes whose role check lives in the domain use case, not the controller. Each one is verified by hand and has a
// domain-level test; adding a route here needs the reason.
const DOMAIN_GATED: Record<string, string> = {
  // institutions-service authorise()/requireAdmin(): ADMIN, or INSTITUTION_ADMIN who is a member of that institution (checked in the database).
  ...Object.fromEntries(
    [
      "GET /v1/desk/institutions",
      "POST /v1/desk/institutions",
      "GET /v1/desk/institutions/:institutionId",
      "POST /v1/desk/institutions/:institutionId",
      "POST /v1/desk/institutions/:institutionId/batches",
      "POST /v1/desk/institutions/:institutionId/batches/:batchId",
      "POST /v1/desk/institutions/:institutionId/batches/:batchId/invite",
      "POST /v1/institutes/:institutionId/seat-plans/checkout",
      "POST /v1/desk/institutions/:institutionId/seat-plans",
      "POST /v1/desk/institutions/:institutionId/seat-plans/:planId/cancel",
      "POST /v1/desk/institutions/:institutionId/admins",
      "POST /v1/desk/institutions/:institutionId/admins/:userId/remove",
      "POST /v1/desk/institutions/:institutionId/seats/:seatId/remove",
      "GET /v1/desk/institutions/:institutionId/batches/:batchId/progress",
      "GET /v1/desk/institutions/:institutionId/batches/:batchId/export",
      "GET /v1/desk/institutions/:institutionId/onboarding",
      "POST /v1/desk/institutions/:institutionId/invites",
      "POST /v1/desk/institutions/:institutionId/invites/:inviteId/resend",
      "POST /v1/desk/institutions/:institutionId/invites/:inviteId/revoke",
    ].map((k) => [k, "institutions domain authorise()"]),
  ),
  // Own inbox and own tour state: every Desk user may read and mark their own; the use case filters by userId and roles.
  "GET /v1/desk/notifications": "own inbox",
  "GET /v1/desk/notifications/unread": "own inbox",
  "POST /v1/desk/notifications/read": "own inbox",
  "GET /v1/desk/tours": "own tour state",
  "POST /v1/desk/tours/seen": "own tour state",
};

interface Found { key: string; call: () => Promise<unknown> }

function handlers(): Found[] {
  const out: Found[] = [];
  for (const mod of Object.values(modules)) {
    for (const C of Object.values(mod)) {
      if (typeof C !== "function" || Reflect.getMetadata("path", C) === undefined) continue;
      const base = String(Reflect.getMetadata("path", C)).replace(/^\/|\/$/g, "");
      const ctor = C as new (...a: unknown[]) => Record<string, (...a: unknown[]) => unknown>;
      for (const name of Object.getOwnPropertyNames(ctor.prototype)) {
        const fn = ctor.prototype[name] as ((...a: unknown[]) => unknown) | undefined;
        if (name === "constructor" || typeof fn !== "function") continue;
        const method = Reflect.getMetadata("method", fn) as number | undefined;
        const sub = Reflect.getMetadata("path", fn) as string | undefined;
        if (method === undefined || sub === undefined) continue;
        const path = "/" + [base, String(sub).replace(/^\/|\/$/g, "")].filter(Boolean).join("/");
        const meta = (Reflect.getMetadata(ARGS, ctor, name) ?? {}) as Record<string, { index: number }>;
        const args: unknown[] = [];
        for (const [k, v] of Object.entries(meta)) args[v.index] = argValue(Number(k.split(":")[0]));
        out.push({
          key: `${METHODS[method] ?? "?"} ${path}`,
          call: async () => {
            const inst = new ctor(...Array.from({ length: ctor.length }, stub));
            return (inst[name] as (...a: unknown[]) => unknown)(...args);
          },
        });
      }
    }
  }
  return out;
}

describe("Desk routes refuse a Desk caller without the role", () => {
  const desk = new Set(routes.filter((r) => r.auth === "desk").map((r) => `${r.method.toUpperCase()} ${toFastifyPath(r.path)}`));
  const found = handlers().filter((h) => desk.has(h.key));

  it("finds the Desk handlers", () => {
    expect(found.length).toBeGreaterThan(60);
  });

  it("every Desk handler refuses before reaching the domain", async () => {
    const open: string[] = [];
    for (const h of found) {
      if (DOMAIN_GATED[h.key]) continue;
      calls = [];
      let refused = false;
      try {
        await h.call();
      } catch (e) {
        refused = e instanceof DomainError && ["FORBIDDEN", "DESK_NOT_ALLOWED"].includes(e.code);
        // A request-body validation error before the role check is not a bypass: nothing was reached.
        if (!refused && calls.every((c) => c.endsWith(".can"))) refused = true;
      }
      // The role matrix lookup ("roles.can") is the check itself; any other dependency call is the domain being reached.
      const reached = calls.filter((c) => !c.endsWith(".can"));
      if (!refused || reached.length) open.push(`${h.key} -> ${reached.join(",") || "no refusal"}`);
    }
    expect(open, "Desk handlers that did not refuse a caller with no matching role").toEqual([]);
  });
});
