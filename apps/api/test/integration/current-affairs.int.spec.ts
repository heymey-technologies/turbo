// Current affairs cards end to end on REAL Postgres (Testcontainers): Desk writes and publishes, learners read.
import { createHmac, randomUUID } from "node:crypto";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { captureMailQueue } from "../support/mail.js";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { createAuditModule } from "@heymey/domain/modules/audit";
import { createCurrentAffairs } from "@heymey/domain/modules/exams";
import { istDayKey } from "@heymey/domain/shared";
import { startPostgres, type StartedDb } from "@heymey/testing";
import { seeder } from "../../../../packages/db/prisma/seed/catalog.js";
import { createApiApp } from "../../src/bootstrap.js";
import { setTestEnv } from "../support/env.js";

let pg: StartedDb;
let app: NestFastifyApplication;
let prisma: PrismaClient;
let otpQueue: ReturnType<typeof captureMailQueue>;
let clientIp = "192.0.2.1";
let ipSeq = 1;

type Res = { statusCode: number; json: () => any }; // eslint-disable-line @typescript-eslint/no-explicit-any

async function call(method: string, url: string, opts: { body?: unknown; token?: string; key?: string | null; headers?: Record<string, string> } = {}): Promise<Res> {
  const headers: Record<string, string> = { "x-forwarded-for": clientIp, ...opts.headers };
  if (opts.token) headers.authorization = `Bearer ${opts.token}`;
  if (opts.key !== null && method !== "GET") headers["idempotency-key"] = opts.key ?? randomUUID();
  const res = await app.getHttpAdapter().getInstance().inject({ method: method as "GET", url, headers, ...(opts.body !== undefined ? { payload: opts.body as object } : {}) });
  return { statusCode: res.statusCode, json: () => res.json() };
}

async function lastCode(to: string): Promise<string> {
  const jobs = (await otpQueue.getJobs(["waiting", "delayed", "prioritized", "active"])).filter((j) => j.data.to === to);
  jobs.sort((a, b) => b.timestamp - a.timestamp);
  if (!jobs[0]) throw new Error("no otp job");
  return jobs[0].data.code as string;
}

function totp(base32: string, at = Date.now()): string {
  const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  let bits = "";
  for (const c of base32.replace(/=+$/, "").toUpperCase()) bits += alphabet.indexOf(c).toString(2).padStart(5, "0");
  const key = Buffer.from(bits.match(/.{8}/g)!.map((b) => parseInt(b, 2)));
  const counter = Buffer.alloc(8);
  counter.writeBigUInt64BE(BigInt(Math.floor(at / 1000 / 30)));
  const h = createHmac("sha1", key).update(counter).digest();
  const o = h[h.length - 1]! & 0xf;
  return String((h.readUInt32BE(o) & 0x7fffffff) % 1_000_000).padStart(6, "0");
}

async function signIn(email: string): Promise<{ token: string; userId: string }> {
  expect((await call("POST", "/v1/auth/otp/request", { body: { email } })).statusCode).toBe(200);
  const res = await call("POST", "/v1/auth/otp/verify", { body: { email, code: await lastCode(email), deviceId: randomUUID(), platform: "android" } });
  expect(res.statusCode).toBe(200);
  const token = res.json().tokens.accessToken as string;
  return { token, userId: (await call("GET", "/v1/me", { token })).json().id as string };
}

/** A Desk session for a user holding `role` (email OTP -> TOTP enrol -> TOTP verify). */
async function deskSignIn(email: string, role: "OPS" | "CREATOR" | "REVIEWER"): Promise<{ token: string; userId: string }> {
  const user = await prisma.user.create({ data: { email } });
  await prisma.roleAssignment.create({ data: { userId: user.id, role, grantedBy: user.id } });
  await call("POST", "/v1/auth/otp/request", { body: { email } });
  const ch = await call("POST", "/v1/auth/otp/verify", { body: { email, code: await lastCode(email), deviceId: randomUUID(), platform: "web", client: "desk" } });
  const challengeToken = ch.json().challengeToken as string;
  const { secret } = (await call("POST", "/v1/auth/desk/totp/enroll", { body: { challengeToken } })).json();
  const ok = await call("POST", "/v1/auth/desk/totp/verify", { body: { challengeToken, code: totp(secret) } });
  expect(ok.statusCode).toBe(200);
  return { token: ok.json().tokens.accessToken as string, userId: user.id };
}

