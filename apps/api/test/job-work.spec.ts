import { describe, expect, it } from "vitest";
import { deletionSweep, fanOutExamAlerts, EXAM_ALERT_LOOKBACK_MS } from "../src/http/jobs/job-work.js";

const NOW = new Date("2026-11-30T20:30:00.000Z");

describe("job exam-alert-fanout", () => {
  function setup(opts: { alerts?: number; followers?: number; held?: number; outOfTimeAfter?: number } = {}) {
    const sent: { alertId: string; n: number }[] = [];
    let sinceSeen: Date | null = null;
    let checks = 0;
    const alerts = Array.from({ length: opts.alerts ?? 1 }, (_, i) => ({ id: `a${i}`, examCode: i % 2 ? "ssc-cgl" : "tnpsc-group-4" }));
    const deps = {
      now: () => NOW,
      exams: {
        recentAlerts: async (since: Date, limit: number) => ((sinceSeen = since), alerts.slice(0, limit)),
        followersOf: async (code: string) => Array.from({ length: code === "ssc-cgl" ? 1 : (opts.followers ?? 3) }, (_, i) => `u${i}`),
      },
      notifications: {
        enqueueExamAlert: async (alertId: string, ids: readonly string[]) => (sent.push({ alertId, n: ids.length }), { queued: ids.length }),
        releaseHeld: async () => opts.held ?? 0,
      },
      outOfTime: () => ++checks > (opts.outOfTimeAfter ?? Number.POSITIVE_INFINITY),
    };
    return { deps, sent, since: () => sinceSeen };
  }

  it("fans each recent alert out to the exam's followers and looks back 48 hours", async () => {
    const s = setup({ alerts: 2, followers: 3 });
    const r = await fanOutExamAlerts(s.deps);
    expect(r).toEqual({ done: true, counts: { alerts: 2, followers: 4, released: 0, queued: 4 } });
    expect(s.sent.map((x) => x.alertId)).toEqual(["a0", "a1"]);
    expect(s.since()?.getTime()).toBe(NOW.getTime() - EXAM_ALERT_LOOKBACK_MS);
  });

  it("sends followers in chunks of 200 and stops when the time budget is spent", async () => {
    const s = setup({ followers: 450 });
    expect((await fanOutExamAlerts(s.deps)).done).toBe(true);
    expect(s.sent.map((x) => x.n)).toEqual([200, 200, 50]);
    const t = setup({ followers: 450, outOfTimeAfter: 1 });
    expect(await fanOutExamAlerts(t.deps)).toMatchObject({ done: false });
    expect(t.sent).toHaveLength(1);
  });

  it("reports released held alerts and carries on when there may be more", async () => {
    expect(await fanOutExamAlerts(setup({ held: 12 }).deps)).toMatchObject({ done: true, counts: { released: 12 } });
    expect(await fanOutExamAlerts(setup({ held: 500 }).deps)).toMatchObject({ done: false });
  });

  it("does nothing, and is done, when no alert is recent", async () => {
    expect(await fanOutExamAlerts(setup({ alerts: 0 }).deps)).toEqual({ done: true, counts: { alerts: 0, followers: 0, released: 0 } });
  });
});

