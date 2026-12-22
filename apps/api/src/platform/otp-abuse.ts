import { createHmac } from "node:crypto";
import { promises as dns } from "node:dns";
import type { PrismaClient } from "@heymey/db";
import { OTP_ABUSE_POLICY, parseDomainList, type AbuseEvent, type MxChecker, type OtpAbuseDeps, type OtpAbuseStore, type OtpSendBudget, type ChallengeVerifier } from "@heymey/domain/modules/auth";
import { istDayKey, type Clock } from "@heymey/domain/shared";
import type { ApiEnv } from "./env.js";

/**
 * Adapters for the email-code defences (docs/security/otp-abuse.md). Every one of them fails open: a missing table, a DNS
 * outage or a Cloudflare outage must never stop a real person from signing up. The limits that live in the rate limiter
 * and the per-address counters still apply when an adapter steps aside.
 */

/** One JSON line per warning. Fields are codes, counts and hashes; the guard never passes an email or an IP address. */
export function jsonAbuseLog(write: (line: string) => void = (l) => console.warn(l)) {
  return { warn: (event: string, fields: Record<string, string | number | boolean | null>) => write(JSON.stringify({ level: "warn", event, ...fields })) };
}

/** HMAC of a subject with the server pepper, so stored rows cannot be turned back into addresses by guessing. */
export const subjectHash = (pepper: string, subject: string) => createHmac("sha256", pepper).update(`otp-abuse:${subject}`).digest("hex").slice(0, 32);

export function pgOtpAbuseStore(prisma: PrismaClient, pepper: string, warn: (line: string) => void = (l) => console.warn(l)): OtpAbuseStore {
  let warned = false;
  const failOpen = async <T>(fallback: T, run: () => Promise<T>): Promise<T> => {
    try {
      return await run();
    } catch {
      if (!warned) {
        warned = true;
        warn(JSON.stringify({ level: "warn", event: "otp.abuse_store_unavailable", hint: "run infra/supabase/sql/082_otp_abuse.sql" }));
      }
      return fallback;
    }
  };
  return {
    blockedUntil: (subjects, now) =>
      failOpen<Date | null>(null, async () => {
        const hashes = subjects.map((s) => subjectHash(pepper, s));
        const rows = await prisma.$queryRaw<{ until: Date | null }[]>`
          SELECT max("blockedUntil") AS until FROM "OtpAbuseBlock"
          WHERE "subject" = ANY(${hashes}::text[]) AND "blockedUntil" > (${now.toISOString()}::timestamptz AT TIME ZONE 'UTC')`;
        return rows[0]?.until ? new Date(rows[0].until) : null;
      }),
    addStrike: (subject, now, memorySeconds) =>
      failOpen(1, async () => {
        const rows = await prisma.$queryRaw<{ strikes: number }[]>`
          INSERT INTO "OtpAbuseBlock" ("subject", "strikes", "updatedAt")
          VALUES (${subjectHash(pepper, subject)}, 1, ${now.toISOString()}::timestamptz AT TIME ZONE 'UTC')
          ON CONFLICT ("subject") DO UPDATE SET
            "strikes" = CASE WHEN "OtpAbuseBlock"."updatedAt" > (${now.toISOString()}::timestamptz AT TIME ZONE 'UTC') - (${memorySeconds} * interval '1 second')
                             THEN "OtpAbuseBlock"."strikes" + 1 ELSE 1 END,
            "updatedAt" = EXCLUDED."updatedAt"
          RETURNING "strikes"`;
        return Number(rows[0]?.strikes ?? 1);
      }),
    blockUntil: (subject, until) =>
      failOpen(undefined, async () => {
        await prisma.$executeRaw`
          UPDATE "OtpAbuseBlock" SET "blockedUntil" = ${until.toISOString()}::timestamptz AT TIME ZONE 'UTC'
          WHERE "subject" = ${subjectHash(pepper, subject)}`;
      }),
    record: (e: AbuseEvent) =>
      failOpen(undefined, async () => {
        await prisma.$executeRaw`
          INSERT INTO "OtpAbuseEvent" ("at", "reason", "subjectKind", "subject", "country")
          VALUES (${e.at.toISOString()}::timestamptz AT TIME ZONE 'UTC', ${e.reason}, ${e.subjectKind}, ${subjectHash(pepper, e.subject)}, ${e.country})`;
      }),
  };
}

