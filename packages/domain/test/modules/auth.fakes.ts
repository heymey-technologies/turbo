 
// In-memory adapters for the identity modules' ports (unit tests only).
import { generateKeyPairSync, randomBytes, randomUUID } from "node:crypto";
import type { Role } from "@heymey/contracts";
import { FakeClock } from "@heymey/testing";
import type { RateLimiter } from "../../src/shared/index.js";
import { createAuditModule, type AuditEntry } from "../../src/modules/audit/index.js";
import { createRolesModule, type RoleRepository } from "../../src/modules/roles/index.js";
import {
  createUsersModule,
  type ConsentRepository,
  type ConsentRow,
  type Profile,
  type UserRecord,
  type UserRepository,
} from "../../src/modules/users/index.js";
import {
  gmailMailbox,
  createAuthModule,
  type AuthRepositories,
  type DeviceRecord,
  type GoogleIdTokenVerifier,
  type OneTimeTokenStore,
  type OtpAbuseDeps,
  type OtpAbuseStore,
  type OtpSendBudget,
  type AbuseEvent,
  type PasskeyRecord,
  type WebAuthnService,
  type OtpRecord,
  type RefreshTokenRecord,
  type SessionRecord,
  type TwoFactorRecord,
} from "../../src/modules/auth/index.js";

export class MemUsers implements UserRepository {
  async searchByNickname(q: string, limit: number): Promise<UserRecord[]> {
    const t = q.toLowerCase();
    return [...this.rows.values()].filter((u) => !u.deletedAt && !u.isGuest && (u.nickname ?? "").toLowerCase().includes(t)).slice(0, limit);
  }

  rows = new Map<string, UserRecord>();
  profiles = new Map<string, Profile>();
  constructor(private readonly clock: FakeClock) {}

  async findById(id: string) {
    return this.rows.get(id) ?? null;
  }
  async findByEmail(email: string) {
    return [...this.rows.values()].find((u) => u.email === email) ?? null;
  }
  async findByGmailMailbox(mailbox: string) {
    return (
      [...this.rows.values()]
        .filter((u) => !u.deletedAt && u.email && gmailMailbox(u.email) === mailbox)
        .sort((a, b) => a.createdAt.getTime() - b.createdAt.getTime())[0] ?? null
    );
  }
  async create(email: string) {
    const existing = await this.findByEmail(email);
    if (existing) return { user: existing, created: false };
    return { user: this.insert(email), created: true };
  }
  async createGuest() {
    return this.insert(null);
  }
  async attachEmail(id: string, email: string) {
    const u = this.rows.get(id);
    if (!u?.isGuest || u.deletedAt || (await this.findByEmail(email))) return null;
    return this.update(id, { email, isGuest: false });
  }
  async requestDeletionForGuestsCreatedBefore(createdBefore: Date, requestedAt: Date) {
    const due = [...this.rows.values()].filter((u) => u.isGuest && !u.deletedAt && !u.deletionRequestedAt && u.createdAt <= createdBefore);
    for (const u of due) await this.update(u.id, { deletionRequestedAt: requestedAt });
    return due.length;
  }
  private insert(email: string | null): UserRecord {
    const user: UserRecord = {
      avatarId: null,
      id: randomUUID(),
      email,
      isGuest: email === null,
      nickname: null,
      district: null,
      calmMode: false,
      liteMode: null,
      hideFromLeaderboards: false,
      minorUntil: null,
      pausedByGuardianAt: null,
      hasProfile: false,
      createdAt: this.clock.now(),
      deletionRequestedAt: null,
      deletedAt: null,
    };
    this.rows.set(user.id, user);
    return user;
  }
  async setMinorState(id: string, state: { minorUntil?: string | null; pausedByGuardianAt?: Date | null }) {
    await this.update(id, state);
  }
  async update(id: string, patch: Partial<UserRecord>) {
    const u = { ...this.rows.get(id)!, ...patch };
    this.rows.set(id, u);
    return u;
  }
  async getProfile(userId: string) {
    return this.profiles.get(userId) ?? null;
  }
  async saveProfile(userId: string, profile: Profile) {
    this.profiles.set(userId, profile);
    await this.update(userId, { hasProfile: true });
  }
  async setDeletionRequestedAt(id: string, at: Date | null) {
    await this.update(id, { deletionRequestedAt: at });
  }
  async dueForErasure(cutoff: Date, limit: number) {
    return [...this.rows.values()]
      .filter((u) => u.deletionRequestedAt && u.deletionRequestedAt <= cutoff && !u.deletedAt)
      .slice(0, limit)
      .map((u) => u.id);
  }
  consents?: MemConsents;
  async erase(id: string, erasedEmail: string, at: Date, cutoff: Date) {
    const u = this.rows.get(id);
    if (!u || u.deletedAt || !u.deletionRequestedAt || u.deletionRequestedAt > cutoff) return false;
    this.profiles.delete(id);
    this.consents?.rows.delete(id);
    await this.update(id, { hasProfile: false, email: erasedEmail, nickname: null, district: null, deletedAt: at });
    return true;
  }
}

