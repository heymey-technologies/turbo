import { describe, expect, it } from "vitest";
import { composeOtpEmail } from "../../src/modules/auth/index.js";

const purposes = ["login", "delete_account", "guardian_action"] as const;

describe("OTP email template", () => {
  for (const purpose of purposes) {
    describe(purpose, () => {
      const mail = composeOtpEmail(purpose, "482913");

      it("matches the snapshot (plain text and HTML)", () => {
        expect(mail.text).toMatchSnapshot();
        expect(mail.html).toMatchSnapshot();
      });

      it("puts the code in the first line of the text, under one fixed subject", () => {
        expect(mail.subject).toBe("Your HeyMey code");
        expect(mail.text.split("\n")[0]).toBe("Your HeyMey code is 482913.");
        expect(mail.html).toContain(">482913<");
      });

      it("shows the code once in one block, with expiry and the did-not-ask line", () => {
        expect(mail.text.startsWith("Your HeyMey code is 482913.")).toBe(true);
        expect(mail.text).toContain("expires in 10 minutes");
        expect(mail.text).toMatch(/ignore this email/i);
        expect(mail.html.match(/>482913</g)).toHaveLength(1);
        expect(mail.html).toContain("10 minutes");
        expect(mail.html).toMatch(/ignore this email/i);
      });

      it("has no links, images or scripts (section 38 step 2)", () => {
        for (const part of [mail.text, mail.html]) {
          expect(part).not.toMatch(/https?:\/\/|www\./i);
        }
        expect(mail.html).not.toMatch(/<(a|img|script|link|iframe)\b/i);
      });

      it("is minimal: no hidden text, no background images, no external styles or fonts, and small", () => {
        expect(mail.html).toContain('<meta name="color-scheme" content="light">');
        expect(mail.html).not.toMatch(/display:\s*none|visibility:\s*hidden|font-size:\s*0|opacity:\s*0|background(-image)?:\s*url|@import|<style|@font-face/i);
        expect(mail.html.length).toBeLessThan(5000);
        expect(mail.text.length).toBeLessThan(500);
      });

      it("uses no promotional words", () => {
        const words = /\b(free|offer|discount|win|prize|urgent|act now|click|limited time|guarantee)\b/i;
        for (const part of [mail.subject, mail.text, mail.html]) expect(part).not.toMatch(words);
        for (const part of [mail.subject, mail.text]) expect(part).not.toMatch(/[!$]/);
      });
    });
  }

  it("says what the code is for", () => {
    expect(composeOtpEmail("login", "000123").text).toContain("sign in to HeyMey");
    expect(composeOtpEmail("delete_account", "000123").text).toContain("confirms deleting your HeyMey account");
    expect(composeOtpEmail("guardian_action", "000123").text).toContain("young person you look after");
  });

  it("escapes anything that is not a digit, so a bad input cannot inject markup", () => {
    expect(composeOtpEmail("login", "<b>1</b>").html).not.toContain("<b>1</b>");
  });
});
