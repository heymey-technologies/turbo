import { describe, expect, it } from "vitest";
import {
  acceptInvite,
  hashToken,
  inviteToInstitution,
  onboardingStatus,
  previewInvite,
  resendInvite,
  revokeInvite,
  type InviteDeps,
  type InviteRow,
  type InviteStore,
} from "../../src/modules/institutions/application/invites.js";
import { composeInviteEmail } from "../../src/modules/institutions/domain/invite-email.js";

const INST = "0192f0c4-0000-7000-8000-0000000000c1";
const actor = { userId: "staff-1", role: "ADMIN" };

function harness(opts: { mailFails?: boolean } = {}) {
  const rows = new Map<string, InviteRow & { hash: string }>();
  const sent: { to: string; subject: string; text: string; html: string }[] = [];
  const audits: { action: string; after?: unknown }[] = [];
  const provisioned: unknown[] = [];
  let now = new Date("2026-12-01T05:00:00Z");
  let n = 0;
  let t = 0;
  const store: InviteStore = {
    create: async (i) => {
      const row = { id: `i${++n}`, institutionId: i.institutionId, email: i.email, contactName: i.contactName, role: i.role, status: "invited" as const, createdAt: i.at, expiresAt: i.expiresAt, lastSentAt: null, sendCount: 1, acceptedAt: null, hash: i.tokenHash };
      rows.set(row.id, row);
      return row;
    },
    byId: async (id) => rows.get(id) ?? null,
    byTokenHash: async (h) => [...rows.values()].find((r) => r.hash === h) ?? null,
    listFor: async () => [...rows.values()],
    rotate: async (id, hash, expiresAt) => {
      const r = rows.get(id);
      if (!r || !["invited", "expired"].includes(r.status)) return false;
      Object.assign(r, { hash, expiresAt, status: "invited", sendCount: r.sendCount + 1 });
      return true;
    },
    markSent: async (id, at) => void (rows.get(id)!.lastSentAt = at),
    markAccepted: async (id, _u, at) => {
      const r = rows.get(id)!;
      if (r.status !== "invited") return false;
      Object.assign(r, { status: "accepted", acceptedAt: at });
      return true;
    },
    revoke: async (id) => {
      const r = rows.get(id)!;
      if (!["invited", "expired"].includes(r.status)) return false;
      r.status = "revoked";
      return true;
    },
    markExpired: async (id) => void (rows.get(id)!.status = "expired"),
  };
  const d: InviteDeps = {
    store,
    institution: async (id) => (id === INST ? { id, name: "Sunrise College", status: "active" } : null),
    mailer: {
      send: async (m) => {
        if (opts.mailFails) throw new Error("provider down");
        sent.push(m);
      },
    },
    provision: async (p) => void provisioned.push(p),
    audit: { record: async (e) => void audits.push(e) },
    now: () => now,
    deskOrigin: "https://desk.heymey.app/",
    randomToken: () => `tok${++t}`,
  };
  return { d, rows, sent, audits, provisioned, advance: (ms: number) => void (now = new Date(now.getTime() + ms)) };
}

describe("institution invitation email", () => {
  const mail = composeInviteEmail({ institutionName: "Sunrise <College>", contactName: "Meena", role: "INSTITUTION_ADMIN", link: "https://desk.heymey.app/invite#abc", expiresAt: new Date("2026-12-08T00:00:00Z") });
  it("has a subject, an HTML body and a plain-text twin with the link and next steps", () => {
    expect(mail.subject).toBe("Set up Sunrise <College> on HeyMey");
    expect(mail.text).toContain("https://desk.heymey.app/invite#abc");
    expect(mail.text).toContain("What happens next");
    expect(mail.text).toContain("Hello Meena,");
    expect(mail.html).toContain('href="https://desk.heymey.app/invite#abc"');
    expect(mail.html).toContain("lang=\"en\"");
  });
  it("escapes what staff typed", () => {
    expect(mail.html).toContain("Sunrise &lt;College&gt;");
    expect(mail.html).not.toContain("<College>");
  });
  it("tells a mentor something different from an administrator", () => {
    const m = composeInviteEmail({ institutionName: "X", contactName: null, role: "MENTOR", link: "https://d/invite#t", expiresAt: new Date("2026-12-08T00:00:00Z") });
    expect(m.text).toContain("mentor");
    expect(m.text).toContain("Hello,");
  });
});

describe("inviting", () => {
  it("emails a single-use link and stores only a hash", async () => {
    const h = harness();
    const r = await inviteToInstitution(h.d, actor, INST, { email: " Meena@Sunrise.EDU ", contactName: "Meena", role: "INSTITUTION_ADMIN" });
    expect(r.delivered).toBe(true);
    expect(r.invite).toMatchObject({ email: "meena@sunrise.edu", status: "invited", sendCount: 1 });
    expect(r.invite.lastSentAt).not.toBeNull();
    expect(h.sent[0]!.text).toContain("https://desk.heymey.app/invite#tok1");
    expect([...h.rows.values()][0]!.hash).toBe(hashToken("tok1"));
    expect(JSON.stringify(h.audits)).not.toContain("tok1");
    expect(JSON.stringify(h.audits)).not.toContain("meena@");
  });
  it("reports when the email could not be sent, and the invite can be resent", async () => {
    const h = harness({ mailFails: true });
    const r = await inviteToInstitution(h.d, actor, INST, { email: "a@b.in", role: "MENTOR" });
    expect(r.delivered).toBe(false);
    expect(r.invite.lastSentAt).toBeNull();
  });
  it("refuses an unknown institution", async () => {
    await expect(inviteToInstitution(harness().d, actor, "nope", { email: "a@b.in", role: "MENTOR" })).rejects.toMatchObject({ code: "INSTITUTION_NOT_FOUND" });
  });
});

