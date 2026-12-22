import { describe, expect, it } from "vitest";
import { gmailMailbox } from "../../src/modules/auth/index.js";

describe("gmailMailbox", () => {
  it("ignores dots, +alias, case and googlemail.com", () => {
    expect(gmailMailbox("John.Doe+exams@Gmail.com")).toBe("johndoe");
    expect(gmailMailbox(" johndoe@googlemail.com ")).toBe("johndoe");
  });
  it("is null for other domains and malformed addresses", () => {
    expect(gmailMailbox("john.doe@example.com")).toBeNull();
    expect(gmailMailbox("@gmail.com")).toBeNull();
    expect(gmailMailbox("+x@gmail.com")).toBeNull();
    expect(gmailMailbox("nogmail")).toBeNull();
  });
});
