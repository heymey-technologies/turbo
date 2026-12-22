# Email deliverability: getting sign-in codes into the inbox

Who does this: the founder (DNS and provider dashboards). Kaaval reviewed the code side.
Nothing in this file says DNS is already set up. Every record below is a to-do until you have checked it with the tests
in section 6. The older `docs/EMAIL_DELIVERABILITY.md` lists the same records for Brevo; `docs/runbooks/email-setup.md`
describes Amazon SES, which is not what the code uses today (Brevo first, Gmail SMTP second). This page is the current one.

## 1. What the code sends

One message type matters: the sign-in code. Source: `packages/domain/src/modules/auth/domain/otp-email.ts` (template) and
`apps/api/src/platform/mail-builder.ts` (headers).

- Subject: `Your HeyMey code`, the same for every purpose. The code is not in the subject.
- Text part first line: `Your HeyMey code is 482913.` The HTML part opens with the same sentence. Both parts are short,
  with no links, no images, no tracking pixel, no hidden text, no styles block and no promotional words. A test fails if
  any of these appear.
- From: `HeyMey <notifications@heymey.app>` (Brevo, Resend). Gmail SMTP sends from the Gmail account instead, because
  Gmail cannot sign for `heymey.app` (section 5).
- Reply-To: `support@heymey.app`.
- Headers: `Auto-Submitted: auto-generated` and `X-Auto-Response-Suppress: OOF, AutoReply`. No `List-Unsubscribe`
  (a one-time security message the person just asked for), no `Precedence: bulk`.
- Message-ID: set by us on the sender's own domain for SMTP. Brevo and Resend assign their own, which is fine.
- Brevo endpoint: `POST https://api.brevo.com/v3/smtp/email`, the transactional API. Never a marketing campaign.
- Volume is capped by the code: sign-up codes stop at 240 a day, with the rest kept for reset, guardian and Desk codes
  (`OTP_DAILY_BUDGET`, default 300). See `docs/security/otp-abuse.md`.

What I could not check from the repo: whether Brevo's account-level link and open tracking is off for transactional mail.
The API payload has no per-message switch for it that I can confirm, so it is a dashboard step (section 2, item 6).

## 2. Brevo checklist

1. Senders, Domains and IPs, Domains: add `heymey.app`. Brevo shows the records to publish. Copy them exactly.
2. Wait until Brevo marks the domain Authenticated for both the Brevo code and DKIM.
3. Senders: add `notifications@heymey.app` and confirm it. The sender must sit on the authenticated domain.
4. Plan: the free plan sends 300 emails a day from a shared IP pool. Shared pools are fine for this volume, but a bad
   neighbour can hurt you. If sign-in codes still land in spam after sections 3 and 4 are done, ask Brevo about a dedicated
   IP only when you send more than about 1,000 a day; below that a dedicated IP has no history and does worse.
5. Transactional, Logs: send a test and confirm status Delivered, not Soft bounce, Blocked or Deferred.
6. Transactional, Settings (name varies by Brevo version): turn off click tracking and open tracking for transactional
   mail. A rewritten link or a tracking pixel makes a one-line code email look like marketing. There are no links in our
   mail, but the setting should be off anyway. Confirm in the dashboard; I could not.
7. Brevo's own blocklist: Brevo stops sending to an address after a hard bounce or a spam complaint. Look at
   Contacts, Blocklist from time to time.

## 3. DNS records for heymey.app

All at the DNS host for `heymey.app` (Cloudflare per the earlier plan). Mail records must be DNS only, not proxied.

| Record | Name | Value | Notes |
| --- | --- | --- | --- |
| Brevo code | `@` | TXT `brevo-code:<value Brevo shows>` | Proves you own the domain |
| DKIM | `brevo1._domainkey` (and `brevo2` if shown) | The CNAME or TXT Brevo shows | Brevo signs mail as `heymey.app` |
| SPF | `@` | TXT, one record only (below) | A second SPF record breaks both |
| DMARC | `_dmarc` | TXT (below) | Start at `p=none` |
| MX | `@` | Real mail receiver | Replies to `support@heymey.app` must arrive; a From domain that cannot receive mail looks suspicious |

SPF, pick the line that matches what you actually use:

- Brevo only: `v=spf1 include:spf.brevo.com ~all`
- Brevo and Google Workspace: `v=spf1 include:spf.brevo.com include:_spf.google.com ~all`
- Add `include:_spf.mx.cloudflare.net` too if you receive through Cloudflare Email Routing and also send from that setup.
- Consumer Gmail (`heymeyapp@gmail.com`) does not use your SPF at all (section 5).

DKIM: Brevo gives the Brevo key. Google gives its own key only if you use Google Workspace on `heymey.app` (Admin console,
Apps, Gmail, Authenticate email, generate a 2048-bit key, publish the TXT record at `google._domainkey`, then Start
authentication). Free Gmail cannot sign for your domain.

DMARC, in this order, a few weeks apart:

1. `v=DMARC1; p=none; rua=mailto:dmarc@heymey.app; adkim=r; aspf=r`. Create the `dmarc@heymey.app` mailbox first
   (Cloudflare Email Routing to a Gmail inbox is enough). Read the daily reports or send them to a free report reader.
2. When reports show Brevo mail passing SPF or DKIM aligned with `heymey.app` for two weeks:
   `v=DMARC1; p=quarantine; pct=25; rua=mailto:dmarc@heymey.app`, then `pct=50`, then `pct=100`.
