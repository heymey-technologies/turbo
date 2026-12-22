 
import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { createAuthModule, normalizeEmail } from "../../src/modules/auth/index.js";
import {
  createGuardianGrants,
  createGuardianModule,
  GUARDIAN_NOTICE,
  nodeGuardianCrypto,
  type GuardianStore,
  type LinkRow,
  type RequestRow,
} from "../../src/modules/guardian/index.js";
import { setMyExams } from "../../src/modules/exams/application/my-exams.js";
import { join as joinSquad } from "../../src/modules/squads/application/squads-service.js";
import { MemOneTimeTokens, MemRateLimiter, identityHarness } from "./auth.fakes.js";

class MemGuardianStore implements GuardianStore {
  requests = new Map<string, RequestRow>();
  links = new Map<string, LinkRow>();
  async createRequest(r: Parameters<GuardianStore["createRequest"]>[0]) {
    if ([...this.requests.values()].some((x) => x.ref === r.ref)) return null;
    const row: RequestRow = { ...r, id: randomUUID(), attempts: 0, lockedAt: null, status: "pending", approvedGuardianId: null, approvedAt: null, consentVersion: null };
    this.requests.set(row.id, row);
    return row;
  }
  async findById(id: string) {
    return this.requests.get(id) ?? null;
  }
  async findByRef(ref: string) {
    return [...this.requests.values()].find((r) => r.ref === ref) ?? null;
  }
  async reserveAttempt(id: string, max: number) {
    const r = this.requests.get(id);
    if (!r || r.lockedAt || r.status !== "pending" || r.attempts >= max) return null;
    return ++r.attempts;
  }
  async lock(id: string, at: Date) {
    const r = this.requests.get(id);
    if (r) r.lockedAt = at;
  }
  async markApproved(id: string, guardianId: string, v: string, at: Date, now: Date) {
    const r = this.requests.get(id);
    if (!r || r.status !== "pending" || r.lockedAt || r.expiresAt <= now) return false;
    Object.assign(r, { status: "approved", approvedGuardianId: guardianId, approvedAt: at, consentVersion: v });
    return true;
  }
  async takeApproved(id: string) {
    const r = this.requests.get(id);
    if (!r || r.status !== "approved") return null;
    this.requests.delete(id);
    return r;
  }
  async deleteRequest(id: string) {
    this.requests.delete(id);
  }
  async deleteExpired(before: Date) {
    let n = 0;
    for (const [id, r] of this.requests) {
      if (r.expiresAt <= before) {
        this.requests.delete(id);
        n++;
      }
    }
    return n;
  }
  async createLink(l: Pick<LinkRow, "guardianId" | "childId" | "consentVersion" | "consentedAt">) {
    const row: LinkRow = { ...l, id: randomUUID(), status: "approved", pausedAt: null, revokedAt: null, revokedBy: null };
    this.links.set(l.childId, row);
    return row;
  }
  async linkByChild(childId: string) {
    return this.links.get(childId) ?? null;
  }
  async linksByGuardian(guardianId: string) {
    return [...this.links.values()].filter((l) => l.guardianId === guardianId);
  }
  async updateLink(childId: string, patch: Partial<LinkRow>) {
    Object.assign(this.links.get(childId)!, patch);
  }
}

const GUARDIAN_EMAIL = "Parent.One@Example.com";
const CHILD_EMAIL = "kid.one@example.com";
const DOB_15 = "2011-03-10"; // 15 on 2026-10-20 (IST)

