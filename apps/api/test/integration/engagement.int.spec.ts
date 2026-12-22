 
// r23 engagement end to end on REAL Postgres (Testcontainers): profile refresh and nudge planner jobs, inbox and opens,
// next action, milestones (Points only), consent-gated analytics with rollup, Desk engagement cards, data export.
import { createHmac, randomUUID } from "node:crypto";
import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { JOBS_SECRET_HEADER } from "@heymey/contracts";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { istDayKey } from "@heymey/domain/shared";
import { startPostgres, type StartedDb } from "@heymey/testing";
import { captureMailQueue } from "../support/mail.js";
import { seeder } from "../../../../packages/db/prisma/seed/catalog.js";
import { createApiApp } from "../../src/bootstrap.js";
import { setTestEnv } from "../support/env.js";

const JOBS_SECRET = randomUUID();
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

const job = (name: string) => call("POST", `/v1/internal/jobs/${name}`, { key: null, headers: { [JOBS_SECRET_HEADER]: JOBS_SECRET } });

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

async function deskSignIn(email: string): Promise<string> {
  const user = await prisma.user.create({ data: { email } });
  await prisma.roleAssignment.create({ data: { userId: user.id, role: "ADMIN", grantedBy: user.id } });
  await call("POST", "/v1/auth/otp/request", { body: { email } });
  const ch = await call("POST", "/v1/auth/otp/verify", { body: { email, code: await lastCode(email), deviceId: randomUUID(), platform: "web", client: "desk" } });
  const challengeToken = ch.json().challengeToken as string;
  const { secret } = (await call("POST", "/v1/auth/desk/totp/enroll", { body: { challengeToken } })).json();
  const ok = await call("POST", "/v1/auth/desk/totp/verify", { body: { challengeToken, code: totp(secret) } });
  expect(ok.statusCode).toBe(200);
  return ok.json().tokens.accessToken as string;
}

/** The current 10-minute IST window the planner serves. */
const windowMinute = () => Math.floor((((Math.floor(Date.now() / 60_000) + 330) % 1440) + 1440) % 1440 / 10) * 10;

