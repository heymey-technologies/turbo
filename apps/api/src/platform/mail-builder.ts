import { randomUUID } from "node:crypto";

/**
 * Pure builders for the outgoing message of each provider, so From, Reply-To, headers and Message-ID are decided in one
 * place and can be unit tested. See docs/EMAIL_DELIVERABILITY.md for the DNS records these rely on.
 *
 * Rules that keep OTP mail out of spam:
 * - The From address matches the domain that signs the mail. Brevo and Resend sign for heymey.app, so they send from
 *   EMAIL_FROM. Gmail SMTP only signs for gmail.com, so it must send from the Gmail account (or a verified Send-as alias),
 *   never from a heymey.app address it cannot sign for.
 * - One From name everywhere, a real Reply-To, a Message-ID on the sender's own domain (SMTP; Brevo and Resend assign their
 *   own), Auto-Submitted, no tracking, no links, no images. Brevo's transactional endpoint is used, never a campaign.
 */
export const REPLY_TO = "support@heymey.app";

export interface MailMessage {
  to: string;
  subject: string;
  text: string;
  html?: string;
}

export interface MailFromEnv {
  EMAIL_FROM: string;
  EMAIL_FROM_NAME: string;
  SMTP_USER?: string | undefined;
  SMTP_FROM?: string | undefined;
}

/** Strips CR/LF so a header value can never be split into a second header. */
const oneLine = (s: string) => s.replace(/[\r\n]+/g, " ").trim();

export const domainOf = (address: string): string => address.split("@")[1]?.toLowerCase() || "heymey.app";

/** Gmail sends as the signed-in account or a verified alias, so SMTP uses SMTP_FROM, else SMTP_USER. */
export const smtpFromAddress = (env: MailFromEnv): string => env.SMTP_FROM ?? env.SMTP_USER ?? env.EMAIL_FROM;

/**
 * "Auto-Submitted: auto-generated" tells mail systems this is a machine-sent transactional message (RFC 3834), so they do
 * not send auto-replies to it and do not treat it as a person-to-person mail. No List-Unsubscribe: it is a one-time
 * security mail the person just asked for, not a mailing list.
 */
const headers = () => ({ "Auto-Submitted": "auto-generated", "X-Auto-Response-Suppress": "OOF, AutoReply" });

export function buildSmtpMail(env: MailFromEnv, m: MailMessage, id: string = randomUUID()) {
  const from = smtpFromAddress(env);
  return {
    from: { name: oneLine(env.EMAIL_FROM_NAME), address: from },
    replyTo: REPLY_TO,
    to: m.to,
    subject: oneLine(m.subject),
    text: m.text,
    ...(m.html ? { html: m.html } : {}),
    messageId: `<${id}@${domainOf(from)}>`,
    headers: headers(),
  };
}

export function buildBrevoPayload(env: MailFromEnv, m: MailMessage) {
  return {
    sender: { email: env.EMAIL_FROM, name: oneLine(env.EMAIL_FROM_NAME) },
    replyTo: { email: REPLY_TO, name: oneLine(env.EMAIL_FROM_NAME) },
    to: [{ email: m.to }],
    subject: oneLine(m.subject),
    textContent: m.text,
    ...(m.html ? { htmlContent: m.html } : {}),
    headers: headers(),
  };
}

export function buildResendPayload(env: MailFromEnv, m: MailMessage) {
  return {
    from: `${oneLine(env.EMAIL_FROM_NAME)} <${env.EMAIL_FROM}>`,
    reply_to: REPLY_TO,
    to: [m.to],
    subject: oneLine(m.subject),
    text: m.text,
    ...(m.html ? { html: m.html } : {}),
    headers: headers(),
  };
}