const today = istDayKey(new Date());
const card = {
  title: "Test card for the integration run",
  summary: "Written only for this test database, never shown to a learner.",
  category: "economy",
  eventDate: today,
  sourceName: "PIB",
  sourceUrl: "https://pib.gov.in/release/1",
  examCodes: [] as string[],
};
/** A fresh API with no page cache, so each read sees the database. The HTTP list keeps pages for 5 minutes. */
const uncached = () => createCurrentAffairs({ prisma, audit: createAuditModule({ prisma }), clock: { now: () => new Date() }, cacheMs: 0 });

let editor: { token: string; userId: string };
let reviewer: { token: string; userId: string };

beforeAll(async () => {
  pg = await startPostgres();
  prisma = createPrismaClient(pg.url);
  await seeder.run(prisma);
  setTestEnv({ DATABASE_URL: pg.url });
  app = await createApiApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
  otpQueue = captureMailQueue();
  editor = await deskSignIn("ca-editor@heymey.app", "CREATOR");
  reviewer = await deskSignIn("ca-reviewer@heymey.app", "REVIEWER");
});

afterAll(async () => {
  await otpQueue?.close();
  await app?.close();
  await prisma?.$disconnect();
  await pg?.stop();
});

beforeEach(() => {
  clientIp = `192.0.2.${++ipSeq}`;
});

