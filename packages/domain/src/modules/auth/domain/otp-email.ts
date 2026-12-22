/**
 * The one-time-code email, as plain text and as HTML. Written to reach the inbox, not the spam folder (docs/runbooks/email-deliverability.md):
 * a fixed subject, the code in both parts, no links, no images, no tracking pixels, no hidden text and no
 * promotional words. The look is table markup with inline styles (Gmail, Outlook and Apple Mail) in the HeyMey palette.
 * Section 38 step 2 still holds.
 */
export type OtpPurpose = "login" | "delete_account" | "guardian_action" | "password_reset";

export interface OtpEmail {
  subject: string;
  text: string;
  html: string;
}

export const OTP_EXPIRY_MINUTES = 10;

/** The same subject for every code, so filters and sender reputation see one consistent message. */
export const OTP_SUBJECT = "Your HeyMey code";

const REASON: Record<OtpPurpose, string> = {
  login: "Use it to sign in to HeyMey.",
  delete_account: "It confirms deleting your HeyMey account.",
  password_reset: "Use it to set a new password for your HeyMey account.",
  guardian_action: "It confirms an action on the HeyMey account of the young person you look after, such as deleting it.",
};

const IGNORE = "Did you not ask for this? Ignore this email and nothing changes on your account.";
const NEVER = "Never share this code with anyone, including people who say they work at HeyMey.";

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

export function composeOtpEmail(purpose: OtpPurpose, code: string): OtpEmail {
  const reason = REASON[purpose];
  const expiry = `It expires in ${OTP_EXPIRY_MINUTES} minutes.`;
  const text = [`Your HeyMey code is ${code}.`, "", `${reason} ${expiry}`, "", IGNORE, NEVER, "", "HeyMey Technologies"].join("\n");

  const font = "'Segoe UI',Helvetica,Arial,sans-serif";
  const html = `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="light">
<meta name="supported-color-schemes" content="light">
<title>${OTP_SUBJECT}</title>
</head>
<body style="margin:0;padding:0;background-color:#f7f1ea;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background-color:#f7f1ea;">
<tr><td align="center" style="padding:32px 16px;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:480px;">
    <tr><td align="center" style="padding:0 0 20px 0;font-family:Georgia,'Times New Roman',serif;font-size:28px;line-height:32px;color:#2b1d17;">Hey<span style="font-style:italic;color:#c97258;">Mey</span></td></tr>
    <tr><td style="background-color:#ffffff;border:1px solid #eadfd3;border-radius:20px;padding:36px 28px;font-family:${font};">
      <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
        <tr><td align="center" style="font-family:${font};font-size:13px;line-height:18px;letter-spacing:1.6px;text-transform:uppercase;color:#a0705e;font-weight:600;padding-bottom:10px;">Your one-time code</td></tr>
        <tr><td align="center" style="font-family:${font};font-size:15px;line-height:23px;color:#5a4a42;padding-bottom:24px;">${esc(reason)}</td></tr>
        <tr><td align="center" style="padding-bottom:24px;">
          <table role="presentation" cellpadding="0" cellspacing="0" border="0"><tr>
            <td align="center" style="background-color:#fbf3ec;border:1px solid #f0d9cb;border-radius:14px;padding:16px 20px 16px 28px;font-family:Consolas,'SF Mono','Courier New',monospace;font-size:36px;line-height:42px;font-weight:700;letter-spacing:8px;color:#2b1d17;">${esc(code)}</td>
          </tr></table>
        </td></tr>
        <tr><td align="center" style="font-family:${font};font-size:14px;line-height:21px;color:#5a4a42;padding-bottom:20px;">Expires in <strong style="color:#2b1d17;">${OTP_EXPIRY_MINUTES} minutes</strong>.</td></tr>
        <tr><td style="border-top:1px solid #f0e6dc;padding-top:20px;font-family:${font};font-size:13px;line-height:20px;color:#7a6a62;">${esc(NEVER)}<br><br>${esc(IGNORE)}</td></tr>
      </table>
    </td></tr>
    <tr><td align="center" style="padding:20px 8px 0 8px;font-family:${font};font-size:12px;line-height:18px;color:#a39289;">HeyMey Technologies<br>You are getting this because someone entered your email on HeyMey.</td></tr>
  </table>
</td></tr>
</table>
</body>
</html>
`;
  return { subject: OTP_SUBJECT, text, html };
}
