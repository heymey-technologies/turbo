// Release 2.1: Desk Expo Challenge bank rules (the Prisma adapter is covered by the API integration test).
import { describe, expect, it } from "vitest";
import { canEditExpoBank, createExpoBank, expoQuestionProblem, type ExpoBankStore, type ExpoQuestionInputDto } from "../../src/modules/content/index.js";

const base: ExpoQuestionInputDto = {
  setName: "expo-challenge-ssc-cgl",
  stem: "Which number comes next: 2, 4, 8, 16?",
  options: [
    { id: "A", text: "24" },
    { id: "B", text: "32" },
  ],
  correctOptionId: "B",
  explanation: "Each number doubles.",
  active: true,
};

describe("expo bank", () => {
  it("accepts a complete question", () => {
    expect(expoQuestionProblem(base)).toBeNull();
  });

  it("refuses a key outside the options, repeated letters and pictures without a description", () => {
    expect(expoQuestionProblem({ ...base, correctOptionId: "C" })?.path).toBe("correctOptionId");
    expect(expoQuestionProblem({ ...base, options: [base.options[0]!, base.options[0]!] })?.path).toBe("options");
    expect(expoQuestionProblem({ ...base, imageUrl: "https://cdn.heymey.app/a.png" })?.path).toBe("imageAlt");
    expect(expoQuestionProblem({ ...base, options: [{ id: "A", text: "", imageUrl: "https://cdn.heymey.app/a.png" }, base.options[1]!] })?.path).toBe("options.0");
    expect(expoQuestionProblem({ ...base, options: [{ id: "A", text: "" }, base.options[1]!] })?.path).toBe("options.0");
  });

  it("saves only valid input", async () => {
    const saved: ExpoQuestionInputDto[] = [];
    const store: ExpoBankStore = {
      list: async () => [],
      setCounts: async () => [{ setName: "expo-challenge-1", active: 12 }],
      save: async (input) => {
        saved.push(input);
        return { ...input, id: "0199f5a0-0000-7000-8000-000000000001", updatedAt: "2026-12-01T00:00:00.000Z" } as never;
      },
    };
    const bank = createExpoBank({ store });
    await expect(bank.save({ ...base, correctOptionId: "Z" }, "staff", new Date())).rejects.toMatchObject({ code: "VALIDATION_FAILED" });
    await bank.save(base, "staff", new Date());
    expect(saved).toHaveLength(1);
    expect((await bank.list()).sets).toEqual([{ setName: "expo-challenge-1", active: 12 }]);
  });

  it("lets Ops, Admin and Publishers edit", () => {
    expect(canEditExpoBank(["OPS"])).toBe(true);
    expect(canEditExpoBank(["PUBLISHER"])).toBe(true);
    expect(canEditExpoBank(["SUPPORT_AGENT", "ASPIRANT"])).toBe(false);
  });
});