beforeAll(async () => {
  pg = await startPostgres();
  prisma = createPrismaClient(pg.url);
  await seeder.run(prisma);
  setTestEnv({ DATABASE_URL: pg.url });
  process.env.JOBS_SECRET = JOBS_SECRET;
  app = await createApiApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
  otpQueue = captureMailQueue();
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

describe("engagement jobs and learner routes", () => {
  it("refresh -> plan one nudge from real state -> inbox (new apps only) -> open once; next action and milestones", async () => {
    const { token, userId } = await signIn("engage-a@example.com");
    const topic = (await prisma.topic.findFirst({ where: { retiredAt: null }, orderBy: { code: "asc" } }))!;
    const now = new Date();
    await prisma.userTopicState.create({ data: { userId, topicId: topic.id, lessonCompletedAt: now } });
    await prisma.studyLog.create({ data: { userId, kind: "lesson", topicId: topic.id, minutes: 12, at: now, istDay: istDayKey(now), source: "online" } });

    const refreshed = await job("engagement-refresh");
    expect(refreshed.statusCode).toBe(200);
    expect(refreshed.json()).toMatchObject({ job: "engagement-refresh", done: true });
    const profile = await prisma.engagementProfile.findUnique({ where: { userId } });
    expect(profile).toMatchObject({ minor: false });
    expect(profile!.lastActiveAt).not.toBeNull();
    await prisma.engagementProfile.update({ where: { userId }, data: { notifyMinute: windowMinute() } });

    const planned = await job("notify-plan");
    expect(planned.statusCode).toBe(200);
    expect(planned.json().counts.users).toBeGreaterThanOrEqual(1);
    expect((await job("notify-plan")).statusCode).toBe(200); // same day again: decided once
    const sends = await prisma.sendLog.findMany({ where: { userId, templateKey: { startsWith: "nudge." } } });
    expect(sends).toHaveLength(1);
    expect(sends[0]).toMatchObject({ templateKey: "nudge.lit_check_pending" });
    // Push is off in tests (no FCM env): queued nudges stay queued; quiet hours drop the push but not the inbox row.
    expect(["queued", "dropped_quiet", "dropped_budget"]).toContain(sends[0]!.status);

    expect((await call("GET", "/v1/me/notices", { token })).json().items).toEqual([]);
    const inbox = (await call("GET", "/v1/me/notices?all=true", { token })).json();
    expect(inbox.items).toEqual([expect.objectContaining({ kind: "nudge", route: `/topic/${topic.id}`, read: false })]);
    expect(inbox.items[0].body).toContain(topic.name);

    const opened = await call("POST", `/v1/me/notices/${inbox.items[0].id}/open`, { token });
    expect(opened.json()).toEqual({ opened: true, route: `/topic/${topic.id}` });
    expect((await prisma.sendLog.findUnique({ where: { id: sends[0]!.id } }))!.openedAt).not.toBeNull();

    const next = await call("GET", "/v1/me/next", { token });
    expect(next.statusCode).toBe(200);
    expect(next.json().best).toMatchObject({ kind: "lit_check", topicId: topic.id });
    expect(next.json().quick.minutes).toBeLessThanOrEqual(2);

    const m1 = (await call("POST", "/v1/me/milestones/check", { token })).json();
    expect(m1.earned).toContainEqual({ code: "first_lesson", points: 20 });
    expect((await call("POST", "/v1/me/milestones/check", { token })).json().earned).toEqual([]);
    const points = await prisma.pointsLedger.findMany({ where: { userId, reason: { startsWith: "milestone:" } } });
    expect(points.find((p) => p.reason === "milestone:first_lesson")?.delta).toBe(20);
    expect(await prisma.sparksLedger.count({ where: { userId } })).toBe(0);

    const odds = await call("GET", "/v1/rewards/surprise-odds");
    expect(odds.json()).toMatchObject({ chancePercent: 10, points: [5, 10, 15, 20] });
  });

  it("analytics: nothing stored without consent; with consent events roll up into Desk cards; export has my data", async () => {
    const { token, userId } = await signIn("engage-b@example.com");
    // No date of birth yet: treated like a possible minor, so analytics is closed (PROFILE_REQUIRED).
    expect((await call("POST", "/v1/me/events", { token, body: { events: [{ name: "app_open", at: new Date().toISOString() }] } })).statusCode).toBe(403);
    const adult = { dateOfBirth: "1998-06-15", qualification: "degree", community: "BC", pstm: false, specialCategories: [] };
    expect((await call("PUT", "/v1/me/profile", { token, body: adult })).statusCode).toBe(200);
    const body = { events: [{ name: "app_open", at: new Date().toISOString() }, { name: "lesson_complete", at: new Date().toISOString(), props: { email: "x@y.in", level: "core" } }] };
    const first = (await call("POST", "/v1/me/events", { token, body })).json();
    expect(first, JSON.stringify(first)).toEqual({ accepted: 0, dropped: 2 });
    expect(await prisma.analyticsEvent.count({ where: { userId } })).toBe(0);

    expect((await call("PUT", "/v1/me/analytics-consent", { token, body: { granted: true } })).json()).toMatchObject({ granted: true });
    expect((await call("POST", "/v1/me/events", { token, body })).json()).toEqual({ accepted: 2, dropped: 0 });
    const stored = await prisma.analyticsEvent.findMany({ where: { userId } });
    expect(stored.find((e) => e.name === "lesson_complete")?.props).toEqual({ level: "core" });

    expect((await job("analytics-rollup")).json()).toMatchObject({ done: true });
    const dau = await prisma.analyticsDaily.findUnique({ where: { istDay_metric_key: { istDay: istDayKey(new Date()), metric: "dau", key: "" } } });
    expect(dau!.value).toBeGreaterThanOrEqual(1);

    const desk = await deskSignIn("engage-desk@example.com");
    const cards = await call("GET", "/v1/desk/growth/engagement?days=7", { token: desk });
    expect(cards.statusCode).toBe(200);
    expect(cards.json().cards.map((c: { key: string }) => c.key)).toEqual([
      "engagement_active", "engagement_retention", "engagement_onboarding", "engagement_core_actions", "engagement_features", "engagement_screens", "engagement_conversion", "engagement_notifications",
    ]);
    // A learner token is not a Desk session.
    expect([401, 403]).toContain((await call("GET", "/v1/desk/growth/engagement", { token })).statusCode);

    const exp = await call("GET", "/v1/me/export", { token });
    expect(exp.statusCode).toBe(200);
    expect(exp.json()).toMatchObject({ account: { id: userId }, settings: { alerts: { nudgeFrequency: "daily" } } });

    // Cleanup keeps today's events (TTL is 30 days).
    expect((await job("cleanup")).statusCode).toBe(200);
    expect(await prisma.analyticsEvent.count({ where: { userId } })).toBe(2);
  });
});
