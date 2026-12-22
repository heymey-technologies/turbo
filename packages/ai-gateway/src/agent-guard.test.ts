import { describe, expect, it } from "vitest";
import {
  AgentLimitError,
  AgentRunGuard,
  acquireRun,
  canonicalHash,
  retryWithBackoff,
  type InFlightCounter,
} from "./agent-guard.js";

const reasonOf = (fn: () => unknown): string | undefined => {
  try {
    fn();
  } catch (e) {
    return e instanceof AgentLimitError ? e.reason : "other";
  }
  return undefined;
};

describe("canonicalHash", () => {
  it("ignores key order and differs on values", () => {
    expect(canonicalHash({ a: 1, b: { c: 2, d: 3 } })).toBe(canonicalHash({ b: { d: 3, c: 2 }, a: 1 }));
    expect(canonicalHash({ a: 1 })).not.toBe(canonicalHash({ a: 2 }));
    expect(canonicalHash([1, 2])).not.toBe(canonicalHash([2, 1]));
  });
});

describe("iteration and tool-call limits", () => {
  it("stops model calls after maxIterations (default 6)", () => {
    const g = new AgentRunGuard();
    for (let i = 0; i < 6; i++) g.beforeModelCall();
    expect(reasonOf(() => g.beforeModelCall())).toBe("MAX_ITERATIONS");
  });
  it("stops after maxToolCalls", () => {
    const g = new AgentRunGuard({ maxToolCalls: 2 });
    g.beforeModelCall();
    g.beforeToolCall("a", 1);
    g.beforeToolCall("b", 1);
    expect(reasonOf(() => g.beforeToolCall("c", 1))).toBe("MAX_TOOL_CALLS");
  });
  it("enforces maxToolCallsPerIteration and resets next iteration", () => {
    const g = new AgentRunGuard({ maxToolCallsPerIteration: 1 });
    g.beforeModelCall();
    g.beforeToolCall("a", 1);
    expect(reasonOf(() => g.beforeToolCall("b", 1))).toBe("MAX_TOOL_CALLS_PER_ITERATION");
    g.beforeModelCall();
    g.beforeToolCall("b", 1);
  });
});

describe("loop detection", () => {
  it("allows 2 repeats of identical calls then stops on the next", () => {
    const g = new AgentRunGuard({ maxToolCalls: 99 });
    g.beforeModelCall();
    g.beforeToolCall("t", { x: 1 });
    g.beforeToolCall("t", { x: 1 });
    g.beforeToolCall("t", { x: 1 });
    expect(reasonOf(() => g.beforeToolCall("t", { x: 1 }))).toBe("REPEATED_TOOL_CALL");
  });
  it("treats different args as different calls", () => {
    const g = new AgentRunGuard({ maxToolCalls: 99 });
    g.beforeModelCall();
    for (let i = 0; i < 8; i++) g.beforeToolCall("t", { x: i });
  });
  it("detects A,B,A,B", () => {
    const g = new AgentRunGuard({ maxToolCalls: 99 });
    g.beforeModelCall();
    g.beforeToolCall("A", 1);
    g.beforeToolCall("B", 1);
    g.beforeToolCall("A", 1);
    expect(reasonOf(() => g.beforeToolCall("B", 1))).toBe("CIRCULAR_TOOL_PATTERN");
  });
  it("detects A,B,C,A,B,C", () => {
    const g = new AgentRunGuard({ maxToolCalls: 99 });
    g.beforeModelCall();
    for (const n of ["A", "B", "C", "A", "B"]) g.beforeToolCall(n, 1);
    expect(reasonOf(() => g.beforeToolCall("C", 1))).toBe("CIRCULAR_TOOL_PATTERN");
  });
});

describe("failures", () => {
  it("stops on consecutive failures and success resets", () => {
    const g = new AgentRunGuard({ maxConsecutiveFailures: 2, maxTotalFailures: 99 });
    g.recordFailure();
    g.recordSuccess();
    g.recordFailure();
    g.recordFailure();
    expect(reasonOf(() => g.beforeModelCall())).toBe("CONSECUTIVE_FAILURES");
  });
  it("stops on total failures", () => {
    const g = new AgentRunGuard({ maxConsecutiveFailures: 99, maxTotalFailures: 3 });
    for (let i = 0; i < 3; i++) {
      g.recordFailure();
      g.recordSuccess();
    }
    expect(reasonOf(() => g.beforeToolCall("a", 1))).toBe("TOTAL_FAILURES");
  });
});