export class MemConsents implements ConsentRepository {
  rows = new Map<string, ConsentRow[]>();
  async append(userId: string, rows: ConsentRow[]) {
    this.rows.set(userId, [...(this.rows.get(userId) ?? []), ...rows]);
  }
  async latest(userId: string) {
    const out = new Map<string, ConsentRow>();
    for (const r of this.rows.get(userId) ?? []) {
      const prev = out.get(r.purpose);
      if (!prev || r.at >= prev.at) out.set(r.purpose, r);
    }
    return [...out.values()];
  }
}

export class MemRoles implements RoleRepository {
  rows: { userId: string; role: Role; grantedBy: string; grantedAt?: Date }[] = [];
  /** email -> userId, for Admin Desk grants by email. */
  emails = new Map<string, string>();
  async activeRoles(userId: string) {
    return this.rows.filter((r) => r.userId === userId).map((r) => r.role);
  }
  async grantIfAbsent(input: { userId: string; role: Role; grantedBy: string }) {
    if (this.rows.some((r) => r.userId === input.userId && r.role === input.role)) return false;
    this.rows.push({ ...input, grantedAt: new Date("2026-11-29T00:00:00Z") });
    return true;
  }
  async listStaff(deskRoles: readonly Role[]) {
    const byUser = new Map<string, { role: Role; grantedAt: Date }[]>();
    for (const r of this.rows) {
      if (!deskRoles.includes(r.role)) continue;
      byUser.set(r.userId, [...(byUser.get(r.userId) ?? []), { role: r.role, grantedAt: r.grantedAt ?? new Date(0) }]);
    }
    const emailOf = new Map([...this.emails].map(([e, id]) => [id, e]));
    return [...byUser].map(([userId, roles]) => ({ userId, email: emailOf.get(userId) ?? null, roles }));
  }
  /** Emails of under-18 accounts, for the "never staff" rule. */
  minors = new Set<string>();
  async findUserByEmail(email: string) {
    const id = this.emails.get(email);
    return id ? { id, isMinor: this.minors.has(email) } : null;
  }
  /** Test helper: an account that has signed up. */
  signUp(email: string): string {
    const id = randomUUID();
    this.emails.set(email, id);
    return id;
  }
  async revoke(userId: string, role: Role) {
    const before = this.rows.length;
    this.rows = this.rows.filter((r) => !(r.userId === userId && r.role === role));
    return this.rows.length < before;
  }
  async countActive(role: Role) {
    return this.rows.filter((r) => r.role === role).length;
  }
}

