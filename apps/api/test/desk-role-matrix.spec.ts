// Kaaval sweep: each Desk role reaches only its own area. The existing desk-role-gate.spec.ts proves a Desk caller with
// NO matching role is refused. This one runs every `auth: "desk"` handler once per Desk role, with `roles.can` answering
// from the shipped default matrix (infra/supabase/sql/014_seed_settings.sql, parsed here so the test cannot drift from it).
// A handler is "reached" when it calls anything other than `roles.can`. The area of a route is discovered by running it as
// ADMIN and recording the permission keys it asks for, so nothing is hand-listed except routes whose gate lives elsewhere,
// and a new Desk route that asks for no permission and is not listed there fails the "classified" test.
import "reflect-metadata";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { routes } from "@heymey/contracts";
import { DomainError } from "@heymey/domain/shared";
import { PERMISSIONS, MATRIX_ROLES } from "@heymey/domain/modules/roles";
const PERMISSION_KEYS: readonly string[] = PERMISSIONS.map((p) => p.key);
import { toFastifyPath } from "../src/platform/route-policy.js";

const modules = import.meta.glob("../src/http/**/*.controller.ts", { eager: true }) as Record<string, Record<string, unknown>>;
const METHODS = ["GET", "POST", "PUT", "DELETE", "PATCH"];
const ARGS = "__routeArguments__";
const UUID = "00000000-0000-4000-8000-000000000000";

// Default matrix from the seed SQL.
const sql = readFileSync(resolve(__dirname, "../../../infra/supabase/sql/014_seed_settings.sql"), "utf8");
const seed = sql.slice(sql.indexOf('INSERT INTO "RolePermission"'));
const seedBlock = seed.slice(0, seed.indexOf("ON CONFLICT"));
const defaults = new Map<string, Set<string>>();
for (const m of seedBlock.matchAll(/\('([A-Z_]+)',\s*'([a-z.]+)'\)/g)) defaults.set(m[1]!, (defaults.get(m[1]!) ?? new Set()).add(m[2]!));
const can = (role: string, key: string) => role === "ADMIN" || (defaults.get(role)?.has(key) ?? false);


let askedKeys: string[] = [];
let reachedCalls: string[] = [];
let allow: (key: string) => boolean = () => true;
const stub = (path = "dep"): unknown =>
  new Proxy(function () {}, {
    get: (_t, p) => (p === "then" || typeof p === "symbol" ? undefined : stub(`${path}.${p}`)),
    apply: async (_t, _this, args: unknown[]) => {
      if (path.endsWith(".can")) {
        const key = String(args[1]);
        askedKeys.push(key);
        return allow(key);
      }
      reachedCalls.push(path);
      return undefined;
    },
  });

interface Found { key: string; run: (roles: string[]) => Promise<void> }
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
        out.push({
          key: `${METHODS[method] ?? "?"} ${path}`,
          run: async (roles) => {
            const req = { auth: { userId: UUID, sessionId: "s", roles, isDesk: true }, ip: "203.0.113.9", id: "r", headers: {} };
            const args: unknown[] = [];
            for (const [k, v] of Object.entries(meta)) {
              const t = Number(k.split(":")[0]);
              args[v.index] = t === 0 ? req : t === 3 || t === 4 || t === 1 ? {} : t === 5 ? UUID : undefined;
            }
            const inst = new ctor(...Array.from({ length: ctor.length }, stub));
            await (inst[name] as (...a: unknown[]) => unknown)(...args);
          },
        });
      }
    }
  }
  return out;
}

async function attempt(h: Found, role: string): Promise<{ refused: boolean; asked: string[]; reached: string[] }> {
  askedKeys = [];
  reachedCalls = [];
  allow = (key) => can(role, key);
  let refused = false;
  try {
    await h.run([role]);
  } catch (e) {
    refused = e instanceof DomainError && ["FORBIDDEN", "DESK_NOT_ALLOWED"].includes(e.code);
  }
  return { refused, asked: [...askedKeys], reached: [...reachedCalls] };
}

const deskKeys = new Set(routes.filter((r) => r.auth === "desk").map((r) => `${r.method.toUpperCase()} ${toFastifyPath(r.path)}`));
const found = handlers().filter((h) => deskKeys.has(h.key));
const staffRoles = [...MATRIX_ROLES] as string[];

