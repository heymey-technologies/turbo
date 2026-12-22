# Email deliverability (OTP and transactional mail)

The current, fuller checklist (DNS, DMARC ramp-up, testing, monitoring, bounces) is
[runbooks/email-deliverability.md](runbooks/email-deliverability.md). Abuse limits that protect the sender reputation are in
[security/otp-abuse.md](security/otp-abuse.md).

Sign-in codes land in spam when the sending domain cannot prove it sent the mail. This page lists what the founder
sets up for `heymey.app` and what the code already does. Code: `apps/api/src/platform/mailer.ts` and
`apps/api/src/platform/mail-builder.ts`; template: `packages/domain/src/modules/auth/domain/otp-email.ts`.

## What the code does

- Tries Brevo first (`EMAIL_PROVIDER=brevo`), sent from `EMAIL_FROM` (`notifications@heymey.app`). If Brevo errors or
  its daily limit is used up, it falls back once to Gmail SMTP (`EMAIL_FALLBACK_PROVIDER=smtp`). The first provider
  that accepts the message ends the chain, so a message is never sent twice. The log says which provider sent it
  and never contains the address or the code.
- Gmail SMTP sends From the Gmail account (`SMTP_FROM`, else `SMTP_USER`). It never claims `heymey.app`, because
  Gmail cannot sign for that domain.
- One From name ("HeyMey"), Reply-To `support@heymey.app`, Message-ID on the sender's own domain.
- Multipart: plain text plus clean HTML. No links, images, tracking pixels or hidden text. Subject:
  `Your HeyMey code` (the same for every purpose). The first line of both parts is `Your HeyMey code is 123456.`, then the
  expiry (10 minutes) and a did-not-ask line. The mail carries `Auto-Submitted: auto-generated`.
- No List-Unsubscribe header: this is a one-time security mail the user just asked for.

## DNS records to add for heymey.app

Use the exact values Brevo shows under Senders, Domains and IPs, Domains. The shapes below are what to expect.

1. Authenticate the domain in Brevo: add the domain `heymey.app`, then add the records Brevo lists.
   - Brevo code: a TXT record on `heymey.app` of the form `brevo-code:<value>`.
   - DKIM: a TXT or CNAME record Brevo gives (for example host `brevo1._domainkey`, plus `brevo2._domainkey` if shown).
   - Return-path / DMARC helper records, if Brevo lists them. Add every row it shows.
2. SPF: one TXT record on `heymey.app`. Only one SPF record may exist; merge the includes.
   - Brevo only: `v=spf1 include:spf.brevo.com ~all`
   - Brevo and Google Workspace: `v=spf1 include:spf.brevo.com include:_spf.google.com ~all`
   - Consumer Gmail (`heymeyapp@gmail.com`) does not use your SPF; see the Gmail section below.
3. DMARC: TXT on `_dmarc.heymey.app`. Ramp up slowly:
   - Week 1 to 2: `v=DMARC1; p=none; rua=mailto:dmarc@heymey.app; adkim=r; aspf=r`
   - After reports show Brevo passing: `v=DMARC1; p=quarantine; pct=25; rua=mailto:dmarc@heymey.app`
   - Then raise `pct` to 50, then 100. Move to `p=reject` only after a clean month.
   - The `rua` mailbox must exist and be able to receive. Use any inbox you read.
4. MX: heymey.app needs working MX records so replies to `support@heymey.app` arrive (Google Workspace, Zoho, or
   Cloudflare Email Routing to a Gmail inbox). A From domain that cannot receive mail looks suspicious.
5. Optional: PTR and BIMI are not needed at this volume.

## Verify in Brevo

1. Senders, Domains and IPs, Domains: `heymey.app` shows Authenticated (green) for both DKIM and the Brevo code.
2. Senders: add `notifications@heymey.app` and confirm it. The sender must be on the authenticated domain.
3. Transactional, Settings: make sure click tracking and open tracking are off for transactional mail.
4. Transactional, Logs: send a test and confirm status Delivered, not Soft bounce or Blocked.
5. Do not use a shared Brevo IP warm-up as an excuse to send bulk mail; keep the volume to OTPs and receipts.

## Mail-tester steps

1. Open mail-tester.com and copy the one-time address it shows.
2. In staging, request a sign-in code to that address (or use the Brevo test send with the same subject and body).
3. Click "Then check your score". Aim for 9/10 or better.
4. Fix in this order: SPF fail, DKIM fail, DMARC missing, domain on a blocklist, then content points.
5. Repeat once for the Gmail SMTP fallback, and expect a lower score (see below).
6. Also send to a fresh Gmail and an Outlook mailbox and open "Show original" in Gmail: SPF, DKIM and DMARC should
   all say PASS with `heymey.app` as the domain.

## Why Gmail SMTP lands in spam

- Gmail signs mail with DKIM for `gmail.com` only. If the From address says `notifications@heymey.app` but the mail is
  signed by gmail.com and sent from Google servers, DMARC for heymey.app fails (SPF and DKIM do not align). Receivers
  then spam or reject it, and with `p=quarantine` it is certain.
- So the code sends Gmail mail From the Gmail address. That passes DMARC for gmail.com but looks unfamiliar next to
  the HeyMey brand, so it scores lower and is the fallback only.
- To make Gmail SMTP send as `notifications@heymey.app` properly you need Google Workspace on heymey.app (the domain is
  then signed with your own DKIM key), or a Gmail "Send mail as" alias verified for that address, plus
  `include:_spf.google.com` in SPF and Google DKIM turned on in the Workspace admin console. Then set `SMTP_FROM`
  to that address. A free Gmail account cannot sign DKIM for your domain, so the alias route alone only helps SPF.
- Gmail also caps free accounts at 500 recipients a day, and Google may pause SMTP for automated sending.

## Founder checklist

1. Add the Brevo domain records, SPF, DMARC (`p=none`) at the DNS host for heymey.app.
2. Confirm Authenticated in Brevo and the sender `notifications@heymey.app`.
3. Make sure `support@heymey.app` and the DMARC `rua` inbox receive mail.
4. Turn off tracking for transactional mail in Brevo.
5. Run mail-tester and one Gmail "Show original" check; share the score with Kural.
6. After two weeks of clean DMARC reports, move DMARC to `quarantine` with `pct=25`, then ramp up.
7. Optional: set up Google Workspace on heymey.app so the SMTP fallback can send From heymey.app, then set
   `SMTP_FROM`.
8. In Vercel, `EMAIL_FROM=notifications@heymey.app`, `EMAIL_FROM_NAME=HeyMey`, `BREVO_API_KEY` and the SMTP
   settings are set; never put them in the repo.
