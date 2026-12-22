export const GUARDIAN_POLICY = {
  /** A pending request is erased after this many days. */
  requestTtlDays: 7,
  maxCodeAttempts: 5,
  /** At most this many approval emails per guardian address per day (no mail-bombing). */
  emailsPerAddressPerDay: 3,
  resendAfterSeconds: 60,
  /** Letters and digits without look-alikes (same as invite codes). */
  alphabet: "ABCDEFGHJKMNPQRSTUVWXYZ23456789",
  refLength: 6,
  secretLength: 6,
} as const;

export const DAY_MS = 24 * 60 * 60 * 1000;

/** "abc-def 123" style input -> { ref, secret } or null. Accepts dash, space or no separator. */
export function parseApprovalCode(input: string): { ref: string; secret: string } | null {
  const c = input.toUpperCase().replace(/[\s-]/g, "");
  const { refLength, secretLength, alphabet } = GUARDIAN_POLICY;
  if (c.length !== refLength + secretLength) return null;
  for (const ch of c) if (!alphabet.includes(ch)) return null;
  return { ref: c.slice(0, refLength), secret: c.slice(refLength) };
}

export function formatApprovalCode(ref: string, secret: string): string {
  return `${ref}-${secret}`;
}

export function composeGuardianEmail(code: string): { subject: string; text: string } {
  return {
    subject: "Someone asked you to approve their HeyMey account",
    text:
      `A young person has asked you, as their parent or legal guardian, to approve a HeyMey study account. ` +
      `If you know them and want to help, open HeyMey (app.heymey.app), choose "I am a parent or guardian" and sign in with THIS email address, then open your profile, choose "Parent or guardian", read the notice and enter this approval code: ${code}. ` +
      `The code works once and expires in 7 days. If you do not know who asked, do nothing: nothing is created and the request is erased.`,
  };
}