export function memAuthRepos() {
  const otps = new Map<string, OtpRecord & { seq?: number }>();
  const devices = new Map<string, DeviceRecord>();
  const sessions = new Map<string, SessionRecord>();
  const tokens = new Map<string, RefreshTokenRecord & { tokenHash: string; createdAt: Date }>();
  const twoFactors = new Map<string, TwoFactorRecord>();
  const passwords = new Map<string, { hash: string; at: Date }>();
  const passkeys = new Map<string, PasskeyRecord>();
  const ceremonies = new Map<string, { challenge: string; userId: string | null; expiresAt: Date }>();
  const ipLog = new Map<string, { ip: string; email: string; at: Date }>();
  let seq = 0;
  const repos: AuthRepositories = {
    passwords: {
      async find(userId) {
        const p = passwords.get(userId);
        return p ? { hash: p.hash } : null;
      },
      async save(userId, hash, at) {
        passwords.set(userId, { hash, at });
      },
      async createIfAbsent(userId, hash, at) {
        if (passwords.has(userId)) return false;
        passwords.set(userId, { hash, at });
        return true;
      },
      async remove(userId) {
        return passwords.delete(userId);
      },
    },
    passkeys: {
      async find(id) {
        const p = passkeys.get(id);
        return p ? { ...p } : null;
      },
      async listForUser(userId) {
        return [...passkeys.values()].filter((p) => p.userId === userId);
      },
      async create(i) {
        passkeys.set(i.id, { id: i.id, userId: i.userId, publicKey: i.publicKey, counter: i.counter, transports: i.transports, createdAt: i.at, lastUsedAt: null });
      },
      async markUsed(id, counter, at) {
        const p = passkeys.get(id)!;
        p.counter = counter;
        p.lastUsedAt = at;
      },
      async remove(id, userId) {
        if (passkeys.get(id)?.userId !== userId) return false;
        return passkeys.delete(id);
      },
      async removeAllForUser(userId) {
        const ids = [...passkeys.values()].filter((p) => p.userId === userId).map((p) => p.id);
        for (const id of ids) passkeys.delete(id);
        return ids.length;
      },
    },
    ceremonies: {
      async create(i) {
        const id = randomUUID();
        ceremonies.set(id, i);
        return { id };
      },
      async take(id, now) {
        const c = ceremonies.get(id);
        ceremonies.delete(id);
        return c && c.expiresAt > now ? { challenge: c.challenge, userId: c.userId } : null;
      },
    },
    otps: {
      async create(i) {
        const id = randomUUID();
        otps.set(id, { id, email: i.email, purpose: i.purpose, codeHash: i.codeHash, attempts: 0, expiresAt: i.expiresAt, usedAt: null, lockedAt: null, createdAt: i.at, seq: seq++ });
        if (i.requestIp) ipLog.set(id, { ip: i.requestIp, email: i.email, at: i.at });
        return { id };
      },
      async latest(email, purpose) {
        return [...otps.values()].filter((o) => o.email === email && o.purpose === purpose).sort((a, b) => +b.createdAt - +a.createdAt || (b.seq ?? 0) - (a.seq ?? 0))[0] ?? null;
      },
      async reserveAttempt(id, now, max) {
        const o = otps.get(id);
        if (!o || o.attempts >= max || o.usedAt || o.lockedAt || o.expiresAt <= now) return null;
        o.attempts += 1;
        return o.attempts;
      },
      async purgeByEmail(email) {
        const ids = [...otps.values()].filter((o) => o.email === email).map((o) => o.id);
        for (const id of ids) otps.delete(id);
        return ids.length;
      },
      async sendOutcomesFromIp(ip, since) {
        const emails = new Set([...ipLog.values()].filter((r) => r.ip === ip && r.at >= since).map((r) => r.email));
        const verified = [...emails].filter((e) => [...otps.values()].some((o) => o.email === e && o.usedAt && o.createdAt >= since)).length;
        return { unverified: emails.size - verified, verified };
      },
      async purgeCreatedBefore(before) {
        const ids = [...otps.values()].filter((o) => o.createdAt < before).map((o) => o.id);
        for (const id of ids) otps.delete(id);
        return ids.length;
      },
      async lock(id, at) {
        const o = otps.get(id)!;
        o.lockedAt ??= at;
      },
      async markUsed(id, at) {
        const o = otps.get(id)!;
        if (o.usedAt || o.lockedAt) return false;
        o.usedAt = at;
        return true;
      },
    },
    devices: {
      async find(id) {
        return devices.get(id) ?? null;
      },
      async upsert(i) {
        const prev = devices.get(i.id);
        devices.set(i.id, { id: i.id, userId: prev?.userId ?? i.userId, platform: i.platform });
      },
      async reassign(id, from, to) {
        const dev = devices.get(id);
        if (!dev || dev.userId !== from) return false;
        dev.userId = to;
        return true;
      },
    },
    sessions: {
      async create(i) {
        const s: SessionRecord = { id: randomUUID(), userId: i.userId, deviceId: i.deviceId, isDesk: i.isDesk, createdAt: i.at, expiresAt: i.expiresAt, revokedAt: null, revokedReason: null };
        sessions.set(s.id, s);
        return { ...s };
      },
      async findById(id) {
        const s = sessions.get(id);
        return s ? { ...s } : null;
      },
      async touch() {},
      async revoke(id, reason, at) {
        const s = sessions.get(id);
        if (!s || s.revokedAt) return false;
        s.revokedAt = at;
        s.revokedReason = reason;
        return true;
      },
      async revokeAllForUser(userId, reason, at) {
        let n = 0;
        for (const s of sessions.values()) {
          if (s.userId === userId && !s.revokedAt) {
            s.revokedAt = at;
            s.revokedReason = reason;
            n++;
          }
        }
        return n;
      },
      async revokeForUserOnDevice(userId, deviceId, reason, at) {
        let n = 0;
        for (const s of sessions.values()) {
          if (s.userId === userId && s.deviceId === deviceId && !s.revokedAt) {
            s.revokedAt = at;
            s.revokedReason = reason;
            n++;
          }
        }
        return n;
      },
      async hasLiveOnDevice(userId, deviceId, now) {
        for (const s of sessions.values()) {
          if (s.userId === userId && s.deviceId === deviceId && !s.revokedAt && s.expiresAt > now) return true;
        }
        return false;
      },
    },
    refreshTokens: {
      async create(i) {
        tokens.set(i.tokenHash, { id: randomUUID(), sessionId: i.sessionId, expiresAt: i.expiresAt, usedAt: null, tokenHash: i.tokenHash, createdAt: i.at });
      },
      async findByHash(h) {
        const t = tokens.get(h);
        return t ? { ...t } : null;
      },
      async markUsed(id, at) {
        const t = [...tokens.values()].find((x) => x.id === id)!;
        if (t.usedAt) return false;
        t.usedAt = at;
        return true;
      },
      async countIssuedSince(sessionId, since) {
        return [...tokens.values()].filter((x) => x.sessionId === sessionId && x.createdAt >= since).length;
      },
    },
    twoFactors: {
      async find(userId) {
        const t = twoFactors.get(userId);
        return t ? { ...t } : null;
      },
      async remove(userId) {
        return twoFactors.delete(userId);
      },
      async savePending(userId, secretEnc, at, replaceIfCreatedBefore) {
        const t = twoFactors.get(userId);
        if (t && (t.confirmedAt || t.createdAt > replaceIfCreatedBefore)) return false;
        twoFactors.set(userId, { userId, secretEnc, confirmedAt: null, lastUsedStep: null, failedAttempts: t?.failedAttempts ?? 0, lockedUntil: t?.lockedUntil ?? null, createdAt: at });
        return true;
      },
      async acceptStep(userId, step, at, confirm) {
        const t = twoFactors.get(userId);
        if (!t || (t.lastUsedStep !== null && t.lastUsedStep >= step) || (confirm && t.confirmedAt)) return false;
        if (t.lockedUntil && t.lockedUntil > at) return false;
        t.lastUsedStep = step;
        t.failedAttempts = 0;
        t.lockedUntil = null;
        if (confirm) t.confirmedAt = at;
        return true;
      },
      async recordFailure(userId, max, lockUntil) {
        const t = twoFactors.get(userId);
        if (!t) return { failedAttempts: 0, locked: false };
        t.failedAttempts += 1;
        if (t.failedAttempts < max) return { failedAttempts: t.failedAttempts, locked: false };
        t.failedAttempts = 0;
        t.lockedUntil = lockUntil;
        return { failedAttempts: max, locked: true };
      },
      async reseal(userId, expectedEnc, secretEnc) {
        const t = twoFactors.get(userId);
        if (t && t.secretEnc === expectedEnc) t.secretEnc = secretEnc;
      },
    },
  };
  return { repos, otps, devices, sessions, tokens, twoFactors, passwords, passkeys, ceremonies };
}

