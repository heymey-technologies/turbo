# Email code abuse: threat model, defences and gaps

Status: implemented on branch `fix/otp-abuse` (PR into `dev`). Needs founder steps before it is fully on: SQL 082, three
environment variables, and a check of `TRUST_PROXY_HOPS` (section 7). Reviewer: Kaaval. Legal text is not touched.

## 1. The problem

Anyone can call `POST /v1/auth/otp/request` with any email address, with no account and no sign-in. Each call sends a
real email from `notifications@heymey.app` (Brevo, then Gmail SMTP). Attackers in Spain and China were seen doing this.
Three things go wrong:

1. Victims get codes they never asked for (email bombing). Some of them mark it as spam.
2. Each message uses part of the free daily quota (Brevo 300, Gmail 500). Real people then see `EMAIL_QUOTA_EXHAUSTED`.
3. Spam complaints and bounces damage the reputation of `heymey.app`, so real codes also land in spam.

## 2. Threat model

| Threat | What the attacker does | Who is hurt |
| --- | --- | --- |
| Email bombing | Many requests for one victim address, or one request for each of many addresses | Victims, and our sender reputation |
| Variant bombing | `a.b@gmail.com`, `ab+1@gmail.com`, `AB@googlemail.com` all reach one mailbox | The same victim, past a per-string limit |
| Quota exhaustion | Spend 300 sends a day so sign-up, password reset and Desk sign-in stop | Every learner and every staff member |
| Reputation damage | Send to dead or throwaway domains, spam traps and people who report it | Deliverability for everyone |
| Enumeration | Compare answers, errors or timing to learn which addresses have an account | The privacy of existing users |
| Rotating clients | Change IP address and country (VPN, botnet) to dodge per-IP limits | Limits that look only at the IP |
| Scripted traffic | A bot that is not our app calls the endpoint directly | Everything above |

Out of scope here: guessing codes (already limited to 5 tries, argon2id with a pepper, 10 minutes), session theft, and
the Desk second factor.

## 3. What existed before this change

Read from the code on `dev` at commit `e294a376`.

- `requestOtp` in `packages/domain/src/modules/auth/application/auth-service.ts`: normalised the address (trim, lower
  case), refused a short list of 40 disposable domains, and limited each exact address to 3 requests per 10 minutes.
- `PlatformGuard` applied `DEFAULT_RATE_LIMIT` plus the contract rule for the route: 10 requests per hour per IP for
  `/v1/auth/otp/request`. IPv6 is bucketed per /64 (`rateLimitIpKey`).
- Rate limits are a Postgres table (`RateLimitCounter`, one atomic upsert in `PgRateLimiter`).
- `httpOtpMailer` tried Brevo, then Gmail SMTP, with a per-provider daily counter (`EmailSendCount`, limits from
  `BREVO_DAILY_LIMIT` and `SMTP_DAILY_LIMIT`). When both were used up it threw `EMAIL_QUOTA_EXHAUSTED`.
- For `password_reset` on an unknown address, and for an app sign-up code on an address that already has a password, no
  email was sent and the answer was the same.
- Codes: argon2id with a pepper, 5 tries, constant-time compare, 10 minutes, deleted after 24 hours.
- Guardian codes and delete-account codes need a signed-in caller whose own address it is. Guardian approval emails
  (`POST /v1/guardian/requests`) are a separate path (see gaps).
- `TRUST_PROXY_HOPS` decides `req.ip`. The default is 0.

## 4. Gaps that made the abuse possible

1. Variants of one mailbox were separate keys. Gmail ignores dots and `+tags`, so one inbox could be hit many times.
2. The only per-IP limit was 10 an hour, which still allows 240 addresses a day from one IP. There was no per-range,
   per-device or daily limit, and no memory: an IP that kept hitting the limit was never blocked.
3. Nothing protected the quota. The first 300 requests of the day, from anyone, used all of it, and sign-up, password
   reset and Desk shared the same pool.
4. Any address with a domain that has no mail server (typos, invented domains) got a send, which produces bounces.
5. The disposable list was short and fixed in code.
6. No bot check on the web app.
7. Timing leaked account existence. A reset for an unknown address returned at once. A reset for a real address waited
   for argon2 and an HTTPS call to the provider. Separately, `EMAIL_QUOTA_EXHAUSTED` was thrown only when a mail would
   actually go out, so it also revealed which addresses have accounts.
8. A `login` code with `client: "desk"` was sent to any address, though Desk sign-in only works for staff.
9. Refusals were not logged in a form anyone could act on.
10. `TRUST_PROXY_HOPS=0` (the default) makes every Vercel caller share one IP bucket. Open item O-1 in
    `docs/security/plan-v2-review.md`; it still has to be checked on staging.

