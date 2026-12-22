// The email-code guard against REAL Postgres, through the HTTP API (docs/security/otp-abuse.md).
// Covers what the unit tests fake: the block store, the event log, the day budget counter and the "never verified" query.
import { randomUUID } from "node:crypto";
import { afterAll, beforeAll, describe, expect, it } from "vitest";
import type { NestFastifyApplication } from "@nestjs/platform-fastify";
import { createPrismaClient, type PrismaClient } from "@heymey/db";
import { startPostgres, type StartedDb } from "@heymey/testing";
import { createApiApp } from "../../src/bootstrap.js";
import { purgeExpiredPlatformRows } from "../../src/platform/pg-stores.js";
import { captureMailQueue } from "../support/mail.js";
import { setTestEnv } from "../support/env.js";

let pg: StartedDb;
let app: NestFastifyApplication;
let prisma: PrismaClient;
let mail: ReturnType<typeof captureMailQueue>;

type Res = { statusCode: number; headers: Record<string, unknown>; json: () => any }; // eslint-disable-line @typescript-eslint/no-explicit-any

async function requestCode(email: string, ip: string, extra: { headers?: Record<string, string>; body?: Record<string, unknown> } = {}): Promise<Res> {
  const res = await app.getHttpAdapter().getInstance().inject({
    method: "POST",
    url: "/v1/auth/otp/request",
    headers: { "x-forwarded-for": ip, "idempotency-key": randomUUID(), "x-hm-app-build": "1.4.0+52", ...extra.headers },
    payload: { email, ...extra.body },
  });
  return { statusCode: res.statusCode, headers: res.headers, json: () => res.json() };
}
const sent = async () => (await mail.getJobs()).length;

beforeAll(async () => {
  pg = await startPostgres();
  setTestEnv({ DATABASE_URL: pg.url });
  process.env.OTP_ABUSE_GUARD = "on"; // this file tests the guard
  mail = captureMailQueue();
  app = await createApiApp({ logger: false });
  await app.init();
  await app.getHttpAdapter().getInstance().ready();
  prisma = createPrismaClient(pg.url);
});

afterAll(async () => {
  await app?.close();
  await prisma?.$disconnect();
  await pg?.stop();
});