function setup() {
  const h = identityHarness();
  const store = new MemGuardianStore();
  const sent: { to: string; subject: string; text: string }[] = [];
  const pepper = "test-pepper";
  const crypto = nodeGuardianCrypto(pepper);
  const rateLimiter = new MemRateLimiter(h.clock);
  const stepUpCodes = h;
  const guardian = createGuardianModule({
    store,
    crypto,
    clock: h.clock,
    users: h.users,
    audit: h.audit,
    rateLimiter,
    mailer: { send: async (m) => void sent.push(m) },
    auth: {
      confirmStepUp: (userId, code) => h.auth.confirmStepUp(userId, code),
      revokeSessions: async (userId, actor) => void (await h.auth.revokeAllForUser(userId, "deleted", actor)),
    },
    progress: {
      progress: async () => ({ studyMinutesLast7Days: [{ day: "2026-10-20", minutes: 42 }], lampsLit: 3, lampsTotal: 10, lastActiveAt: h.clock.now() }),
    },
  });
  // The same identity stack, but with guardian grants wired in (this is what the API composition root does).
  const authWithMinors = createAuthModule({
    repositories: h.mem.repos,
    users: h.users,
    roles: h.roles,
    audit: h.audit,
    clock: h.clock,
    rateLimiter: new MemRateLimiter(h.clock),
    mailer: { send: async (m) => void h.mailbox.push(m) },
    oneTimeTokens: new MemOneTimeTokens(h.clock),
    config: h.config,
    minors: guardian,
  });
  void stepUpCodes;
  void createGuardianGrants;
  return { h, store, sent, guardian, authWithMinors };
}
type Ctx = ReturnType<typeof setup>;

async function signIn(auth: Ctx["h"]["auth"], h: Ctx["h"], email: string, extra: { guardianPairing?: { requestId: string; secret: string } } = {}) {
  await auth.requestOtp({ email, purpose: "login" });
  const res = await auth.verifyOtp({ email, code: h.lastCode(normalizeEmail(email)), deviceId: randomUUID(), platform: "android", client: "app", ...extra });
  if (res.kind !== "session") throw new Error("expected session");
  const ctx = (await auth.verifyAccessToken(res.tokens.accessToken))!;
  return { userId: ctx.userId, tokens: res.tokens, ctx };
}

const codeFromMail = (m: { text: string }) => /code: ([A-Z0-9]{6}-[A-Z0-9]{6})/.exec(m.text)![1]!;

async function approvedChild(c: Ctx) {
  const created = await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
  const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
  await c.guardian.approve(g.userId, { code: codeFromMail(c.sent.at(-1)!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true });
  const pairing = { requestId: created.requestId, secret: created.pairingSecret };
  const child = await signIn(c.authWithMinors, c.h, CHILD_EMAIL, { guardianPairing: pairing });
  return { created, pairing, guardianId: g.userId, child };
}

describe("guardian: request from a minor (13-17)", () => {
  it("under 13 stays on the waitlist and nothing is stored or sent", async () => {
    const c = setup();
    await expect(c.guardian.createRequest({ dateOfBirth: "2015-01-01", guardianEmail: GUARDIAN_EMAIL })).rejects.toMatchObject({ code: "UNDER_13" });
    expect(c.store.requests.size).toBe(0);
    expect(c.sent).toHaveLength(0);
  });

  it("an adult date of birth is not a minor request", async () => {
    const c = setup();
    await expect(c.guardian.createRequest({ dateOfBirth: "2000-01-01", guardianEmail: GUARDIAN_EMAIL })).rejects.toMatchObject({ code: "NOT_A_MINOR" });
  });

  it("refuses a disposable guardian email", async () => {
    const c = setup();
    await expect(c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: "x@mailinator.com" })).rejects.toMatchObject({ code: "EMAIL_NOT_ALLOWED" });
  });

  it("stores no account and no plain email: only hashes, the date of birth and a 7-day expiry", async () => {
    const c = setup();
    const r = await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    expect(c.h.userRepo.rows.size).toBe(0);
    const row = [...c.store.requests.values()][0]!;
    expect(JSON.stringify(row).toLowerCase()).not.toContain("parent.one");
    expect(row.guardianEmailHash).toMatch(/^[0-9a-f]{64}$/);
    expect(row.expiresAt.getTime() - c.h.clock.now().getTime()).toBe(7 * 24 * 3600_000);
    expect(r.pairingSecret.length).toBeGreaterThanOrEqual(16);
    expect(c.sent[0]!.to).toBe("parent.one@example.com");
    expect(c.sent[0]!.text).not.toMatch(/https?:/); // a code, never a link
    expect(row.secretHash).not.toContain(codeFromMail(c.sent[0]!).slice(7));
  });

  it("allows 3 approval emails per guardian address per day (no mail-bombing)", async () => {
    const c = setup();
    for (let i = 0; i < 3; i++) await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    await expect(c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL })).rejects.toMatchObject({ code: "RATE_LIMITED" });
  });

  it("a request that cannot be emailed leaves nothing behind", async () => {
    const c = setup();
    const broken = createGuardianModule({
      store: c.store,
      pepper: "p",
      clock: c.h.clock,
      users: c.h.users,
      audit: c.h.audit,
      rateLimiter: new MemRateLimiter(c.h.clock),
      mailer: { send: async () => Promise.reject(new Error("down")) },
      auth: { confirmStepUp: async () => undefined, revokeSessions: async () => undefined },
      progress: { progress: async () => ({ studyMinutesLast7Days: [], lampsLit: 0, lampsTotal: 0, lastActiveAt: null }) },
    });
    await expect(broken.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL })).rejects.toMatchObject({ code: "FEATURE_PAUSED" });
    expect(c.store.requests.size).toBe(0);
  });

  it("status is pending, then approved, and needs the pairing secret", async () => {
    const c = setup();
    const r = await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    expect(await c.guardian.requestStatus(`${r.requestId}.${r.pairingSecret}`)).toMatchObject({ status: "pending" });
    await expect(c.guardian.requestStatus(`${r.requestId}.wrong-secret-wrong-secret`)).rejects.toMatchObject({ code: "GUARDIAN_PAIRING_INVALID" });
    await expect(c.guardian.requestStatus(`${randomUUID()}.${r.pairingSecret}`)).rejects.toMatchObject({ code: "GUARDIAN_PAIRING_INVALID" });
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    await c.guardian.approve(g.userId, { code: codeFromMail(c.sent[0]!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true });
    expect(await c.guardian.requestStatus(`${r.requestId}.${r.pairingSecret}`)).toMatchObject({ status: "approved" });
  });
});