describe("budget", () => {
  it("stops when tokens exceeded", () => {
    const g = new AgentRunGuard({ maxTokens: 100 });
    g.recordUsage({ tokens: 101, costMicroUsd: 0 });
    expect(reasonOf(() => g.beforeModelCall())).toBe("MAX_TOKENS");
  });
  it("stops when cost exceeded", () => {
    const g = new AgentRunGuard({ maxCostMicroUsd: 50 });
    g.recordUsage({ tokens: 1, costMicroUsd: 51 });
    expect(reasonOf(() => g.beforeToolCall("a", 1))).toBe("MAX_COST");
  });
  it("stops on wall clock using the injected clock", () => {
    let t = 0;
    const g = new AgentRunGuard({ maxWallClockMs: 1000 }, { now: () => t });
    g.beforeModelCall();
    t = 1001;
    expect(reasonOf(() => g.beforeModelCall())).toBe("WALL_CLOCK");
  });
  it("snapshot reports totals only", () => {
    const g = new AgentRunGuard();
    g.beforeModelCall();
    g.beforeToolCall("secret-tool", { secret: "pii@example.com" });
    g.recordUsage({ tokens: 5, costMicroUsd: 7 });
    const s = JSON.stringify(g.snapshot());
    expect(s).not.toContain("pii@example.com");
    expect(s).not.toContain("secret-tool");
    expect(g.snapshot()).toMatchObject({ iterations: 1, toolCalls: 1, tokens: 5, costMicroUsd: 7, depth: 0 });
  });
});

describe("recursion", () => {
  it("child depth is limited (default 2)", () => {
    const g = new AgentRunGuard();
    const c1 = g.child();
    const c2 = c1.child();
    expect(c2.snapshot().depth).toBe(2);
    expect(reasonOf(() => c2.child())).toBe("MAX_RECURSION_DEPTH");
  });
  it("children share and cannot reset the parent budget", () => {
    const g = new AgentRunGuard({ maxIterations: 3 });
    g.beforeModelCall();
    const c = g.child();
    c.beforeModelCall();
    c.beforeModelCall();
    expect(reasonOf(() => g.beforeModelCall())).toBe("MAX_ITERATIONS");
    const c2 = g.child();
    expect(reasonOf(() => c2.beforeModelCall())).toBe("MAX_ITERATIONS");
  });
  it("cancelling the parent cancels children", () => {
    const g = new AgentRunGuard();
    const c = g.child();
    g.cancel("stop");
    expect(reasonOf(() => c.beforeModelCall())).toBe("CANCELLED");
  });
});

describe("cancellation", () => {
  it("cancel(reason) makes checks throw CANCELLED", () => {
    const g = new AgentRunGuard();
    g.cancel("user left");
    expect(reasonOf(() => g.beforeModelCall())).toBe("CANCELLED");
  });
  it("external AbortSignal cancels", () => {
    const ac = new AbortController();
    const g = new AgentRunGuard({}, { signal: ac.signal });
    ac.abort();
    expect(reasonOf(() => g.beforeToolCall("a", 1))).toBe("CANCELLED");
  });
  it("pre-aborted signal is honoured", () => {
    const ac = new AbortController();
    ac.abort();
    const g = new AgentRunGuard({}, { signal: ac.signal });
    expect(g.signal.aborted).toBe(true);
  });
  it("race rejects when cancelled mid-await", async () => {
    const g = new AgentRunGuard();
    const p = g.race(new Promise(() => undefined));
    g.cancel("x");
    await expect(p).rejects.toMatchObject({ reason: "CANCELLED" });
  });
  it("race rejects on timeout", async () => {
    const g = new AgentRunGuard();
    await expect(g.race(new Promise(() => undefined), { timeoutMs: 10 })).rejects.toMatchObject({ reason: "TIMEOUT" });
  });
  it("race resolves and propagates rejections", async () => {
    const g = new AgentRunGuard();
    await expect(g.race(Promise.resolve(5), { timeoutMs: 50 })).resolves.toBe(5);
    await expect(g.race(Promise.reject(new Error("boom")))).rejects.toThrow("boom");
  });
  it("race is capped by remaining wall clock", async () => {
    const g = new AgentRunGuard({ maxWallClockMs: 20 });
    await expect(g.race(new Promise(() => undefined))).rejects.toMatchObject({ reason: "WALL_CLOCK" });
  });
});

