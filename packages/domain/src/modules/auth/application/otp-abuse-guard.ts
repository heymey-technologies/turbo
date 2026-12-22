import { DomainError } from "../../../shared/errors.js";
import type { Clock } from "../../../shared/clock.js";
import type { RateLimiter } from "../../../shared/ports.js";
import { isDisposableEmail } from "../domain/policy.js";
import {
  OTP_ABUSE_POLICY as P,
  blockSeconds,
  coarseCountry,
  domainOf,
  ipKeys,
  isCriticalOtp,
  isPlausibleEmail,
  mailboxKey,
  type AbuseReason,
} from "../domain/otp-abuse.js";
import type { AuthCrypto, OtpAbuseDeps, OtpRepository } from "./ports.js";

/** The slice of AuthDeps the guard needs. */
export interface GuardDeps {
  repos: { otps: Pick<OtpRepository, "sendOutcomesFromIp"> };
  clock: Clock;
  rateLimiter: RateLimiter;
  crypto: Pick<AuthCrypto, "sha256">;
  abuse?: OtpAbuseDeps | undefined;
}

export interface GuardInput {
  /** Normalised (lower case, trimmed) email. */
  email: string;
  purpose: string;
  client: "app" | "desk" | undefined;
  /**
   * A signed-in person asking for a code to their own address (delete account, guardian action). The client-address
   * blocks, device limits, MX and challenge checks are skipped for them: there is no stranger's inbox to protect.
   */
  authenticated?: boolean;
  ip?: string | null | undefined;
  deviceId?: string | null | undefined;
  /** The app build header. Present on the apps, absent on scripts and most bots (it is a hint, not proof). */
  appBuild?: string | null | undefined;
  country?: string | null | undefined;
  challengeToken?: string | null | undefined;
}

export type GuardResult = { verdict: "proceed" | "drop"; requestsThisHour: number };

const hasBuild = (v: string | null | undefined) => typeof v === "string" && /^[\w.+\-/ ]{1,64}$/.test(v);

type Fields = Record<string, string | number | boolean | null>;

/** Reason codes, counts and hashes only: never an email or an IP address. */
function logWarn(d: GuardDeps, event: string, reason: AbuseReason, extra: Fields = {}): void {
  d.abuse?.log?.warn(event, { reason, ...extra });
}

/**
 * Everything that can refuse a code request before an account is looked up, so nothing here depends on whether the
 * address has an account. A blocked client gets verdict "drop" (answer like a success, send nothing). The refusals a real
 * person should see are thrown: RATE_LIMITED, EMAIL_NOT_ALLOWED, CHALLENGE_REQUIRED and EMAIL_QUOTA_EXHAUSTED.
 *
 * The disposable-domain check and the per-address hour and day limits always run. Everything else needs `abuse` to be
 * configured (the API does it; unit tests of other modules do not).
 */