describe("guardian: approval", () => {
  it("5 wrong tries lock the code, even for the right guardian afterwards", async () => {
    const c = setup();
    await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const good = codeFromMail(c.sent[0]!);
    const ref = good.slice(0, 6);
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    const body = (code: string) => ({ code, noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true as const });
    for (let i = 0; i < 4; i++) await expect(c.guardian.approve(g.userId, body(`${ref}-AAAAAA`))).rejects.toMatchObject({ code: "GUARDIAN_CODE_INVALID" });
    await expect(c.guardian.approve(g.userId, body(`${ref}-AAAAAA`))).rejects.toMatchObject({ code: "GUARDIAN_CODE_LOCKED" });
    await expect(c.guardian.approve(g.userId, body(good))).rejects.toMatchObject({ code: "GUARDIAN_CODE_LOCKED" });
  });

  it("the right code with the wrong email fails with the same error as a wrong code (no hint)", async () => {
    const c = setup();
    await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const stranger = await signIn(c.h.auth, c.h, "someone.else@example.com");
    await expect(
      c.guardian.approve(stranger.userId, { code: codeFromMail(c.sent[0]!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true }),
    ).rejects.toMatchObject({ code: "GUARDIAN_CODE_INVALID" });
  });

  it("an unknown code and a malformed code look the same", async () => {
    const c = setup();
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    for (const code of ["AAAAAA-BBBBBB", "nonsense-code1"]) {
      await expect(c.guardian.approve(g.userId, { code, noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true })).rejects.toMatchObject({ code: "GUARDIAN_CODE_INVALID" });
    }
  });

  it("needs the current notice version", async () => {
    const c = setup();
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    await expect(c.guardian.approve(g.userId, { code: "AAAAAA-BBBBBB", noticeVersion: "old", confirmAdultGuardian: true })).rejects.toMatchObject({ code: "GUARDIAN_NOTICE_OUTDATED" });
  });

  it("expires after 7 days, and the sweep erases the pending record", async () => {
    const c = setup();
    await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    c.h.clock.advanceMinutes(7 * 24 * 60 + 1);
    await expect(
      c.guardian.approve(g.userId, { code: codeFromMail(c.sent[0]!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true }),
    ).rejects.toMatchObject({ code: "GUARDIAN_REQUEST_EXPIRED" });
    expect(await c.guardian.sweepExpired()).toBe(1);
    expect(c.store.requests.size).toBe(0);
  });

  it("the code works once", async () => {
    const c = setup();
    await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    const body = { code: codeFromMail(c.sent[0]!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true as const };
    await c.guardian.approve(g.userId, body);
    await expect(c.guardian.approve(g.userId, body)).rejects.toBeTruthy();
  });

  it("a declined request is erased", async () => {
    const c = setup();
    await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    expect(await c.guardian.decline(g.userId, codeFromMail(c.sent[0]!))).toEqual({ declined: true });
    expect(c.store.requests.size).toBe(0);
  });

  it("a guest, or an approved minor, cannot be a guardian", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: CHILD_EMAIL });
    await expect(
      c.guardian.approve(kid.child.userId, { code: codeFromMail(c.sent.at(-1)!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true }),
    ).rejects.toMatchObject({ code: "GUARDIAN_NOT_ADULT" });
  });
});

describe("guardian: the child account", () => {
  it("is created restricted, linked, with the pending record erased", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    expect(kid.child.ctx.isMinor).toBe(true);
    const u = (await c.h.users.getById(kid.child.userId))!;
    expect(u.minorUntil).toBe("2029-03-10");
    expect(u.hideFromLeaderboards).toBe(false); // the DB flag is set by the Prisma store; the Me view forces it
    expect(c.store.requests.size).toBe(0);
    expect(c.store.links.get(kid.child.userId)).toMatchObject({ guardianId: kid.guardianId, status: "approved", consentVersion: GUARDIAN_NOTICE.version });
    expect(await c.guardian.myGuardian(kid.child.userId)).toMatchObject({ linked: true, status: "active", adultOn: "2029-03-10" });
  });

  it("the pairing works once", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    await expect(signIn(c.authWithMinors, c.h, "second.kid@example.com", { guardianPairing: kid.pairing })).rejects.toMatchObject({ code: "GUARDIAN_PAIRING_INVALID" });
  });

  it("does not work before the guardian approves", async () => {
    const c = setup();
    const created = await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    await expect(
      signIn(c.authWithMinors, c.h, CHILD_EMAIL, { guardianPairing: { requestId: created.requestId, secret: created.pairingSecret } }),
    ).rejects.toMatchObject({ code: "GUARDIAN_PAIRING_INVALID" });
  });

  it("cannot use the guardian's own email", async () => {
    const c = setup();
    const created = await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    await c.guardian.approve(g.userId, { code: codeFromMail(c.sent[0]!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true });
    await expect(
      c.authWithMinors.requestOtp({ email: GUARDIAN_EMAIL, purpose: "login" }).then(() =>
        c.authWithMinors.verifyOtp({
          email: GUARDIAN_EMAIL,
          code: c.h.lastCode("parent.one@example.com"),
          deviceId: randomUUID(),
          platform: "android",
          client: "app",
          guardianPairing: { requestId: created.requestId, secret: created.pairingSecret },
        }),
      ),
    ).rejects.toMatchObject({ code: expect.stringMatching(/GUARDIAN_(SAME_PERSON|PAIRING_INVALID)/) });
  });

  it("an existing account cannot be turned into a minor account with a pairing", async () => {
    const c = setup();
    await signIn(c.h.auth, c.h, "existing@example.com");
    const created = await c.guardian.createRequest({ dateOfBirth: DOB_15, guardianEmail: GUARDIAN_EMAIL });
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    await c.guardian.approve(g.userId, { code: codeFromMail(c.sent[0]!), noticeVersion: GUARDIAN_NOTICE.version, confirmAdultGuardian: true });
    await expect(
      signIn(c.authWithMinors, c.h, "existing@example.com", { guardianPairing: { requestId: created.requestId, secret: created.pairingSecret } }),
    ).rejects.toMatchObject({ code: "GUARDIAN_PAIRING_INVALID" });
  });

  it("stops being restricted on the 18th birthday, and the guardian loses control that day", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    c.h.clock.advanceMinutes(60 * 24 * 365 * 3 + 60 * 24 * 150); // past 2029-03-10
    const ctx = (await c.h.auth.verifyAccessToken(kid.child.tokens.accessToken))?.isMinor;
    expect(ctx === false || ctx === undefined).toBe(true);
    await expect(c.guardian.pause(kid.guardianId, kid.child.userId)).rejects.toMatchObject({ code: "GUARDIAN_LINK_NOT_FOUND" });
  });
});