/** The day's code sends against a ceiling, in the same table as the provider counters (provider name "otp"). */
export function pgOtpBudget(prisma: PrismaClient, clock: Clock): OtpSendBudget {
  return {
    async isExhausted(limit) {
      if (limit <= 0) return true;
      const rows = await prisma.$queryRaw<{ count: number }[]>`
        SELECT "count" FROM "EmailSendCount" WHERE "provider" = 'otp' AND "dayKey" = ${istDayKey(clock.now())}`;
      return Number(rows[0]?.count ?? 0) >= limit;
    },
    async reserve(limit) {
      if (limit <= 0) return false;
      const rows = await prisma.$queryRaw<{ count: number }[]>`
        INSERT INTO "EmailSendCount" ("provider", "dayKey", "count") VALUES ('otp', ${istDayKey(clock.now())}, 1)
        ON CONFLICT ("provider", "dayKey") DO UPDATE SET "count" = "EmailSendCount"."count" + 1
        WHERE "EmailSendCount"."count" < ${limit}
        RETURNING "count"`;
      return rows.length > 0;
    },
  };
}

// ---------------------------------------------------------------- MX check

/** Big providers that certainly accept mail: no DNS lookup, so sign-up stays fast for most people. */
const KNOWN_MAIL_DOMAINS = new Set([
  "gmail.com", "googlemail.com", "outlook.com", "hotmail.com", "live.com", "msn.com", "yahoo.com", "yahoo.in", "yahoo.co.in",
  "ymail.com", "rediffmail.com", "icloud.com", "me.com", "proton.me", "protonmail.com", "zoho.com", "aol.com",
]);

export interface DnsResolver {
  resolveMx(domain: string): Promise<{ exchange: string; priority: number }[]>;
  resolve4(domain: string): Promise<string[]>;
  resolve6(domain: string): Promise<string[]>;
}

const DEFINITE_NO = new Set(["ENOTFOUND", "ENODATA", "NXDOMAIN"]);
const code = (e: unknown) => (e as { code?: string })?.code ?? "";

/**
 * "yes" when the domain has an MX record (or, as mail rules allow, an address record); "no" when DNS says there is
 * neither (or the domain publishes a null MX, RFC 7505); "unknown" for a timeout or a server failure. Answers are cached
 * in memory for 6 hours (1 hour for "no"), up to 5000 domains, so repeat lookups cost nothing.
 */
export function dnsMxChecker(
  options: { resolver?: DnsResolver; timeoutMs?: number; now?: () => number } = {},
): MxChecker {
  const timeoutMs = options.timeoutMs ?? OTP_ABUSE_POLICY.mxTimeoutMs;
  const now = options.now ?? (() => performance.now());
  const resolver: DnsResolver = options.resolver ?? makeResolver(timeoutMs);
  const cache = new Map<string, { answer: "yes" | "no"; until: number }>();

  const withTimeout = <T>(p: Promise<T>): Promise<T> =>
    Promise.race([p, new Promise<T>((_, reject) => setTimeout(() => reject(Object.assign(new Error("dns timeout"), { code: "ETIMEOUT" })), timeoutMs).unref())]);

  async function lookup(domain: string): Promise<"yes" | "no" | "unknown"> {
    try {
      const mx = await withTimeout(resolver.resolveMx(domain));
      if (mx.length === 1 && (mx[0]?.exchange === "" || mx[0]?.exchange === ".")) return "no"; // null MX: "this domain accepts no mail"
      if (mx.length > 0) return "yes";
    } catch (e) {
      if (!DEFINITE_NO.has(code(e))) return "unknown";
    }
    // No MX: mail rules fall back to the domain's own address record.
    for (const fn of [resolver.resolve4, resolver.resolve6]) {
      try {
        if ((await withTimeout(fn.call(resolver, domain))).length > 0) return "yes";
      } catch (e) {
        if (!DEFINITE_NO.has(code(e))) return "unknown";
      }
    }
    return "no";
  }

  return {
    async check(domain) {
      const d = domain.toLowerCase();
      if (KNOWN_MAIL_DOMAINS.has(d)) return "yes";
      const hit = cache.get(d);
      if (hit && hit.until > now()) return hit.answer;
      const answer = await lookup(d);
      if (answer !== "unknown") {
        if (cache.size >= 5000) cache.delete(cache.keys().next().value as string);
        cache.set(d, { answer, until: now() + (answer === "yes" ? 6 : 1) * 3600_000 });
      }
      return answer;
    },
  };
}

