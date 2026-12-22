export type InviteRole = "INSTITUTION_ADMIN" | "MENTOR";

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

const ROLE_COPY: Record<InviteRole, { title: string; lead: string; steps: string[] }> = {
  INSTITUTION_ADMIN: {
    title: "administrator",
    lead: "You can set up batches, share batch codes with your learners and see progress that learners have chosen to share.",
    steps: [
      "Open the set-up link below and sign in with this email address. We send a 6-digit code to this inbox, no password to create.",
      "Create a batch for each group and the exam it prepares for. Each batch gets its own invite code.",
      "Give the code to your learners. A learner joins only after reading what is shared and agreeing, and can leave at any time.",
    ],
  },
  MENTOR: {
    title: "mentor",
    lead: "You will be linked to this institution as a teacher or mentor.",
    steps: [
      "Open the set-up link below and sign in with this email address. We send a 6-digit code to this inbox, no password to create.",
      "Your institution administrator adds you to the right batches.",
      "You see only what learners have chosen to share, and only while they stay in the batch.",
    ],
  },
};

/**
 * The invitation email: a warm HTML version and a plain-text twin. No tracking pixels, no images that must load, no
 * invented contact details. The link carries a single-use token that expires.
 */
export function composeInviteEmail(a: { institutionName: string; contactName: string | null; role: InviteRole; link: string; expiresAt: Date }): {
  subject: string;
  text: string;
  html: string;
} {
  const copy = ROLE_COPY[a.role];
  const greeting = a.contactName?.trim() ? `Hello ${a.contactName.trim()},` : "Hello,";
  const until = a.expiresAt.toLocaleDateString("en-IN", { day: "numeric", month: "long", year: "numeric", timeZone: "Asia/Kolkata" });
  const subject = `Set up ${a.institutionName} on HeyMey`;
  const text = [
    greeting,
    "",
    `HeyMey Technologies has invited you to be an ${copy.title} for ${a.institutionName} on HeyMey, the study app for Indian exams.`,
    copy.lead,
    "",
    "What happens next",
    ...copy.steps.map((s, i) => `${i + 1}. ${s}`),
    "",
    `Your set-up link (works once, valid until ${until}):`,
    a.link,
    "",
    "If you were not expecting this, you can ignore this email. Nothing happens until the link is used, and it stops working by itself.",
    "If the link has expired or you need a new one, reply to this email and we will send another.",
    "",
    "HeyMey Technologies",
  ].join("\n");

  const steps = copy.steps
    .map(
      (s, i) =>
        `<tr><td valign="top" style="padding:0 14px 14px 0;width:28px"><div style="width:28px;height:28px;border-radius:14px;background:#FFE8CC;color:#8A4B08;font:700 14px/28px Nunito,Arial,sans-serif;text-align:center">${i + 1}</div></td><td style="padding:3px 0 14px;font:400 15px/1.55 Nunito,Arial,sans-serif;color:#3B2F26">${esc(s)}</td></tr>`,
    )
    .join("");
  const html = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${esc(subject)}</title></head>
<body style="margin:0;padding:0;background:#FBF6EE">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#FBF6EE"><tr><td align="center" style="padding:32px 16px">
<table role="presentation" width="560" cellpadding="0" cellspacing="0" style="max-width:560px;width:100%;background:#FFFFFF;border-radius:20px;border:1px solid #EFE3D2">
<tr><td style="padding:32px 36px 8px;font:800 20px/1 Nunito,Arial,sans-serif;color:#C2570C">HeyMey</td></tr>
<tr><td style="padding:8px 36px 0;font:800 26px/1.25 Nunito,Arial,sans-serif;color:#2B2118">Set up ${esc(a.institutionName)}</td></tr>
<tr><td style="padding:16px 36px 0;font:400 15px/1.6 Nunito,Arial,sans-serif;color:#3B2F26">${esc(greeting)}<br><br>HeyMey Technologies has invited you to be an ${esc(copy.title)} for <strong>${esc(a.institutionName)}</strong> on HeyMey. ${esc(copy.lead)}</td></tr>
<tr><td style="padding:24px 36px 0"><table role="presentation" cellpadding="0" cellspacing="0"><tr><td style="font:800 13px/1 Nunito,Arial,sans-serif;letter-spacing:.06em;text-transform:uppercase;color:#8A7A68;padding-bottom:14px">What happens next</td></tr></table>
<table role="presentation" cellpadding="0" cellspacing="0" width="100%">${steps}</table></td></tr>
<tr><td style="padding:8px 36px 0"><a href="${esc(a.link)}" style="display:inline-block;background:#C2570C;color:#FFFFFF;text-decoration:none;font:800 16px/1 Nunito,Arial,sans-serif;padding:16px 28px;border-radius:14px">Set up your access</a></td></tr>
<tr><td style="padding:14px 36px 0;font:400 13px/1.55 Nunito,Arial,sans-serif;color:#6B5B4B">The link works once and is valid until ${esc(until)}. If the button does not open, copy this address into your browser:<br><span style="word-break:break-all;color:#3B2F26">${esc(a.link)}</span></td></tr>
<tr><td style="padding:24px 36px 32px;font:400 13px/1.55 Nunito,Arial,sans-serif;color:#6B5B4B;border-top:1px solid #EFE3D2">If you were not expecting this, ignore this email. Nothing happens until the link is used, and it stops working by itself. Need a new link? Reply to this email.<br><br>HeyMey Technologies</td></tr>
</table></td></tr></table></body></html>`;
  return { subject, text, html };
}