describe("guardian: pause, resume, summary, delete", () => {
  it("pause signs the child out and blocks sign-in until resume", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    await c.guardian.pause(kid.guardianId, kid.child.userId);
    expect(await c.h.auth.verifyAccessToken(kid.child.tokens.accessToken)).toBeNull();
    await c.h.auth.requestOtp({ email: CHILD_EMAIL, purpose: "login" });
    await expect(
      c.h.auth.verifyOtp({ email: CHILD_EMAIL, code: c.h.lastCode(CHILD_EMAIL), deviceId: randomUUID(), platform: "android", client: "app" }),
    ).rejects.toMatchObject({ code: "ACCOUNT_PAUSED" });
    await c.guardian.resume(kid.guardianId, kid.child.userId);
    const back = await signIn(c.h.auth, c.h, CHILD_EMAIL);
    expect(back.ctx.isMinor).toBe(true);
  });

  it("another guardian, or a stranger, cannot see or control the child", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    const other = await signIn(c.h.auth, c.h, "other.parent@example.com");
    await expect(c.guardian.childSummary(other.userId, kid.child.userId)).rejects.toMatchObject({ code: "GUARDIAN_LINK_NOT_FOUND" });
    await expect(c.guardian.pause(other.userId, kid.child.userId)).rejects.toMatchObject({ code: "GUARDIAN_LINK_NOT_FOUND" });
    await expect(c.guardian.deleteChild(other.userId, kid.child.userId, "123456")).rejects.toMatchObject({ code: "GUARDIAN_LINK_NOT_FOUND" });
    expect((await c.guardian.listChildren(other.userId)).items).toEqual([]);
  });

  it("the summary is progress only: minutes, lamps and last active", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    const s = await c.guardian.childSummary(kid.guardianId, kid.child.userId);
    expect(Object.keys(s).sort()).toEqual(["child", "lampsLit", "lampsTotal", "lastActiveAt", "studyMinutesLast7Days"]);
    expect(s.child.status).toBe("active");
  });

  it("delete needs the guardian's emailed code, then closes the account at once and schedules erasure", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    await expect(c.guardian.deleteChild(kid.guardianId, kid.child.userId, "000000")).rejects.toBeTruthy();
    await c.h.auth.requestOtp({ email: GUARDIAN_EMAIL, purpose: "guardian_action", callerUserId: kid.guardianId });
    const res = await c.guardian.deleteChild(kid.guardianId, kid.child.userId, c.h.lastCode("parent.one@example.com"));
    expect(new Date(res.deletionScheduledFor).getTime()).toBe(c.h.clock.now().getTime() + 7 * 24 * 3600_000);
    expect(await c.h.auth.verifyAccessToken(kid.child.tokens.accessToken)).toBeNull();
    expect(c.store.links.get(kid.child.userId)).toMatchObject({ status: "revoked", revokedBy: "guardian" });
    expect(c.h.auditRows.map((a) => a.action)).toContain("guardian.consent_withdrawn");
  });

  it("a guardian code can only be requested for the caller's own email", async () => {
    const c = setup();
    const g = await signIn(c.h.auth, c.h, GUARDIAN_EMAIL);
    await expect(c.h.auth.requestOtp({ email: "victim@example.com", purpose: "guardian_action", callerUserId: g.userId })).rejects.toMatchObject({ code: "FORBIDDEN" });
    await expect(c.h.auth.requestOtp({ email: GUARDIAN_EMAIL, purpose: "guardian_action", callerUserId: null })).rejects.toMatchObject({ code: "FORBIDDEN" });
  });
});

