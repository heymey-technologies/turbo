import { describe, expect, it } from "vitest";
import { createSparksWallet, type SparksStore } from "../../src/modules/economy/wallet/sparks.js";
import { DomainError } from "../../src/shared/errors.js";

/** Mirrors the Prisma store's contract: spend checks key and balance and appends in one step (the database holds an advisory lock). */
class Mem implements SparksStore {
  rows: { userId: string; delta: number; key: string; source: string }[] = [];
  async append(a: { userId: string; delta: number; source: string; key: string }) {
    if (this.rows.some((r) => r.key === a.key)) return false;
    this.rows.push({ userId: a.userId, delta: a.delta, key: a.key, source: a.source });
    return true;
  }
  async spend(a: { userId: string; amount: number; key: string }) {
    if (this.rows.some((r) => r.key === a.key)) return false;
    if (this.sum(a.userId) < a.amount) throw new DomainError("NOT_ENOUGH_SPARKS");
    this.rows.push({ userId: a.userId, delta: -a.amount, key: a.key, source: "spend" });
    return true;
  }
  private sum(u: string) {
    return this.rows.filter((r) => r.userId === u).reduce((n, r) => n + r.delta, 0);
  }
  async balance(u: string) {
    await Promise.resolve(); // a yield point: a read-then-append spend would interleave here
    return this.sum(u);
  }
  async spentSince() {
    return false;
  }
}

describe("Sparks spend is atomic", () => {
  it("10 parallel spends against a balance for one: exactly one succeeds", async () => {
    const store = new Mem();
    const w = createSparksWallet(store);
    await w.creditPurchase("u1", 50, "pay_1");
    const results = await Promise.allSettled(Array.from({ length: 10 }, (_, i) => w.spend("u1", 50, "frame", `k${i}`)));
    expect(results.filter((r) => r.status === "fulfilled" && r.value === true)).toHaveLength(1);
    expect(results.filter((r) => r.status === "rejected" && (r.reason as DomainError).code === "NOT_ENOUGH_SPARKS")).toHaveLength(9);
    expect(await w.balance("u1")).toBe(0);
  });

  it("the same key twice gives one ledger row and one debit", async () => {
    const store = new Mem();
    const w = createSparksWallet(store);
    await w.creditPurchase("u1", 100, "pay_1");
    expect(await w.spend("u1", 40, "frame", "same")).toBe(true);
    expect(await w.spend("u1", 40, "frame", "same")).toBe(false);
    expect(store.rows.filter((r) => r.source === "spend")).toHaveLength(1);
    expect(await w.balance("u1")).toBe(60);
  });

  it("refuses a spend above the balance", async () => {
    const w = createSparksWallet(new Mem());
    await expect(w.spend("u1", 1, "frame", "k")).rejects.toMatchObject({ code: "NOT_ENOUGH_SPARKS" });
  });
});