export async function guardOtpRequest(d: GuardDeps, input: GuardInput): Promise<GuardResult> {
  const a = d.abuse;
  const now = d.clock.now();
  const critical = isCriticalOtp(input.purpose, input.client);
  const outward = !input.authenticated;
  const keys = a?.config.ipSignalsTrusted && outward ? ipKeys(input.ip) : null;
  const build = hasBuild(input.appBuild);
  const country = coarseCountry(input.country);
  const mailbox = d.crypto.sha256(mailboxKey(input.email));
  const emailHash = mailbox.slice(0, 12);

  const refuse = async (reason: AbuseReason, retryAfterSeconds: number): Promise<never> => {
    logWarn(d, "otp.request_refused", reason, { emailHash, build, country, purpose: input.purpose });
    if (a && keys) {
      await a.store.record({ reason, subjectKind: "ip", subject: keys.exact, country, at: now });
      await countRefusal(d, keys.exact, now, country);
    }
    throw new DomainError("RATE_LIMITED", { retryAfterSeconds });
  };
  const hit = async (key: string, limit: number, window: number, reason: AbuseReason) => {
    const r = await d.rateLimiter.hit(key, limit, window);
    if (!r.allowed) await refuse(reason, r.retryAfterSeconds);
  };

  // 1. A blocked client gets the same answer as everyone, and nothing is sent.
  if (a && keys) {
    const until = await a.store.blockedUntil([`ip:${keys.exact}`, `range:${keys.range}`], now);
    if (until) {
      logWarn(d, "otp.request_dropped", "blocked", { emailHash, country });
      return { verdict: "drop", requestsThisHour: 1 };
    }
    // Several different addresses were sent a code from this client and none was ever entered: that is inbox filling, not sign-up.
    if (input.ip) {
      const { unverified, verified } = await d.repos.otps.sendOutcomesFromIp(input.ip, new Date(now.getTime() - P.windows.day * 1000));
      if (unverified >= P.unverifiedEmailsBeforeBlock && verified < (unverified + verified) * P.minVerifiedShare) {
        await blockSubject(d, "ip", keys.exact, "unverified_pattern", now, country);
        return { verdict: "drop", requestsThisHour: 1 };
      }
    }
  }

  // 2. Throwaway domains and addresses that cannot be real. The person sees a clear message and can use another address.
  if (outward) {
    const extra = a?.extraDisposableDomains ? await a.extraDisposableDomains() : [];
    if (!isPlausibleEmail(input.email) || isDisposableEmail(input.email, extra)) {
      await noteBadAddress(d, input, "disposable_domain");
      throw new DomainError("EMAIL_NOT_ALLOWED");
    }
  }

  // 3. Counters, cheapest to widest. A refused request stops at the first counter that is full.
  if (a && outward && input.deviceId) {
    const dev = d.crypto.sha256(input.deviceId).slice(0, 16);
    await hit(`otp2:dev:h:${dev}`, P.device.hourLimit, P.windows.hour, "device_limit");
    await hit(`otp2:dev:d:${dev}`, P.device.dayLimit, P.windows.day, "device_limit");
  }
  if (a && keys) {
    const ip = build ? P.ip : P.ipNoBuild;
    const range = build ? P.range : P.rangeNoBuild;
    await hit(`otp2:ip:h:${keys.exact}`, ip.hourLimit, P.windows.hour, "ip_limit");
    await hit(`otp2:ip:d:${keys.exact}`, ip.dayLimit, P.windows.day, "ip_limit");
    await hit(`otp2:rg:h:${keys.range}`, range.hourLimit, P.windows.hour, "range_limit");
    await hit(`otp2:rg:d:${keys.range}`, range.dayLimit, P.windows.day, "range_limit");
  }
  if (a) {
    for (const c of P.cooldowns) await hit(`otp2:cd:${c.windowSeconds}:${mailbox}`, c.limit, c.windowSeconds, "cooldown");
  }
  const perHour = await d.rateLimiter.hit(`otp2:em:h:${mailbox}`, P.email.hourLimit, P.windows.hour);
  if (!perHour.allowed) await refuse("email_limit", perHour.retryAfterSeconds);
  await hit(`otp2:em:d:${mailbox}`, P.email.dayLimit, P.windows.day, "email_limit");
  const requestsThisHour = perHour.count ?? 1;
  if (!a) return { verdict: "proceed", requestsThisHour };

  // 4. Bot check, where the web app shows one. A token that fails is refused; a service that cannot be reached is not held against the person.
  if (a.challenge && outward) {
    const token = input.challengeToken?.trim();
    if (token) {
      if ((await a.challenge.verify(token, input.ip ?? null)) === "failed") {
        logWarn(d, "otp.request_refused", "challenge_failed", { emailHash, country });
        if (keys) await countRefusal(d, keys.exact, now, country);
        throw new DomainError("CHALLENGE_REQUIRED", { reason: "failed" });
      }
    } else if (a.config.requireChallenge && !build) {
      logWarn(d, "otp.request_refused", "challenge_missing", { emailHash, country });
      throw new DomainError("CHALLENGE_REQUIRED", { reason: "missing" });
    }
  }

  // 5. A domain with no mail server cannot receive the code: refuse before a send is spent. DNS that does not answer is allowed.
  if (a.mx && outward && (await a.mx.check(domainOf(input.email))) === "no") {
    await noteBadAddress(d, input, "no_mail_server");
    throw new DomainError("EMAIL_NOT_ALLOWED");
  }

  // 6. The day's send budget. Read only here, so the answer is the same for every address; the send itself reserves it.
  if (a.budget && (await a.budget.isExhausted(budgetLimit(a, critical)))) {
    logWarn(d, "otp.budget_exhausted", "budget", { critical, purpose: input.purpose });
    throw new DomainError("EMAIL_QUOTA_EXHAUSTED", { alternatives: ["google", "passkey"] });
  }
  return { verdict: "proceed", requestsThisHour };
}

