/**
 * Pure rules for stopping people from using the email-code endpoint to fill strangers' inboxes (docs/security/otp-abuse.md).
 * No I/O here: the service in application/otp-abuse-guard.ts applies these with the rate limiter and the stores.
 */

const MINUTE = 60;
const HOUR = 60 * MINUTE;
const DAY = 24 * HOUR;

/** Every number the guard uses, in one place so the doc, the tests and the code agree. */
export const OTP_ABUSE_POLICY = {
  /** One mailbox, whatever spelling: 3 codes an hour, 6 a day. */
  email: { hourLimit: 3, dayLimit: 6 },
  /**
   * Resend gap that grows: at most 1 code per 60 s, then at most 2 per 5 minutes, then the hour limit. Counted per
   * address whether or not a code went out, so the answer never depends on whether the address has an account.
   */
  cooldowns: [
    { limit: 1, windowSeconds: 60 },
    { limit: 2, windowSeconds: 300 },
  ],
  /** What the app is told to wait after the 1st, 2nd and 3rd request in an hour. */
  resendAfterSeconds: [60, 300, 3600],
  /** Every answer takes at least this long, so a reply to an address with no account is not quicker than a real send. */
  responseFloorMs: 800,
  /** One client address (IPv4 exact, IPv6 /64). The tighter pair applies to requests that carry no app build header. */
  ip: { hourLimit: 12, dayLimit: 40 },
  ipNoBuild: { hourLimit: 6, dayLimit: 15 },
  /**
   * A wider range (IPv4 /24, IPv6 /48). Mobile carriers put hundreds of people behind one IPv4 address and a stall shares
   * one Wi-Fi, so these are loose on purpose: the per-address limits, the unverified pattern and the day budget do the real work.
   */
  range: { hourLimit: 40, dayLimit: 120 },
  rangeNoBuild: { hourLimit: 20, dayLimit: 60 },
  /** One install (the deviceId the app sends). */
  device: { hourLimit: 4, dayLimit: 10 },
  /** Refused requests from one address in an hour before the address is blocked. */
  refusalsBeforeBlock: 10,
  /**
   * A client is blocked when, in 24 hours, at least this many addresses were sent a code from it and never entered it,
   * and fewer than `minVerifiedShare` of the addresses it sent to were ever verified. People who abandon a sign-up are
   * normal; a client where almost nobody ever completes one is filling inboxes.
   */
  unverifiedEmailsBeforeBlock: 8,
  minVerifiedShare: 0.2,
  /** Disposable or undeliverable addresses tried from one client address in an hour before it is blocked. */
  badAddressesBeforeBlock: 3,
  /** Blocks last 1 hour, then double on every repeat (2 h, 4 h ... up to 24 h). The count is forgotten after 7 days. */
  block: { baseSeconds: HOUR, maxSeconds: DAY, strikeMemorySeconds: 7 * DAY },
  /** Daily send budget protecting the provider quota. Sign-up codes stop at this share, the rest is for critical mail. */
  budget: { defaultDailyTotal: 300, nonCriticalShare: 0.8 },
  /** DNS lookups give up after this long and the address is allowed (fail open). */
  mxTimeoutMs: 1500,
  windows: { hour: HOUR, day: DAY },
} as const;

export type AbuseReason =
  | "blocked"
  | "email_limit"
  | "ip_limit"
  | "range_limit"
  | "device_limit"
  | "cooldown"
  | "disposable_domain"
  | "no_mail_server"
  | "challenge_failed"
  | "challenge_missing"
  | "unverified_pattern"
  | "refusal_burst"
  | "bad_address_burst"
  | "budget";

/** Seconds a block lasts for the n-th strike inside the memory window (n starts at 1). */
export function blockSeconds(strikes: number): number {
  const n = Math.max(1, Math.floor(strikes));
  const { baseSeconds, maxSeconds } = OTP_ABUSE_POLICY.block;
  return Math.min(maxSeconds, baseSeconds * 2 ** Math.min(n - 1, 10));
}

/** What to tell the app to wait, given how many requests this address made in the last hour (1 or more). */
export function resendGapSeconds(requestsLastHour: number): number {
  const steps = OTP_ABUSE_POLICY.resendAfterSeconds;
  return steps[Math.min(Math.max(1, Math.floor(requestsLastHour)) - 1, steps.length - 1)] ?? 60;
}

