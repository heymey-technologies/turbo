// PERMANENT (Phase 4 referrals). Invite rewards are Points (and a badge trophy) only: never Sparks, never money.
// Never delete, skip or weaken (blueprint §26.2 rule 3). IDs live in MANIFEST.json.
import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import { FakeClock } from "@heymey/testing";
import { assertPointsReason, assertSparksSource, createEconomyProgression } from "../../src/modules/economy/index.js";
import { FakeEconomyRepo, fakePeople } from "../modules/economy.fakes.js";

const firewallError = expect.objectContaining({ code: "FIREWALL_VIOLATION" });
const modules = join(__dirname, "../../src/modules");
function sources(dir: string): string[] {
  return readdirSync(dir).flatMap((f) => {
    const p = join(dir, f);
    return statSync(p).isDirectory() ? sources(p) : p.endsWith(".ts") ? [readFileSync(p, "utf8")] : [];
  });
}

describe("referral firewall", () => {
  it("FW-030 Referrals credit only Points and a badge trophy, through the economy API: never Sparks, never anything worth money", async () => {
    expect(() => assertPointsReason("referral:abc")).not.toThrow();
    expect(() => assertPointsReason("referral:")).toThrow(firewallError);
    for (const s of ["referral", "referral:abc", "invite"]) expect(() => assertSparksSource(s)).toThrow(firewallError);

    const repo = new FakeEconomyRepo();
    const api = createEconomyProgression({
      repository: repo,
      clock: new FakeClock("2026-11-25T04:30:00.000Z"),
      people: fakePeople({}),
      learning: { subjectFullyLit: async () => false },
    });
    const u = "0199f5a0-0000-7000-8000-000000000001";
    expect(await api.awardReferralPoints({ userId: u, referralId: "r1", amount: 100 })).toBe(true);
    expect(await api.awardReferralPoints({ userId: u, referralId: "r1", amount: 100 })).toBe(false);
    expect(repo.points.map((p) => [p.reason, p.delta])).toEqual([["referral:r1", 100]]);
    await expect(api.awardReferralPoints({ userId: u, referralId: "r2", amount: -5 })).rejects.toEqual(firewallError);
    await expect(api.awardReferralPoints({ userId: u, referralId: "r3", amount: 101 })).rejects.toEqual(firewallError);

    const referrals = sources(join(modules, "referrals")).join("\n");
    expect(referrals).not.toMatch(/sparks|wallet|billing|entitlement|razorpay/i);
  });
});