function makeResolver(timeoutMs: number): DnsResolver {
  const r = new dns.Resolver({ timeout: timeoutMs, tries: 1 });
  return { resolveMx: (d) => r.resolveMx(d), resolve4: (d) => r.resolve4(d), resolve6: (d) => r.resolve6(d) };
}

// ---------------------------------------------------------------- Turnstile

/**
 * Cloudflare Turnstile siteverify. "failed" only when Cloudflare says the token is not valid; a network error or a 5xx
 * is "unknown" and the request goes on (the other limits still apply).
 */
export function turnstileVerifier(secret: string, fetchImpl: typeof fetch = globalThis.fetch, timeoutMs = 3000): ChallengeVerifier {
  return {
    async verify(token, ip) {
      try {
        const body = new URLSearchParams({ secret, response: token });
        if (ip) body.set("remoteip", ip);
        const res = await fetchImpl("https://challenges.cloudflare.com/turnstile/v0/siteverify", {
          method: "POST",
          body,
          signal: AbortSignal.timeout(timeoutMs),
        });
        if (!res.ok) return "unknown";
        const json = (await res.json()) as { success?: boolean };
        return json.success === true ? "ok" : "failed";
      } catch {
        return "unknown";
      }
    },
  };
}

// ---------------------------------------------------------------- Desk-editable throwaway domains

/** Setting `auth.extra_disposable_domains` (a list or comma separated text), cached for 5 minutes. Empty when unreadable. */
export function pgExtraDisposableDomains(prisma: PrismaClient, now: () => number = () => performance.now()): () => Promise<readonly string[]> {
  let cached: { until: number; list: string[] } | null = null;
  return async () => {
    if (cached && cached.until > now()) return cached.list;
    let list: string[] = [];
    try {
      const rows = await prisma.$queryRaw<{ value: unknown }[]>`SELECT "value" FROM "Setting" WHERE "key" = 'auth.extra_disposable_domains'`;
      list = parseDomainList(rows[0]?.value);
    } catch {
      /* unreadable: the built-in lists still apply */
    }
    cached = { until: now() + 5 * 60_000, list };
    return list;
  };
}

// ---------------------------------------------------------------- wiring

type AbuseEnv = Pick<ApiEnv, "OTP_PEPPER" | "TRUST_PROXY_HOPS"> & Partial<Pick<ApiEnv, "TURNSTILE_SECRET" | "OTP_REQUIRE_CHALLENGE" | "OTP_DAILY_BUDGET">>;

export function buildOtpAbuse(env: AbuseEnv, prisma: PrismaClient, clock: Clock): OtpAbuseDeps {
  return {
    store: pgOtpAbuseStore(prisma, env.OTP_PEPPER),
    budget: pgOtpBudget(prisma, clock),
    mx: dnsMxChecker(),
    ...(env.TURNSTILE_SECRET ? { challenge: turnstileVerifier(env.TURNSTILE_SECRET) } : {}),
    extraDisposableDomains: pgExtraDisposableDomains(prisma),
    log: jsonAbuseLog(),
    config: {
      dailyBudget: env.OTP_DAILY_BUDGET ?? OTP_ABUSE_POLICY.budget.defaultDailyTotal,
      requireChallenge: env.OTP_REQUIRE_CHALLENGE === true,
      // One trusted proxy hop is how Vercel presents the client address (docs/security/otp-abuse.md). With 0 every caller looks the same.
      ipSignalsTrusted: env.TRUST_PROXY_HOPS >= 1,
    },
  };
}