/**
 * The key one mailbox is limited under, so variants of one address share one budget: lower case, any "+tag" removed, and
 * for Gmail also dots removed and googlemail.com read as gmail.com. Used for counters only; stored emails are never rewritten.
 */
export function mailboxKey(email: string): string {
  const e = email.trim().toLowerCase();
  const at = e.lastIndexOf("@");
  if (at <= 0) return e;
  let domain = e.slice(at + 1).replace(/\.$/, "");
  let local = e.slice(0, at);
  const plus = local.indexOf("+");
  if (plus > 0) local = local.slice(0, plus);
  if (domain === "googlemail.com") domain = "gmail.com";
  if (domain === "gmail.com") local = local.replaceAll(".", "");
  return `${local}@${domain}`;
}

export function domainOf(email: string): string {
  return email.slice(email.lastIndexOf("@") + 1).toLowerCase().replace(/\.$/, "");
}

/** Shape check only (the contract already ran z.email): one "@", sane lengths, labels with letters, no empty labels. */
export function isPlausibleEmail(email: string): boolean {
  if (email.length > 254 || /[\s<>(),;:\\"]|\p{Cc}/u.test(email)) return false;
  const at = email.lastIndexOf("@");
  if (at < 1 || at !== email.indexOf("@")) return false;
  const local = email.slice(0, at);
  const domain = email.slice(at + 1);
  if (local.length > 64 || local.startsWith(".") || local.endsWith(".") || local.includes("..")) return false;
  const labels = domain.split(".");
  if (labels.length < 2 || labels.some((l) => l.length === 0 || l.length > 63 || l.startsWith("-") || l.endsWith("-"))) return false;
  const tld = labels[labels.length - 1] ?? "";
  return /^[a-z]{2,}$/i.test(tld) || /^xn--[a-z0-9-]+$/i.test(tld);
}

export interface IpKeys {
  /** IPv4 as is, IPv6 as its /64. */
  exact: string;
  /** IPv4 /24, IPv6 /48. */
  range: string;
}

/** The two buckets a client address is limited under, or null when the value is not an IP address. */
export function ipKeys(ip: string | null | undefined): IpKeys | null {
  if (!ip) return null;
  const raw = ip.trim().toLowerCase();
  const mapped = /^::ffff:(\d{1,3}(?:\.\d{1,3}){3})$/.exec(raw);
  const v4 = mapped?.[1] ?? (/^\d{1,3}(?:\.\d{1,3}){3}$/.test(raw) ? raw : null);
  if (v4) {
    const parts = v4.split(".").map(Number);
    if (parts.length !== 4 || parts.some((p) => !Number.isInteger(p) || p < 0 || p > 255)) return null;
    return { exact: v4, range: `${parts[0]}.${parts[1]}.${parts[2]}.0/24` };
  }
  if (!raw.includes(":") || !/^[0-9a-f:]+$/.test(raw) || raw.split("::").length > 2) return null;
  const [head = "", tail = ""] = raw.split("::");
  const left = head ? head.split(":") : [];
  const right = tail ? tail.split(":") : [];
  const fill = raw.includes("::") ? Math.max(0, 8 - left.length - right.length) : 0;
  const groups = [...left, ...Array<string>(fill).fill("0"), ...right];
  if (groups.length !== 8 || groups.some((g) => g.length === 0 || g.length > 4)) return null;
  const norm = groups.map((g) => g.replace(/^0+(?=.)/, ""));
  return { exact: `${norm.slice(0, 4).join(":")}::/64`, range: `${norm.slice(0, 3).join(":")}::/48` };
}

/** Mail that must keep flowing when the day's sign-up budget is gone: reset, guardian and delete confirmations, Desk. */
export function isCriticalOtp(purpose: string, client: "app" | "desk" | undefined): boolean {
  return purpose !== "login" || client === "desk";
}

/** Coarse country from the edge header: two letters or nothing. Never anything else. */
export function coarseCountry(value: string | null | undefined): string | null {
  const c = value?.trim().toUpperCase();
  return c && /^[A-Z]{2}$/.test(c) ? c : null;
}

/**
 * More throwaway-mail domains than the short list in policy.ts. Each is a service that hands out inboxes with no sign-up.
 * Sub-domains count. The API adds the Desk-editable list (Setting `auth.extra_disposable_domains`) on top of this.
 */
export const MORE_DISPOSABLE_EMAIL_DOMAINS: readonly string[] = [
  "guerrillamail.org", "guerrillamail.biz", "guerrillamail.de", "guerrillamail.info", "spam4.me", "pokemail.net",
  "mailinator.net", "mailinator2.com", "notmailinator.com", "reallymymail.com", "sogetthis.com", "spamhereplease.com",
  "tempinbox.com", "tempmailo.com", "temp-mail.io", "tempmail.dev", "tempmail.plus", "tempmailaddress.com", "tmail.ws",
  "10minutemail.org", "10minutemail.co.uk", "10minemail.com", "20minutemail.com", "minutemail.com", "emailfake.com",
  "fakemailgenerator.com", "email-fake.com", "mailtemp.net", "mail-temp.com", "tmpeml.com", "mailforspam.com",
  "yopmail.fr", "yopmail.org", "cool.fr.nf", "jetable.org", "nospam.ze.tc", "courriel.fr.nf",
  "trashmail.net", "trashmail.org", "trashmail.io", "trash-mail.com", "wegwerfmail.de", "wegwerfmail.net", "wegwerfemail.de",
  "mailnull.com", "mailsac.com", "mail.tm", "dropmail.me", "emltmp.com", "mohmal.im", "mohmal.tech",
  "getnada.cc", "nada.ltd", "abyssmail.com", "boximail.com", "clrmail.com", "cuvox.de", "dayrep.com", "einrot.com",
  "fleckens.hu", "gustr.com", "jourrapide.com", "rhyta.com", "superrito.com", "teleworm.us", "armyspy.com",
  "anonbox.net", "discardmail.com", "discardmail.de", "disposablemail.com", "dispostable.org",
  "easytrashmail.com", "eyepaste.com", "fakeinbox.net", "filzmail.com", "get2mail.fr", "harakirimail.com",
  "incognitomail.com", "incognitomail.org", "instantemailaddress.com", "kasmail.com", "keemail.me", "linshiyouxiang.net",
  "mailexpire.com", "mailmoat.com", "mailnator.com", "mailzilla.com", "mt2015.com", "mytrashmail.com", "no-spam.ws",
  "objectmail.com", "proxymail.eu", "rcpt.at", "safetymail.info", "selfdestructingmail.com", "sendspamhere.com",
  "snakemail.com", "spamavert.com", "spambog.com", "spamfree24.org", "spamgourmet.net", "spamgourmet.org", "spamspot.com",
  "supermailer.jp", "tempemail.co.za", "tempemail.net", "tempinbox.co.uk", "temporaryemail.net", "temporaryinbox.com",
  "thankyou2010.com", "throwam.com", "throwawayemailaddress.com", "tmailinator.com", "trashymail.com", "wh4f.org",
  "yepmail.net", "zoemail.org", "1secmail.com", "1secmail.net", "1secmail.org", "esiix.com", "wwjmp.com", "xojxe.com",
  "kzccv.com", "qiott.com", "vjuum.com", "laafd.com", "txcct.com", "icznn.com", "ezztt.com", "oosln.com", "vddaz.com",
  "chacuo.net", "jsncos.com", "luxusmail.org", "mailpick.biz", "maileme101.com", "burnermail.com", "guerillamail.com",
  "mail7.io", "inboxbear.com", "tempail.com", "fexpost.com", "fexbox.org",
  "tafmail.com", "wuuvo.com", "gimpmail.com", "bupmail.com", "ymail.pw",
];

/**
 * Is the address on a throwaway domain? `lists` are domain lists (exact or any sub-domain); the caller passes the built-in
 * lists plus the Desk-editable one.
 */
export function onDomainList(normalizedEmail: string, ...lists: readonly (readonly string[])[]): boolean {
  const domain = domainOf(normalizedEmail);
  for (const list of lists) {
    for (const d of list) {
      if (domain === d || domain.endsWith(`.${d}`)) return true;
    }
  }
  return false;
}

/** Parses the Desk setting: a list or a comma/space/newline separated string of domains; anything else is ignored. */
export function parseDomainList(value: unknown): string[] {
  const raw = Array.isArray(value) ? value.filter((v): v is string => typeof v === "string") : typeof value === "string" ? value.split(/[\s,;]+/) : [];
  return raw.map((d) => d.trim().toLowerCase().replace(/^@/, "").replace(/\.$/, "")).filter((d) => /^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$/.test(d));
}