// Which roles get past the role check of each route, as observed by running the handler once per role. Reviewed by Kaaval,
// 2026-12-07. S Support agent, M Moderator, R Reviewer, P Publisher, C Creator, O Ops, F Finance, I Institution admin, A Admin.
// A new Desk route is missing here and fails; a changed gate differs from here and fails, so the change gets reviewed.
// Institutions routes (admin of that institution, checked in the database) and each user's own inbox and tour state are
// excluded: their gates are domain-level and covered by desk-role-gate.spec.ts and the institutions domain tests.
const SHORT: Record<string, string> = { SUPPORT_AGENT: "S", MODERATOR: "M", REVIEWER: "R", PUBLISHER: "P", CREATOR: "C", OPS: "O", FINANCE: "F", INSTITUTION_ADMIN: "I", ADMIN: "A" };
const EXPECTED: Record<string, string> = {
  "GET /v1/desk/ai/usage": "FA",
  "GET /v1/desk/payments": "FA",
  "GET /v1/desk/billing/products": "FA",
  "POST /v1/desk/billing/products/:productId": "A",
  "POST /v1/desk/billing/products/:productId/promo": "A",
  "POST /v1/desk/billing/products/:productId/promo/end": "A",
  "GET /v1/desk/finance/payments": "FA",
  "GET /v1/desk/finance/payments/:purchaseId": "FA",
  "POST /v1/desk/finance/payments/:purchaseId/refund": "FA",
  "GET /v1/desk/finance/summary": "FA",
  "GET /v1/desk/finance/attention": "FA",
  "GET /v1/desk/finance/reconciliation": "FA",
  "GET /v1/desk/finance/export": "FA",
  "GET /v1/desk/questions": "RCOA",
  "POST /v1/desk/questions/bulk": "ROA",
  "POST /v1/desk/media/sign": "RCOA",
  "GET /v1/desk/ops/changes": "OA",
  "POST /v1/desk/paper-questions/bulk-verify": "ROA",
  "POST /v1/desk/paper-questions/bulk-unpublish": "ROA",
  "GET /v1/desk/ops/content-coverage": "OA",
  "POST /v1/desk/ops/content-publish": "OA",
  "GET /v1/desk/automation-log": "OA",
  "POST /v1/desk/automation-log/undo": "OA",
  "GET /v1/desk/paper-questions": "ROA",
  "POST /v1/desk/paper-questions/approve-auto-checked": "ROA",
  "PATCH /v1/desk/paper-questions/:id": "ROA",
  "POST /v1/desk/paper-questions/:id/decision": "ROA",
  "POST /v1/desk/paper-questions/:id/topic": "ROA",
  "GET /v1/desk/paper-sources": "OA",
  "POST /v1/desk/paper-sources/:id/enabled": "OA",
  "POST /v1/desk/paper-sources/:id/run": "OA",
  "GET /v1/desk/papers/coverage": "OA",
  "GET /v1/desk/papers/unplaced": "OA",
  "POST /v1/desk/papers/assign": "OA",
  "POST /v1/desk/papers/add": "OA",
  "GET /v1/desk/papers": "OA",
  "POST /v1/desk/papers/bulk": "OA",
  "POST /v1/desk/papers/:paperId/status": "OA",
  "GET /v1/desk/papers/service": "OA",
  "POST /v1/desk/papers/run": "OA",
  "POST /v1/desk/papers/rekey": "OA",
  "GET /v1/desk/review/summary": "RA",
  "GET /v1/desk/review/queue": "RA",
  "GET /v1/desk/review/questions/:questionId": "RA",
  "GET /v1/desk/review/lessons/:lessonId": "RA",
  "POST /v1/desk/review/decisions": "RA",
  "GET /v1/desk/review/reports": "RA",
  "POST /v1/desk/review/reports/:reportId/status": "RA",
  "GET /v1/desk/studio/summary": "CA",
  "GET /v1/desk/studio/items": "CA",
  "GET /v1/desk/studio/topics": "RCOA",
  "GET /v1/desk/studio/questions/:questionId": "CA",
  "GET /v1/desk/studio/lessons/:lessonId": "CA",
  "POST /v1/desk/studio/questions": "CA",
  "POST /v1/desk/studio/lessons": "CA",
  "POST /v1/desk/studio/submit": "CA",
  "POST /v1/desk/studio/import": "CA",
  "GET /v1/desk/cosmetics": "OA",
  "POST /v1/desk/cosmetics": "OA",
  "POST /v1/desk/cosmetics/artwork-ticket": "OA",
  "GET /v1/desk/sparks/overview": "FA",
  "GET /v1/desk/sparks/ledger": "SFA",
  "GET /v1/desk/growth/engagement": "OFA",
  "GET /v1/desk/ops/mocks": "OA",
  "POST /v1/desk/ops/mocks/build": "OA",
  "GET /v1/desk/exam-changes": "OA",
  "POST /v1/desk/exam-changes/:changeId/approve": "OA",
  "POST /v1/desk/exam-changes/:changeId/reject": "OA",
  "GET /v1/desk/challenges": "POA",
  "POST /v1/desk/challenges": "OA",
  "POST /v1/desk/challenges/:challengeId": "OA",
  "POST /v1/desk/challenges/:challengeId/publish": "OA",
  "POST /v1/desk/challenges/:challengeId/archive": "OA",
  "GET /v1/desk/expo/questions": "POA",
  "POST /v1/desk/expo/questions": "POA",
  "GET /v1/desk/sticker-codes/:code": "SOA",
  "GET /v1/desk/stall": "SOA",
  "POST /v1/desk/sticker-codes/redeem": "SOA",
  "GET /v1/desk/feed": "MA",
  "POST /v1/desk/feed/bulk": "MA",
  "POST /v1/desk/feed/hide": "MA",
  "GET /v1/desk/guardian/:childId": "SA",
  "POST /v1/desk/guardian/:childId/revoke": "SA",
  "POST /v1/desk/institutions/onboard": "A",
  "GET /v1/desk/moderation/summary": "MA",
  "GET /v1/desk/moderation/cases": "MA",
  "GET /v1/desk/moderation/cases/:caseId": "MA",
  "POST /v1/desk/moderation/cases/:caseId/decide": "MA",
  "GET /v1/desk/moderation/users/:userId": "MA",
  "POST /v1/desk/moderation/lookup": "MA",
  "POST /v1/desk/moderation/sanctions/:sanctionId/lift": "MA",
  "GET /v1/desk/moderation/appeals": "MA",
  "POST /v1/desk/moderation/appeals/:appealId/decide": "MA",
  "GET /v1/desk/growth/insights": "OFA",
  "GET /v1/desk/growth": "OA",
  "GET /v1/desk/ops/summary": "OA",
  "GET /v1/desk/ops/alert-drafts": "OA",
  "POST /v1/desk/ops/alert-drafts": "OA",
  "POST /v1/desk/ops/alert-drafts/:draftId/approve": "OA",
  "POST /v1/desk/ops/alert-drafts/:draftId/discard": "OA",
  "GET /v1/desk/ops/alerts": "OA",
  "GET /v1/desk/ops/flags": "OA",
  "POST /v1/desk/ops/flags": "A",
  "POST /v1/desk/ops/switches": "OA",
  "GET /v1/desk/ops/settings": "OA",
  "POST /v1/desk/ops/settings": "A",
  "GET /v1/desk/admin/audit": "A",
  "GET /v1/desk/admin/audit/export": "A",
  "GET /v1/desk/admin/email-usage": "A",
  "GET /v1/desk/admin/staff": "A",
  "POST /v1/desk/admin/staff/grant": "A",
  "POST /v1/desk/admin/staff/lookup": "A",
  "POST /v1/desk/admin/staff/reset-authenticator": "A",
  "POST /v1/desk/admin/staff/revoke": "A",
  "POST /v1/desk/admin/staff/status": "A",
  "GET /v1/desk/admin/role-permissions": "A",
  "POST /v1/desk/admin/role-permissions": "A",
  "GET /v1/desk/ops/distracting-apps": "OA",
  "POST /v1/desk/ops/distracting-apps": "OA",
  "POST /v1/desk/ops/distracting-apps/remove": "OA",
  "POST /v1/desk/rooms/:roomId/close": "MA",
  "GET /v1/desk/support/summary": "SA",
  "GET /v1/desk/support/tickets": "SA",
  "GET /v1/desk/support/tickets/:ticketId": "SA",
  "POST /v1/desk/support/tickets/:ticketId/reveal-email": "SA",
  "POST /v1/desk/support/tickets/:ticketId/replies": "SA",
  "POST /v1/desk/support/tickets/update": "SA",
  "GET /v1/desk/support/saved-replies": "SA",
  "POST /v1/desk/support/saved-replies": "SA",
  "POST /v1/desk/support/saved-replies/:replyId/delete": "SA",
  "GET /v1/desk/users": "SOA",
  "GET /v1/desk/users/:userId": "SOA",
  "POST /v1/desk/users/:userId/reveal-email": "SA",
  "GET /v1/desk/syllabus/:examCode": "COA",
  "POST /v1/desk/syllabus/subjects": "OA",
  "PATCH /v1/desk/syllabus/subjects/:code": "OA",
  "POST /v1/desk/syllabus/topics": "COA",
  "PATCH /v1/desk/syllabus/topics/:topicId": "COA",
  "POST /v1/desk/syllabus/topics/:topicId/lesson-draft": "CA",
  "GET /v1/desk/tracks": "OA",
  "PATCH /v1/desk/tracks/:code": "OA",
};
const SKIPPED = (key: string) => (/\/v1\/(desk\/institutions|institutes\/)/.test(key) && !key.endsWith("/onboard")) || /\/v1\/desk\/(notifications|tours)/.test(key);

