// R22: a question nobody has reviewed is labelled unverified, never served as if verified (CLAUDE.md section 6).
import { describe, expect, it } from "vitest";
import { sourceOf } from "../../src/modules/content/domain/question.js";

const noPyq = { examCode: null, paperCode: null, year: null, number: null };

describe("sourceOf", () => {
  it("marks a question with no reviewer as unverified", () => {
    expect(sourceOf({ citation: "c", url: null }, noPyq, null).unverified).toBe(true);
  });

  it("does not mark a reviewed question", () => {
    expect(sourceOf({ citation: "c", url: null }, noPyq, "0199f5a0-aaaa-7000-8000-000000000001")).not.toHaveProperty("unverified");
  });

  it("keeps older callers that pass no reviewer unchanged", () => {
    expect(sourceOf({ citation: "c", url: null }, noPyq)).toEqual({ citation: "c", url: null, pyq: null });
  });
});