/**
 * Fake authenticator protocol: the "credential" a test sends is `{ id, challenge, counter }`. Registration and sign-in
 * succeed only when the challenge echoes the one the server issued (and, for sign-in, the counter moved forward).
 */
export class FakeWebAuthn implements WebAuthnService {
  private n = 0;
  async registrationOptions(i: { userId: string; userName: string; excludeIds: string[] }) {
    const challenge = `reg-${this.n++}`;
    return { options: { challenge, user: { name: i.userName }, excludeCredentials: i.excludeIds.map((id) => ({ id })) }, challenge };
  }
  async verifyRegistration(i: { response: Record<string, unknown>; challenge: string }) {
    if (i.response.challenge !== i.challenge || typeof i.response.id !== "string") return null;
    return { id: i.response.id, publicKey: `pk-${i.response.id}`, counter: 0, transports: ["internal"], deviceType: "multiDevice", backedUp: true };
  }
  async authenticationOptions() {
    const challenge = `auth-${this.n++}`;
    return { options: { challenge }, challenge };
  }
  credentialIdOf(r: Record<string, unknown>) {
    return typeof r.id === "string" ? r.id : null;
  }
  async verifyAuthentication(i: { response: Record<string, unknown>; challenge: string; credential: { counter: number; publicKey: string; id: string } }) {
    const counter = Number(i.response.counter ?? 0);
    if (i.response.challenge !== i.challenge || i.credential.publicKey !== `pk-${i.credential.id}`) return null;
    if (counter !== 0 && counter <= i.credential.counter) return null;
    return { newCounter: counter };
  }
}