## 5. What this change does

All domain logic is in `packages/domain/src/modules/auth` (`domain/otp-abuse.ts` pure rules,
`application/otp-abuse-guard.ts` the guard). The controller stays thin. Adapters for Postgres, DNS and Turnstile are in
`apps/api/src/platform/otp-abuse.ts`. Every number below is in `OTP_ABUSE_POLICY`.

### 5.1 Order of checks

`requestOtp` runs, in this order, before it looks at whether the address has an account:

1. Blocked client? Answer like a success, send nothing (section 5.4).
2. Throwaway domain or a malformed address? `EMAIL_NOT_ALLOWED`.
3. Counters (first full counter refuses): device, client address, client range, resend gap, per address.
4. Bot check, if Turnstile is configured.
5. Domain has no mail server (DNS)? `EMAIL_NOT_ALLOWED`. A DNS timeout lets the address through.
6. Day budget used up? `EMAIL_QUOTA_EXHAUSTED`.

Only then does it look up the account (reset, app sign-up, Desk), reserve one send from the budget, store the hashed code
and mail it. Every refusal reason is the same for an address with an account and one without, because nothing before step
6 reads the account.

### 5.2 Limits

| Layer | Limit | Notes |
| --- | --- | --- |
| One mailbox (after folding) | 3 per hour, 6 per day | Folding: lower case, `+tag` removed, Gmail dots removed, `googlemail.com` read as `gmail.com`. Used for counters only; stored emails are never rewritten. |
| Resend gap | 1 per 60 s, then 2 per 5 min | The app is told to wait 60 s, then 300 s, then 3600 s (`resendAfterSeconds`). Counted per address whether or not a mail went out. |
| One client address (IPv4, or IPv6 /64) | 12 per hour, 40 per day | 6 per hour and 15 per day when the request has no `X-HM-App-Build` header. |
| One client range (IPv4 /24, IPv6 /48) | 40 per hour, 120 per day | 20 and 60 without the header. Loose on purpose: mobile carriers put hundreds of people behind one IPv4 and the stall shares one Wi-Fi. |
| One install (`deviceId`, when sent) | 4 per hour, 10 per day | |
| Contract rule on the route (unchanged) | 10 per hour per IP | `PlatformGuard`. This is stricter than the 12 above, so the effective per-IP hourly limit stays 10. Raise it in `routes.ts` if a busy shared address needs more. |
| Day budget, sign-up codes | 80% of `OTP_DAILY_BUDGET` (default 300), so 240 | Counted per day in IST. |
| Day budget, critical codes | 100% of `OTP_DAILY_BUDGET` | Critical means password reset, guardian action, delete account, and `client: "desk"`. |

Refused requests are answered `RATE_LIMITED` with `Retry-After`, because a real person on a shared address needs to know
to wait. The refusal does not depend on whether the address has an account, so it reveals nothing.

### 5.3 Rejecting bad addresses

- Throwaway domains: the 40-domain list in `policy.ts`, 149 more in `otp-abuse.ts`, and a list Desk can edit later
  (Setting key `auth.extra_disposable_domains`, a JSON list or comma separated text, cached 5 minutes). Sub-domains count.
- Shape check: one `@`, sane lengths, no control characters, a letters-only top-level domain.
- MX check: `dns.resolveMx`, then `A` and `AAAA` as mail rules allow, with a 1.5 s timeout. A domain with neither, or with
  a null MX (RFC 7505), is refused. Timeouts and server failures are "unknown" and the address is allowed. Answers are
  cached in memory (6 hours for yes, 1 hour for no). Gmail, Outlook, Yahoo, iCloud, Proton and a few more skip the lookup.

### 5.4 Blocking clients that behave like inbox fillers

A client address is blocked for 1 hour, then 2, 4, 8, 16 and at most 24 hours on each repeat inside 7 days when it:

- is refused 10 times in an hour, or
- has been sent codes for at least 8 different addresses in 24 hours and fewer than 20% of those addresses ever entered
  a code (the "never verify" pattern; people who finish sign-up are not counted, so a stall on one Wi-Fi is safe), or
- tries 3 throwaway or mail-less addresses in an hour.

A blocked client gets the same success-shaped answer as everyone, after the same wait, and nothing is sent. It cannot tell
that it is blocked. Blocks and strike counts live in `OtpAbuseBlock` (SQL 082), keyed by an HMAC of the address with
`OTP_PEPPER`, never the address. A block on a range covers every address in it. A signed-in person confirming their own
address (delete account, guardian action) is never blocked by client address.

