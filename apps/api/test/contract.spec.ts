// THE CONTRACT TEST (blueprint §34.4): the API serves exactly the routes in @heymey/contracts, no more, no less.
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import { FastifyAdapter, type NestFastifyApplication } from "@nestjs/platform-fastify";
import { routes } from "@heymey/contracts";
import { createApiApp } from "../src/bootstrap.js";
import { toFastifyPath } from "../src/platform/route-policy.js";
import { setTestEnv } from "./support/env.js";

let app: NestFastifyApplication;
const registered: string[] = [];

beforeAll(async () => {
  setTestEnv();
  const adapter = new FastifyAdapter();
  adapter.getInstance().addHook("onRoute", (r) => {
    for (const m of [r.method].flat()) if (m !== "HEAD" && m !== "OPTIONS") registered.push(`${m} ${r.url}`);
  });
  app = await createApiApp({ logger: false, adapter });
  await app.init();
});

afterAll(async () => {
  await app?.close();
});

describe("contract", () => {
  const contract = routes.map((r) => `${r.method.toUpperCase()} ${toFastifyPath(r.path)}`).sort();

  it("every contract route is implemented by the API", () => {
    const missing = contract.filter((r) => !registered.includes(r));
    expect(missing, "routes in @heymey/contracts without a controller").toEqual([]);
  });

  it("the API serves no route that is not in the contract", () => {
    const extra = registered.filter((r) => !contract.includes(r));
    expect(extra, "controller routes missing from @heymey/contracts").toEqual([]);
  });

  it("every state-changing route requires an Idempotency-Key, and only read-only POSTs opt out", () => {
    const writes = routes.filter((r) => r.method !== "get" && !r.idempotent).map((r) => r.path);
    expect(writes).toEqual([
      "/v1/eligibility/check",
      // BOLT-0014: machine caller (changedetection.io) cannot send an Idempotency-Key; each (watchUuid, changeId)
      // is stored once and a replay gets 409 WEBHOOK_REPLAYED (U-exams logical design, Contract).
      "/v1/webhooks/changedetection",
      // Kaaval: Admin lookup of one account by exact email. Read-only apart from its audit row, so a repeat changes nothing.
      "/v1/desk/admin/staff/lookup",
      // r30: a signed upload URL for one Help photo. It only hands out a short-lived URL; an unused photo expires, so a repeat changes nothing.
      "/v1/support/images",
      // Plan v2 §8: machine caller (pg_cron + pg_net) with a shared secret; every job is idempotent and chunked.
      "/v1/internal/jobs/{name}",
      // BOLT-0136: machine caller (papers service) upserts by official URL, so a repeat changes nothing.
      "/v1/internal/papers",
      // r21 bolt D: same caller; drafts upsert by (paper address, question number), so a repeat changes nothing.
      "/v1/internal/papers/questions",
      // D-2026-12-02-02: same caller; only pending drafts are claimed (status guard), so a repeat publishes nothing twice.
      "/v1/internal/papers/auto-publish",
      // r21 bolt C: same papers-service caller; each notice is deduplicated by a hash of its link and title.
      "/v1/internal/papers/notices",
      // Plan v2 Phase 1: Razorpay webhooks are signed over the raw body and keyed by order id; a repeat changes nothing.
      "/v1/webhooks/razorpay",
      // Plan v2 Phase 8: read-only lookup of an institute code (POST so the code stays out of URLs and logs); joins nothing.
      "/v1/institutes/preview",
      "/v1/institution-invites/preview",
    ]);
  });
});