describe("code requests with the guard on, against Postgres", () => {
  it("a second request for the same mailbox, in any spelling, is refused with a wait; one mail went out", async () => {
    const first = await requestCode("rahul.sharma@gmail.com", "198.51.100.10");
    expect(first.statusCode).toBe(200);
    expect(first.json()).toEqual({ resendAfterSeconds: 60 });
    const again = await requestCode("rahulsharma+news@googlemail.com", "198.51.100.11");
    expect(again.statusCode).toBe(429);
    expect(again.json().error.code).toBe("RATE_LIMITED");
    expect(Number(again.headers["retry-after"])).toBeGreaterThan(0);
    expect(await sent()).toBe(1);
  });

  it("counts sends against the day budget and keeps a coarse country, a reason and a keyed hash for refusals (no email, no IP)", async () => {
    const before = await prisma.$queryRaw<{ count: number }[]>`SELECT "count" FROM "EmailSendCount" WHERE "provider" = 'otp'`;
    expect(Number(before[0]?.count ?? 0)).toBe(1);
    await requestCode("rahul.sharma@gmail.com", "198.51.100.12", { headers: { "x-vercel-ip-country": "ES" } });
    const events = await prisma.$queryRaw<{ reason: string; subjectKind: string; subject: string; country: string | null }[]>`
      SELECT "reason", "subjectKind", "subject", "country" FROM "OtpAbuseEvent"`;
    const mine = events.find((e) => e.country === "ES");
    expect(mine).toMatchObject({ reason: "cooldown", subjectKind: "ip", country: "ES" });
    expect(mine?.subject).toMatch(/^[0-9a-f]{32}$/);
    const dump = JSON.stringify(events);
    expect(dump).not.toContain("198.51.100");
    expect(dump).not.toContain("rahul");
  });

  it("a client that was sent codes for 8 different addresses that never entered one is blocked: later requests look like success and send nothing", async () => {
    const ip = "203.0.113.200";
    for (let i = 0; i < 8; i++) expect((await requestCode(`filler.person${i}@gmail.com`, ip)).statusCode).toBe(200);
    const mailsBefore = await sent();
    const dropped = await requestCode("someone.new@gmail.com", ip);
    expect(dropped.statusCode).toBe(200);
    expect(dropped.json()).toEqual({ resendAfterSeconds: 60 });
    expect(await sent()).toBe(mailsBefore);

    const blocks = await prisma.$queryRaw<{ strikes: number; blockedUntil: Date }[]>`SELECT "strikes", "blockedUntil" FROM "OtpAbuseBlock"`;
    expect(blocks).toHaveLength(1);
    expect(blocks[0]?.strikes).toBe(1);
    expect(blocks[0]!.blockedUntil.getTime()).toBeGreaterThan(Date.now() + 50 * 60_000);
    const events = await prisma.$queryRaw<{ reason: string }[]>`SELECT "reason" FROM "OtpAbuseEvent" WHERE "reason" = 'unverified_pattern'`;
    expect(events.length).toBeGreaterThan(0);
  });

  it("people who do enter their code are not counted as inbox filling", async () => {
    const ip = "203.0.113.201";
    for (let i = 0; i < 9; i++) {
      const email = `finisher${i}@gmail.com`;
      expect((await requestCode(email, ip)).statusCode).toBe(200);
      const code = [...(await mail.getJobs())].reverse().find((j) => j.data.to === email)!.data.code;
      const v = await app.getHttpAdapter().getInstance().inject({
        method: "POST",
        url: "/v1/auth/otp/verify",
        headers: { "x-forwarded-for": ip, "idempotency-key": randomUUID() },
        payload: { email, code, deviceId: randomUUID(), platform: "android", client: "app" },
      });
      expect(v.statusCode).toBe(200);
    }
    const blocked = await prisma.$queryRaw<{ n: number }[]>`SELECT count(*)::int AS n FROM "OtpAbuseBlock" WHERE "blockedUntil" > now()`;
    expect(Number(blocked[0]?.n)).toBe(1); // only the filler client from the previous test
  });

  it("a throwaway domain gets EMAIL_NOT_ALLOWED and no mail", async () => {
    const mailsBefore = await sent();
    const r = await requestCode("x@mailinator.com", "198.51.100.30");
    expect(r.statusCode).toBe(400);
    expect(r.json().error.code).toBe("EMAIL_NOT_ALLOWED");
    expect(await sent()).toBe(mailsBefore);
  });

  it("a malformed device id or an oversize challenge token is a validation error, not a send", async () => {
    const mailsBefore = await sent();
    expect((await requestCode("a.b@gmail.com", "198.51.100.31", { body: { deviceId: "nope" } })).statusCode).toBe(400);
    expect((await requestCode("c.d@gmail.com", "198.51.100.32", { body: { challengeToken: "x".repeat(3000) } })).statusCode).toBe(400);
    expect(await sent()).toBe(mailsBefore);
  });

  it("the daily cleanup job removes old events and idle blocks, and leaves current ones", async () => {
    await prisma.$executeRaw`INSERT INTO "OtpAbuseEvent" ("at", "reason", "subjectKind", "subject") VALUES (now() - interval '31 days', 'ip_limit', 'ip', 'old')`;
    await prisma.$executeRaw`INSERT INTO "OtpAbuseBlock" ("subject", "strikes", "blockedUntil", "updatedAt") VALUES ('old-idle', 2, now() - interval '8 days', now() - interval '8 days')`;
    const counts = await purgeExpiredPlatformRows(prisma, 100);
    expect(counts.otpAbuse).toBe(2);
    const left = await prisma.$queryRaw<{ n: number }[]>`SELECT count(*)::int AS n FROM "OtpAbuseEvent" WHERE "subject" = 'old'`;
    expect(Number(left[0]?.n)).toBe(0);
    const live = await prisma.$queryRaw<{ n: number }[]>`SELECT count(*)::int AS n FROM "OtpAbuseBlock" WHERE "blockedUntil" > now()`;
    expect(Number(live[0]?.n)).toBe(1);
  });
});
