# Receive and send mail as @heymey.app (Cloudflare Email Routing + Gmail)

Goal: people write to `support@heymey.app` (or `hello@`, `grievance@` ...), the mail lands in one free Gmail inbox, and
you answer from Gmail **as that address**. Nothing here is automatic: it is dashboard work in Cloudflare, Gmail and
Brevo. The app already uses these addresses (Reply-To `support@heymey.app`, grievance and DMARC addresses on the legal
pages and in the DNS plan), so they must exist before launch. See also
[email-deliverability.md](email-deliverability.md) for SPF, DKIM and DMARC.

## 1. Pick the addresses (one Gmail inbox receives all of them)

| Address | Used for | Notes |
| --- | --- | --- |
| `support@heymey.app` | Reply-To on every system mail, help requests | Must be read daily. |
| `hello@heymey.app` or `contact@heymey.app` | Website contact, press, partners | Pick one for the site and forward the other. |
| `grievance@heymey.app` | DPDP grievance officer (legal pages) | Legally expected to be answered; keep a label and a reminder. |
| `privacy@heymey.app` | Data requests, deletion questions | Optional but common. |
| `billing@heymey.app` | Payment and refund questions | Optional until real payments start. |
| `ops@heymey.app` | Desk and ops team | Already referenced in docs. |
| `dmarc@heymey.app` | DMARC aggregate reports (`rua=`) | Reports arrive daily; make a Gmail filter that labels and skips the inbox. |
| `notifications@heymey.app` | Sending only (OTP, receipts) | Forward it to support so a reply is not lost. |

Do not turn on a catch-all: it fills the inbox with spam addressed to random names.

## 2. Cloudflare Email Routing (receiving)

Needs the domain's DNS on Cloudflare (change the nameservers at the registrar if it is not yet there).

1. Cloudflare dashboard, `heymey.app`, **Email**, **Email Routing**, **Get started**.
2. Add the destination address (your Gmail, for example `heymeyapp@gmail.com`) and click the verification link Cloudflare mails to it.
3. **Routing rules**, **Create address**: custom address `support`, action *Send to an email*, destination the Gmail. Repeat for every address in the table.
4. Let Cloudflare add its records when it offers to. It adds three MX records (`route1/2/3.mx.cloudflare.net`) and an SPF TXT.
5. **One SPF record only.** If a Brevo SPF record already exists, do not keep two. Merge into one TXT on `heymey.app`:
   `v=spf1 include:_spf.mx.cloudflare.net include:spf.brevo.com ~all`
6. If old MX records from another provider exist, Cloudflare asks to remove them. Remove them, otherwise mail goes to two places.
7. Keep the Vercel records for the website and app as they are (set them to *DNS only* if Vercel asks for it).
8. Test: send a mail from any other account to `support@heymey.app`. It should reach Gmail within a minute (check Spam once).

## 3. Gmail "Send mail as" (replying as support@heymey.app)

Use Brevo's SMTP relay, not Gmail's own servers. Mail sent through Gmail's servers for `heymey.app` is signed for
`gmail.com`, fails DMARC alignment once DMARC is `quarantine`, and lands in spam. Brevo already signs `heymey.app`.

1. Brevo: **Senders, Domains and IPs**: `heymey.app` is Authenticated. Add `support@heymey.app` as a sender.
2. Brevo: **SMTP & API**, **SMTP**: note the SMTP login and create an SMTP key (not the API key).
3. Gmail: **Settings** (gear), **See all settings**, **Accounts and Import**, **Send mail as**, **Add another email address**.
4. Name: `HeyMey Support`. Address: `support@heymey.app`. Keep *Treat as an alias* ticked.
5. SMTP server `smtp-relay.brevo.com`, port `587`, your Brevo SMTP login and key, **TLS**.
6. Gmail sends a confirmation code to `support@heymey.app`. It arrives through Cloudflare into the same inbox. Enter it.
7. In **Send mail as**, tick *Reply from the same address the message was sent to*.
8. Repeat steps 3 to 7 for `hello@`, `grievance@` and any other address you answer from.
9. Test: send from Gmail as `support@heymey.app` to a mail-tester.com address and a normal inbox. Aim for 9/10 or better.

Brevo counts these replies in the same 300 mails a day as the OTP codes. A few human replies a day are fine. The Desk page
**Email and OTP usage** shows the app's own use.

## 4. After it works

- Gmail filter: `to:dmarc@heymey.app` -> apply label *DMARC*, skip inbox.
- Gmail filter: `to:grievance@heymey.app` -> label *Grievance*, star, never spam.
- Turn on 2-step verification for the Gmail account and keep the recovery phone and email current. This inbox is the
  password-reset path for the whole company.
- Add `support@` and `grievance@` to the footer and legal pages only after step 2.8 passes.