describe("current affairs", () => {
  it("draft, publish, learner reads, withdraw, edit: each step guarded and audited", async () => {
    expect((await call("POST", "/v1/desk/current-affairs", { token: editor.token, body: card, key: null })).statusCode).toBe(400);
    const made = await call("POST", "/v1/desk/current-affairs", { token: editor.token, body: card });
    expect(made.statusCode).toBe(200);
    expect(made.json()).toMatchObject({ status: "draft", eventDate: today, examCodes: [] });
    const { id, updatedAt } = made.json() as { id: string; updatedAt: string };

    // An editor cannot publish. A reviewer cannot publish a version they did not read.
    expect((await call("POST", `/v1/desk/current-affairs/${id}/publish`, { token: editor.token, body: { updatedAt } })).statusCode).toBe(403);
    expect((await call("POST", `/v1/desk/current-affairs/${id}/publish`, { token: reviewer.token, body: { updatedAt: "2026-01-01T00:00:00.000Z" } })).statusCode).toBe(409);
    expect((await uncached().mine(reviewer.userId, { limit: 20 })).items).toEqual([]);

    const live = await call("POST", `/v1/desk/current-affairs/${id}/publish`, { token: reviewer.token, body: { updatedAt } });
    expect(live.statusCode).toBe(200);
    expect(await prisma.currentAffairsCard.findUnique({ where: { id } })).toMatchObject({ status: "published", publishedBy: reviewer.userId, createdBy: editor.userId });

    const learner = await signIn("ca-learner@example.com");
    const mine = await call("GET", "/v1/me/current-affairs", { token: learner.token });
    expect(mine.statusCode).toBe(200);
    expect(mine.json()).toEqual({
      items: [{ id, title: card.title, summary: card.summary, category: "economy", eventDate: today, sourceName: "PIB", sourceUrl: card.sourceUrl }],
      nextCursor: null,
    });

    expect((await call("PATCH", `/v1/desk/current-affairs/${id}`, { token: editor.token, body: card })).statusCode).toBe(409);
    expect((await call("POST", `/v1/desk/current-affairs/${id}/withdraw`, { token: reviewer.token })).json()).toMatchObject({ status: "withdrawn" });
    expect((await uncached().mine(learner.userId, { limit: 20 })).items).toEqual([]);
    expect((await call("PATCH", `/v1/desk/current-affairs/${id}`, { token: editor.token, body: { ...card, title: "A corrected test card" } })).json()).toMatchObject({ status: "draft", title: "A corrected test card" });

    const actions = await prisma.auditLog.findMany({ where: { target: `current_affairs_card:${id}` }, orderBy: { id: "asc" }, select: { action: true } });
    expect(actions.map((a) => a.action)).toEqual(["current_affairs.create", "current_affairs.publish", "current_affairs.withdraw", "current_affairs.edit"]);
  });

  it("refuses other roles, learners, unofficial sources and unknown exams", async () => {
    const ops = await deskSignIn("ca-ops@heymey.app", "OPS");
    const learner = await signIn("ca-nosy@example.com");
    expect((await call("GET", "/v1/desk/current-affairs", { token: ops.token })).statusCode).toBe(403);
    expect((await call("GET", "/v1/desk/current-affairs", { token: learner.token })).statusCode).toBe(401);
    expect((await call("GET", "/v1/me/current-affairs")).statusCode).toBe(401);
    expect((await call("GET", "/v1/me/current-affairs?cursor=bad", { token: learner.token })).statusCode).toBe(400);
    const bad = await call("POST", "/v1/desk/current-affairs", { token: editor.token, body: { ...card, sourceUrl: "https://example.com/news" } });
    expect([bad.statusCode, bad.json().error.code]).toEqual([422, "ALERT_SOURCE_NOT_OFFICIAL"]);
    expect((await call("POST", "/v1/desk/current-affairs", { token: editor.token, body: { ...card, examCodes: ["no-such-exam"] } })).statusCode).toBe(404);
  });

  it("filters by exam, category and 60 days, and pages in the database without repeats", async () => {
    await prisma.currentAffairsCard.deleteMany();
    const learner = await signIn("ca-pages@example.com");
    await prisma.userExamChoice.create({ data: { userId: learner.userId, examCode: "tnpsc-group-4", isMain: true } });
    const daysAgo = (n: number) => new Date(`${istDayKey(new Date(Date.now() - n * 86_400_000))}T00:00:00.000Z`);
    const base = { summary: card.summary, sourceName: "PIB", sourceUrl: card.sourceUrl, status: "published", createdBy: editor.userId };
    await prisma.currentAffairsCard.createMany({
      data: [
        { ...base, title: "all exams, today", category: "economy", eventDate: daysAgo(0) },
        { ...base, title: "my exam, today", category: "sports", eventDate: daysAgo(0), examCodes: ["tnpsc-group-4"] },
        { ...base, title: "my exam, 60 days ago", category: "sports", eventDate: daysAgo(60), examCodes: ["ssc-cgl", "tnpsc-group-4"] },
        { ...base, title: "too old", category: "sports", eventDate: daysAgo(61) },
        { ...base, title: "another exam", category: "sports", eventDate: daysAgo(0), examCodes: ["ssc-cgl"] },
        { ...base, title: "a draft", category: "sports", eventDate: daysAgo(0), status: "draft" },
      ],
    });
    const api = uncached();
    const seen: string[] = [];
    let cursor: string | undefined;
    do {
      const p = await api.mine(learner.userId, { limit: 1, cursor });
      seen.push(...p.items.map((i) => i.title));
      cursor = p.nextCursor ?? undefined;
    } while (cursor);
    expect(seen).toHaveLength(3);
    expect(new Set(seen.slice(0, 2))).toEqual(new Set(["all exams, today", "my exam, today"]));
    expect(seen[2]).toBe("my exam, 60 days ago");
    expect((await api.mine(learner.userId, { limit: 20, category: "economy" })).items).toHaveLength(1);
  });

  // Last: it removes the table.
  it("before the SQL is run: learners get an empty list, Desk is told, a write answers 503", async () => {
    await prisma.$executeRawUnsafe(`DROP TABLE "CurrentAffairsCard"`);
    expect(await uncached().mine(editor.userId, { limit: 20 })).toEqual({ items: [], nextCursor: null });
    const desk = await call("GET", "/v1/desk/current-affairs", { token: reviewer.token });
    expect([desk.statusCode, desk.json()]).toEqual([200, { ready: false, items: [], nextCursor: null }]);
    const write = await call("POST", "/v1/desk/current-affairs", { token: editor.token, body: card });
    expect([write.statusCode, write.json().error.code]).toEqual([503, "FEATURE_PAUSED"]);
  });
});