### 5.5 Bot check

- Web: optional Cloudflare Turnstile. Set `TURNSTILE_SECRET` and the API verifies `challengeToken` when the web app sends
  one. A token that fails is refused with `CHALLENGE_REQUIRED` (403). A Cloudflare outage lets the request through.
  `OTP_REQUIRE_CHALLENGE=true` makes a token mandatory for web requests with no app build header. Leave it off until the
  Flutter web app shows the widget; today no client sends a token.
- Android app: a signed "client proof" built from the app build and a timestamp would only be an HMAC with a key inside
  the APK, which anyone can extract, so it is not used. Instead, requests without the `X-HM-App-Build` header get the
  tighter limits above. The header is a hint, not proof (a script can send it). Play Integrity is the real answer and is a
  follow-up (section 8).

### 5.6 No geo-blocking

Country is not used to refuse anyone. VPNs, learners abroad and the study-abroad track make it a poor signal and it would
block real people. The country from `x-vercel-ip-country` is kept only as two letters in abuse events and warning logs, so
the founder can see where traffic comes from.

### 5.7 What a response reveals

- The answer (`resendAfterSeconds`) and the minimum response time (800 ms) are the same whether a mail is sent or not.
  The no-send paths also run one argon2 hash, so CPU time is alike.
- A Desk code (`client: "desk"`) is sent only to a live account with a Desk role. Other addresses get the same answer and no mail.
- When the day budget is used up, the error is the same for every address (the check happens before the account lookup).
- Residual: if both providers are at their own quota, `EMAIL_QUOTA_EXHAUSTED` still comes from the send itself and then
  differs between an address with an account and one without. The budget stops sends well below that point (300 against
  300 plus 500), so this needs the budget to be set far too high.
- Residual: the 800 ms floor hides most timing differences but not all. A provider call slower than 800 ms is visible. The
  clean fix is to send in the background and answer at once (follow-up, section 8).

### 5.8 Logs and events

Refusals are logged as one JSON line with `event`, `reason`, a 12 character hash of the mailbox, and `country`. Never the
address, never the IP. Events are appended to `OtpAbuseEvent` with a reason code, the subject kind, the keyed hash of the
client address and a coarse country, and the daily `cleanup` job deletes them after 30 days.
Events: `otp.request_refused`, `otp.request_dropped`, `otp.client_blocked`, `otp.budget_exhausted`,
`otp.abuse_store_unavailable`. In Vercel logs, search for `"event":"otp.client_blocked"`.

## 6. Failure behaviour

`OTP_ABUSE_GUARD=off` in Vercel is the emergency switch. It turns off every layer except the per-address hour and day
limits and the throwaway-domain list, and needs a redeploy.

Every adapter fails open so a real person is never locked out by our own defence: missing SQL 082 tables, a DNS
failure, a Cloudflare failure and an unreadable Desk list all step aside and log one warning. The per-address limits, the
resend gap, the client counters in `RateLimitCounter` and the day budget keep working.
If `TRUST_PROXY_HOPS` is 0, client address limits and blocks are switched off (every caller would otherwise share one
bucket). Address, device and budget limits stay on.

## 7. How the client IP is derived on Vercel

`bootstrap.ts` builds Fastify with `trustProxy: trustHops(TRUST_PROXY_HOPS)`. With `1`, `req.ip` is the last entry of
`X-Forwarded-For`. Per Vercel's documentation, Vercel replaces `X-Forwarded-For` with the client address instead of
appending to what the client sent, and also sets `x-real-ip` and `x-vercel-forwarded-for`, so a spoofed header does not
reach the app. The country comes from `x-vercel-ip-country`.

Not verified by me: I could not call staging. The founder step is to log `req.ip` once on staging and confirm it is the
caller's address, as `docs/security/plan-v2-review.md` O-1 already asks. Until `TRUST_PROXY_HOPS=1` is set in Vercel
production, the client address layers do nothing.

## 8. Remaining gaps and follow-ups

1. Guardian approval mail (`POST /v1/guardian/requests`) sends to any address with only a per-address limit (a daily cap)
   and the route rule. It needs the same guard (shared limits, MX check, budget). Owner: the guardian module.
2. Desk sign-in (`desk_auth_repository.dart` `requestCode`) sends no `client` field. Passing `client: ClientKind.desk`
   lets the server send only to staff. Until then the Desk sign-in screen behaves like a normal sign-up request.
3. The mobile app and Flutter web should send `X-HM-App-Build: <version>+<build>`, `deviceId` in the code request, and on
   web a Turnstile token. The API already accepts all three. Without them the tighter no-build limits apply.