describe("job deletion-sweep", () => {
  function setup(batches: { id: string; email: string | null }[][], opts: { outOfTimeAfter?: number; feedFails?: string; uploadsFail?: string; aiFails?: string } = {}) {
    const log: string[] = [];
    let call = 0;
    let checks = 0;
    const deps = {
      users: {
        scheduleInactiveGuestErasure: async () => 2,
        eraseDueAccounts: async (hooks: { beforeErase(u: { id: string; email: string | null }): Promise<void> }) => {
          const batch = batches[call++] ?? [];
          const erased: string[] = [];
          // Like the users module: a failed clean-up leaves the account due (not erased) and the batch carries on.
          for (const u of batch) {
            try {
              await hooks.beforeErase(u);
            } catch {
              log.push(`kept:${u.id}`);
              continue;
            }
            erased.push(u.id);
          }
          return erased;
        },
      },
      sessions: { revokeAllForUser: async (id: string, reason: string, actor: { role: string }) => (log.push(`revoke:${id}:${reason}:${actor.role}`), 1) },
      otps: { purgeOtpCodesFor: async (email: string) => (log.push(`otp:${email}`), 3) },
      notifications: { forgetUser: async (id: string) => (log.push(`push:${id}`), 1) },
      feed: {
        forgetUser: async (id: string) => {
          if (id === opts.feedFails) throw new Error("storage unavailable");
          return (log.push(`photos:${id}`), { imagesRemoved: id === "u1" ? 2 : 0 });
        },
      },
      // Squad chat photos and Help photos (storage buckets chat-images and help-images).
      uploads: {
        forgetUser: async (id: string) => {
          if (id === opts.uploadsFail) throw new Error("storage unavailable");
          return (log.push(`uploads:${id}`), id === "u1" ? 3 : 0);
        },
      },
      // AI usage rows keyed by the person's pseudonym (SQL 080).
      ai: {
        forgetUser: async (id: string) => {
          if (id === opts.aiFails) throw new Error("database unavailable");
          return (log.push("ai:" + id), id === "u1" ? 4 : 0);
        },
      },
      credentials: { purgeCredentialsFor: async (id: string) => (log.push(`credentials:${id}`), id === "u1" ? 2 : 0) },
      institutions: { eraseLearner: async (id: string) => void log.push(`seat:${id}`) },
      billing: { cancelAllSubscriptions: async (id: string) => (log.push(`mandates:${id}`), id === "u1" ? 1 : 0) },
      engagement: { forgetUser: async (id: string) => (log.push(`engagement:${id}`), 3) },
      outOfTime: () => ++checks > (opts.outOfTimeAfter ?? Number.POSITIVE_INFINITY),
    };
    return { deps, log };
  }

  it("schedules idle guests, erases due accounts, and leaves no OTP rows, sessions or push tokens", async () => {
    const s = setup([[{ id: "u1", email: "a@example.test" }, { id: "g1", email: null }]]);
    const r = await deletionSweep(s.deps);
    expect(r).toEqual({ done: true, counts: { inactiveGuestsScheduled: 2, erased: 2, otpRowsPurged: 3, sessionsRevoked: 2, pushTokensRemoved: 2, mandatesCancelled: 1, imagesRemoved: 2, uploadsRemoved: 3, engagementRows: 6, aiRows: 4, credentialsRemoved: 2 } });
    // Everything goes BEFORE the account is marked erased, so a failure is retried: seat and shared progress end, every
    // UPI Autopay mandate is stopped, sessions, push tokens, photos, chats and sign-in credentials are removed.
    expect(s.log).toEqual([
      "otp:a@example.test", "seat:u1", "mandates:u1", "revoke:u1:deleted:SYSTEM", "push:u1", "photos:u1", "uploads:u1", "engagement:u1", "ai:u1", "credentials:u1",
      "seat:g1", "mandates:g1", "revoke:g1:deleted:SYSTEM", "push:g1", "photos:g1", "uploads:g1", "engagement:g1", "ai:g1", "credentials:g1",
    ]);
  });

  it("a clean-up that fails keeps that account due for the next run and does not erase it", async () => {
    const s = setup([[{ id: "u1", email: "a@example.test" }, { id: "g1", email: null }]], { feedFails: "u1" });
    const r = await deletionSweep(s.deps);
    expect(r).toMatchObject({ done: true, counts: { erased: 1 } });
    expect(s.log).toContain("kept:u1");
    expect(s.log).not.toContain("credentials:u1"); // credentials go last, after every step that can fail
    expect(s.log).toContain("credentials:g1");
  });

  it("AI usage rows are deleted before the account is erased, and a failure keeps the account due (DPDP)", async () => {
    const s = setup([[{ id: "u1", email: "a@example.test" }, { id: "g1", email: null }]], { aiFails: "u1" });
    const r = await deletionSweep(s.deps);
    expect(r).toMatchObject({ done: true, counts: { erased: 1, aiRows: 0 } });
    expect(s.log).toContain("kept:u1");
    expect(s.log).not.toContain("credentials:u1");
    expect(s.log).toContain("ai:g1");
  });

  it("an upload deletion that fails keeps the account due, like every other step (DPDP)", async () => {
    const s = setup([[{ id: "u1", email: "a@example.test" }, { id: "g1", email: null }]], { uploadsFail: "u1" });
    const r = await deletionSweep(s.deps);
    expect(r).toMatchObject({ done: true, counts: { erased: 1 } });
    expect(s.log).toContain("kept:u1");
    expect(s.log).not.toContain("credentials:u1");
  });

  it("keeps going while batches are full, and stops at the time budget", async () => {
    const full = Array.from({ length: 500 }, (_, i) => ({ id: `u${i}`, email: null }));
    const r = await deletionSweep(setup([full, [{ id: "last", email: null }]]).deps);
    expect(r).toMatchObject({ done: true, counts: { erased: 501 } });
    const t = await deletionSweep(setup([full, full], { outOfTimeAfter: 1 }).deps);
    expect(t).toMatchObject({ done: false, counts: { erased: 500 } });
  });

  it("an empty day is a clean no-op", async () => {
    expect(await deletionSweep(setup([]).deps)).toEqual({ done: true, counts: { inactiveGuestsScheduled: 2, erased: 0, otpRowsPurged: 0, sessionsRevoked: 0, pushTokensRemoved: 0, mandatesCancelled: 0, imagesRemoved: 0, uploadsRemoved: 0, engagementRows: 0, aiRows: 0, credentialsRemoved: 0 } });
  });
});