describe("acquireRun (in-flight cap)", () => {
  const memory = (): InFlightCounter & { n: Map<string, number> } => {
    const n = new Map<string, number>();
    return {
      n,
      increment: async (s) => {
        n.set(s, (n.get(s) ?? 0) + 1);
        return n.get(s)!;
      },
      decrement: async (s) => {
        n.set(s, (n.get(s) ?? 1) - 1);
      },
    };
  };
  it("rejects over the cap, rolls back, and release is idempotent", async () => {
    const c = memory();
    const r1 = await acquireRun(c, "u1", 1);
    await expect(acquireRun(c, "u1", 1)).rejects.toMatchObject({ reason: "TOO_MANY_RUNS" });
    expect(c.n.get("u1")).toBe(1);
    await r1();
    await r1();
    expect(c.n.get("u1")).toBe(0);
    await acquireRun(c, "u1", 1);
    await acquireRun(c, "u2", 1);
  });
});

describe("retryWithBackoff", () => {
  const retryable = () => Object.assign(new Error("r"), { retryable: true });
  const opts = { sleep: async () => undefined, random: () => 0.5 };
  it("retries retryable errors up to maxAttempts", async () => {
    let calls = 0;
    await expect(
      retryWithBackoff(
        async () => {
          calls++;
          throw retryable();
        },
        { maxAttempts: 3, ...opts },
      ),
    ).rejects.toThrow("r");
    expect(calls).toBe(3);
  });
  it("does not retry unmarked errors", async () => {
    let calls = 0;
    await expect(
      retryWithBackoff(async () => {
        calls++;
        throw new Error("fatal");
      }, opts),
    ).rejects.toThrow("fatal");
    expect(calls).toBe(1);
  });
  it("returns on success after a retry", async () => {
    let calls = 0;
    const v = await retryWithBackoff(async () => (++calls < 2 ? Promise.reject(retryable()) : "ok"), opts);
    expect(v).toBe("ok");
  });
  it("hard-caps attempts at 5 even if asked for more", async () => {
    let calls = 0;
    await expect(
      retryWithBackoff(
        async () => {
          calls++;
          throw retryable();
        },
        { maxAttempts: 100, ...opts },
      ),
    ).rejects.toThrow();
    expect(calls).toBe(5);
  });
  it("uses exponential delays with jitter, capped", async () => {
    const delays: number[] = [];
    await expect(
      retryWithBackoff(async () => Promise.reject(retryable()), {
        maxAttempts: 4,
        baseDelayMs: 100,
        maxDelayMs: 250,
        random: () => 1,
        sleep: async (ms) => void delays.push(ms),
      }),
    ).rejects.toThrow();
    expect(delays).toEqual([100, 200, 250]);
  });
  it("stops when the total time cap would be exceeded", async () => {
    let t = 0;
    let calls = 0;
    await expect(
      retryWithBackoff(
        async () => {
          calls++;
          throw retryable();
        },
        {
          maxAttempts: 5,
          baseDelayMs: 100,
          random: () => 1,
          totalTimeMs: 150,
          now: () => t,
          sleep: async (ms) => void (t += ms),
        },
      ),
    ).rejects.toThrow("r");
    expect(calls).toBe(2);
  });
  it("does not retry after abort", async () => {
    const ac = new AbortController();
    let calls = 0;
    await expect(
      retryWithBackoff(
        async () => {
          calls++;
          ac.abort();
          throw retryable();
        },
        { signal: ac.signal, ...opts },
      ),
    ).rejects.toMatchObject({ reason: "CANCELLED" });
    expect(calls).toBe(1);
  });
});