4. Play Integrity (Android) and Turnstile on web are the real proof that a request comes from our app. The build header is
   only a hint.
5. Send in the background (Vercel `waitUntil` or a queue) so timing cannot leak anything.
6. A Brevo webhook for hard bounces and spam complaints, and a suppression list checked before sending. None exists today.
   See `docs/runbooks/email-deliverability.md`.
7. Desk now has an Admin screen, Email and OTP usage (section 11), for refusal counts by reason, active blocks and the code
   budget. Still missing: a view by country and an editor for the disposable list. Data is in `OtpAbuseEvent` and `OtpAbuseBlock`.
8. A distributed attacker with many addresses and many ranges can still spend the 240 sign-up sends a day. The budget
   limits the damage to the sign-up path; password reset, guardian and Desk keep their reserved 60. Google sign-in and
   passkeys are not affected.
9. Gmail SMTP fallback sends from the Gmail address, which hurts the brand and counts against the Gmail quota. Keep the
   budget at or below the Brevo quota so the fallback is rare.

## 9. Founder checklist

1. Run `infra/supabase/sql/082_otp_abuse.sql` in staging, then production (after a fresh backup, as always). Its last
   query must show `tables 2, tables_without_rls 0, client_grants 0`. Run it before deploying the API.
1a. Run `infra/supabase/sql/083_email_send_log.sql` after 082 (before deploying; last query `tables 1, tables_without_rls 0,
   client_grants 0`) if you want the Desk usage screen to fill in. Mail works without it.
2. Vercel (API project), staging first: `TRUST_PROXY_HOPS=1`. Optional: `OTP_DAILY_BUDGET` (default 300, keep it at or below
   the Brevo daily limit), `TURNSTILE_SECRET`, `OTP_REQUIRE_CHALLENGE` (leave `false`).
3. After deploy, request a code twice in a row from one phone. The second must answer 429 with a wait of about a minute.
4. Check one request's logged client address on staging (O-1).
5. Optional now, needed before `OTP_REQUIRE_CHALLENGE`: create a Turnstile site in Cloudflare (free), hand the site key to the
   web owner and put the secret key in `TURNSTILE_SECRET`.

## 10. Tests

- `packages/domain/test/modules/otp-abuse.spec.ts`: folding, IP keys, back-off, limits, address shape, domain lists.
- `packages/domain/test/modules/auth.otp-abuse.spec.ts`: each layer end to end on a fake clock, blocks and back-off, the
  stall case, response parity, Desk-only sends, budget split, logs without personal data, no geo refusal.
- `apps/api/test/otp-abuse.spec.ts`: MX classification, Turnstile, fail-open store, Desk list, wiring.
- The Postgres queries (`sendOutcomesFromIp`, the block store and the budget) are exercised only against a real database.
  Docker was not available when this was written, so `pnpm test:integration` was not run for them.

## 11. Email and OTP usage (Desk, Admin)

Desk, Admin group, "Email and OTP usage" (`GET /v1/desk/admin/email-usage`, role ADMIN, `Cache-Control: private, no-store`).
It exists so the founder can see that the Brevo (300 a day) and Gmail SMTP (500 a day) quotas and the abuse limits work.

- **Where it comes from.** `httpPlainMailer` in `apps/api/src/platform/mailer.ts` is the single place every message is sent
  from (codes, guardian, receipts, institution invites). For each attempt it appends one row to `EmailSendLog`
  (SQL 083): time, provider (`brevo`, `smtp`, `resend`, or `none` when nothing could be tried), purpose, outcome (`sent`,
  `failed`, `quota_exhausted`, `skipped`), a short error code and a 12-character keyed hash of the mailbox. Never the
  address, the code or any message text. A provider with no key is `skipped` with `not_configured`. The write is best
  effort: a missing table never stops mail. The daily `cleanup` job deletes rows after 30 days.
- **What it shows.** Today (India day) and the last 7 days per provider; quota used (the quota gate's own counter in
  `EmailSendCount`), remaining, percent used with amber from 80% and red at 100%; a split by purpose; refused requests by
  reason, active blocks, throwaway-domain refusals, the code budget against `OTP_DAILY_BUDGET` and the sign-up stop at 80%;
  the last 20 failures (error codes only); and whether each provider is configured, as a yes or no.
- **Before SQL 083 is run** the screen says "Recording starts after SQL 083 is run". The quota bars still work because they
  read `EmailSendCount`.
- The old Docker-era worker (`apps/worker`, `email.otp`) is not part of the production path (CLAUDE.md section 3) and does not
  record here.