3. `p=reject` only after a clean month at `quarantine`. Do not skip step 1: a wrong record at `quarantine` sends your own
   real mail to spam.

Dedicated sending subdomain (optional, recommended once volume grows): send codes from `mail.heymey.app` or
`auth.heymey.app` and keep the root domain for people. A newsletter or a spam complaint then cannot damage code delivery.
It needs its own Brevo domain, DKIM and SPF record, and `EMAIL_FROM=notifications@auth.heymey.app`. Do not move marketing mail
onto the same subdomain as sign-in codes.

BIMI (a logo in the inbox) is optional and needs DMARC at `quarantine` or `reject`, a verified mark certificate (paid),
and an SVG logo. Skip it until everything else is green.

## 4. Warm-up and volume

- A new domain has no reputation. Start with real sign-ins only, a few dozen a day, and let it grow. Do not send test mail
  to hundreds of addresses to "warm up".
- Never send to purchased or guessed lists. Bounces above about 2 percent, or spam complaints above about 0.1 percent,
  are what get a sender flagged.
- The abuse limits in `docs/security/otp-abuse.md` matter for reputation as much as for the quota: every code mailed to a
  stranger is a possible complaint.
- Keep codes short-lived and few: one code per request, 3 an hour per address. Do not add a "send again" button that
  mails faster than the 60 s gap.

## 5. The Gmail SMTP fallback

Gmail signs with `gmail.com` only. If the From said `notifications@heymey.app` while Google signed it, DMARC would fail
and receivers would spam or reject it. So the code sends fallback mail From the Gmail account. That passes DMARC for
`gmail.com` but looks unfamiliar and scores lower. Treat it as an emergency path. To send as `notifications@heymey.app` from
Google you need Google Workspace on the domain, with its own DKIM key and `include:_spf.google.com` in SPF, then set
`SMTP_FROM` to that address. A free Gmail "Send mail as" alias fixes SPF only.
Gmail also limits free accounts to about 500 recipients a day and can pause SMTP for automated sending.

## 6. How to test

1. Mail Tester (mail-tester.com): copy the address it shows, request a sign-in code to it from staging, then press
   "Then check your score". Aim for 9 out of 10 or better. Fix in this order: SPF fail, DKIM fail, DMARC missing, domain on
   a blocklist, then content points. Mail Tester allows a few free tests a day. Repeat once for the Gmail fallback and
   expect a lower score.
2. Gmail "Show original" on a real inbox: SPF PASS, DKIM PASS and DMARC PASS, each naming `heymey.app`.
3. Send one to a fresh Outlook.com and a Yahoo address. Check spam folders, and check Gmail's "Promotions" tab too.
4. Google Postmaster Tools (postmaster.google.com): add `heymey.app` and verify with a DNS TXT record. It shows spam rate,
   domain and IP reputation, and authentication. It needs a few hundred messages a day to Gmail users before it shows
   data, so it will be empty at first. Check it weekly once it fills.
5. Microsoft SNDS and Smart Network Data Services work only with a dedicated IP, so skip them on the shared Brevo pool.
6. MXToolbox (mxtoolbox.com): check SPF, DKIM (selector `brevo1`), DMARC and blocklists for `heymey.app`.

## 7. Bounces and complaints

Today the code does nothing with bounces or complaints. Brevo itself stops sending to a hard-bounced or complaining
address for transactional mail. Our code has no Brevo webhook endpoint and no suppression list.

Recommended follow-up (a bolt for the backend owner): a signed webhook route that Brevo calls for `hard_bounce`, `spam`,
`blocked` and `invalid` events, a small suppression table, and a check before sending. Until then, once a week:

1. Brevo, Transactional, Logs: filter by Hard bounce, Blocked and Spam. Note repeat addresses.
2. Brevo, Contacts, Blocklist: confirm those addresses are listed.
3. If one domain keeps bouncing, add it to Setting `auth.extra_disposable_domains` (a JSON list of domains).

## 8. Monitoring checklist

Daily for the first two weeks, then weekly:

- Brevo daily count against 300, and the Gmail fallback count against 500. A fallback send means Brevo failed or hit its
  limit; find out why.
- Vercel logs: count `"event":"otp.client_blocked"` and `"event":"otp.budget_exhausted"`. A day with budget exhausted
  means either an attack or real growth; read the `reason` and `country` fields on `otp.request_refused` to tell.
- Brevo logs: hard bounce rate under 2 percent, complaints under 0.1 percent, nothing stuck Deferred.
- DMARC reports (`dmarc@heymey.app`): every sending source is known to you. An unknown source is someone spoofing the domain.
- Google Postmaster Tools: spam rate under 0.1 percent, domain reputation High or Medium.
- Mail Tester once a month, and after any change to DNS, template or provider.
- Real users: ask support how many people said "the code did not arrive". That number is the real metric.

## 9. If codes still land in spam

In order: DMARC is still `p=none` and SPF or DKIM does not align (fix records); you are sending from the Gmail fallback
(check the log line `mailer: sent via smtp`); the sender is on a blocklist (MXToolbox); a complaint spike (check Brevo
logs, tighten limits); the receiver is a corporate or college filter that blocks new domains (ask the person to allow
`notifications@heymey.app`, and tell them the sender name is HeyMey). Codes also go to spam more for brand-new sender
addresses, which fades as normal mail builds history.