describe("accepting", () => {
  it("previews with a masked address, then provisions once for the invited email", async () => {
    const h = harness();
    await inviteToInstitution(h.d, actor, INST, { email: "meena@sunrise.edu", role: "INSTITUTION_ADMIN" });
    const p = await previewInvite(h.d, "tok1");
    expect(p).toMatchObject({ institutionName: "Sunrise College", role: "INSTITUTION_ADMIN" });
    expect(p.emailHint).toBe("m****@sunrise.edu");
    const done = await acceptInvite(h.d, { userId: "u9", email: "Meena@Sunrise.edu" }, "tok1");
    expect(done).toEqual({ institutionId: INST, role: "INSTITUTION_ADMIN" });
    expect(h.provisioned).toHaveLength(1);
    await expect(acceptInvite(h.d, { userId: "u9", email: "meena@sunrise.edu" }, "tok1")).rejects.toMatchObject({ code: "INVITE_ALREADY_USED" });
    expect(h.provisioned).toHaveLength(1);
  });
  it("refuses a different signed-in email", async () => {
    const h = harness();
    await inviteToInstitution(h.d, actor, INST, { email: "meena@sunrise.edu", role: "MENTOR" });
    await expect(acceptInvite(h.d, { userId: "u2", email: "other@x.in" }, "tok1")).rejects.toMatchObject({ code: "INVITE_EMAIL_MISMATCH" });
    await expect(acceptInvite(h.d, { userId: "u2", email: null }, "tok1")).rejects.toMatchObject({ code: "INVITE_EMAIL_MISMATCH" });
    expect(h.provisioned).toEqual([]);
  });
  it("expires after seven days", async () => {
    const h = harness();
    await inviteToInstitution(h.d, actor, INST, { email: "m@x.in", role: "MENTOR" });
    h.advance(7 * 24 * 3600 * 1000 + 1);
    await expect(previewInvite(h.d, "tok1")).rejects.toMatchObject({ code: "INVITE_EXPIRED" });
    await expect(acceptInvite(h.d, { userId: "u", email: "m@x.in" }, "tok1")).rejects.toMatchObject({ code: "INVITE_EXPIRED" });
  });
  it("rejects a token nobody issued", async () => {
    await expect(previewInvite(harness().d, "nope")).rejects.toMatchObject({ code: "INVITE_INVALID" });
  });
});

describe("resend and revoke", () => {
  it("resend replaces the link, so the old one stops working", async () => {
    const h = harness();
    await inviteToInstitution(h.d, actor, INST, { email: "m@x.in", role: "MENTOR" });
    h.advance(8 * 24 * 3600 * 1000);
    const r = await resendInvite(h.d, actor, INST, "i1");
    expect(r.invite).toMatchObject({ status: "invited", sendCount: 2 });
    await expect(previewInvite(h.d, "tok1")).rejects.toMatchObject({ code: "INVITE_INVALID" });
    expect((await previewInvite(h.d, "tok2")).role).toBe("MENTOR");
  });
  it("cannot resend an accepted invite, and revoke kills the link", async () => {
    const h = harness();
    await inviteToInstitution(h.d, actor, INST, { email: "m@x.in", role: "MENTOR" });
    expect(await revokeInvite(h.d, actor, INST, "i1")).toEqual({ revoked: true });
    await expect(previewInvite(h.d, "tok1")).rejects.toMatchObject({ code: "INVITE_INVALID" });
    await expect(resendInvite(h.d, actor, INST, "i1")).rejects.toMatchObject({ code: "INVITE_INVALID" });
    const h2 = harness();
    await inviteToInstitution(h2.d, actor, INST, { email: "m@x.in", role: "MENTOR" });
    await acceptInvite(h2.d, { userId: "u", email: "m@x.in" }, "tok1");
    await expect(resendInvite(h2.d, actor, INST, "i1")).rejects.toMatchObject({ code: "INVITE_ALREADY_USED" });
  });
  it("will not touch another institution's invite", async () => {
    const h = harness();
    await inviteToInstitution(h.d, actor, INST, { email: "m@x.in", role: "MENTOR" });
    await expect(revokeInvite(h.d, actor, "other-inst", "i1")).rejects.toMatchObject({ code: "INVITE_INVALID" });
  });
});

describe("onboarding status", () => {
  const inv = (status: string, role = "INSTITUTION_ADMIN") => ({ status, role }) as never;
  it("moves from invited to accepted to active", () => {
    expect(onboardingStatus({ invites: [], hasLiveSeatPlan: false, batchCount: 0 })).toBe("not_invited");
    expect(onboardingStatus({ invites: [inv("invited")], hasLiveSeatPlan: false, batchCount: 0 })).toBe("invited");
    expect(onboardingStatus({ invites: [inv("accepted")], hasLiveSeatPlan: false, batchCount: 0 })).toBe("accepted");
    expect(onboardingStatus({ invites: [inv("accepted")], hasLiveSeatPlan: true, batchCount: 0 })).toBe("active");
    expect(onboardingStatus({ invites: [inv("accepted", "MENTOR")], hasLiveSeatPlan: true, batchCount: 1 })).toBe("not_invited");
  });
});
