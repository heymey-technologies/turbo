import { describe, expect, it } from "vitest";
import { createSyllabusModule, type SyllabusRepository } from "../../src/modules/syllabus/index.js";
import { ttlCache } from "../../src/shared/index.js";

function world(ttlMs = 1000, maxKeys?: number) {
  let t = 0;
  let loads = 0;
  const clock = { now: () => new Date(t) };
  const cached = ttlCache<number>({ clock, ttlMs, ...(maxKeys ? { maxKeys } : {}) });
  return { clock, at: (ms: number) => void (t = ms), loads: () => loads, get: (key: string) => cached(key, async () => ++loads) };
}

describe("ttlCache", () => {
  it("keeps a value until the time is up, per key", async () => {
    const w = world();
    expect([await w.get("a"), await w.get("a"), await w.get("b")]).toEqual([1, 1, 2]);
    w.at(999);
    expect(await w.get("a")).toBe(1);
    w.at(1000);
    expect(await w.get("a")).toBe(3);
  });

  it("shares one load between calls that arrive together", async () => {
    const w = world();
    expect(await Promise.all([w.get("a"), w.get("a")])).toEqual([1, 1]);
    expect(w.loads()).toBe(1);
  });

  it("does not keep a failed load", async () => {
    const cached = ttlCache<string>({ clock: { now: () => new Date(0) }, ttlMs: 1000 });
    await expect(cached("a", () => Promise.reject(new Error("db down")))).rejects.toThrow("db down");
    expect(await cached("a", async () => "ok")).toBe("ok");
  });

  it("drops the oldest key over the limit", async () => {
    const w = world(1000, 2);
    for (const k of ["a", "b", "c"]) await w.get(k);
    expect(await w.get("c")).toBe(3);
    expect(await w.get("a")).toBe(4);
  });

  it("the syllabus module reads an exam's topics once while the cache is fresh, and every time without one", async () => {
    let reads = 0;
    const repository = { topicsForExam: async () => (reads++, []) } as unknown as SyllabusRepository;
    const cached = createSyllabusModule({ repository, cache: { clock: { now: () => new Date(0) }, ttlMs: 1000 } });
    await cached.topicsForExam("tnpsc-group-4");
    await cached.topicsForExam("tnpsc-group-4");
    expect(reads).toBe(1);
    const plain = createSyllabusModule({ repository });
    await plain.topicsForExam("tnpsc-group-4");
    await plain.topicsForExam("tnpsc-group-4");
    expect(reads).toBe(3);
  });
});