describe("Desk role matrix", () => {
  it("the seed matrix parsed, and every permission it names exists in the catalogue", () => {
    expect([...defaults.keys()].sort()).toEqual(expect.arrayContaining(["ADMIN", "FINANCE", "MODERATOR", "OPS", "SUPPORT_AGENT"]));
    for (const keys of defaults.values()) for (const k of keys) expect(PERMISSION_KEYS.includes(k as never), k).toBe(true);
  });

  it("every Desk route in the contract has a controller handler", () => {
    expect(found.length).toBe(deskKeys.size);
  });

  it("every Desk route is classified: a reviewed role list above, or a domain-level gate named in SKIPPED", () => {
    const missing = found.filter((h) => !SKIPPED(h.key) && !(h.key in EXPECTED)).map((h) => h.key);
    expect(missing, "new Desk routes: run them per role, review who gets in, and add them to EXPECTED").toEqual([]);
    const gone = Object.keys(EXPECTED).filter((k) => !found.some((h) => h.key === k));
    expect(gone, "routes in EXPECTED that no longer exist").toEqual([]);
  });

  it("each Desk role reaches exactly the routes of its area, and a refused role never touches the domain or sees a validation error first", async () => {
    const wrong: string[] = [];
    for (const h of found) {
      const expected = EXPECTED[h.key];
      if (expected === undefined) continue;
      for (const role of staffRoles) {
        const r = await attempt(h, role);
        const allowed = expected.includes(SHORT[role]!);
        if (allowed === r.refused) wrong.push(`${role} ${allowed ? "should get in to" : "must be refused on"} ${h.key}`);
        if (!allowed && r.reached.length) wrong.push(`${role} reached the domain on ${h.key}`);
      }
    }
    expect(wrong).toEqual([]);
  });

  it("a route that checks the permission matrix gives exactly the roles the default matrix gives", async () => {
    let checked = 0;
    const wrong: string[] = [];
    for (const h of found) {
      const area = (await attempt(h, "ADMIN")).asked;
      if (area.length === 0) continue;
      checked++;
      for (const role of staffRoles) {
        const r = await attempt(h, role);
        if (area.every((k) => can(role, k)) === r.refused) wrong.push(`${role} on ${h.key} [${area.join(",")}]`);
      }
    }
    expect(checked).toBeGreaterThan(10);
    expect(wrong).toEqual([]);
  });

  it("ADMIN reaches every route, and a Desk caller with no staff role reaches none", async () => {
    const wrong: string[] = [];
    for (const h of found.filter((x) => !SKIPPED(x.key))) {
      if ((await attempt(h, "ADMIN")).refused) wrong.push(`ADMIN refused on ${h.key}`);
      if (!(await attempt(h, "ASPIRANT")).refused) wrong.push(`ASPIRANT reached ${h.key}`);
    }
    expect(wrong).toEqual([]);
  });

  it("SUPPORT_AGENT is refused on every Finance route, FINANCE on every Support, Moderation and Admin route", async () => {
    const finance = found.filter((h) => h.key.includes("/v1/desk/finance"));
    expect(finance.length).toBeGreaterThan(5);
    for (const h of finance) expect((await attempt(h, "SUPPORT_AGENT")).refused, `SUPPORT_AGENT on ${h.key}`).toBe(true);
    const others = found.filter((x) => /\/v1\/desk\/(support|moderation|admin)/.test(x.key));
    expect(others.length).toBeGreaterThan(20);
    for (const h of others) expect((await attempt(h, "FINANCE")).refused, `FINANCE on ${h.key}`).toBe(true);
  });

  it("no non-admin role reaches a staff-management or audit route", async () => {
    const admin = found.filter((h) => /\/v1\/desk\/admin\//.test(h.key));
    expect(admin.length).toBeGreaterThan(5);
    for (const h of admin) for (const role of staffRoles.filter((r) => r !== "ADMIN")) expect((await attempt(h, role)).refused, `${role} on ${h.key}`).toBe(true);
  });
});
