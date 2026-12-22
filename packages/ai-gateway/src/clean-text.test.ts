import { describe, expect, it } from "vitest";
import { cleanOption, cleanStem, cleanText } from "./clean-text.js";

const BS = String.fromCharCode(92);

describe("cleanText", () => {
  it("removes heading and bold markup", () => {
    expect(cleanText("## **Which** city is the capital?")).toBe("Which city is the capital?");
  });
  it("removes #* residue", () => {
    expect(cleanText("#* Chennai")).toBe("Chennai");
    expect(cleanText("Chennai *#")).toBe("Chennai");
  });
  it("leaves maths alone", () => {
    const src = `Find $a_b*c$ if ${BS}frac{a}{b} = 2*3`;
    expect(cleanText(src)).toBe(src);
  });
  it("drops stray backslashes and escapes", () => {
    expect(cleanText(`x ${BS}${BS} y ${BS}_ z ${BS}* w`)).toBe("x y _ z w");
  });
  it("keeps blanks, drops underscore emphasis", () => {
    expect(cleanText("Fill ____ and _word_ and snake_case")).toBe("Fill _____ and word and snake_case");
  });
  it("removes page headers and footers", () => {
    expect(cleanText("Which one?\nPage 3 of 9\n- 4 -\n5 / 12\nNext")).toBe("Which one? Next");
  });
  it("joins broken lines and keeps lists", () => {
    expect(cleanText("The capital of\nTamil Nadu is\n\nSecond para")).toBe("The capital of Tamil Nadu is\nSecond para");
    expect(cleanText("Choose:\n(A) one\n(B) two")).toBe("Choose:\n(A) one\n(B) two");
  });
  it("keeps Tamil and Hindi intact", () => {
    const ta = "தமிழ்நாட்டின் தலைநகரம் எது?";
    const hi = "भारत की राजधानी क्या है?";
    expect(cleanText(`**${ta}**`)).toBe(ta);
    expect(cleanText(`## ${hi}`)).toBe(hi);
    expect(cleanText("வணக்கம்* next")).toBe("வணக்கம் next");
  });
  it("keeps C# and is idempotent", () => {
    expect(cleanText("C# and F# are languages")).toBe("C# and F# are languages");
    const once = cleanText(`## **A** #* b${BS}_c\n\nPage 2`);
    expect(cleanText(once)).toBe(once);
  });
  it("handles empty input", () => {
    expect(cleanText(null)).toBe("");
    expect(cleanText("")).toBe("");
  });
});

describe("cleanStem and cleanOption", () => {
  it("strips question numbers on stems only", () => {
    expect(cleanStem("Q. 12. What is 2*3 ?")).toBe("What is 2*3 ?");
    expect(cleanStem("45) Who wrote it?")).toBe("Who wrote it?");
    expect(cleanText("45) Who wrote it?")).toBe("45) Who wrote it?");
  });
  it("strips an option label only when it is its own", () => {
    expect(cleanOption("(B) Madurai", "B")).toBe("Madurai");
    expect(cleanOption("A. P. J. Abdul Kalam", "C")).toBe("A. P. J. Abdul Kalam");
    expect(cleanOption("a) Delhi", "A")).toBe("Delhi");
  });
});