/** Called right before a code is mailed. Counts the send; throws if the budget ran out between the check and now. */
export async function reserveSend(d: GuardDeps, input: Pick<GuardInput, "purpose" | "client">): Promise<void> {
  const a = d.abuse;
  if (!a?.budget) return;
  if (!(await a.budget.reserve(budgetLimit(a, isCriticalOtp(input.purpose, input.client))))) {
    throw new DomainError("EMAIL_QUOTA_EXHAUSTED", { alternatives: ["google", "passkey"] });
  }
}

/** Sign-up codes stop at 80% of the budget; reset, guardian, delete and Desk codes may use all of it. */
export function budgetLimit(a: OtpAbuseDeps, critical: boolean): number {
  const total = Math.max(0, Math.floor(a.config.dailyBudget));
  return critical ? total : Math.floor(total * P.budget.nonCriticalShare);
}

/** A bad address (throwaway domain or no mail server) tried from this client: counted, and three in an hour block it. */
async function noteBadAddress(d: GuardDeps, input: GuardInput, reason: "disposable_domain" | "no_mail_server"): Promise<void> {
  const a = d.abuse;
  const keys = a?.config.ipSignalsTrusted ? ipKeys(input.ip) : null;
  const now = d.clock.now();
  const country = coarseCountry(input.country);
  logWarn(d, "otp.request_refused", reason, { emailHash: d.crypto.sha256(mailboxKey(input.email)).slice(0, 12), country });
  if (!a || !keys) return;
  await a.store.record({ reason, subjectKind: "ip", subject: keys.exact, country, at: now });
  const r = await d.rateLimiter.hit(`otp2:bad:${keys.exact}`, P.badAddressesBeforeBlock, P.windows.hour);
  if (!r.allowed) await blockSubject(d, "ip", keys.exact, "bad_address_burst", now, country);
}

async function countRefusal(d: GuardDeps, ip: string, now: Date, country: string | null): Promise<void> {
  const r = await d.rateLimiter.hit(`otp2:refused:${ip}`, P.refusalsBeforeBlock, P.windows.hour);
  if (!r.allowed) await blockSubject(d, "ip", ip, "refusal_burst", now, country);
}

/** Blocks a client address for an hour, doubling on each repeat inside a week, up to a day. */
async function blockSubject(d: GuardDeps, kind: "ip" | "range", subject: string, reason: AbuseReason, now: Date, country: string | null): Promise<void> {
  const a = d.abuse;
  if (!a) return;
  const key = `${kind}:${subject}`;
  // One strike per block period at most: a request that arrives while the block is being set must not double it.
  const gate = await d.rateLimiter.hit(`otp2:strike:${key}`, 1, P.block.baseSeconds);
  if (!gate.allowed) return;
  const strikes = await a.store.addStrike(key, now, P.block.strikeMemorySeconds);
  const seconds = blockSeconds(strikes);
  await a.store.blockUntil(key, new Date(now.getTime() + seconds * 1000));
  await a.store.record({ reason, subjectKind: kind, subject, country, at: now });
  logWarn(d, "otp.client_blocked", reason, { kind, strikes, seconds, country });
}