/** Google tokens in tests: `google:<email>` is a verified token, `google-unverified:<email>` is not. */
export const fakeGoogle: GoogleIdTokenVerifier = {
  async verify(token) {
    const [kind, email] = token.split(":");
    if (!email) return null;
    if (kind === "google") return { email, emailVerified: true };
    if (kind === "google-unverified") return { email, emailVerified: false };
    return null;
  },
};

/** `SET NX EX` semantics on the fake clock (SEC-H2 single-use challenges). */
export class MemOneTimeTokens implements OneTimeTokenStore {
  readonly used = new Map<string, number>();
  constructor(private readonly clock: FakeClock) {}
  async consume(jti: string, ttlSeconds: number) {
    const now = this.clock.now().getTime();
    const until = this.used.get(jti);
    if (until !== undefined && until > now) return false;
    this.used.set(jti, now + ttlSeconds * 1000);
    return true;
  }
}

/** Fixed-window limiter on the fake clock. */
export class MemRateLimiter implements RateLimiter {
  private windows = new Map<string, { count: number; resetAt: number }>();
  constructor(private readonly clock: FakeClock) {}
  async hit(key: string, limit: number, windowSeconds: number) {
    const now = this.clock.now().getTime();
    let w = this.windows.get(key);
    if (!w || now >= w.resetAt) this.windows.set(key, (w = { count: 0, resetAt: now + windowSeconds * 1000 }));
    w.count++;
    return { allowed: w.count <= limit, retryAfterSeconds: Math.ceil((w.resetAt - now) / 1000), count: w.count };
  }
}

export const testKeys = () => {
  const { privateKey, publicKey } = generateKeyPairSync("ed25519");
  return {
    jwtPrivateKeyPem: privateKey.export({ type: "pkcs8", format: "pem" }).toString(),
    jwtPublicKeyPem: publicKey.export({ type: "spki", format: "pem" }).toString(),
    jwtIssuer: "http://localhost:4567",
    otpPepper: randomBytes(32).toString("hex"),
    totpEncKey: randomBytes(32).toString("base64"),
  };
};

