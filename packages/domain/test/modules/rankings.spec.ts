import { describe, expect, it } from "vitest";
import { createFocusModule, rankBoard, type FocusStore } from "../../src/modules/focus/index.js";

const person = (displayName: string) => ({ displayName, avatarId: null });

describe("rankBoard", () => {
  it("ranks listed people by score, ties share a rank, and skips people who are not listed or have no time", () => {
    const scores = new Map([
      ["a", 300],
      ["b", 500],
      ["c", 300],
      ["hidden", 900],
      ["zero", 0],
      ["d", 100],
    ]);
    const people = new Map([
      ["a", person("Anu")],
      ["b", person("Bala")],
      ["c", person("Chitra")],
      ["d", person("Devi")],
      ["zero", person("Zero")],
    ]);
    const r = rankBoard({ scores, people, me: "c", limit: 10 });
    expect(r.entries.map((e) => [e.rank, e.displayName, e.value])).toEqual([
      [1, "Bala", 500],
      [2, "Anu", 300],
      [2, "Chitra", 300],
      [4, "Devi", 100],
    ]);
    expect(r.entries.find((e) => e.isMe)?.displayName).toBe("Chitra");
    expect(r.total).toBe(4);
  });

  it("pins my row even when I am outside the top list", () => {
    const scores = new Map([
      ["a", 50],
      ["b", 40],
      ["me", 10],
    ]);
    const people = new Map([
      ["a", person("Anu")],
      ["b", person("Bala")],
      ["me", person("Me")],
    ]);
    const r = rankBoard({ scores, people, me: "me", limit: 2 });
    expect(r.entries).toHaveLength(2);
    expect(r.me).toMatchObject({ rank: 3, displayName: "Me", value: 10, isMe: true });
  });

  it("gives no rank to me when I am not listed, and an empty board stays empty", () => {
    const r = rankBoard({ scores: new Map([["me", 100]]), people: new Map(), me: "me", limit: 10 });
    expect(r.entries).toEqual([]);
    expect(r.me).toBeNull();
    expect(r.total).toBe(0);
  });
});

describe("focus periodTotals", () => {
  it("sums finished focus seconds in the IST week or month", async () => {
    const calls: { from: Date; to: Date }[] = [];
    const store = {
      totals: async (ids: string[], from: Date, to: Date) => {
        calls.push({ from, to });
        return new Map(ids.map((id) => [id, 60]));
      },
    } as unknown as FocusStore;
    const focus = createFocusModule({ store, now: () => new Date("2026-11-30T10:00:00Z") });
    const w = await focus.periodTotals(["a"], "week");
    expect(w.totals.get("a")).toBe(60);
    expect(w.from.toISOString()).toBe("2026-11-29T18:30:00.000Z");
    const m = await focus.periodTotals(["a"], "month");
    expect(m.from.toISOString()).toBe("2026-10-31T18:30:00.000Z");
    expect(m.to.toISOString()).toBe("2026-11-30T18:30:00.000Z");
  });
});
