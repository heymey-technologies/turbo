import { describe, expect, it } from "vitest";
import { composeOtpEmail } from "@heymey/domain/modules/auth";
import { REPLY_TO, buildBrevoPayload, buildResendPayload, buildSmtpMail, domainOf } from "../src/platform/mail-builder.js";

const env = { EMAIL_FROM: "notifications@heymey.app", EMAIL_FROM_NAME: "HeyMey", SMTP_USER: "heymeyapp@gmail.com" };
const otp = composeOtpEmail("login", "482913");
const m = { to: "user@example.com", subject: otp.subject, text: otp.text, html: otp.html };

describe("mail builder", () => {
  it("uses one fixed, plain subject for every code", () => {
    expect(otp.subject).toBe("Your HeyMey code");
    expect(composeOtpEmail("password_reset", "111111").subject).toBe(otp.subject);
    expect(otp.subject).not.toMatch(/[!$\d]|free|urgent|act now/i);
  });

  it("marks the mail as machine-sent, on every provider, and has no list or tracking headers", () => {
    const all = [buildBrevoPayload(env, m).headers, buildSmtpMail(env, m).headers, buildResendPayload(env, m).headers];
    for (const h of all) {
      expect(h).toMatchObject({ "Auto-Submitted": "auto-generated" });
      expect(Object.keys(h).join(",")).not.toMatch(/unsubscribe|precedence|tracking/i);
    }
  });

  it("sends multipart text and html, with no links, images or tracking", () => {
    const b = buildBrevoPayload(env, m);
    expect(b.textContent).toContain("482913");
    expect(b.htmlContent).toContain(">482913<");
    for (const part of [b.textContent, b.htmlContent ?? ""]) expect(part).not.toMatch(/https?:\/\/|<img|<a\b/i);
  });

  it("Brevo sends from the heymey.app address with one From name and a Reply-To", () => {
    const b = buildBrevoPayload(env, m);
    expect(b.sender).toEqual({ email: "notifications@heymey.app", name: "HeyMey" });
    expect(b.replyTo.email).toBe(REPLY_TO);
  });

  it("Gmail SMTP sends from the Gmail account, never claiming heymey.app", () => {
    const s = buildSmtpMail(env, m, "abc");
    expect(s.from).toEqual({ name: "HeyMey", address: "heymeyapp@gmail.com" });
    expect(s.messageId).toBe("<abc@gmail.com>");
    expect(s.replyTo).toBe(REPLY_TO);
  });

  it("SMTP uses SMTP_FROM (a verified alias) and its domain in the Message-ID", () => {
    const s = buildSmtpMail({ ...env, SMTP_FROM: "notifications@heymey.app" }, m, "abc");
    expect(s.from.address).toBe("notifications@heymey.app");
    expect(s.messageId).toBe("<abc@heymey.app>");
  });

  it("strips line breaks so a subject or name cannot inject a header", () => {
    const s = buildSmtpMail({ ...env, EMAIL_FROM_NAME: "Hey\r\nBcc: x@y.z" }, { ...m, subject: "a\r\nBcc: x@y.z" });
    expect(s.subject).not.toMatch(/[\r\n]/);
    expect(s.from.name).not.toMatch(/[\r\n]/);
  });

  it("Resend payload carries the same From and Reply-To", () => {
    const r = buildResendPayload(env, m);
    expect(r.from).toBe("HeyMey <notifications@heymey.app>");
    expect(r.reply_to).toBe(REPLY_TO);
  });

  it("domainOf falls back to heymey.app", () => {
    expect(domainOf("a@b.co")).toBe("b.co");
    expect(domainOf("nonsense")).toBe("heymey.app");
  });
});