/** Everything wired with in-memory adapters, a fake clock, and a mailbox that captures codes. */
/** Blocks, strikes and the event log in memory, on the fake clock. */
export class MemAbuseStore implements OtpAbuseStore {
  blocks = new Map<string, Date>();
  strikes = new Map<string, { n: number; at: Date }>();
  events: AbuseEvent[] = [];
  async blockedUntil(subjects: readonly string[], now: Date) {
    const live = subjects.map((s) => this.blocks.get(s)).filter((d): d is Date => Boolean(d && d > now));
    return live.length ? new Date(Math.max(...live.map((d) => +d))) : null;
  }
  async addStrike(subject: string, now: Date, memorySeconds: number) {
    const prev = this.strikes.get(subject);
    const n = prev && now.getTime() - prev.at.getTime() < memorySeconds * 1000 ? prev.n + 1 : 1;
    this.strikes.set(subject, { n, at: now });
    return n;
  }
  async blockUntil(subject: string, until: Date) {
    this.blocks.set(subject, until);
  }
  async record(event: AbuseEvent) {
    this.events.push(event);
  }
}

/** A daily send counter that never resets (tests stay inside one day). */
export class MemSendBudget implements OtpSendBudget {
  used = 0;
  async isExhausted(limit: number) {
    return this.used >= limit;
  }
  async reserve(limit: number) {
    if (this.used >= limit) return false;
    this.used++;
    return true;
  }
}

export interface HarnessOptions {
  /** Turns the code-request defences on. Missing parts are filled with in-memory fakes. */
  abuse?: Partial<OtpAbuseDeps> | true;
}

export function identityHarness(start = "2026-10-20T06:00:00.000Z", options: HarnessOptions = {}) {
  const clock = new FakeClock(start);
  const auditRows: AuditEntry[] = [];
  const audit = createAuditModule({ repository: { append: async (e) => void auditRows.push(e) } });
  const roleRepo = new MemRoles();
  const roles = createRolesModule({ repository: roleRepo, audit });
  const userRepo = new MemUsers(clock);
  const consentRepo = new MemConsents();
  userRepo.consents = consentRepo;
  const users = createUsersModule({ repositories: { users: userRepo, consents: consentRepo }, audit, clock, roles });
  const mem = memAuthRepos();
  const mailbox: { otpId: string; to: string; code: string; purpose: string }[] = [];
  const config = testKeys();
  const oneTimeTokens = new MemOneTimeTokens(clock);
  const abuseStore = new MemAbuseStore();
  const budget = new MemSendBudget();
  const warnings: { event: string; fields: Record<string, unknown> }[] = [];
  const sleeps: number[] = [];
  const abuse: OtpAbuseDeps | undefined = options.abuse
    ? {
        store: abuseStore,
        budget,
        sleep: async (ms) => void sleeps.push(ms),
        log: { warn: (event, fields) => void warnings.push({ event, fields }) },
        config: { dailyBudget: 300, requireChallenge: false, ipSignalsTrusted: true },
        ...(options.abuse === true ? {} : options.abuse),
      }
    : undefined;
  const auth = createAuthModule({
    repositories: mem.repos,
    users,
    roles,
    audit,
    clock,
    rateLimiter: new MemRateLimiter(clock),
    mailer: { send: async (m) => void mailbox.push(m) },
    oneTimeTokens,
    config,
    webauthn: new FakeWebAuthn(),
    google: fakeGoogle,
    ...(abuse ? { abuse } : {}),
  });
  const lastCode = (to?: string) => [...mailbox].reverse().find((m) => !to || m.to === to)!.code;
  return { clock, audit, auditRows, roles, roleRepo, users, userRepo, consentRepo, auth, mem, mailbox, lastCode, config, oneTimeTokens, abuseStore, budget, warnings, sleeps };
}

export const ACTOR = { userId: null, role: "VISITOR", ip: "127.0.0.1", requestId: "req-test" };