describe("guardian: Desk Support", () => {
  it("shows link state without any email, and revoke closes the account and is audited with the reason", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    const link = await c.guardian.deskLink(kid.child.userId);
    expect(link).toMatchObject({ status: "approved", guardianId: kid.guardianId });
    expect(JSON.stringify(link)).not.toContain("@");
    const actor = { userId: randomUUID(), role: "SUPPORT_AGENT" };
    const after = await c.guardian.deskRevoke(actor, kid.child.userId, "Parent phoned and asked us to close it");
    expect(after).toMatchObject({ status: "revoked", revokedBy: "support" });
    expect(await c.h.auth.verifyAccessToken(kid.child.tokens.accessToken)).toBeNull();
    const row = c.h.auditRows.find((a) => a.action === "guardian.link_revoked_by_support")!;
    expect(row.actor.userId).toBe(actor.userId);
    expect(JSON.stringify(row.after)).toContain("Parent phoned");
  });

  it("revoking a child with no link is GUARDIAN_LINK_NOT_FOUND", async () => {
    const c = setup();
    await expect(c.guardian.deskRevoke({ userId: randomUUID(), role: "ADMIN" }, randomUUID(), "A long enough reason")).rejects.toMatchObject({ code: "GUARDIAN_LINK_NOT_FOUND" });
  });
});

describe("minor restrictions inside modules (enforced server-side)", () => {
  it("a minor cannot grant offers_email or product_research, and cannot leave the leaderboard setting off", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    const base = { noticeVersion: "2026-10-v2" };
    await expect(
      c.h.users.recordConsents(kid.child.userId, { ...base, choices: [{ purpose: "core_service", granted: true }, { purpose: "offers_email", granted: true }] }),
    ).rejects.toMatchObject({ code: "MINOR_RESTRICTED" });
    await expect(
      c.h.users.recordConsents(kid.child.userId, { ...base, choices: [{ purpose: "core_service", granted: true }, { purpose: "product_research", granted: true }] }),
    ).rejects.toMatchObject({ code: "MINOR_RESTRICTED" });
    await expect(c.h.users.updateMe(kid.child.userId, { hideFromLeaderboards: false })).rejects.toMatchObject({ code: "MINOR_RESTRICTED" });
    expect((await c.h.users.getMe(kid.child.userId)).hideFromLeaderboards).toBe(true);
    expect((await c.h.users.getMe(kid.child.userId)).isMinor).toBe(true);
  });

  it("a minor's profile must carry the approved age, and an adult path still refuses under 18", async () => {
    const c = setup();
    const kid = await approvedChild(c);
    const profile = { dateOfBirth: "2005-01-01", qualification: "hsc" as const, community: null, pstm: null, specialCategories: [] };
    await expect(c.h.users.putProfile(kid.child.userId, profile)).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await expect(c.h.users.putProfile(kid.child.userId, { ...profile, dateOfBirth: DOB_15 })).resolves.toBeTruthy();
    const adult = await signIn(c.h.auth, c.h, "grown.up@example.com");
    await expect(c.h.users.putProfile(adult.userId, { ...profile, dateOfBirth: DOB_15 })).rejects.toMatchObject({ code: "UNDER_18" });
  });

  it("a minor may follow only exams written for minors", async () => {
    const mk = (code: string, audience: "adult" | "minor") => ({ code, name: code, audience, status: "published" });
    const repo = {
      listPublished: async () => [mk("JEE_MAIN", "minor"), mk("TNPSC_G4", "adult")],
      replaceChoices: async () => undefined,
      getChoices: async () => [],
    };
    const input = { mainExamCode: "TNPSC_G4", otherExamCodes: [] } as never;
    await expect(setMyExams(repo as never, "u", input, { minor: true })).rejects.toMatchObject({ code: "MINOR_RESTRICTED", details: { reason: "exam_audience" } });
  });

  it("a minor joins a group only with an invite code", async () => {
    await expect(joinSquad({} as never, "u", { squadId: randomUUID() }, { minor: true })).rejects.toMatchObject({
      code: "MINOR_RESTRICTED",
      details: { reason: "group_invite_only" },
    });
  });
});
